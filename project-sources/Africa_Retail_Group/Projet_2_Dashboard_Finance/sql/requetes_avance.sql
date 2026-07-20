-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 2 : DASHBOARD FINANCE
-- ============================================================================
-- Fichier : requetes_avance.sql
-- Description : 15 requêtes SQL de niveau avancé - Module Finance
-- Compétences : CTE, fonctions de fenêtre, procédures stockées, vues, analyse avancée
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- ============================================================================
-- REQUÊTE 1 : Compte de résultat avec comparaison mensuelle (CTE + LAG)
-- Question métier : Comment le résultat net évolue-t-il par rapport au mois précédent ?
-- Compétence : CTE + LAG()
-- ============================================================================
WITH resultats_ord AS (
    SELECT Periode, Annee, Mois,
           Chiffre_Affaires, Marge_Brute, EBITDA,
           Resultat_Exploitation, Resultat_Net,
           Marge_Brute_Pct, Marge_Nette_Pct
    FROM resultats_mensuels
    ORDER BY Periode
)
SELECT Periode, Annee, Mois,
       Chiffre_Affaires,
       LAG(Chiffre_Affaires) OVER (ORDER BY Periode) AS CA_Precedent_FCFA,
       Chiffre_Affaires - LAG(Chiffre_Affaires) OVER (ORDER BY Periode) AS Var_CA_FCFA,
       ROUND((Chiffre_Affaires - LAG(Chiffre_Affaires) OVER (ORDER BY Periode))
             * 100.0 / NULLIF(LAG(Chiffre_Affaires) OVER (ORDER BY Periode), 0), 2) AS Croissance_CA_Pct,
       Resultat_Net,
       LAG(Resultat_Net) OVER (ORDER BY Periode) AS RN_Precedent_FCFA,
       Resultat_Net - LAG(Resultat_Net) OVER (ORDER BY Periode) AS Var_RN_FCFA
FROM resultats_ord
ORDER BY Periode;
-- Exemple de résultat : Compte de résultat avec variation mensuelle

-- ============================================================================
-- REQUÊTE 2 : Analyse de Pareto des comptes de charges
-- Question métier : Quels comptes de charges représentent 80% des coûts ?
-- Compétence : CTE + somme cumulée
-- ============================================================================
WITH charges_comptes AS (
    SELECT e.ID_Compte, c.Libelle,
           SUM(e.Debit) - SUM(e.Credit) AS Total_Charges_FCFA
    FROM ecritures_comptables e
    JOIN comptes c ON e.ID_Compte = c.ID_Compte
    WHERE c.Classe = '6'
    GROUP BY e.ID_Compte, c.Libelle
),
charges_classees AS (
    SELECT ID_Compte, Libelle, Total_Charges_FCFA,
           SUM(Total_Charges_FCFA) OVER () AS Total_General_FCFA,
           SUM(Total_Charges_FCFA) OVER (ORDER BY Total_Charges_FCFA DESC) AS Cumul_FCFA
    FROM charges_comptes
)
SELECT ID_Compte, Libelle, Total_Charges_FCFA,
       ROUND(Total_Charges_FCFA * 100.0 / Total_General_FCFA, 2) AS Part_Pct,
       ROUND(Cumul_FCFA * 100.0 / Total_General_FCFA, 2) AS Part_Cumulee_Pct
FROM charges_classees
WHERE Cumul_FCFA * 100.0 / Total_General_FCFA <= 80
ORDER BY Total_Charges_FCFA DESC;
-- Exemple de résultat : Comptes contribuant à 80% des charges

-- ============================================================================
-- REQUÊTE 3 : Moyenne mobile du CA et détection de tendances
-- Question métier : Quelle est la tendance lissée du chiffre d'affaires ?
-- Compétence : AVG() OVER (ROWS BETWEEN)
-- ============================================================================
WITH ca_mensuel AS (
    SELECT Periode, Annee, Mois, Chiffre_Affaires, EBITDA, Resultat_Net
    FROM resultats_mensuels
)
SELECT Periode, Chiffre_Affaires,
       ROUND(AVG(Chiffre_Affaires) OVER (
           ORDER BY Periode
           ROWS BETWEEN 2 PRECEDING AND 2 FOLLOWING
       )) AS Moyenne_Mobile_5M_FCFA,
       ROUND(AVG(Chiffre_Affaires) OVER (
           ORDER BY Periode
           ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING
       )) AS Moyenne_Mobile_3M_FCFA,
       CASE
           WHEN Chiffre_Affaires > AVG(Chiffre_Affaires) OVER (
               ORDER BY Periode ROWS BETWEEN 2 PRECEDING AND 2 FOLLOWING) * 1.1
               THEN 'Au-dessus de la tendance'
           WHEN Chiffre_Affaires < AVG(Chiffre_Affaires) OVER (
               ORDER BY Periode ROWS BETWEEN 2 PRECEDING AND 2 FOLLOWING) * 0.9
               THEN 'En dessous de la tendance'
           ELSE 'Dans la tendance'
       END AS Position_Tendance
FROM ca_mensuel
ORDER BY Periode;
-- Exemple de résultat : CA avec moyenne mobile et position vs tendance

-- ============================================================================
-- REQUÊTE 4 : Waterfall des charges du compte de résultat
-- Question métier : Comment se décompose le passage du CA au résultat net ?
-- Compétence : CTE multiples pour waterfall
-- ============================================================================
WITH waterfall AS (
    SELECT 'Chiffre d\'affaires' AS Poste, Chiffre_Affaires AS Montant_FCFA, 1 AS Ordre
    FROM resultats_mensuels WHERE Periode = (SELECT MAX(Periode) FROM resultats_mensuels)
    UNION ALL
    SELECT 'Coût des marchandises', -Cout_Marchandises, 2
    FROM resultats_mensuels WHERE Periode = (SELECT MAX(Periode) FROM resultats_mensuels)
    UNION ALL
    SELECT 'Marge brute', Marge_Brute, 3
    FROM resultats_mensuels WHERE Periode = (SELECT MAX(Periode) FROM resultats_mensuels)
    UNION ALL
    SELECT 'Charges de personnel', -Charges_Personnel, 4
    FROM resultats_mensuels WHERE Periode = (SELECT MAX(Periode) FROM resultats_mensuels)
    UNION ALL
    SELECT 'Charges opérationnelles', -Charges_Operationnelles, 5
    FROM resultats_mensuels WHERE Periode = (SELECT MAX(Periode) FROM resultats_mensuels)
    UNION ALL
    SELECT 'EBITDA', EBITDA, 6
    FROM resultats_mensuels WHERE Periode = (SELECT MAX(Periode) FROM resultats_mensuels)
    UNION ALL
    SELECT 'Amortissements', -Amortissements, 7
    FROM resultats_mensuels WHERE Periode = (SELECT MAX(Periode) FROM resultats_mensuels)
    UNION ALL
    SELECT 'Charges financières', -Charges_Financieres, 8
    FROM resultats_mensuels WHERE Periode = (SELECT MAX(Periode) FROM resultats_mensuels)
    UNION ALL
    SELECT 'Résultat net', Resultat_Net, 9
    FROM resultats_mensuels WHERE Periode = (SELECT MAX(Periode) FROM resultats_mensuels)
)
SELECT Poste, Montant_FCFA,
       ROUND(Montant_FCFA * 100.0 / NULLIF(
           (SELECT Chiffre_Affaires FROM resultats_mensuels
            WHERE Periode = (SELECT MAX(Periode) FROM resultats_mensuels)), 0), 2) AS Part_CA_Pct
FROM waterfall
ORDER BY Ordre;
-- Exemple de résultat : Décomposition waterfall du compte de résultat

-- ============================================================================
-- REQUÊTE 5 : Analyse des écarts budgétaires avec scoring
-- Question métier : Quels postes budgétaires nécessitent une attention particulière ?
-- Compétence : CTE + CASE + scoring composite
-- ============================================================================
WITH ecarts_detailles AS (
    SELECT Periode, Annee, Mois,
           Budget_Ventes, Realise_Ventes,
           Realise_Ventes - Budget_Ventes AS Ecart_Ventes_FCFA,
           ROUND((Realise_Ventes - Budget_Ventes) * 100.0 / NULLIF(Budget_Ventes, 0), 2) AS Ecart_Ventes_Pct,
           Budget_Achats, Realise_Achats,
           Realise_Achats - Budget_Achats AS Ecart_Achats_FCFA,
           ROUND((Realise_Achats - Budget_Achats) * 100.0 / NULLIF(Budget_Achats, 0), 2) AS Ecart_Achats_Pct,
           Budget_EBITDA, Realise_EBITDA,
           Realise_EBITDA - Budget_EBITDA AS Ecart_EBITDA_FCFA,
           ROUND((Realise_EBITDA - Budget_EBITDA) * 100.0 / NULLIF(Budget_EBITDA, 0), 2) AS Ecart_EBITDA_Pct
    FROM budget
),
scoring AS (
    SELECT *,
           CASE
               WHEN Ecart_Ventes_Pct >= 5 THEN 1
               WHEN Ecart_Ventes_Pct >= -5 THEN 0
               ELSE -1
           END +
           CASE
               WHEN Ecart_Achats_Pct <= -5 THEN 1
               WHEN Ecart_Achats_Pct <= 5 THEN 0
               ELSE -1
           END +
           CASE
               WHEN Ecart_EBITDA_Pct >= 5 THEN 1
               WHEN Ecart_EBITDA_Pct >= -5 THEN 0
               ELSE -1
           END AS Score_Global
    FROM ecarts_detailles
)
SELECT Periode, Annee, Mois,
       Ecart_Ventes_Pct, Ecart_Achats_Pct, Ecart_EBITDA_Pct,
       Score_Global,
       CASE
           WHEN Score_Global >= 2 THEN 'Performance excellente'
           WHEN Score_Global >= 1 THEN 'Bonne performance'
           WHEN Score_Global >= 0 THEN 'Performance acceptable'
           WHEN Score_Global >= -1 THEN 'Attention requise'
           ELSE 'Alerte - action corrective nécessaire'
       END AS Niveau_Alerte
FROM scoring
ORDER BY Score_Global ASC, Periode;
-- Exemple de résultat : Scoring budgétaire avec niveau d'alerte

-- ============================================================================
-- REQUÊTE 6 : Analyse de la formation du résultat par cascade
-- Question métier : Comment se forme le résultat étape par étape ?
-- Compétence : CTE + calculs séquentiels
-- ============================================================================
WITH cascade_resultat AS (
    SELECT Periode, Annee, Mois,
           Chiffre_Affaires,
           Cout_Marchandises,
           Chiffre_Affaires - Cout_Marchandises AS Etape1_Marge_Brute,
           Chiffre_Affaires - Cout_Marchandises - Charges_Personnel AS Etape2_Apres_Personnel,
           Chiffre_Affaires - Cout_Marchandises - Charges_Personnel - Charges_Operationnelles AS Etape3_EBITDA,
           EBITDA - Amortissements AS Etape4_Resultat_Exploitation,
           EBITDA - Amortissements - Charges_Financieres AS Etape5_Resultat_Avant_Impot,
           Resultat_Net AS Etape6_Resultat_Net
    FROM resultats_mensuels
)
SELECT Periode,
       Chiffre_Affaires,
       Etape1_Marge_Brute,
       ROUND(Etape1_Marge_Brute * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Pct_Etape1,
       Etape2_Apres_Personnel,
       ROUND(Etape2_Apres_Personnel * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Pct_Etape2,
       Etape3_EBITDA,
       ROUND(Etape3_EBITDA * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Pct_Etape3,
       Etape4_Resultat_Exploitation,
       ROUND(Etape4_Resultat_Exploitation * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Pct_Etape4,
       Etape6_Resultat_Net,
       ROUND(Etape6_Resultat_Net * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Pct_Etape6
FROM cascade_resultat
ORDER BY Periode;
-- Exemple de résultat : Cascade du résultat avec taux à chaque étape

-- ============================================================================
-- REQUÊTE 7 : Analyse du cycle de conversion du cash (CCC)
-- Question métier : Combien de temps faut-il pour convertir les investissements en cash ?
-- Compétence : CTE + calculs financiers
-- ============================================================================
WITH ccc_mensuel AS (
    SELECT Periode, Annee, Mois,
           Rotation_Stocks_Jours,
           Delai_Client_Jours,
           Delai_Fournisseur_Jours,
           Rotation_Stocks_Jours + Delai_Client_Jours - Delai_Fournisseur_Jours AS CCC_Jours
    FROM ratios_financiers
)
SELECT Periode, Annee, Mois,
       Rotation_Stocks_Jours,
       Delai_Client_Jours,
       Delai_Fournisseur_Jours,
       CCC_Jours,
       LAG(CCC_Jours) OVER (ORDER BY Periode) AS CCC_Precedent_Jours,
       CCC_Jours - LAG(CCC_Jours) OVER (ORDER BY Periode) AS Variation_CCC_Jours,
       CASE
           WHEN CCC_Jours < 30 THEN 'Cycle court - Excellent'
           WHEN CCC_Jours < 60 THEN 'Cycle acceptable'
           WHEN CCC_Jours < 90 THEN 'Cycle long - À surveiller'
           ELSE 'Cycle très long - Action urgente'
       END AS Appreciation_CCC
FROM ccc_mensuel
ORDER BY Periode;
-- Exemple de résultat : Cycle de conversion du cash avec appréciation

-- ============================================================================
-- REQUÊTE 8 : Analyse des tendances de trésorerie avec seuils d'alerte
-- Question métier : La trésorerie est-elle à un niveau critique ?
-- Compétence : CTE + fonctions de fenêtre + seuils
-- ============================================================================
WITH tresorerie_analyse AS (
    SELECT Periode, Annee, Mois,
           Solde_Debut, Encaissements, Decaissements, Flux_Net, Solde_Fin,
           AVG(Solde_Fin) OVER (ORDER BY Periode ROWS BETWEEN 5 PRECEDING AND CURRENT ROW) AS Moyenne_Glissee_FCFA,
           MIN(Solde_Fin) OVER (ORDER BY Periode ROWS BETWEEN 5 PRECEDING AND CURRENT ROW) AS Min_Glisse_FCFA,
           MAX(Solde_Fin) OVER (ORDER BY Periode ROWS BETWEEN 5 PRECEDING AND CURRENT ROW) AS Max_Glisse_FCFA
    FROM tresorerie
)
SELECT Periode, Solde_Debut, Flux_Net, Solde_Fin,
       Moyenne_Glissee_FCFA,
       ROUND(Solde_Fin * 100.0 / NULLIF(Moyenne_Glissee_FCFA, 0), 2) AS Position_Vs_Moyenne_Pct,
       CASE
           WHEN Solde_Fin < Moyenne_Glissee_FCFA * 0.5 THEN 'CRITIQUE - Trésorerie très basse'
           WHEN Solde_Fin < Moyenne_Glissee_FCFA * 0.8 THEN 'ATTENTION - Trésorerie en baisse'
           WHEN Solde_Fin > Moyenne_Glissee_FCFA * 1.2 THEN 'CONFORTABLE - Trésorerie élevée'
           ELSE 'NORMAL - Trésorerie dans la moyenne'
       END AS Alerte_Tresorerie,
       Encaissements - Decaissements AS Flux_Net_Calcule,
       ROUND(Encaissements * 100.0 / NULLIF(Encaissements + Decaissements, 0), 2) AS Taux_Encaissement_Pct
FROM tresorerie_analyse
ORDER BY Periode;
-- Exemple de résultat : Analyse de trésorerie avec alertes

-- ============================================================================
-- REQUÊTE 9 : Analyse multidimensionnelle des ratios
-- Question métier : Comment les ratios financiers se comportent-ils entre eux ?
-- Compétence : CTE + corrélations
-- ============================================================================
WITH ratios_normalises AS (
    SELECT Periode, Annee, Mois,
           Ratio_Liquidite,
           (Ratio_Liquidite - AVG(Ratio_Liquidite) OVER ()) / NULLIF(STDDEV(Ratio_Liquidite) OVER (), 0) AS Z_Liquidite,
           ROE_Pct,
           (ROE_Pct - AVG(ROE_Pct) OVER ()) / NULLIF(STDDEV(ROE_Pct) OVER (), 0) AS Z_ROE,
           Marge_Nette_Pct,
           (Marge_Nette_Pct - AVG(Marge_Nette_Pct) OVER ()) / NULLIF(STDDEV(Marge_Nette_Pct) OVER (), 0) AS Z_Marge,
           Taux_EBITDA_Pct,
           (Taux_EBITDA_Pct - AVG(Taux_EBITDA_Pct) OVER ()) / NULLIF(STDDEV(Taux_EBITDA_Pct) OVER (), 0) AS Z_EBITDA
    FROM ratios_financiers
)
SELECT Periode,
       Ratio_Liquidite, Z_Liquidite,
       ROE_Pct, Z_ROE,
       Marge_Nette_Pct, Z_Marge,
       Taux_EBITDA_Pct, Z_EBITDA,
       (Z_Liquidite + Z_ROE + Z_Marge + Z_EBITDA) / 4 AS Score_Global_Normalise,
       RANK() OVER (ORDER BY (Z_Liquidite + Z_ROE + Z_Marge + Z_EBITDA) / 4 DESC) AS Rang_Sante_Financiere
FROM ratios_normalises
ORDER BY Score_Global_Normalise DESC;
-- Exemple de résultat : Score de santé financière normalisé

-- ============================================================================
-- REQUÊTE 10 : Simulation d'impact d'une variation du CA sur le résultat
-- Question métier : Quel serait l'impact d'une baisse de 10% du CA ?
-- Compétence : CTE + simulation
-- ============================================================================
WITH scenario_base AS (
    SELECT AVG(Chiffre_Affaires) AS CA_Moyen,
           AVG(Cout_Marchandises) AS CMV_Moyen,
           AVG(Charges_Personnel) AS Personnel_Moyen,
           AVG(Charges_Operationnelles) AS Ope_Moyen,
           AVG(Amortissements) AS Amort_Moyen,
           AVG(Charges_Financieres) AS Financier_Moyen,
           AVG(Impot_Societe) AS Impot_Moyen,
           AVG(Resultat_Net) AS RN_Moyen
    FROM resultats_mensuels
),
scenarios AS (
    SELECT
        CA_Moyen AS CA_S0,
        CA_Moyen * 0.9 AS CA_S1_Baisse10,
        CA_Moyen * 1.1 AS CA_S2_Hausse10,
        CMV_Moyen AS CMV_S0,
        CMV_Moyen * 0.9 AS CMV_S1,  -- Le CMV baisse proportionnellement
        CMV_Moyen * 1.1 AS CMV_S2,
        Personnel_Moyen,  -- Charges fixes
        Ope_Moyen,        -- Charges fixes
        Amort_Moyen,      -- Charges fixes
        Financier_Moyen   -- Charges fixes
    FROM scenario_base
)
SELECT
    'Scénario 0 : Base' AS Scenario,
    CA_S0 AS CA_FCFA,
    CMV_S0 AS CMV_FCFA,
    CA_S0 - CMV_S0 - Personnel_Moyen - Ope_Moyen AS EBITDA_Simule_FCFA,
    CA_S0 - CMV_S0 - Personnel_Moyen - Ope_Moyen - Amort_Moyen - Financier_Moyen AS RN_Simule_FCFA,
    ROUND((CA_S0 - CMV_S0 - Personnel_Moyen - Ope_Moyen - Amort_Moyen - Financier_Moyen) * 100.0
          / NULLIF(CA_S0, 0), 2) AS Marge_Nette_Pct
FROM scenarios
UNION ALL
SELECT
    'Scénario 1 : Baisse CA -10%' AS Scenario,
    CA_S1_Baisse10 AS CA_FCFA,
    CMV_S1 AS CMV_FCFA,
    CA_S1_Baisse10 - CMV_S1 - Personnel_Moyen - Ope_Moyen AS EBITDA_Simule_FCFA,
    CA_S1_Baisse10 - CMV_S1 - Personnel_Moyen - Ope_Moyen - Amort_Moyen - Financier_Moyen AS RN_Simule_FCFA,
    ROUND((CA_S1_Baisse10 - CMV_S1 - Personnel_Moyen - Ope_Moyen - Amort_Moyen - Financier_Moyen) * 100.0
          / NULLIF(CA_S1_Baisse10, 0), 2) AS Marge_Nette_Pct
FROM scenarios
UNION ALL
SELECT
    'Scénario 2 : Hausse CA +10%' AS Scenario,
    CA_S2_Hausse10 AS CA_FCFA,
    CMV_S2 AS CMV_FCFA,
    CA_S2_Hausse10 - CMV_S2 - Personnel_Moyen - Ope_Moyen AS EBITDA_Simule_FCFA,
    CA_S2_Hausse10 - CMV_S2 - Personnel_Moyen - Ope_Moyen - Amort_Moyen - Financier_Moyen AS RN_Simule_FCFA,
    ROUND((CA_S2_Hausse10 - CMV_S2 - Personnel_Moyen - Ope_Moyen - Amort_Moyen - Financier_Moyen) * 100.0
          / NULLIF(CA_S2_Hausse10, 0), 2) AS Marge_Nette_Pct
FROM scenarios;
-- Exemple de résultat : Simulation d'impact sur 3 scénarios

-- ============================================================================
-- REQUÊTE 11 : Analyse des journaux comptables avec validation d'équilibre
-- Question métier : Les écritures comptables sont-elles équilibrées ?
-- Compétence : CTE + validation + HAVING
-- ============================================================================
WITH controle_equilibre AS (
    SELECT Date_Ecriture, Journal, Numero_Piece,
           SUM(Debit) AS Total_Debit,
           SUM(Credit) AS Total_Credit,
           SUM(Debit) - SUM(Credit) AS Difference
    FROM ecritures_comptables
    GROUP BY Date_Ecriture, Journal, Numero_Piece
)
SELECT Date_Ecriture, Journal, Numero_Piece,
       Total_Debit, Total_Credit, Difference,
       CASE
           WHEN ABS(Difference) = 0 THEN 'Équilibré'
           WHEN ABS(Difference) <= 1000 THEN 'Écart mineur (< 1 000 FCFA)'
           ELSE 'ANOMALIE - Écart significatif'
       END AS Statut_Ecriture
FROM controle_equilibre
WHERE Difference <> 0
ORDER BY ABS(Difference) DESC;
-- Exemple de résultat : Écritures déséquilibrées (anomalies)

-- ============================================================================
-- REQUÊTE 12 : Tableau de bord financier avec KPI calculés
-- Question métier : Quels sont les KPI financiers clés du mois dernier ?
-- Compétence : CTE multiples + agrégats avancés
-- ============================================================================
WITH dernier_mois AS (
    SELECT MAX(Periode) AS Dernier_Periode FROM resultats_mensuels
),
kpi_courant AS (
    SELECT r.*, t.Solde_Fin, t.Flux_Net,
           b.Realise_Ventes AS Budget_Ventes_Rep,
           b.Budget_Ventes
    FROM resultats_mensuels r
    JOIN tresorerie t ON r.Periode = t.Periode
    JOIN budget b ON r.Periode = b.Periode
    JOIN dernier_mois dm ON r.Periode = dm.Dernier_Periode
),
kpi_precedent AS (
    SELECT r.Periode, r.Chiffre_Affaires, r.Resultat_Net, r.EBITDA
    FROM resultats_mensuels r
    JOIN (
        SELECT DATE_SUB(STR_TO_DATE(CONCAT(MAX(Periode), '-01'), '%Y-%m-%d'), INTERVAL 1 MONTH) AS Prec
        FROM resultats_mensuels
    ) sub ON r.Periode = DATE_FORMAT(sub.Prec, '%Y-%m')
)
SELECT
    kc.Periode,
    kc.Chiffre_Affaires AS CA_FCFA,
    kc.Budget_Ventes AS Budget_Ventes_FCFA,
    ROUND((kc.Chiffre_Affaires - kc.Budget_Ventes) * 100.0 / NULLIF(kc.Budget_Ventes, 0), 2) AS Realisation_Budget_Pct,
    kc.Marge_Brute,
    kc.Marge_Brute_Pct,
    kc.EBITDA,
    kc.Taux_EBITDA_Pct,
    kc.Resultat_Net,
    kc.Marge_Nette_Pct,
    kc.Solde_Fin AS Tresorerie_FCFA,
    kc.Flux_Net AS Flux_Tresorerie_Mensuel_FCFA,
    COALESCE(kp.Chiffre_Affaires, 0) AS CA_Mois_Precedent_FCFA,
    ROUND((kc.Chiffre_Affaires - COALESCE(kp.Chiffre_Affaires, 0)) * 100.0
          / NULLIF(kp.Chiffre_Affaires, 0), 2) AS Croissance_CA_Mensuelle_Pct
FROM kpi_courant kc
LEFT JOIN kpi_precedent kp ON 1=1;
-- Exemple de résultat : Tableau de bord financier consolidé

-- ============================================================================
-- REQUÊTE 13 : Analyse de la saisonnalité financière
-- Question métier : Y a-t-il une saisonnalité dans nos résultats financiers ?
-- Compétence : CTE + calculs de saisonnalité
-- ============================================================================
WITH mensuel AS (
    SELECT Mois,
           AVG(Chiffre_Affaires) AS CA_Moyen_Mensuel,
           AVG(Resultat_Net) AS RN_Moyen_Mensuel,
           AVG(EBITDA) AS EBITDA_Moyen_Mensuel
    FROM resultats_mensuels
    GROUP BY Mois
),
moyenne_generale AS (
    SELECT AVG(CA_Moyen_Mensuel) AS CA_Moy_Gen,
           AVG(RN_Moyen_Mensuel) AS RN_Moy_Gen,
           AVG(EBITDA_Moyen_Mensuel) AS EBITDA_Moy_Gen
    FROM mensuel
)
SELECT m.Mois,
       m.CA_Moyen_Mensuel,
       ROUND(m.CA_Moyen_Mensuel / g.CA_Moy_Gen, 3) AS Indice_Saisonnalite_CA,
       m.RN_Moyen_Mensuel,
       ROUND(m.RN_Moyen_Mensuel / g.RN_Moy_Gen, 3) AS Indice_Saisonnalite_RN,
       m.EBITDA_Moyen_Mensuel,
       ROUND(m.EBITDA_Moyen_Mensuel / g.EBITDA_Moy_Gen, 3) AS Indice_Saisonnalite_EBITDA,
       CASE
           WHEN m.CA_Moyen_Mensuel > g.CA_Moy_Gen * 1.15 THEN 'Haute saison'
           WHEN m.CA_Moyen_Mensuel < g.CA_Moy_Gen * 0.85 THEN 'Basse saison'
           ELSE 'Saison normale'
       END AS Type_Saison
FROM mensuel m
CROSS JOIN moyenne_generale g
ORDER BY m.Mois;
-- Exemple de résultat : Indices de saisonnalité par mois

-- ============================================================================
-- REQUÊTE 14 : Analyse du levier opérationnel
-- Question métier : Quel est l'effet de levier opérationnel de l'entreprise ?
-- Compétence : CTE + calcul de levier
-- ============================================================================
WITH donnees_trim AS (
    SELECT
        YEAR(Periode) AS Annee,
        QUARTER(STR_TO_DATE(CONCAT(Periode, '-01'), '%Y-%m-%d')) AS Trimestre,
        SUM(Chiffre_Affaires) AS CA_Trim_FCFA,
        SUM(Marge_Brute) AS Marge_Brute_Trim_FCFA,
        SUM(Charges_Personnel) + SUM(Charges_Operationnelles) AS Charges_Fixes_Trim_FCFA,
        SUM(EBITDA) AS EBITDA_Trim_FCFA,
        ROUND(SUM(Marge_Brute) * 100.0 / NULLIF(SUM(Chiffre_Affaires), 0), 2) AS Taux_Marge_Brute_Pct
    FROM resultats_mensuels
    GROUP BY YEAR(Periode), QUARTER(STR_TO_DATE(CONCAT(Periode, '-01'), '%Y-%m-%d'))
),
avec_variation AS (
    SELECT Annee, Trimestre,
           CA_Trim_FCFA,
           Marge_Brute_Trim_FCFA,
           Charges_Fixes_Trim_FCFA,
           EBITDA_Trim_FCFA,
           LAG(CA_Trim_FCFA) OVER (ORDER BY Annee, Trimestre) AS CA_Trim_Prec,
           LAG(EBITDA_Trim_FCFA) OVER (ORDER BY Annee, Trimestre) AS EBITDA_Trim_Prec,
           Taux_Marge_Brute_Pct
    FROM donnees_trim
)
SELECT Annee, Trimestre,
       CA_Trim_FCFA,
       EBITDA_Trim_FCFA,
       CASE
           WHEN LAG(CA_Trim_FCFA) OVER (ORDER BY Annee, Trimestre) > 0
                AND CA_Trim_FCFA <> LAG(CA_Trim_FCFA) OVER (ORDER BY Annee, Trimestre)
           THEN ROUND(
               ((EBITDA_Trim_FCFA - EBITDA_Trim_Prec) * 100.0 / NULLIF(EBITDA_Trim_Prec, 0))
               / NULLIF(
                   (CA_Trim_FCFA - CA_Trim_Prec) * 100.0 / NULLIF(CA_Trim_Prec, 0), 0),
               2)
           ELSE NULL
       END AS Levier_Operationnel,
       Taux_Marge_Brute_Pct,
       ROUND(Charges_Fixes_Trim_FCFA * 100.0 / NULLIF(CA_Trim_FCFA, 0), 2) AS Poids_Charges_Fixes_Pct
FROM avec_variation
ORDER BY Annee, Trimestre;
-- Exemple de résultat : Levier opérationnel par trimestre

-- ============================================================================
-- REQUÊTE 15 : Scorecard financière avec feux tricolores
-- Question métier : Quel est l'état de santé financier global de l'entreprise ?
-- Compétence : CTE + CASE complexe + scoring
-- ============================================================================
WITH kpi_finance AS (
    SELECT
        'Liquidité' AS Indicateur,
        ROUND(AVG(Ratio_Liquidite), 2) AS Valeur,
        'Ratio > 1.5 = Vert | 1.0-1.5 = Orange | < 1.0 = Rouge' AS Seuil,
        CASE
            WHEN AVG(Ratio_Liquidite) >= 1.5 THEN 'Vert'
            WHEN AVG(Ratio_Liquidite) >= 1.0 THEN 'Orange'
            ELSE 'Rouge'
        END AS Feu
    FROM ratios_financiers
    WHERE Periode = (SELECT MAX(Periode) FROM ratios_financiers)
    UNION ALL
    SELECT
        'Endettement',
        ROUND(AVG(Ratio_Endettement), 2),
        'Ratio < 0.5 = Vert | 0.5-0.75 = Orange | > 0.75 = Rouge',
        CASE
            WHEN AVG(Ratio_Endettement) <= 0.5 THEN 'Vert'
            WHEN AVG(Ratio_Endettement) <= 0.75 THEN 'Orange'
            ELSE 'Rouge'
        END
    FROM ratios_financiers
    WHERE Periode = (SELECT MAX(Periode) FROM ratios_financiers)
    UNION ALL
    SELECT
        'ROE',
        ROUND(AVG(ROE_Pct), 2),
        'ROE > 15% = Vert | 8-15% = Orange | < 8% = Rouge',
        CASE
            WHEN AVG(ROE_Pct) >= 15 THEN 'Vert'
            WHEN AVG(ROE_Pct) >= 8 THEN 'Orange'
            ELSE 'Rouge'
        END
    FROM ratios_financiers
    WHERE Periode = (SELECT MAX(Periode) FROM ratios_financiers)
    UNION ALL
    SELECT
        'Marge nette',
        ROUND(AVG(Marge_Nette_Pct), 2),
        'Marge > 8% = Vert | 3-8% = Orange | < 3% = Rouge',
        CASE
            WHEN AVG(Marge_Nette_Pct) >= 8 THEN 'Vert'
            WHEN AVG(Marge_Nette_Pct) >= 3 THEN 'Orange'
            ELSE 'Rouge'
        END
    FROM ratios_financiers
    WHERE Periode = (SELECT MAX(Periode) FROM ratios_financiers)
    UNION ALL
    SELECT
        'Taux EBITDA',
        ROUND(AVG(Taux_EBITDA_Pct), 2),
        'Taux > 12% = Vert | 6-12% = Orange | < 6% = Rouge',
        CASE
            WHEN AVG(Taux_EBITDA_Pct) >= 12 THEN 'Vert'
            WHEN AVG(Taux_EBITDA_Pct) >= 6 THEN 'Orange'
            ELSE 'Rouge'
        END
    FROM ratios_financiers
    WHERE Periode = (SELECT MAX(Periode) FROM ratios_financiers)
)
SELECT Indicateur, Valeur, Seuil, Feu,
       CASE WHEN Feu = 'Vert' THEN 2 WHEN Feu = 'Orange' THEN 1 ELSE 0 END AS Score
FROM kpi_finance
ORDER BY Score DESC, Indicateur;
-- Exemple de résultat : Scorecard financière avec feux tricolores
