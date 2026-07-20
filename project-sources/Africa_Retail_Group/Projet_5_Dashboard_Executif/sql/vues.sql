-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 5 : DASHBOARD EXÉCUTIF
-- ============================================================================
-- Fichier : vues.sql
-- Description : Vues exécutives combinant tous les domaines métier
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- Suppression des vues existantes
DROP VIEW IF EXISTS v_kpi_consolidés;
DROP VIEW IF EXISTS v_tendance_mensuelle;
DROP VIEW IF EXISTS v_performance_geographique;
DROP VIEW IF EXISTS v_chaine_valeur;
DROP VIEW IF EXISTS v_equilibre_financier;
DROP VIEW IF EXISTS v_capital_humain_roi;
DROP VIEW IF EXISTS v_scorecard_executive;
DROP VIEW IF EXISTS v_alertes_consolidées;
DROP VIEW IF EXISTS v_segmentation_globale;
DROP VIEW IF EXISTS v_synthese_mensuelle;

-- ============================================================================
-- VUE 1 : KPI consolidés tous domaines
-- Description : Vue des KPI clés mensuels de tous les domaines
-- ============================================================================
CREATE VIEW v_kpi_consolidés AS
SELECT r.Periode, r.Annee, r.Mois,
       -- Ventes
       r.Chiffre_Affaires AS CA_FCFA,
       r.Marge_Brute,
       r.Marge_Brute_Pct,
       -- Finance
       r.EBITDA,
       r.Taux_EBITDA_Pct,
       r.Resultat_Net,
       r.Marge_Nette_Pct,
       t.Solde_Fin AS Tresorerie_FCFA,
       t.Flux_Net,
       rf.Ratio_Liquidite,
       rf.Ratio_Endettement,
       rf.ROE_Pct,
       -- RH
       k.Effectif_Actif,
       k.Masse_Salariale,
       k.Taux_Turnover_Pct,
       k.Taux_Absenteisme_Pct,
       k.Performance_Moyenne,
       k.Pct_Femmes,
       k.Cout_Formation_Mois
FROM resultats_mensuels r
JOIN tresorerie t ON r.Periode = t.Periode
JOIN ratios_financiers rf ON r.Periode = rf.Periode
JOIN kpi_rh k ON r.Periode = k.Periode
ORDER BY r.Periode;
-- Utilisation : SELECT * FROM v_kpi_consolidés WHERE Annee = 2024;

-- ============================================================================
-- VUE 2 : Tendance mensuelle avec variations
-- Description : Vue des tendances mensuelles avec comparaison N-1
-- ============================================================================
CREATE VIEW v_tendance_mensuelle AS
SELECT r.Periode, r.Annee, r.Mois,
       r.Chiffre_Affaires,
       LAG(r.Chiffre_Affaires) OVER (ORDER BY r.Periode) AS CA_Precedent,
       ROUND((r.Chiffre_Affaires - LAG(r.Chiffre_Affaires) OVER (ORDER BY r.Periode))
             * 100.0 / NULLIF(LAG(r.Chiffre_Affaires) OVER (ORDER BY r.Periode), 0), 2) AS Croissance_CA_Pct,
       r.Resultat_Net,
       LAG(r.Resultat_Net) OVER (ORDER BY r.Periode) AS RN_Precedent,
       r.Marge_Nette_Pct,
       t.Solde_Fin AS Tresorerie_FCFA,
       k.Effectif_Actif,
       k.Taux_Turnover_Pct,
       k.Performance_Moyenne
FROM resultats_mensuels r
JOIN tresorerie t ON r.Periode = t.Periode
JOIN kpi_rh k ON r.Periode = k.Periode
ORDER BY r.Periode;
-- Utilisation : SELECT * FROM v_tendance_mensuelle ORDER BY Periode DESC LIMIT 12;

-- ============================================================================
-- VUE 3 : Performance géographique consolidée
-- Description : Vue des performances par pays (ventes + clients + RH)
-- ============================================================================
CREATE VIEW v_performance_geographique AS
SELECT v.Pays,
       COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
       SUM(v.Montant_Total) AS CA_Total_FCFA,
       ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA,
       COUNT(DISTINCT v.ID_Client) AS Clients_Actifs,
       ROUND(SUM(v.Montant_Total) / NULLIF(COUNT(DISTINCT v.ID_Client), 0)) AS CA_Par_Client_FCFA,
       (SELECT COUNT(*) FROM employes e WHERE e.Pays = v.Pays AND e.Statut = 'Actif') AS Effectif_Pays,
       (SELECT ROUND(AVG(Salaire_Base)) FROM employes e WHERE e.Pays = v.Pays AND e.Statut = 'Actif') AS Salaire_Moyen_FCFA,
       ROUND(SUM(v.Montant_Total) / NULLIF(
           (SELECT COUNT(*) FROM employes e WHERE e.Pays = v.Pays AND e.Statut = 'Actif'), 0)) AS CA_Par_Employe_FCFA,
       RANK() OVER (ORDER BY SUM(v.Montant_Total) DESC) AS Rang_CA
FROM ventes v
GROUP BY v.Pays
ORDER BY CA_Total_FCFA DESC;
-- Utilisation : SELECT * FROM v_performance_geographique;

-- ============================================================================
-- VUE 4 : Chaîne de valeur complète
-- Description : Vue de la chaîne de valeur du CA à la trésorerie
-- ============================================================================
CREATE VIEW v_chaine_valeur AS
SELECT r.Periode,
       r.Chiffre_Affaires,
       r.Cout_Marchandises,
       r.Marge_Brute,
       ROUND(r.Marge_Brute * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Taux_Marge_Brute_Pct,
       r.Charges_Personnel + r.Charges_Operationnelles AS Charges_Operationnelles_Totales,
       r.EBITDA,
       r.Resultat_Exploitation,
       r.Resultat_Net,
       ROUND(r.Resultat_Net * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Taux_Marge_Nette_Pct,
       t.Flux_Net AS Flux_Tresorerie,
       t.Solde_Fin AS Tresorerie_Fin_Mois_FCFA,
       ROUND(t.Flux_Net * 100.0 / NULLIF(r.Resultat_Net, 0), 2) AS Taux_Conversion_Tresorerie_Pct
FROM resultats_mensuels r
JOIN tresorerie t ON r.Periode = t.Periode
ORDER BY r.Periode;
-- Utilisation : SELECT * FROM v_chaine_valeur WHERE Periode >= '2024-01';

-- ============================================================================
-- VUE 5 : Équilibre financier
-- Description : Vue de l'équilibre charges / revenus avec RH
-- ============================================================================
CREATE VIEW v_equilibre_financier AS
SELECT r.Periode, r.Annee, r.Mois,
       r.Chiffre_Affaires,
       r.Cout_Marchandises,
       ROUND(r.Cout_Marchandises * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Pct_Cout_March,
       r.Charges_Personnel,
       ROUND(r.Charges_Personnel * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Pct_Charges_Pers,
       r.Charges_Operationnelles,
       ROUND(r.Charges_Operationnelles * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Pct_Charges_Ope,
       r.Amortissements,
       r.Charges_Financieres,
       r.Resultat_Net,
       k.Masse_Salariale,
       k.Cout_Formation_Mois,
       k.Masse_Salariale + k.Cout_Formation_Mois AS Cout_Total_RH_FCFA,
       ROUND((k.Masse_Salariale + k.Cout_Formation_Mois) * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Pct_Cout_RH_CA
FROM resultats_mensuels r
JOIN kpi_rh k ON r.Periode = k.Periode
ORDER BY r.Periode;
-- Utilisation : SELECT * FROM v_equilibre_financier WHERE Annee = 2024;

-- ============================================================================
-- VUE 6 : ROI du capital humain
-- Description : Vue du retour sur investissement du capital humain
-- ============================================================================
CREATE VIEW v_capital_humain_roi AS
SELECT k.Periode,
       k.Effectif_Actif,
       k.Masse_Salariale,
       k.Cout_Formation_Mois,
       k.Masse_Salariale + k.Cout_Formation_Mois AS Invest_RH_Total_FCFA,
       k.Performance_Moyenne,
       k.Taux_Turnover_Pct,
       r.Chiffre_Affaires,
       ROUND(r.Chiffre_Affaires / NULLIF(k.Effectif_Actif, 0)) AS CA_Par_Employe_FCFA,
       ROUND(r.Chiffre_Affaires / NULLIF(k.Masse_Salariale + k.Cout_Formation_Mois, 0), 2) AS ROI_Capital_Humain,
       ROUND((k.Masse_Salariale + k.Cout_Formation_Mois) * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Pct_Cout_RH_CA,
       CASE
           WHEN r.Chiffre_Affaires / NULLIF(k.Masse_Salariale + k.Cout_Formation_Mois, 0) > 5 THEN 'Excellent ROI'
           WHEN r.Chiffre_Affaires / NULLIF(k.Masse_Salariale + k.Cout_Formation_Mois, 0) > 3 THEN 'Bon ROI'
           WHEN r.Chiffre_Affaires / NULLIF(k.Masse_Salariale + k.Cout_Formation_Mois, 0) > 2 THEN 'ROI acceptable'
           ELSE 'ROI insuffisant'
       END AS Appreciation_ROI
FROM kpi_rh k
JOIN resultats_mensuels r ON k.Periode = r.Periode
ORDER BY k.Periode;
-- Utilisation : SELECT * FROM v_capital_humain_roi ORDER BY Periode DESC LIMIT 12;

-- ============================================================================
-- VUE 7 : Scorecard exécutive
-- Description : Vue de la scorecard avec feux tricolores
-- ============================================================================
CREATE VIEW v_scorecard_executive AS
SELECT r.Periode,
       -- Finance
       r.Chiffre_Affaires,
       r.Resultat_Net,
       r.Marge_Nette_Pct,
       CASE
           WHEN r.Marge_Nette_Pct >= 8 THEN 'Vert'
           WHEN r.Marge_Nette_Pct >= 3 THEN 'Orange'
           ELSE 'Rouge'
       END AS Feu_Marge,
       rf.Ratio_Liquidite,
       CASE
           WHEN rf.Ratio_Liquidite >= 1.5 THEN 'Vert'
           WHEN rf.Ratio_Liquidite >= 1.0 THEN 'Orange'
           ELSE 'Rouge'
       END AS Feu_Liquidite,
       -- RH
       k.Taux_Turnover_Pct,
       CASE
           WHEN k.Taux_Turnover_Pct <= 5 THEN 'Vert'
           WHEN k.Taux_Turnover_Pct <= 10 THEN 'Orange'
           ELSE 'Rouge'
       END AS Feu_Turnover,
       k.Performance_Moyenne,
       CASE
           WHEN k.Performance_Moyenne >= 70 THEN 'Vert'
           WHEN k.Performance_Moyenne >= 55 THEN 'Orange'
           ELSE 'Rouge'
       END AS Feu_Performance
FROM resultats_mensuels r
JOIN ratios_financiers rf ON r.Periode = rf.Periode
JOIN kpi_rh k ON r.Periode = k.Periode
ORDER BY r.Periode;
-- Utilisation : SELECT * FROM v_scorecard_executive ORDER BY Periode DESC LIMIT 1;

-- ============================================================================
-- VUE 8 : Alertes consolidées
-- Description : Vue des alertes actives tous domaines
-- ============================================================================
CREATE VIEW v_alertes_consolidées AS
SELECT r.Periode,
       -- Alertes financières
       CASE WHEN r.Marge_Nette_Pct < 3 THEN 'Marge nette critique' ELSE NULL END AS Alerte_Finance_1,
       CASE WHEN t.Solde_Fin < (SELECT AVG(Solde_Fin) FROM tresorerie) * 0.8 THEN 'Trésorerie basse' ELSE NULL END AS Alerte_Finance_2,
       CASE WHEN rf.Ratio_Liquidite < 1.0 THEN 'Liquidité insuffisante' ELSE NULL END AS Alerte_Finance_3,
       -- Alertes RH
       CASE WHEN k.Taux_Turnover_Pct > 10 THEN 'Turnover élevé' ELSE NULL END AS Alerte_RH_1,
       CASE WHEN k.Taux_Absenteisme_Pct > 8 THEN 'Absentéisme élevé' ELSE NULL END AS Alerte_RH_2,
       CASE WHEN k.Performance_Moyenne < 55 THEN 'Performance insuffisante' ELSE NULL END AS Alerte_RH_3,
       -- Synthèse
       (CASE WHEN r.Marge_Nette_Pct < 3 THEN 1 ELSE 0 END
      + CASE WHEN t.Solde_Fin < (SELECT AVG(Solde_Fin) FROM tresorerie) * 0.8 THEN 1 ELSE 0 END
      + CASE WHEN rf.Ratio_Liquidite < 1.0 THEN 1 ELSE 0 END
      + CASE WHEN k.Taux_Turnover_Pct > 10 THEN 1 ELSE 0 END
      + CASE WHEN k.Taux_Absenteisme_Pct > 8 THEN 1 ELSE 0 END
      + CASE WHEN k.Performance_Moyenne < 55 THEN 1 ELSE 0 END
       ) AS Nb_Alertes_Actives,
       CASE
           WHEN (CASE WHEN r.Marge_Nette_Pct < 3 THEN 1 ELSE 0 END
               + CASE WHEN t.Solde_Fin < (SELECT AVG(Solde_Fin) FROM tresorerie) * 0.8 THEN 1 ELSE 0 END
               + CASE WHEN rf.Ratio_Liquidite < 1.0 THEN 1 ELSE 0 END
               + CASE WHEN k.Taux_Turnover_Pct > 10 THEN 1 ELSE 0 END
               + CASE WHEN k.Taux_Absenteisme_Pct > 8 THEN 1 ELSE 0 END
               + CASE WHEN k.Performance_Moyenne < 55 THEN 1 ELSE 0 END) >= 3 THEN 'CRITIQUE'
           WHEN (CASE WHEN r.Marge_Nette_Pct < 3 THEN 1 ELSE 0 END
               + CASE WHEN t.Solde_Fin < (SELECT AVG(Solde_Fin) FROM tresorerie) * 0.8 THEN 1 ELSE 0 END
               + CASE WHEN rf.Ratio_Liquidite < 1.0 THEN 1 ELSE 0 END
               + CASE WHEN k.Taux_Turnover_Pct > 10 THEN 1 ELSE 0 END
               + CASE WHEN k.Taux_Absenteisme_Pct > 8 THEN 1 ELSE 0 END
               + CASE WHEN k.Performance_Moyenne < 55 THEN 1 ELSE 0 END) >= 1 THEN 'ATTENTION'
           ELSE 'NORMAL'
       END AS Niveau_Alerte_Global
FROM resultats_mensuels r
JOIN tresorerie t ON r.Periode = t.Periode
JOIN ratios_financiers rf ON r.Periode = rf.Periode
JOIN kpi_rh k ON r.Periode = k.Periode
ORDER BY r.Periode DESC;
-- Utilisation : SELECT * FROM v_alertes_consolidées WHERE Niveau_Alerte_Global != 'NORMAL';

-- ============================================================================
-- VUE 9 : Segmentation globale client
-- Description : Vue de la segmentation client avec toutes les dimensions
-- ============================================================================
CREATE VIEW v_segmentation_globale AS
SELECT rfm.Segment_RFM,
       COUNT(*) AS Nb_Clients,
       ROUND(AVG(rfm.Montant_Total)) AS CA_Moyen_Client_FCFA,
       ROUND(AVG(rfm.Panier_Moyen)) AS Panier_Moyen_FCFA,
       ROUND(AVG(sc.Score_Global), 2) AS Score_Fidelite_Moyen,
       ROUND(AVG(sc.Prob_Churn) * 100, 2) AS Prob_Churn_Moy_Pct,
       COALESCE((SELECT ROUND(AVG(s.Score_Global), 2) FROM satisfaction_client s
                 WHERE s.ID_Client IN (SELECT ID_Client FROM segmentation_rfm WHERE Segment_RFM = rfm.Segment_RFM)
                ), 0) AS Satisfaction_Moyenne,
       SUM(rfm.Montant_Total) AS CA_Total_Segment_FCFA,
       ROUND(SUM(rfm.Montant_Total) * 100.0 / NULLIF((SELECT SUM(Montant_Total) FROM segmentation_rfm), 0), 2) AS Part_CA_Pct
FROM segmentation_rfm rfm
JOIN scoring_client sc ON rfm.ID_Client = sc.ID_Client
GROUP BY rfm.Segment_RFM
ORDER BY CA_Total_Segment_FCFA DESC;
-- Utilisation : SELECT * FROM v_segmentation_globale;

-- ============================================================================
-- VUE 10 : Synthèse mensuelle exécutive
-- Description : Vue récapitulative mensuelle pour la direction générale
-- ============================================================================
CREATE VIEW v_synthese_mensuelle AS
SELECT r.Periode, r.Annee, r.Mois,
       -- VENTES
       r.Chiffre_Affaires,
       r.Marge_Brute,
       r.Marge_Brute_Pct,
       -- FINANCE
       r.EBITDA,
       r.Taux_EBITDA_Pct,
       r.Resultat_Net,
       r.Marge_Nette_Pct,
       t.Solde_Fin AS Tresorerie_FCFA,
       rf.Ratio_Liquidite,
       rf.ROE_Pct,
       -- BUDGET
       b.Realise_Ventes,
       ROUND((b.Realise_Ventes - b.Budget_Ventes) * 100.0 / NULLIF(b.Budget_Ventes, 0), 2) AS Realisation_Budget_Pct,
       -- RH
       k.Effectif_Actif,
       k.Taux_Turnover_Pct,
       k.Performance_Moyenne,
       k.Pct_Femmes,
       -- KPI CALCULÉS
       ROUND(r.Chiffre_Affaires / NULLIF(k.Effectif_Actif, 0)) AS CA_Par_Employe_FCFA,
       ROUND(r.Chiffre_Affaires / NULLIF(k.Masse_Salariale + k.Cout_Formation_Mois, 0), 2) AS ROI_Capital_Humain,
       -- DIAGNOSTIC
       CASE
           WHEN r.Marge_Nette_Pct >= 8 AND k.Taux_Turnover_Pct <= 5 THEN 'Excellente'
           WHEN r.Marge_Nette_Pct >= 3 AND k.Taux_Turnover_Pct <= 10 THEN 'Bonne'
           WHEN r.Marge_Nette_Pct >= 0 THEN 'Acceptable'
           ELSE 'À surveiller'
       END AS Diagnostic_Global
FROM resultats_mensuels r
JOIN tresorerie t ON r.Periode = t.Periode
JOIN ratios_financiers rf ON r.Periode = rf.Periode
JOIN budget b ON r.Periode = b.Periode
JOIN kpi_rh k ON r.Periode = k.Periode
ORDER BY r.Periode DESC;
-- Utilisation : SELECT * FROM v_synthese_mensuelle ORDER BY Periode DESC LIMIT 6;
