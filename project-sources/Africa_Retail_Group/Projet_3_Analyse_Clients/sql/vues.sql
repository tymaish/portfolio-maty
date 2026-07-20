-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 3 : ANALYSE CLIENTS
-- ============================================================================
-- Fichier : vues.sql
-- Description : 10 vues utiles pour le reporting de l'analyse clients
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- Suppression des vues existantes
DROP VIEW IF EXISTS v_profil_client_complet;
DROP VIEW IF EXISTS v_satisfaction_par_segment;
DROP VIEW IF EXISTS v_performance_campagnes;
DROP VIEW IF EXISTS v_risques_churn;
DROP VIEW IF EXISTS v_retours_analyse;
DROP VIEW IF EXISTS v_clv_par_segment;
DROP VIEW IF EXISTS v_activite_mensuelle_client;
DROP VIEW IF EXISTS v_mode_paiement_segment;
DROP VIEW IF EXISTS v_funnel_retour;
DROP VIEW IF EXISTS v_tableau_bord_client;

-- ============================================================================
-- VUE 1 : Profil client complet (RFM + Scoring + Satisfaction)
-- Description : Vue synthétique du profil client avec toutes les dimensions
-- ============================================================================
CREATE VIEW v_profil_client_complet AS
SELECT rfm.ID_Client, rfm.Segment_RFM, rfm.Score_RFM,
       rfm.Dernier_Achat, rfm.Recence_Jours, rfm.Frequence,
       rfm.Montant_Total, rfm.Panier_Moyen,
       sc.Niveau_Fidelite, sc.Score_Global AS Score_Fidelite, sc.Prob_Churn,
       COALESCE(sat.Score_Sat, 0) AS Score_Satisfaction_Moyen,
       COALESCE(sat.Nb_Sondages, 0) AS Nb_Sondages,
       COALESCE(ret.Nb_Retours, 0) AS Nb_Retours
FROM segmentation_rfm rfm
JOIN scoring_client sc ON rfm.ID_Client = sc.ID_Client
LEFT JOIN (
    SELECT ID_Client, AVG(Score_Global) AS Score_Sat, COUNT(*) AS Nb_Sondages
    FROM satisfaction_client GROUP BY ID_Client
) sat ON rfm.ID_Client = sat.ID_Client
LEFT JOIN (
    SELECT ID_Client, COUNT(*) AS Nb_Retours
    FROM retours_produits GROUP BY ID_Client
) ret ON rfm.ID_Client = ret.ID_Client
ORDER BY rfm.Score_RFM DESC;
-- Utilisation : SELECT * FROM v_profil_client_complet WHERE Segment_RFM = 'Champions';

-- ============================================================================
-- VUE 2 : Satisfaction par segment RFM
-- Description : Vue des scores de satisfaction agrégés par segment
-- ============================================================================
CREATE VIEW v_satisfaction_par_segment AS
SELECT rfm.Segment_RFM,
       COUNT(s.ID_Sondage) AS Nombre_Reponses,
       ROUND(AVG(s.Score_Global), 2) AS Score_Global_Moyen,
       ROUND(AVG(s.Score_Qualite), 2) AS Score_Qualite_Moyen,
       ROUND(AVG(s.Score_Prix), 2) AS Score_Prix_Moyen,
       ROUND(AVG(s.Score_Service), 2) AS Score_Service_Moyen,
       ROUND(AVG(s.Score_Livraison), 2) AS Score_Livraison_Moyen,
       COUNT(CASE WHEN s.NPS_Categorie = 'Promoteur' THEN 1 END) AS Nb_Promoteurs,
       COUNT(CASE WHEN s.NPS_Categorie = 'Passif' THEN 1 END) AS Nb_Passifs,
       COUNT(CASE WHEN s.NPS_Categorie = 'Détracteur' THEN 1 END) AS Nb_Detracteurs,
       ROUND((COUNT(CASE WHEN s.NPS_Categorie = 'Promoteur' THEN 1 END)
            - COUNT(CASE WHEN s.NPS_Categorie = 'Détracteur' THEN 1 END))
            * 100.0 / COUNT(*), 2) AS NPS_Segment
FROM segmentation_rfm rfm
JOIN satisfaction_client s ON rfm.ID_Client = s.ID_Client
GROUP BY rfm.Segment_RFM
ORDER BY Score_Global_Moyen DESC;
-- Utilisation : SELECT * FROM v_satisfaction_par_segment;

-- ============================================================================
-- VUE 3 : Performance des campagnes marketing
-- Description : Vue d'analyse de l'efficacité des campagnes
-- ============================================================================
CREATE VIEW v_performance_campagnes AS
SELECT ID_Campagne, Nom_Campagne, Type_Campagne,
       Date_Debut, Date_Fin,
       Objectif, Budget_FCFA, Nb_Cibles,
       Nb_Reponses, Nb_Conversions, Revenu_Genere,
       Taux_Reponse_Pct, Taux_Conversion_Pct, ROI_Pct,
       Revenu_Genere - Budget_FCFA AS Profit_Net_FCFA,
       CASE
           WHEN ROI_Pct > 100 THEN 'Très rentable'
           WHEN ROI_Pct > 0 THEN 'Rentable'
           WHEN ROI_Pct > -50 THEN 'Peu rentable'
           ELSE 'Non rentable'
       END AS Categorie_Performance,
       ROUND(Nb_Conversions * 1.0 / NULLIF(Nb_Cibles, 0) * 100, 2) AS Cout_Acquisition_Client_FCFA
FROM campagnes_marketing
ORDER BY ROI_Pct DESC;
-- Utilisation : SELECT * FROM v_performance_campagnes WHERE Categorie_Performance = 'Très rentable';

-- ============================================================================
-- VUE 4 : Clients à risque de churn
-- Description : Vue des clients avec probabilité de churn élevée
-- ============================================================================
CREATE VIEW v_risques_churn AS
SELECT sc.ID_Client, sc.Niveau_Fidelite, sc.Score_Global,
       sc.Prob_Churn,
       ROUND(sc.Prob_Churn * 100, 2) AS Prob_Churn_Pct,
       rfm.Segment_RFM, rfm.Recence_Jours, rfm.Frequence,
       rfm.Montant_Total, rfm.Panier_Moyen,
       CASE
           WHEN sc.Prob_Churn >= 0.7 THEN 'Critique'
           WHEN sc.Prob_Churn >= 0.5 THEN 'Élevé'
           WHEN sc.Prob_Churn >= 0.3 THEN 'Modéré'
           ELSE 'Faible'
       END AS Niveau_Risque,
       CASE
           WHEN sc.Prob_Churn >= 0.5 THEN 'Campagne de rétention'
           WHEN sc.Prob_Churn >= 0.3 THEN 'Offre promotionnelle'
           ELSE 'Maintenir l\'engagement'
       END AS Action_Recommandee
FROM scoring_client sc
JOIN segmentation_rfm rfm ON sc.ID_Client = rfm.ID_Client
ORDER BY sc.Prob_Churn DESC;
-- Utilisation : SELECT * FROM v_risques_churn WHERE Niveau_Risque IN ('Critique', 'Élevé');

-- ============================================================================
-- VUE 5 : Analyse des retours produits
-- Description : Vue d'analyse complète des retours
-- ============================================================================
CREATE VIEW v_retours_analyse AS
SELECT r.ID_Retour, r.Date_Retour, r.ID_Client, r.ID_Produit,
       r.Motif, r.Quantite, r.Montant_Remboursement,
       r.Statut, r.Delai_Traitement_Jours,
       DATE_FORMAT(r.Date_Retour, '%Y-%m') AS Mois_Retour,
       CASE
           WHEN r.Delai_Traitement_Jours <= 3 THEN 'Rapide'
           WHEN r.Delai_Traitement_Jours <= 7 THEN 'Acceptable'
           WHEN r.Delai_Traitement_Jours <= 14 THEN 'Lent'
           ELSE 'Très lent'
       END AS Qualite_Traitement,
       rfm.Segment_RFM
FROM retours_produits r
LEFT JOIN segmentation_rfm rfm ON r.ID_Client = rfm.ID_Client
ORDER BY r.Date_Retour DESC;
-- Utilisation : SELECT * FROM v_retours_analyse WHERE Qualite_Traitement = 'Très lent';

-- ============================================================================
-- VUE 6 : Valeur Vie Client (CLV) par segment
-- Description : Vue de la valeur vie client estimée
-- ============================================================================
CREATE VIEW v_clv_par_segment AS
SELECT rfm.Segment_RFM,
       COUNT(*) AS Nombre_Clients,
       ROUND(AVG(rfm.Montant_Total)) AS CA_Moyen_Client_FCFA,
       ROUND(AVG(rfm.Panier_Moyen)) AS Panier_Moyen_FCFA,
       ROUND(AVG(rfm.Frequence), 1) AS Frequence_Moyenne,
       ROUND(AVG(rfm.Recence_Jours), 0) AS Recence_Moyenne_Jours,
       ROUND(AVG(1 - sc.Prob_Churn), 4) AS Taux_Retention_Estime,
       ROUND(AVG(rfm.Panier_Moyen) * AVG(rfm.Frequence) * AVG(1 - sc.Prob_Churn) / NULLIF(AVG(sc.Prob_Churn), 0), 0) AS CLV_Estimee_FCFA,
       ROUND(AVG(rfm.Montant_Total) * COUNT(*)) AS Valeur_Totale_Segment_FCFA
FROM segmentation_rfm rfm
JOIN scoring_client sc ON rfm.ID_Client = sc.ID_Client
GROUP BY rfm.Segment_RFM
ORDER BY CLV_Estimee_FCFA DESC;
-- Utilisation : SELECT * FROM v_clv_par_segment;

-- ============================================================================
-- VUE 7 : Activité mensuelle des clients
-- Description : Vue de l'activité mensuelle par client
-- ============================================================================
CREATE VIEW v_activite_mensuelle_client AS
SELECT DATE_FORMAT(Date_Transaction, '%Y-%m') AS Mois,
       COUNT(DISTINCT ID_Client) AS Clients_Actifs,
       COUNT(*) AS Nombre_Transactions,
       SUM(Montant_Net) AS CA_Mensuel_FCFA,
       ROUND(AVG(Montant_Net)) AS Panier_Moyen_FCFA,
       COUNT(DISTINCT ID_Produit) AS Produits_Differents,
       SUM(CASE WHEN Mode_Paiement = 'Carte' THEN 1 ELSE 0 END) AS Nb_Paiement_Carte,
       SUM(CASE WHEN Mode_Paiement = 'Mobile Money' THEN 1 ELSE 0 END) AS Nb_Paiement_Mobile,
       SUM(CASE WHEN Mode_Paiement = 'Espèces' THEN 1 ELSE 0 END) AS Nb_Paiement_Especes
FROM transactions_clients
WHERE Type_Transaction = 'Achat' AND Statut_Commande = 'Livrée'
GROUP BY DATE_FORMAT(Date_Transaction, '%Y-%m')
ORDER BY Mois;
-- Utilisation : SELECT * FROM v_activite_mensuelle_client ORDER BY Mois DESC LIMIT 12;

-- ============================================================================
-- VUE 8 : Modes de paiement par segment
-- Description : Vue croisée des modes de paiement et segments RFM
-- ============================================================================
CREATE VIEW v_mode_paiement_segment AS
SELECT rfm.Segment_RFM, t.Mode_Paiement,
       COUNT(*) AS Nombre_Transactions,
       SUM(t.Montant_Net) CA_Total_FCFA,
       ROUND(AVG(t.Montant_Net)) AS Panier_Moyen_FCFA,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY rfm.Segment_RFM), 2) AS Part_Dans_Segment_Pct
FROM transactions_clients t
JOIN segmentation_rfm rfm ON t.ID_Client = rfm.ID_Client
WHERE t.Type_Transaction = 'Achat' AND t.Statut_Commande = 'Livrée'
GROUP BY rfm.Segment_RFM, t.Mode_Paiement
ORDER BY rfm.Segment_RFM, Nombre_Transactions DESC;
-- Utilisation : SELECT * FROM v_mode_paiement_segment WHERE Segment_RFM = 'Champions';

-- ============================================================================
-- VUE 9 : Funnel de traitement des retours
-- Description : Vue du processus de retour avec statuts
-- ============================================================================
CREATE VIEW v_funnel_retour AS
SELECT DATE_FORMAT(Date_Retour, '%Y-%m') AS Mois,
       COUNT(*) AS Total_Retours_Inities,
       SUM(CASE WHEN Statut = 'Remboursé' THEN 1 ELSE 0 END) AS Retours_Remourses,
       SUM(CASE WHEN Statut = 'Refusé' THEN 1 ELSE 0 END) AS Retours_Refuses,
       SUM(CASE WHEN Statut = 'En cours' THEN 1 ELSE 0 END) AS Retours_En_Cours,
       ROUND(SUM(CASE WHEN Statut = 'Remboursé' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Taux_Resolution_Pct,
       ROUND(AVG(Delai_Traitement_Jours), 1) AS Delai_Moyen_Jours,
       SUM(Montant_Remboursement) AS Total_Remourse_FCFA,
       COUNT(DISTINCT ID_Client) AS Clients_Concernes,
       COUNT(DISTINCT Motif) AS Nb_Motifs_Differents
FROM retours_produits
GROUP BY DATE_FORMAT(Date_Retour, '%Y-%m')
ORDER BY Mois;
-- Utilisation : SELECT * FROM v_funnel_retour ORDER BY Mois DESC LIMIT 6;

-- ============================================================================
-- VUE 10 : Tableau de bord client consolidé
-- Description : Vue récapitulative pour le dashboard direction
-- ============================================================================
CREATE VIEW v_tableau_bord_client AS
SELECT rfm.Segment_RFM,
       COUNT(*) AS Nombre_Clients,
       ROUND(AVG(rfm.Score_RFM), 1) AS Score_RFM_Moyen,
       ROUND(AVG(rfm.Panier_Moyen)) AS Panier_Moyen_FCFA,
       ROUND(AVG(rfm.Montant_Total)) AS CA_Moyen_Client_FCFA,
       ROUND(AVG(rfm.Frequence), 1) AS Frequence_Moyenne,
       ROUND(AVG(rfm.Recence_Jours), 0) AS Recence_Moy_Jours,
       ROUND(AVG(sc.Score_Global), 2) AS Score_Fidelite_Moyen,
       ROUND(AVG(sc.Prob_Churn) * 100, 2) AS Prob_Churn_Moy_Pct,
       SUM(CASE WHEN sc.Prob_Churn > 0.5 THEN 1 ELSE 0 END) AS Nb_Clients_Haut_Risque,
       SUM(rfm.Montant_Total) AS CA_Total_Segment_FCFA
FROM segmentation_rfm rfm
JOIN scoring_client sc ON rfm.ID_Client = sc.ID_Client
GROUP BY rfm.Segment_RFM
ORDER BY CA_Total_Segment_FCFA DESC;
-- Utilisation : SELECT * FROM v_tableau_bord_client;
