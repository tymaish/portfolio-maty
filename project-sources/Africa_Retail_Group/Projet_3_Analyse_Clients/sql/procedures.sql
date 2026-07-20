-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 3 : ANALYSE CLIENTS
-- ============================================================================
-- Fichier : procedures.sql
-- Description : 5 procédures stockées pour l'analyse client
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- Suppression des procédures existantes
DROP PROCEDURE IF EXISTS sp_rapport_client;
DROP PROCEDURE IF EXISTS sp_analyse_campagne;
DROP PROCEDURE IF EXISTS sp_segmentation_rfm_dynamique;
DROP PROCEDURE IF EXISTS sp_alerte_churn;
DROP PROCEDURE IF EXISTS sp_analyse_satisfaction;

-- ============================================================================
-- PROCÉDURE 1 : Rapport détaillé d'un client
-- Description : Génère un rapport complet pour un client donné
-- Paramètres : p_id_client (VARCHAR) - Identifiant du client
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_rapport_client(
    IN p_id_client VARCHAR(20)
)
BEGIN
    IF p_id_client IS NULL THEN
        SELECT 'Erreur : Le paramètre p_id_client est obligatoire' AS Message;
    ELSE
        -- Profil RFM du client
        SELECT 'PROFIL RFM' AS Section,
               ID_Client, Segment_RFM, Score_RFM,
               Dernier_Achat, Recence_Jours, Frequence,
               Montant_Total, Panier_Moyen
        FROM segmentation_rfm
        WHERE ID_Client = p_id_client;

        -- Score de fidélité
        SELECT 'SCORING FIDÉLITÉ' AS Section,
               ID_Client, Score_Global, Niveau_Fidelite, Prob_Churn,
               ROUND(Prob_Churn * 100, 2) AS Prob_Churn_Pct,
               CASE
                   WHEN Prob_Churn > 0.7 THEN 'Risque critique'
                   WHEN Prob_Churn > 0.5 THEN 'Risque élevé'
                   WHEN Prob_Churn > 0.3 THEN 'Risque modéré'
                   ELSE 'Faible risque'
               END AS Niveau_Risque_Churn
        FROM scoring_client
        WHERE ID_Client = p_id_client;

        -- Dernières transactions
        SELECT 'DERNIÈRES TRANSACTIONS' AS Section,
               ID_Transaction, Date_Transaction, ID_Produit,
               Type_Transaction, Quantite, Montant_Net,
               Mode_Paiement, Statut_Commande
        FROM transactions_clients
        WHERE ID_Client = p_id_client
        ORDER BY Date_Transaction DESC
        LIMIT 10;

        -- Historique satisfaction
        SELECT 'SATISFACTION' AS Section,
               Date_Sondage, Canal_Sondage,
               Score_Global, Score_Qualite, Score_Prix,
               Score_Service, Score_Livraison, NPS_Categorie, Recommande
        FROM satisfaction_client
        WHERE ID_Client = p_id_client
        ORDER BY Date_Sondage DESC
        LIMIT 5;

        -- Retours
        SELECT 'RETOURS' AS Section,
               ID_Retour, Date_Retour, ID_Produit, Motif,
               Quantite, Montant_Remboursement, Statut, Delai_Traitement_Jours
        FROM retours_produits
        WHERE ID_Client = p_id_client
        ORDER BY Date_Retour DESC
        LIMIT 5;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_rapport_client('C001');

-- ============================================================================
-- PROCÉDURE 2 : Analyse de l'efficacité d'une campagne
-- Description : Analyse détaillée d'une campagne marketing
-- Paramètres : p_id_campagne (VARCHAR) - Identifiant de la campagne
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_analyse_campagne(
    IN p_id_campagne VARCHAR(20)
)
BEGIN
    DECLARE v_nom_campagne VARCHAR(200);

    SELECT Nom_Campagne INTO v_nom_campagne
    FROM campagnes_marketing
    WHERE ID_Campagne = p_id_campagne;

    IF v_nom_campagne IS NULL THEN
        SELECT CONCAT('Erreur : Campagne ', p_id_campagne, ' introuvable') AS Message;
    ELSE
        -- Informations de la campagne
        SELECT ID_Campagne, Nom_Campagne, Type_Campagne,
               Date_Debut, Date_Fin, Objectif,
               Budget_FCFA, Nb_Cibles, Nb_Reponses, Nb_Conversions,
               Revenu_Genere, Taux_Reponse_Pct, Taux_Conversion_Pct, ROI_Pct
        FROM campagnes_marketing
        WHERE ID_Campagne = p_id_campagne;

        -- Analyse de rentabilité
        SELECT
            v_nom_campagne AS Campagne,
            Budget_FCFA,
            Revenu_Genere,
            Revenu_Genere - Budget_FCFA AS Profit_Net_FCFA,
            ROI_Pct,
            CASE
                WHEN ROI_Pct > 200 THEN 'Excellente'
                WHEN ROI_Pct > 100 THEN 'Très bonne'
                WHEN ROI_Pct > 0 THEN 'Rentable'
                WHEN ROI_Pct > -50 THEN 'Peu rentable'
                ELSE 'Non rentable'
            END AS Appreciation,
            ROUND(Budget_FCFA * 1.0 / NULLIF(Nb_Conversions, 0), 0) AS Cout_Acquisition_Client_FCFA
        FROM campagnes_marketing
        WHERE ID_Campagne = p_id_campagne;

        -- Comparaison avec la moyenne des campagnes du même type
        SELECT cm.Type_Campagne,
               ROUND(AVG(cm.ROI_Pct), 2) AS ROI_Moyen_Type_Pct,
               ROUND(AVG(cm.Taux_Conversion_Pct), 2) AS Taux_Conversion_Moyen_Pct,
               (SELECT ROI_Pct FROM campagnes_marketing WHERE ID_Campagne = p_id_campagne) AS ROI_Campagne_Pct,
               (SELECT ROI_Pct FROM campagnes_marketing WHERE ID_Campagne = p_id_campagne)
                   - ROUND(AVG(cm.ROI_Pct), 2) AS Ecart_Vs_Moyenne_Pct
        FROM campagnes_marketing cm
        WHERE cm.Type_Campagne = (SELECT Type_Campagne FROM campagnes_marketing WHERE ID_Campagne = p_id_campagne)
        GROUP BY cm.Type_Campagne;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_analyse_campagne('CAMP001');

-- ============================================================================
-- PROCÉDURE 3 : Segmentation RFM dynamique
-- Description : Recalcule la segmentation RFM à partir des transactions
-- Paramètres : p_periode_debut (DATE) - Début de la période d'analyse
--                       p_periode_fin (DATE) - Fin de la période d'analyse
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_segmentation_rfm_dynamique(
    IN p_periode_debut DATE,
    IN p_periode_fin DATE
)
BEGIN
    IF p_periode_debut IS NULL OR p_periode_fin IS NULL THEN
        SELECT 'Erreur : Les dates de début et fin sont obligatoires' AS Message;
    ELSEIF p_periode_debut > p_periode_fin THEN
        SELECT 'Erreur : La date de début doit être antérieure à la date de fin' AS Message;
    ELSE
        -- Calcul RFM brut
        WITH rfm_calc AS (
            SELECT ID_Client,
                   DATEDIFF(p_periode_fin, MAX(Date_Transaction)) AS Recence_Jours,
                   COUNT(DISTINCT ID_Transaction) AS Frequence,
                   SUM(Montant_Net) AS Montant_Total_FCFA
            FROM transactions_clients
            WHERE Type_Transaction = 'Achat'
              AND Statut_Commande = 'Livrée'
              AND Date_Transaction BETWEEN p_periode_debut AND p_periode_fin
            GROUP BY ID_Client
        ),
        rfm_scored AS (
            SELECT ID_Client, Recence_Jours, Frequence, Montant_Total_FCFA,
                   NTILE(5) OVER (ORDER BY Recence_Jours DESC) AS S_Recence,
                   NTILE(5) OVER (ORDER BY Frequence) AS S_Frequence,
                   NTILE(5) OVER (ORDER BY Montant_Total_FCFA) AS S_Montant
            FROM rfm_calc
        )
        SELECT ID_Client, Recence_Jours, Frequence, Montant_Total_FCFA,
               S_Recence AS Score_Recence, S_Frequence AS Score_Frequence, S_Montant AS Score_Montant,
               S_Recence + S_Frequence + S_Montant AS Score_RFM,
               CASE
                   WHEN S_Recence + S_Frequence + S_Montant >= 13 THEN 'Champions'
                   WHEN S_Recence >= 4 AND S_Frequence >= 3 THEN 'Clients fidèles'
                   WHEN S_Recence >= 4 AND S_Montant >= 3 THEN 'Dépensiers récents'
                   WHEN S_Frequence >= 4 AND S_Montant >= 3 THEN 'Clients loyaux à risque'
                   WHEN S_Recence <= 2 AND S_Frequence >= 3 THEN 'Clients à réactiver'
                   WHEN S_Recence <= 2 AND S_Montant >= 4 THEN 'Grands clients perdus'
                   WHEN S_Recence + S_Frequence + S_Montant <= 4 THEN 'Clients perdus'
                   ELSE 'Clients moyens'
               END AS Segment_Calcule,
               ROUND(Montant_Total_FCFA / NULLIF(Frequence, 0)) AS Panier_Moyen_FCFA
        FROM rfm_scored
        ORDER BY Score_RFM DESC;

        -- Répartition par segment
        WITH rfm_calc AS (
            SELECT ID_Client,
                   DATEDIFF(p_periode_fin, MAX(Date_Transaction)) AS Recence_Jours,
                   COUNT(DISTINCT ID_Transaction) AS Frequence,
                   SUM(Montant_Net) AS Montant_Total_FCFA
            FROM transactions_clients
            WHERE Type_Transaction = 'Achat'
              AND Statut_Commande = 'Livrée'
              AND Date_Transaction BETWEEN p_periode_debut AND p_periode_fin
            GROUP BY ID_Client
        ),
        rfm_scored AS (
            SELECT ID_Client,
                   NTILE(5) OVER (ORDER BY Recence_Jours DESC) AS S_Recence,
                   NTILE(5) OVER (ORDER BY Frequence) AS S_Frequence,
                   NTILE(5) OVER (ORDER BY Montant_Total_FCFA) AS S_Montant,
                   Montant_Total_FCFA
            FROM rfm_calc
        )
        SELECT
            CASE
                WHEN S_Recence + S_Frequence + S_Montant >= 13 THEN 'Champions'
                WHEN S_Recence + S_Frequence + S_Montant <= 4 THEN 'Clients perdus'
                ELSE 'Autres segments'
            END AS Segment,
            COUNT(*) AS Nombre_Clients,
            SUM(Montant_Total_FCFA) AS CA_Segment_FCFA,
            ROUND(AVG(Montant_Total_FCFA)) AS CA_Moyen_Client_FCFA
        FROM rfm_scored
        GROUP BY Segment
        ORDER BY CA_Segment_FCFA DESC;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_segmentation_rfm_dynamique('2024-01-01', '2024-12-31');

-- ============================================================================
-- PROCÉDURE 4 : Alerte churn - clients à risque
-- Description : Identifie et catégorise les clients à risque de churn
-- Paramètres : p_seuil_churn (DECIMAL) - Seuil de probabilité de churn (0-1)
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_alerte_churn(
    IN p_seuil_churn DECIMAL(5,4)
)
BEGIN
    IF p_seuil_churn IS NULL OR p_seuil_churn <= 0 OR p_seuil_churn > 1 THEN
        SET p_seuil_churn = 0.5;  -- Seuil par défaut 50%
    END IF;

    -- Liste des clients à risque
    SELECT sc.ID_Client,
           sc.Niveau_Fidelite,
           sc.Score_Global,
           ROUND(sc.Prob_Churn * 100, 2) AS Prob_Churn_Pct,
           rfm.Segment_RFM,
           rfm.Recence_Jours,
           rfm.Frequence,
           rfm.Montant_Total AS CA_Historique_FCFA,
           rfm.Panier_Moyen,
           CASE
               WHEN sc.Prob_Churn >= 0.7 THEN 'Critique - Contact immédiat'
               WHEN sc.Prob_Churn >= 0.5 THEN 'Élevé - Offre de rétention'
               WHEN sc.Prob_Churn >= 0.3 THEN 'Modéré - Suivi personnalisé'
               ELSE 'Faible - Maintenir engagement'
           END AS Action_Recommandee,
           CASE
               WHEN sc.Prob_Churn >= 0.7 THEN 'Appel téléphonique + offre exclusive'
               WHEN sc.Prob_Churn >= 0.5 THEN 'Email personnalisé + remise'
               WHEN sc.Prob_Churn >= 0.3 THEN 'Newsletter ciblée + programme fidélité'
               ELSE 'Communication standard'
           END AS Canal_Recommande
    FROM scoring_client sc
    JOIN segmentation_rfm rfm ON sc.ID_Client = rfm.ID_Client
    WHERE sc.Prob_Churn >= p_seuil_churn
    ORDER BY sc.Prob_Churn DESC;

    -- Synthèse par niveau de risque
    SELECT
        CASE
            WHEN Prob_Churn >= 0.7 THEN 'Critique (>=70%)'
            WHEN Prob_Churn >= 0.5 THEN 'Élevé (50-70%)'
            WHEN Prob_Churn >= 0.3 THEN 'Modéré (30-50%)'
            ELSE 'Faible (<30%)'
        END AS Niveau_Risque,
        COUNT(*) AS Nombre_Clients,
        ROUND(AVG(Montant_Total)) AS CA_Moyen_Par_Client_FCFA,
        SUM(Montant_Total) AS CA_Total_Risque_FCFA,
        ROUND(AVG(Prob_Churn) * 100, 2) AS Prob_Churn_Moy_Pct
    FROM scoring_client sc
    JOIN segmentation_rfm rfm ON sc.ID_Client = rfm.ID_Client
    WHERE sc.Prob_Churn >= p_seuil_churn
    GROUP BY Niveau_Risque
    ORDER BY Prob_Churn_Moy_Pct DESC;
END //

DELIMITER ;
-- Exécution : CALL sp_alerte_churn(0.3);
-- Exécution : CALL sp_alerte_churn(NULL);  -- Seuil par défaut 50%

-- ============================================================================
-- PROCÉDURE 5 : Analyse de la satisfaction client
-- Description : Analyse complète de la satisfaction avec recommandations
-- Paramètres : p_periode_debut (DATE) - Début de la période
--                       p_periode_fin (DATE) - Fin de la période
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_analyse_satisfaction(
    IN p_periode_debut DATE,
    IN p_periode_fin DATE
)
BEGIN
    IF p_periode_debut IS NULL OR p_periode_fin IS NULL THEN
        SELECT 'Erreur : Les dates de début et fin sont obligatoires' AS Message;
    ELSE
        -- Scores moyens de satisfaction
        SELECT 'SCORES MOYENS' AS Section,
               COUNT(*) AS Nombre_Reponses,
               ROUND(AVG(Score_Global), 2) AS Score_Global_Moyen,
               ROUND(AVG(Score_Qualite), 2) AS Score_Qualite,
               ROUND(AVG(Score_Prix), 2) AS Score_Prix,
               ROUND(AVG(Score_Service), 2) AS Score_Service,
               ROUND(AVG(Score_Livraison), 2) AS Score_Livraison
        FROM satisfaction_client
        WHERE Date_Sondage BETWEEN p_periode_debut AND p_periode_fin;

        -- NPS détaillé
        SELECT 'NPS DÉTAILLÉ' AS Section,
               COUNT(CASE WHEN NPS_Categorie = 'Promoteur' THEN 1 END) AS Promoteurs,
               COUNT(CASE WHEN NPS_Categorie = 'Passif' THEN 1 END) AS Passifs,
               COUNT(CASE WHEN NPS_Categorie = 'Détracteur' THEN 1 END) AS Detracteurs,
               COUNT(*) AS Total,
               ROUND((COUNT(CASE WHEN NPS_Categorie = 'Promoteur' THEN 1 END)
                    - COUNT(CASE WHEN NPS_Categorie = 'Détracteur' THEN 1 END))
                    * 100.0 / COUNT(*), 2) AS NPS_Score,
               CASE
                   WHEN (COUNT(CASE WHEN NPS_Categorie = 'Promoteur' THEN 1 END)
                       - COUNT(CASE WHEN NPS_Categorie = 'Détracteur' THEN 1 END))
                       * 100.0 / COUNT(*) >= 50 THEN 'Excellent'
                   WHEN (COUNT(CASE WHEN NPS_Categorie = 'Promoteur' THEN 1 END)
                       - COUNT(CASE WHEN NPS_Categorie = 'Détracteur' THEN 1 END))
                       * 100.0 / COUNT(*) >= 30 THEN 'Bon'
                   WHEN (COUNT(CASE WHEN NPS_Categorie = 'Promoteur' THEN 1 END)
                       - COUNT(CASE WHEN NPS_Categorie = 'Détracteur' THEN 1 END))
                       * 100.0 / COUNT(*) >= 0 THEN 'Moyen'
                   ELSE 'Mauvais'
               END AS Appreciation_NPS
        FROM satisfaction_client
        WHERE Date_Sondage BETWEEN p_periode_debut AND p_periode_fin;

        -- Points faibles identifiés (scores < 7)
        SELECT 'POINTS FAIBLES' AS Section,
               'Qualité' AS Dimension, ROUND(AVG(Score_Qualite), 2) AS Score_Moyen
        FROM satisfaction_client
        WHERE Date_Sondage BETWEEN p_periode_debut AND p_periode_fin
          AND Score_Qualite < 7
        UNION ALL
        SELECT 'POINTS FAIBLES', 'Prix', ROUND(AVG(Score_Prix), 2)
        FROM satisfaction_client
        WHERE Date_Sondage BETWEEN p_periode_debut AND p_periode_fin
          AND Score_Prix < 7
        UNION ALL
        SELECT 'POINTS FAIBLES', 'Service', ROUND(AVG(Score_Service), 2)
        FROM satisfaction_client
        WHERE Date_Sondage BETWEEN p_periode_debut AND p_periode_fin
          AND Score_Service < 7
        UNION ALL
        SELECT 'POINTS FAIBLES', 'Livraison', ROUND(AVG(Score_Livraison), 2)
        FROM satisfaction_client
        WHERE Date_Sondage BETWEEN p_periode_debut AND p_periode_fin
          AND Score_Livraison < 7;

        -- Satisfaction par canal de sondage
        SELECT 'PAR CANAL' AS Section,
               Canal_Sondage,
               COUNT(*) AS Nb_Reponses,
               ROUND(AVG(Score_Global), 2) AS Score_Moyen,
               COUNT(CASE WHEN NPS_Categorie = 'Promoteur' THEN 1 END) AS Promoteurs,
               COUNT(CASE WHEN NPS_Categorie = 'Détracteur' THEN 1 END) AS Detracteurs
        FROM satisfaction_client
        WHERE Date_Sondage BETWEEN p_periode_debut AND p_periode_fin
        GROUP BY Canal_Sondage
        ORDER BY Score_Moyen DESC;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_analyse_satisfaction('2024-01-01', '2024-12-31');
