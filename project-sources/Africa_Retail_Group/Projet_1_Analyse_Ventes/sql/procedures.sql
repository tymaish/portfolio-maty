-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 1 : ANALYSE DES VENTES
-- ============================================================================
-- Fichier : procedures.sql
-- Description : 5 procédures stockées pour l'analyse des ventes
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- Suppression des procédures existantes
DROP PROCEDURE IF EXISTS sp_ca_mensuel_pays;
DROP PROCEDURE IF EXISTS sp_top_produits_periode;
DROP PROCEDURE IF EXISTS sp_rapport_commercial;
DROP PROCEDURE IF EXISTS sp_analyse_segment_client;
DROP PROCEDURE IF EXISTS sp_analyse_tendance_ventes;

-- ============================================================================
-- PROCÉDURE 1 : Chiffre d'affaires mensuel par pays
-- Description : Génère un rapport mensuel de CA pour un pays donné
-- Paramètres : p_pays (VARCHAR) - Pays à analyser
--                       p_annee (INT) - Année à analyser
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_ca_mensuel_pays(
    IN p_pays VARCHAR(80),
    IN p_annee INT
)
BEGIN
    -- Vérification des paramètres
    IF p_pays IS NULL OR p_annee IS NULL THEN
        SELECT 'Erreur : Les paramètres p_pays et p_annee sont obligatoires' AS Message;
    ELSE
        -- Rapport mensuel détaillé
        SELECT
            MONTH(v.Date_Vente) AS Mois_Num,
            MONTHNAME(v.Date_Vente) AS Mois_Nom,
            COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
            COUNT(DISTINCT v.ID_Client) AS Nombre_Clients,
            SUM(v.Montant_Total) AS CA_Mensuel_FCFA,
            ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA,
            SUM(v.Quantite) AS Quantite_Vendue,
            ROUND(AVG(v.Remise_Pct), 2) AS Remise_Moyenne_Pct
        FROM ventes v
        WHERE v.Pays = p_pays
          AND YEAR(v.Date_Vente) = p_annee
        GROUP BY MONTH(v.Date_Vente), MONTHNAME(v.Date_Vente)
        ORDER BY Mois_Num;

        -- Résumé annuel
        SELECT
            p_pays AS Pays,
            p_annee AS Annee,
            COUNT(DISTINCT v.ID_Vente) AS Total_Ventes_Annee,
            COUNT(DISTINCT v.ID_Client) AS Total_Clients_Annee,
            SUM(v.Montant_Total) AS CA_Annuel_FCFA,
            ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_Annuel_FCFA,
            ROUND(AVG(v.Remise_Pct), 2) AS Remise_Moyenne_Annuelle_Pct
        FROM ventes v
        WHERE v.Pays = p_pays
          AND YEAR(v.Date_Vente) = p_annee;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_ca_mensuel_pays('Sénégal', 2024);

-- ============================================================================
-- PROCÉDURE 2 : Top produits sur une période donnée
-- Description : Identifie les meilleurs produits sur une période
-- Paramètres : p_date_debut (DATE) - Début de la période
--                       p_date_fin (DATE) - Fin de la période
--                       p_top_n (INT) - Nombre de produits à retourner
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_top_produits_periode(
    IN p_date_debut DATE,
    IN p_date_fin DATE,
    IN p_top_n INT
)
BEGIN
    -- Valeurs par défaut
    IF p_top_n IS NULL OR p_top_n <= 0 THEN
        SET p_top_n = 10;
    END IF;

    IF p_date_debut IS NULL THEN
        SELECT 'Erreur : La date de début est obligatoire' AS Message;
    ELSEIF p_date_fin IS NULL THEN
        SELECT 'Erreur : La date de fin est obligatoire' AS Message;
    ELSEIF p_date_debut > p_date_fin THEN
        SELECT 'Erreur : La date de début doit être antérieure à la date de fin' AS Message;
    ELSE
        -- Top produits par CA
        SELECT
            'Top par Chiffre d\'Affaires' AS Classement,
            p.ID_Produit,
            p.Nom_Produit,
            p.Categorie,
            p.Marque,
            SUM(v.Quantite) AS Quantite_Vendue,
            SUM(v.Montant_Total) AS CA_Total_FCFA,
            ROUND(AVG(v.Prix_Vente)) AS Prix_Moyen_Vente_FCFA,
            ROUND(AVG(v.Remise_Pct), 2) AS Remise_Moyenne_Pct
        FROM ventes v
        JOIN produits p ON v.ID_Produit = p.ID_Produit
        WHERE v.Date_Vente BETWEEN p_date_debut AND p_date_fin
        GROUP BY p.ID_Produit, p.Nom_Produit, p.Categorie, p.Marque
        ORDER BY CA_Total_FCFA DESC
        LIMIT p_top_n;

        -- Top produits par quantité
        SELECT
            'Top par Quantité Vendue' AS Classement,
            p.ID_Produit,
            p.Nom_Produit,
            p.Categorie,
            p.Marque,
            SUM(v.Quantite) AS Quantite_Vendue,
            SUM(v.Montant_Total) AS CA_Total_FCFA,
            ROUND(AVG(v.Prix_Vente)) AS Prix_Moyen_Vente_FCFA
        FROM ventes v
        JOIN produits p ON v.ID_Produit = p.ID_Produit
        WHERE v.Date_Vente BETWEEN p_date_debut AND p_date_fin
        GROUP BY p.ID_Produit, p.Nom_Produit, p.Categorie, p.Marque
        ORDER BY Quantite_Vendue DESC
        LIMIT p_top_n;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_top_produits_periode('2024-01-01', '2024-12-31', 10);

-- ============================================================================
-- PROCÉDURE 3 : Rapport de performance d'un commercial
-- Description : Génère un rapport complet pour un commercial donné
-- Paramètres : p_id_commercial (VARCHAR) - Identifiant du commercial
--                       p_annee (INT) - Année d'analyse
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_rapport_commercial(
    IN p_id_commercial VARCHAR(20),
    IN p_annee INT
)
BEGIN
    DECLARE v_nom_commercial VARCHAR(200);

    -- Vérification de l'existence du commercial
    SELECT CONCAT(Prenom, ' ', Nom) INTO v_nom_commercial
    FROM employes
    WHERE ID_Employe = p_id_commercial;

    IF v_nom_commercial IS NULL THEN
        SELECT CONCAT('Erreur : Commercial ', p_id_commercial, ' introuvable') AS Message;
    ELSE
        -- Informations du commercial
        SELECT
            e.ID_Employe,
            CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Commercial,
            e.Service, e.Poste, e.Ville, e.Pays,
            e.Salaire_Base, e.Prime,
            e.Date_Embauche,
            FLOOR(DATEDIFF(CURDATE(), e.Date_Embauche) / 365) AS Anciennete_Annees
        FROM employes e
        WHERE e.ID_Employe = p_id_commercial;

        -- Performance mensuelle
        SELECT
            MONTH(v.Date_Vente) AS Mois_Num,
            MONTHNAME(v.Date_Vente) AS Mois_Nom,
            COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
            COUNT(DISTINCT v.ID_Client) AS Nb_Clients,
            SUM(v.Montant_Total) AS CA_Mensuel_FCFA,
            ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA,
            ROUND(AVG(v.Remise_Pct), 2) AS Remise_Moyenne_Pct
        FROM ventes v
        WHERE v.ID_Commercial = p_id_commercial
          AND YEAR(v.Date_Vente) = p_annee
        GROUP BY MONTH(v.Date_Vente), MONTHNAME(v.Date_Vente)
        ORDER BY Mois_Num;

        -- Répartition par canal
        SELECT
            v.Canal,
            COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
            SUM(v.Montant_Total) AS CA_Canal_FCFA,
            ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA
        FROM ventes v
        WHERE v.ID_Commercial = p_id_commercial
          AND YEAR(v.Date_Vente) = p_annee
        GROUP BY v.Canal
        ORDER BY CA_Canal_FCFA DESC;

        -- Top 5 catégories vendues
        SELECT
            p.Categorie,
            COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
            SUM(v.Montant_Total) AS CA_Categorie_FCFA
        FROM ventes v
        JOIN produits p ON v.ID_Produit = p.ID_Produit
        WHERE v.ID_Commercial = p_id_commercial
          AND YEAR(v.Date_Vente) = p_annee
        GROUP BY p.Categorie
        ORDER BY CA_Categorie_FCFA DESC
        LIMIT 5;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_rapport_commercial('E001', 2024);

-- ============================================================================
-- PROCÉDURE 4 : Analyse détaillée d'un segment client
-- Description : Analyse complète d'un segment client avec KPI
-- Paramètres : p_segment (VARCHAR) - Segment à analyser
--                       p_pays (VARCHAR) - Pays (optionnel, NULL = tous)
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_analyse_segment_client(
    IN p_segment VARCHAR(50),
    IN p_pays VARCHAR(80)
)
BEGIN
    IF p_segment IS NULL THEN
        SELECT 'Erreur : Le paramètre p_segment est obligatoire' AS Message;
    ELSE
        -- Profil démographique du segment
        SELECT
            c.Segment,
            COALESCE(p_pays, 'Tous') AS Pays_Filtre,
            COUNT(*) AS Effectif_Total,
            ROUND(AVG(c.Age), 1) AS Age_Moyen,
            COUNT(CASE WHEN c.Sexe = 'M' THEN 1 END) AS Nb_Hommes,
            COUNT(CASE WHEN c.Sexe = 'F' THEN 1 END) AS Nb_Femmes,
            ROUND(COUNT(CASE WHEN c.Sexe = 'F' THEN 1 END) * 100.0 / COUNT(*), 2) AS Part_Femmes_Pct,
            COUNT(DISTINCT c.Ville) AS Nb_Villes
        FROM clients c
        WHERE c.Segment = p_segment
          AND (p_pays IS NULL OR c.Pays = p_pays)
        GROUP BY c.Segment;

        -- Performance d'achat du segment
        SELECT
            c.Segment,
            COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
            COUNT(DISTINCT v.ID_Client) AS Clients_Actifs,
            SUM(v.Montant_Total) AS CA_Total_FCFA,
            ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA,
            ROUND(SUM(v.Montant_Total) / NULLIF(COUNT(DISTINCT v.ID_Client), 0)) AS CA_Par_Client_FCFA,
            ROUND(AVG(v.Remise_Pct), 2) AS Remise_Moyenne_Pct,
            SUM(v.Quantite) AS Quantite_Totale
        FROM clients c
        JOIN ventes v ON c.ID_Client = v.ID_Client
        WHERE c.Segment = p_segment
          AND (p_pays IS NULL OR c.Pays = p_pays)
        GROUP BY c.Segment;

        -- Canaux préférés du segment
        SELECT
            v.Canal,
            COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
            SUM(v.Montant_Total) AS CA_Canal_FCFA,
            ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA
        FROM clients c
        JOIN ventes v ON c.ID_Client = v.ID_Client
        WHERE c.Segment = p_segment
          AND (p_pays IS NULL OR c.Pays = p_pays)
        GROUP BY v.Canal
        ORDER BY CA_Canal_FCFA DESC;

        -- Top 5 catégories achetées par le segment
        SELECT
            p.Categorie,
            COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
            SUM(v.Quantite) AS Quantite_Achetee,
            SUM(v.Montant_Total) AS CA_Categorie_FCFA
        FROM clients c
        JOIN ventes v ON c.ID_Client = v.ID_Client
        JOIN produits p ON v.ID_Produit = p.ID_Produit
        WHERE c.Segment = p_segment
          AND (p_pays IS NULL OR c.Pays = p_pays)
        GROUP BY p.Categorie
        ORDER BY CA_Categorie_FCFA DESC
        LIMIT 5;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_analyse_segment_client('Premium', 'Sénégal');
-- Exécution : CALL sp_analyse_segment_client('Premium', NULL); -- Tous les pays

-- ============================================================================
-- PROCÉDURE 5 : Analyse des tendances de vente avec prévision simple
-- Description : Analyse les tendances de vente et calcule une prévision
--               par régression linéaire simple
-- Paramètres : p_pays (VARCHAR) - Pays à analyser
--                       p_nb_mois_prevision (INT) - Nombre de mois à prévoir
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_analyse_tendance_ventes(
    IN p_pays VARCHAR(80),
    IN p_nb_mois_prevision INT
)
BEGIN
    IF p_nb_mois_prevision IS NULL OR p_nb_mois_prevision <= 0 THEN
        SET p_nb_mois_prevision = 3;
    END IF;

    IF p_pays IS NULL THEN
        SELECT 'Erreur : Le paramètre p_pays est obligatoire' AS Message;
    ELSE
        -- Données historiques mensuelles
        WITH RECURSIVE ca_historique AS (
            SELECT
                ROW_NUMBER() OVER (ORDER BY DATE_FORMAT(Date_Vente, '%Y-%m')) AS Rang_Mois,
                DATE_FORMAT(Date_Vente, '%Y-%m') AS Mois,
                SUM(Montant_Total) AS CA_Mensuel_FCFA
            FROM ventes
            WHERE Pays = p_pays
            GROUP BY DATE_FORMAT(Date_Vente, '%Y-%m')
        ),
        regression AS (
            SELECT
                COUNT(*) AS N,
                SUM(Rang_Mois) AS Sum_X,
                SUM(CA_Mensuel_FCFA) AS Sum_Y,
                SUM(Rang_Mois * CA_Mensuel_FCFA) AS Sum_XY,
                SUM(Rang_Mois * Rang_Mois) AS Sum_X2
            FROM ca_historique
        ),
        coefficients AS (
            SELECT
                (N * Sum_XY - Sum_X * Sum_Y) / (N * Sum_X2 - Sum_X * Sum_X) AS Pente,
                (Sum_Y - ((N * Sum_XY - Sum_X * Sum_Y) / (N * Sum_X2 - Sum_X * Sum_X)) * Sum_X) / N AS Constante,
                N
            FROM regression
        )
        SELECT
            p_pays AS Pays,
            'Analyse de tendance' AS Type_Analyse,
            (SELECT COUNT(*) FROM ca_historique) AS Nb_Mois_Historique,
            (SELECT MIN(Mois) FROM ca_historique) AS Premier_Mois,
            (SELECT MAX(Mois) FROM ca_historique) AS Dernier_Mois,
            (SELECT MIN(CA_Mensuel_FCFA) FROM ca_historique) AS CA_Min_FCFA,
            (SELECT MAX(CA_Mensuel_FCFA) FROM ca_historique) AS CA_Max_FCFA,
            (SELECT ROUND(AVG(CA_Mensuel_FCFA)) FROM ca_historique) AS CA_Moyen_FCFA,
            (SELECT ROUND(Pente) FROM coefficients) AS Pente_Tendance_FCFA_Mois,
            CASE
                WHEN (SELECT Pente FROM coefficients) > 0 THEN 'Tendance haussière'
                WHEN (SELECT Pente FROM coefficients) < 0 THEN 'Tendance baissière'
                ELSE 'Tendance stable'
            END AS Direction_Tendance;

        -- Prévisions pour les prochains mois
        WITH RECURSIVE ca_historique AS (
            SELECT
                ROW_NUMBER() OVER (ORDER BY DATE_FORMAT(Date_Vente, '%Y-%m')) AS Rang_Mois,
                DATE_FORMAT(Date_Vente, '%Y-%m') AS Mois,
                SUM(Montant_Total) AS CA_Mensuel_FCFA
            FROM ventes
            WHERE Pays = p_pays
            GROUP BY DATE_FORMAT(Date_Vente, '%Y-%m')
        ),
        regression AS (
            SELECT
                COUNT(*) AS N,
                SUM(Rang_Mois) AS Sum_X,
                SUM(CA_Mensuel_FCFA) AS Sum_Y,
                SUM(Rang_Mois * CA_Mensuel_FCFA) AS Sum_XY,
                SUM(Rang_Mois * Rang_Mois) AS Sum_X2
            FROM ca_historique
        ),
        coefficients AS (
            SELECT
                (N * Sum_XY - Sum_X * Sum_Y) / (N * Sum_X2 - Sum_X * Sum_X) AS Pente,
                (Sum_Y - ((N * Sum_XY - Sum_X * Sum_Y) / (N * Sum_X2 - Sum_X * Sum_X)) * Sum_X) / N AS Constante
            FROM regression
        ),
        mois_futurs AS (
            SELECT 1 AS Offset
            UNION ALL
            SELECT Offset + 1 FROM mois_futurs WHERE Offset < p_nb_mois_prevision
        )
        SELECT
            DATE_FORMAT(DATE_ADD(
                (SELECT MAX(STR_TO_DATE(CONCAT(Mois, '-01'), '%Y-%m-%d')) FROM ca_historique),
                INTERVAL mf.Offset MONTH
            ), '%Y-%m') AS Mois_Prevision,
            mf.Offset AS Mois_Relatif,
            ROUND(co.Constante + co.Pente * ((SELECT MAX(Rang_Mois) FROM ca_historique) + mf.Offset)) AS CA_Prevu_FCFA,
            'Prévision par régression linéaire' AS Methode
        FROM mois_futurs mf
        CROSS JOIN coefficients co
        ORDER BY mf.Offset;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_analyse_tendance_ventes('Sénégal', 3);
