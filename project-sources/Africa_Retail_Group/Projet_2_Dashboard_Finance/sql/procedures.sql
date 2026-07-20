-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 2 : DASHBOARD FINANCE
-- ============================================================================
-- Fichier : procedures.sql
-- Description : 5 procédures stockées pour le reporting financier
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- Suppression des procédures existantes
DROP PROCEDURE IF EXISTS sp_rapport_mensuel_finance;
DROP PROCEDURE IF EXISTS sp_analyse_ecarts_budget;
DROP PROCEDURE IF EXISTS sp_scorecard_financiere;
DROP PROCEDURE IF EXISTS sp_compte_resultat_periode;
DROP PROCEDURE IF EXISTS sp_analyse_tresorerie;

-- ============================================================================
-- PROCÉDURE 1 : Rapport financier mensuel
-- Description : Génère un rapport financier complet pour un mois donné
-- Paramètres : p_periode (VARCHAR) - Période au format AAAA-MM
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_rapport_mensuel_finance(
    IN p_periode VARCHAR(10)
)
BEGIN
    IF p_periode IS NULL THEN
        SELECT 'Erreur : Le paramètre p_periode est obligatoire (format AAAA-MM)' AS Message;
    ELSE
        -- Compte de résultat du mois
        SELECT 'COMPTE DE RÉSULTAT' AS Section,
               Periode, Chiffre_Affaires, Cout_Marchandises, Marge_Brute,
               Charges_Personnel, Charges_Operationnelles, EBITDA,
               Amortissements, Resultat_Exploitation, Charges_Financieres,
               Resultat_Avant_Impot, Impot_Societe, Resultat_Net,
               Marge_Brute_Pct, Marge_Nette_Pct, Taux_EBITDA_Pct
        FROM resultats_mensuels
        WHERE Periode = p_periode;

        -- Trésorerie du mois
        SELECT 'TRÉSORERIE' AS Section,
               Periode, Solde_Debut, Encaissements, Decaissements, Flux_Net, Solde_Fin
        FROM tresorerie
        WHERE Periode = p_periode;

        -- Ratios financiers du mois
        SELECT 'RATIOS FINANCIERS' AS Section,
               Periode, Ratio_Liquidite, Ratio_Endettement, ROE_Pct,
               Marge_Brute_Pct, Marge_Nette_Pct, Taux_EBITDA_Pct,
               Rotation_Stocks_Jours, Delai_Client_Jours, Delai_Fournisseur_Jours
        FROM ratios_financiers
        WHERE Periode = p_periode;

        -- Écarts budget du mois
        SELECT 'ÉCARTS BUDGET' AS Section,
               Periode,
               Budget_Ventes, Realise_Ventes,
               Realise_Ventes - Budget_Ventes AS Ecart_Ventes,
               Budget_EBITDA, Realise_EBITDA,
               Realise_EBITDA - Budget_EBITDA AS Ecart_EBITDA
        FROM budget
        WHERE Periode = p_periode;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_rapport_mensuel_finance('2024-06');

-- ============================================================================
-- PROCÉDURE 2 : Analyse détaillée des écarts budgétaires
-- Description : Analyse complète des écarts budget vs réalisé pour une année
-- Paramètres : p_annee (INT) - Année à analyser
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_analyse_ecarts_budget(
    IN p_annee INT
)
BEGIN
    IF p_annee IS NULL THEN
        SELECT 'Erreur : Le paramètre p_annee est obligatoire' AS Message;
    ELSE
        -- Détail mensuel des écarts
        SELECT Mois,
               Budget_Ventes, Realise_Ventes,
               Realise_Ventes - Budget_Ventes AS Ecart_Ventes_FCFA,
               ROUND((Realise_Ventes - Budget_Ventes) * 100.0 / NULLIF(Budget_Ventes, 0), 2) AS Ecart_Ventes_Pct,
               Budget_Achats, Realise_Achats,
               Realise_Achats - Budget_Achats AS Ecart_Achats_FCFA,
               ROUND((Realise_Achats - Budget_Achats) * 100.0 / NULLIF(Budget_Achats, 0), 2) AS Ecart_Achats_Pct,
               Budget_Personnel, Realise_Personnel,
               Realise_Personnel - Budget_Personnel AS Ecart_Personnel_FCFA,
               Budget_EBITDA, Realise_EBITDA,
               Realise_EBITDA - Budget_EBITDA AS Ecart_EBITDA_FCFA,
               ROUND((Realise_EBITDA - Budget_EBITDA) * 100.0 / NULLIF(Budget_EBITDA, 0), 2) AS Ecart_EBITDA_Pct
        FROM budget
        WHERE Annee = p_annee
        ORDER BY Mois;

        -- Synthèse annuelle
        SELECT
            p_annee AS Annee,
            'SYNTHÈSE ANNUELLE' AS Type,
            SUM(Budget_Ventes) AS Budget_Ventes_Annuel,
            SUM(Realise_Ventes) AS Realise_Ventes_Annuel,
            SUM(Realise_Ventes) - SUM(Budget_Ventes) AS Ecart_Ventes_Annuel,
            ROUND((SUM(Realise_Ventes) - SUM(Budget_Ventes)) * 100.0
                  / NULLIF(SUM(Budget_Ventes), 0), 2) AS Taux_Realisation_Ventes_Pct,
            SUM(Budget_EBITDA) AS Budget_EBITDA_Annuel,
            SUM(Realise_EBITDA) AS Realise_EBITDA_Annuel,
            SUM(Realise_EBITDA) - SUM(Budget_EBITDA) AS Ecart_EBITDA_Annuel,
            ROUND((SUM(Realise_EBITDA) - SUM(Budget_EBITDA)) * 100.0
                  / NULLIF(SUM(Budget_EBITDA), 0), 2) AS Taux_Realisation_EBITDA_Pct,
            SUM(Budget_Achats) AS Budget_Achats_Annuel,
            SUM(Realise_Achats) AS Realise_Achats_Annuel
        FROM budget
        WHERE Annee = p_annee;

        -- Mois en alerte (écart EBITDA < -5%)
        SELECT Mois,
               Budget_EBITDA, Realise_EBITDA,
               ROUND((Realise_EBITDA - Budget_EBITDA) * 100.0 / NULLIF(Budget_EBITDA, 0), 2) AS Ecart_EBITDA_Pct,
               'ALERTE' AS Statut
        FROM budget
        WHERE Annee = p_annee
          AND (Realise_EBITDA - Budget_EBITDA) * 100.0 / NULLIF(Budget_EBITDA, 0) < -5
        ORDER BY Ecart_EBITDA_Pct ASC;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_analyse_ecarts_budget(2024);

-- ============================================================================
-- PROCÉDURE 3 : Scorecard financière avec feux tricolores
-- Description : Génère une scorecard financière avec indicateurs colorés
-- Paramètres : p_periode (VARCHAR) - Période au format AAAA-MM
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_scorecard_financiere(
    IN p_periode VARCHAR(10)
)
BEGIN
    DECLARE v_ca BIGINT;
    DECLARE v_rn BIGINT;
    DECLARE v_ebitda BIGINT;

    IF p_periode IS NULL THEN
        SELECT 'Erreur : Le paramètre p_periode est obligatoire' AS Message;
    ELSE
        -- Récupération des valeurs clés
        SELECT Chiffre_Affaires, Resultat_Net, EBITDA
        INTO v_ca, v_rn, v_ebitda
        FROM resultats_mensuels
        WHERE Periode = p_periode;

        -- Scorecard détaillée
        SELECT 'Rentabilité' AS Axe,
               'Marge nette' AS Indicateur,
               (SELECT Marge_Nette_Pct FROM ratios_financiers WHERE Periode = p_periode) AS Valeur,
               '%' AS Unite,
               CASE
                   WHEN (SELECT Marge_Nette_Pct FROM ratios_financiers WHERE Periode = p_periode) >= 8 THEN 'Vert'
                   WHEN (SELECT Marge_Nette_Pct FROM ratios_financiers WHERE Periode = p_periode) >= 3 THEN 'Orange'
                   ELSE 'Rouge'
               END AS Feu
        UNION ALL
        SELECT 'Rentabilité', 'ROE',
               (SELECT ROE_Pct FROM ratios_financiers WHERE Periode = p_periode),
               '%',
               CASE
                   WHEN (SELECT ROE_Pct FROM ratios_financiers WHERE Periode = p_periode) >= 15 THEN 'Vert'
                   WHEN (SELECT ROE_Pct FROM ratios_financiers WHERE Periode = p_periode) >= 8 THEN 'Orange'
                   ELSE 'Rouge'
               END
        UNION ALL
        SELECT 'Rentabilité', 'Taux EBITDA',
               (SELECT Taux_EBITDA_Pct FROM ratios_financiers WHERE Periode = p_periode),
               '%',
               CASE
                   WHEN (SELECT Taux_EBITDA_Pct FROM ratios_financiers WHERE Periode = p_periode) >= 12 THEN 'Vert'
                   WHEN (SELECT Taux_EBITDA_Pct FROM ratios_financiers WHERE Periode = p_periode) >= 6 THEN 'Orange'
                   ELSE 'Rouge'
               END
        UNION ALL
        SELECT 'Liquidité', 'Ratio de liquidité',
               (SELECT Ratio_Liquidite FROM ratios_financiers WHERE Periode = p_periode),
               'ratio',
               CASE
                   WHEN (SELECT Ratio_Liquidite FROM ratios_financiers WHERE Periode = p_periode) >= 1.5 THEN 'Vert'
                   WHEN (SELECT Ratio_Liquidite FROM ratios_financiers WHERE Periode = p_periode) >= 1.0 THEN 'Orange'
                   ELSE 'Rouge'
               END
        UNION ALL
        SELECT 'Solvabilité', 'Ratio d\'endettement',
               (SELECT Ratio_Endettement FROM ratios_financiers WHERE Periode = p_periode),
               'ratio',
               CASE
                   WHEN (SELECT Ratio_Endettement FROM ratios_financiers WHERE Periode = p_periode) <= 0.5 THEN 'Vert'
                   WHEN (SELECT Ratio_Endettement FROM ratios_financiers WHERE Periode = p_periode) <= 0.75 THEN 'Orange'
                   ELSE 'Rouge'
               END
        UNION ALL
        SELECT 'Efficacité', 'Délai client (jours)',
               (SELECT Delai_Client_Jours FROM ratios_financiers WHERE Periode = p_periode),
               'jours',
               CASE
                   WHEN (SELECT Delai_Client_Jours FROM ratios_financiers WHERE Periode = p_periode) <= 30 THEN 'Vert'
                   WHEN (SELECT Delai_Client_Jours FROM ratios_financiers WHERE Periode = p_periode) <= 60 THEN 'Orange'
                   ELSE 'Rouge'
               END
        UNION ALL
        SELECT 'Efficacité', 'Rotation stocks (jours)',
               (SELECT Rotation_Stocks_Jours FROM ratios_financiers WHERE Periode = p_periode),
               'jours',
               CASE
                   WHEN (SELECT Rotation_Stocks_Jours FROM ratios_financiers WHERE Periode = p_periode) <= 45 THEN 'Vert'
                   WHEN (SELECT Rotation_Stocks_Jours FROM ratios_financiers WHERE Periode = p_periode) <= 90 THEN 'Orange'
                   ELSE 'Rouge'
               END;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_scorecard_financiere('2024-06');

-- ============================================================================
-- PROCÉDURE 4 : Compte de résultat comparatif
-- Description : Compare le compte de résultat entre deux périodes
-- Paramètres : p_periode_debut (VARCHAR) - Période de début
--                       p_periode_fin (VARCHAR) - Période de fin
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_compte_resultat_periode(
    IN p_periode_debut VARCHAR(10),
    IN p_periode_fin VARCHAR(10)
)
BEGIN
    IF p_periode_debut IS NULL OR p_periode_fin IS NULL THEN
        SELECT 'Erreur : Les deux paramètres de période sont obligatoires' AS Message;
    ELSEIF p_periode_debut > p_periode_fin THEN
        SELECT 'Erreur : La période de début doit être antérieure à la période de fin' AS Message;
    ELSE
        -- Compte de résultat agrégé sur la période
        SELECT
            CONCAT(p_periode_debut, ' à ', p_periode_fin) AS Periode_Analyse,
            SUM(Chiffre_Affaires) AS CA_Total_FCFA,
            SUM(Cout_Marchandises) AS Cout_March_Total_FCFA,
            SUM(Marge_Brute) AS Marge_Brute_Total_FCFA,
            ROUND(SUM(Marge_Brute) * 100.0 / NULLIF(SUM(Chiffre_Affaires), 0), 2) AS Taux_Marge_Brute_Pct,
            SUM(Charges_Personnel) AS Charges_Pers_Total_FCFA,
            SUM(Charges_Operationnelles) AS Charges_Ope_Total_FCFA,
            SUM(EBITDA) AS EBITDA_Total_FCFA,
            ROUND(SUM(EBITDA) * 100.0 / NULLIF(SUM(Chiffre_Affaires), 0), 2) AS Taux_EBITDA_Pct,
            SUM(Amortissements) AS Amort_Total_FCFA,
            SUM(Resultat_Exploitation) AS Resultat_Explo_Total_FCFA,
            SUM(Charges_Financieres) AS Charges_Fin_Total_FCFA,
            SUM(Resultat_Net) AS Resultat_Net_Total_FCFA,
            ROUND(SUM(Resultat_Net) * 100.0 / NULLIF(SUM(Chiffre_Affaires), 0), 2) AS Taux_Marge_Nette_Pct
        FROM resultats_mensuels
        WHERE Periode BETWEEN p_periode_debut AND p_periode_fin;

        -- Détail mensuel
        SELECT Periode, Mois,
               Chiffre_Affaires, Marge_Brute, EBITDA, Resultat_Net,
               Marge_Brute_Pct, Taux_EBITDA_Pct, Marge_Nette_Pct
        FROM resultats_mensuels
        WHERE Periode BETWEEN p_periode_debut AND p_periode_fin
        ORDER BY Periode;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_compte_resultat_periode('2024-01', '2024-06');

-- ============================================================================
-- PROCÉDURE 5 : Analyse de la trésorerie avec prévisions
-- Description : Analyse la trésorerie passée et génère des prévisions simples
-- Paramètres : p_annee (INT) - Année de référence
--                       p_nb_mois_prevu (INT) - Nombre de mois à prévoir
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_analyse_tresorerie(
    IN p_annee INT,
    IN p_nb_mois_prevu INT
)
BEGIN
    IF p_annee IS NULL THEN
        SELECT 'Erreur : Le paramètre p_annee est obligatoire' AS Message;
    ELSE
        IF p_nb_mois_prevu IS NULL OR p_nb_mois_prevu <= 0 THEN
            SET p_nb_mois_prevu = 3;
        END IF;

        -- Trésorerie historique
        SELECT Periode, Mois,
               Solde_Debut, Encaissements, Decaissements, Flux_Net, Solde_Fin,
               ROUND(Flux_Net * 100.0 / NULLIF(Solde_Debut, 0), 2) AS Variation_Pct,
               ROUND(Encaissements - Decaissements) AS Flux_Net_Calcule
        FROM tresorerie
        WHERE Annee = p_annee
        ORDER BY Mois;

        -- Statistiques annuelles
        SELECT
            p_annee AS Annee,
            SUM(Encaissements) AS Total_Encaissements_FCFA,
            SUM(Decaissements) AS Total_Decaissements_FCFA,
            SUM(Flux_Net) AS Flux_Net_Annuel_FCFA,
            ROUND(AVG(Flux_Net)) AS Flux_Moyen_Mensuel_FCFA,
            MIN(Solde_Fin) AS Solde_Min_FCFA,
            MAX(Solde_Fin) AS Solde_Max_FCFA,
            ROUND(AVG(Solde_Fin)) AS Solde_Moyen_FCFA,
            MIN(Flux_Net) AS Flux_Min_Mensuel_FCFA,
            MAX(Flux_Net) AS Flux_Max_Mensuel_FCFA
        FROM tresorerie
        WHERE Annee = p_annee;

        -- Prévision simple (basée sur la moyenne des flux nets)
        WITH RECURSIF mois_futurs AS (
            SELECT 1 AS Offset
            UNION ALL
            SELECT Offset + 1 FROM mois_futurs WHERE Offset < p_nb_mois_prevu
        )
        SELECT
            DATE_FORMAT(DATE_ADD(
                MAKEDATE(p_annee, 1) + INTERVAL 11 MONTH,
                INTERVAL mf.Offset MONTH
            ), '%Y-%m') AS Mois_Prevision,
            mf.Offset AS Mois_Relatif,
            ROUND((SELECT AVG(Flux_Net) FROM tresorerie WHERE Annee = p_annee)) AS Flux_Prevu_Moyen_FCFA,
            ROUND((SELECT Solde_Fin FROM tresorerie WHERE Annee = p_annee ORDER BY Mois DESC LIMIT 1)
                  + mf.Offset * (SELECT AVG(Flux_Net) FROM tresorerie WHERE Annee = p_annee)) AS Solde_Prevu_FCFA,
            'Prévision basée sur la moyenne des flux' AS Methode
        FROM mois_futurs mf
        ORDER BY mf.Offset;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_analyse_tresorerie(2024, 3);
