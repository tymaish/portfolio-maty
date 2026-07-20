-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 5 : DASHBOARD EXÉCUTIF
-- ============================================================================
-- Fichier : requetes_executif.sql
-- Description : 20 requêtes SQL de niveau exécutif combinant tous les domaines
-- Compétences : CTE complexes, multi-domaine, KPI consolidés, tableaux de bord
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- ============================================================================
-- REQUÊTE 1 : Tableau de bord exécutif consolidé
-- Question métier : Quelle est la santé globale de l'entreprise ?
-- Domaine : Multi-domaine
-- ============================================================================
SELECT
    (SELECT MAX(Periode) FROM kpi_rh) AS Dernier_Mois,
    -- VENTES
    (SELECT SUM(Montant_Total) FROM ventes WHERE DATE_FORMAT(Date_Vente, '%Y-%m') = (SELECT MAX(Periode) FROM kpi_rh)) AS CA_Mois_FCFA,
    (SELECT COUNT(DISTINCT ID_Client) FROM ventes WHERE DATE_FORMAT(Date_Vente, '%Y-%m') = (SELECT MAX(Periode) FROM kpi_rh)) AS Clients_Actifs_Mois,
    -- FINANCE
    (SELECT Resultat_Net FROM resultats_mensuels WHERE Periode = (SELECT MAX(Periode) FROM kpi_rh)) AS Resultat_Net_Mois_FCFA,
    (SELECT Solde_Fin FROM tresorerie WHERE Periode = (SELECT MAX(Periode) FROM kpi_rh)) AS Tresorerie_FCFA,
    (SELECT Taux_EBITDA_Pct FROM ratios_financiers WHERE Periode = (SELECT MAX(Periode) FROM kpi_rh)) AS Taux_EBITDA_Pct,
    -- CLIENTS
    (SELECT ROUND(AVG(Prob_Churn) * 100, 2) FROM scoring_client) AS Prob_Churn_Moy_Pct,
    (SELECT COUNT(*) FROM segmentation_rfm WHERE Segment_RFM = 'Champions') AS Nb_Champions,
    -- RH
    (SELECT Effectif_Actif FROM kpi_rh WHERE Periode = (SELECT MAX(Periode) FROM kpi_rh)) AS Effectif,
    (SELECT Taux_Turnover_Pct FROM kpi_rh WHERE Periode = (SELECT MAX(Periode) FROM kpi_rh)) AS Turnover_Pct,
    (SELECT Performance_Moyenne FROM kpi_rh WHERE Periode = (SELECT MAX(Periode) FROM kpi_rh)) AS Performance_Moy;
-- Exemple de résultat : KPI consolidés tous domaines

-- ============================================================================
-- REQUÊTE 2 : Analyse Croisée CA vs Masse Salariale par mois
-- Question métier : L'évolution du CA suit-elle celle de la masse salariale ?
-- Domaine : Ventes + Finance + RH
-- ============================================================================
SELECT r.Periode,
       r.Chiffre_Affaires,
       k.Masse_Salariale,
       ROUND(k.Masse_Salariale * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Pct_Masse_Sal_CA,
       r.Resultat_Net,
       r.Marge_Nette_Pct,
       k.Effectif_Actif,
       ROUND(r.Chiffre_Affaires / NULLIF(k.Effectif_Actif, 0)) AS CA_Par_Employe_FCFA,
       ROUND(k.Masse_Salariale / NULLIF(k.Effectif_Actif, 0)) AS Salaire_Moyen_FCFA
FROM resultats_mensuels r
JOIN kpi_rh k ON r.Periode = k.Periode
ORDER BY r.Periode;
-- Exemple de résultat : CA vs masse salariale mensuelle

-- ============================================================================
-- REQUÊTE 3 : Performance commerciale vs performance RH
-- Question métier : Les commerciaux performants sont-ils bien rémunérés ?
-- Domaine : Ventes + RH
-- ============================================================================
WITH perf_commercial AS (
    SELECT v.ID_Commercial,
           COUNT(DISTINCT v.ID_Vente) AS Nb_Ventes,
           SUM(v.Montant_Total) AS CA_Total_FCFA
    FROM ventes v
    GROUP BY v.ID_Commercial
)
SELECT e.ID_Employe,
       CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Commercial,
       e.Service, e.Salaire_Base, e.Prime,
       e.Salaire_Base + COALESCE(e.Prime, 0) AS Remuneration_Totale_FCFA,
       COALESCE(pc.Nb_Ventes, 0) AS Nb_Ventes,
       COALESCE(pc.CA_Total_FCFA, 0) AS CA_Genere_FCFA,
       COALESCE(ev.Score_Global, 0) AS Score_Evaluation,
       ROUND(COALESCE(pc.CA_Total_FCFA, 0) / NULLIF(e.Salaire_Base + COALESCE(e.Prime, 0), 0), 2) AS Ratio_CA_Remuneration
FROM employes e
LEFT JOIN perf_commercial pc ON e.ID_Employe = pc.ID_Commercial
LEFT JOIN evaluations ev ON e.ID_Employe = ev.ID_Employe AND ev.Annee_Evaluation = YEAR(CURDATE()) - 1
WHERE e.Statut = 'Actif' AND e.Service = 'Commercial'
ORDER BY CA_Genere_FCFA DESC;
-- Exemple de résultat : Performance commerciale vs rémunération

-- ============================================================================
-- REQUÊTE 4 : Impact de la satisfaction client sur le CA par segment
-- Question métier : Les clients satisfaits génèrent-ils plus de CA ?
-- Domaine : Ventes + Clients
-- ============================================================================
SELECT rfm.Segment_RFM,
       COUNT(DISTINCT rfm.ID_Client) AS Nb_Clients,
       ROUND(AVG(rfm.Montant_Total)) AS CA_Moyen_Client_FCFA,
       ROUND(AVG(rfm.Panier_Moyen)) AS Panier_Moyen_FCFA,
       COALESCE((SELECT ROUND(AVG(s.Score_Global), 2)
                 FROM satisfaction_client s
                 WHERE s.ID_Client IN (SELECT ID_Client FROM segmentation_rfm WHERE Segment_RFM = rfm.Segment_RFM)
                ), 0) AS Satisfaction_Moyenne,
       COALESCE((SELECT ROUND(AVG(sc.Prob_Churn) * 100, 2)
                 FROM scoring_client sc
                 WHERE sc.ID_Client IN (SELECT ID_Client FROM segmentation_rfm WHERE Segment_RFM = rfm.Segment_RFM)
                ), 0) AS Prob_Churn_Moy_Pct
FROM segmentation_rfm rfm
GROUP BY rfm.Segment_RFM
ORDER BY CA_Moyen_Client_FCFA DESC;
-- Exemple de résultat : Satisfaction vs CA par segment

-- ============================================================================
-- REQUÊTE 5 : ROI du capital humain (CA par employé vs coût total)
-- Question métier : Quel est le retour sur investissement du capital humain ?
-- Domaine : Ventes + Finance + RH
-- ============================================================================
WITH cout_rh AS (
    SELECT Periode, Effectif_Actif, Masse_Salariale,
           Cout_Formation_Mois
    FROM kpi_rh
)
SELECT cr.Periode,
       cr.Effectif_Actif,
       cr.Masse_Salariale,
       cr.Cout_Formation_Mois,
       cr.Masse_Salariale + cr.Cout_Formation_Mois AS Cout_Total_RH_FCFA,
       r.Chiffre_Affaires,
       ROUND(r.Chiffre_Affaires / NULLIF(cr.Effectif_Actif, 0)) AS CA_Par_Employe_FCFA,
       ROUND(r.Chiffre_Affaires / NULLIF(cr.Masse_Salariale + cr.Cout_Formation_Mois, 0), 2) AS ROI_Capital_Humain,
       ROUND((cr.Masse_Salariale + cr.Cout_Formation_Mois) * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Pct_Cout_RH_CA
FROM cout_rh cr
JOIN resultats_mensuels r ON cr.Periode = r.Periode
ORDER BY cr.Periode;
-- Exemple de résultat : ROI du capital humain

-- ============================================================================
-- REQUÊTE 6 : Analyse intégrée budget vs réalisé (tous domaines)
-- Question métier : Sommes-nous sur la bonne trajectoire budgétaire ?
-- Domaine : Finance + RH
-- ============================================================================
SELECT b.Periode, b.Annee, b.Mois,
       b.Budget_Ventes, b.Realise_Ventes,
       ROUND((b.Realise_Ventes - b.Budget_Ventes) * 100.0 / NULLIF(b.Budget_Ventes, 0), 2) AS Realisation_Ventes_Pct,
       b.Budget_Personnel, b.Realise_Personnel,
       ROUND((b.Realise_Personnel - b.Budget_Personnel) * 100.0 / NULLIF(b.Budget_Personnel, 0), 2) AS Realisation_Personnel_Pct,
       b.Budget_EBITDA, b.Realise_EBITDA,
       ROUND((b.Realise_EBITDA - b.Budget_EBITDA) * 100.0 / NULLIF(b.Budget_EBITDA, 0), 2) AS Realisation_EBITDA_Pct,
       k.Effectif_Actif,
       k.Taux_Turnover_Pct,
       k.Performance_Moyenne
FROM budget b
JOIN kpi_rh k ON b.Periode = k.Periode
ORDER BY b.Periode;
-- Exemple de résultat : Budget vs réalisé avec KPI RH

-- ============================================================================
-- REQUÊTE 7 : Efficacité marketing vs rentabilité financière
-- Question métier : Le marketing est-il rentable ?
-- Domaine : Clients + Finance
-- ============================================================================
SELECT DATE_FORMAT(cm.Date_Debut, '%Y-%m') AS Mois_Campagne,
       COUNT(cm.ID_Campagne) AS Nb_Campagnes,
       SUM(cm.Budget_FCFA) AS Budget_Marketing_FCFA,
       SUM(cm.Revenu_Genere) AS Revenu_Genere_FCFA,
       ROUND(AVG(cm.ROI_Pct), 2) AS ROI_Moyen_Pct,
       r.Chiffre_Affaires,
       ROUND(SUM(cm.Revenu_Genere) * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Part_CA_Marketing_Pct,
       r.Marge_Nette_Pct
FROM campagnes_marketing cm
LEFT JOIN resultats_mensuels r ON DATE_FORMAT(cm.Date_Debut, '%Y-%m') = r.Periode
GROUP BY DATE_FORMAT(cm.Date_Debut, '%Y-%m'), r.Chiffre_Affaires, r.Marge_Nette_Pct
ORDER BY Mois_Campagne;
-- Exemple de résultat : Efficacité marketing vs rentabilité

-- ============================================================================
-- REQUÊTE 8 : Scorecard multidimensionnelle
-- Question métier : Comment se comportent nos KPI clés tous domaines confondus ?
-- Domaine : Multi-domaine
-- ============================================================================
WITH dernier_mois AS (
    SELECT MAX(Periode) AS P FROM kpi_rh
)
SELECT
    'Ventes' AS Domaine, 'CA mensuel' AS Indicateur,
    (SELECT SUM(Montant_Total) FROM ventes WHERE DATE_FORMAT(Date_Vente, '%Y-%m') = (SELECT P FROM dernier_mois)) AS Valeur,
    'FCFA' AS Unite
UNION ALL
SELECT 'Ventes', 'Clients actifs',
    (SELECT COUNT(DISTINCT ID_Client) FROM ventes WHERE DATE_FORMAT(Date_Vente, '%Y-%m') = (SELECT P FROM dernier_mois)), 'nb'
UNION ALL
SELECT 'Finance', 'Résultat net',
    (SELECT Resultat_Net FROM resultats_mensuels WHERE Periode = (SELECT P FROM dernier_mois)), 'FCFA'
UNION ALL
SELECT 'Finance', 'Trésorerie',
    (SELECT Solde_Fin FROM tresorerie WHERE Periode = (SELECT P FROM dernier_mois)), 'FCFA'
UNION ALL
SELECT 'Finance', 'Taux EBITDA',
    (SELECT Taux_EBITDA_Pct FROM ratios_financiers WHERE Periode = (SELECT P FROM dernier_mois)), '%'
UNION ALL
SELECT 'Clients', 'NPS estimé',
    (SELECT ROUND((COUNT(CASE WHEN NPS_Categorie = 'Promoteur' THEN 1 END) - COUNT(CASE WHEN NPS_Categorie = 'Détracteur' THEN 1 END)) * 100.0 / COUNT(*), 0)
     FROM satisfaction_client), 'score'
UNION ALL
SELECT 'Clients', 'Prob. churn moyenne',
    (SELECT ROUND(AVG(Prob_Churn) * 100, 1) FROM scoring_client), '%'
UNION ALL
SELECT 'RH', 'Effectif actif',
    (SELECT Effectif_Actif FROM kpi_rh WHERE Periode = (SELECT P FROM dernier_mois)), 'nb'
UNION ALL
SELECT 'RH', 'Turnover',
    (SELECT Taux_Turnover_Pct FROM kpi_rh WHERE Periode = (SELECT P FROM dernier_mois)), '%'
UNION ALL
SELECT 'RH', 'Performance moyenne',
    (SELECT Performance_Moyenne FROM kpi_rh WHERE Periode = (SELECT P FROM dernier_mois)), 'score';
-- Exemple de résultat : Scorecard multi-domaine

-- ============================================================================
-- REQUÊTE 9 : Analyse géographique consolidée (ventes + clients + employés)
-- Question métier : Quelle est notre empreinte géographique ?
-- Domaine : Ventes + Clients + RH
-- ============================================================================
SELECT v.Pays,
       COUNT(DISTINCT v.ID_Vente) AS Nb_Ventes,
       SUM(v.Montant_Total) AS CA_Pays_FCFA,
       COUNT(DISTINCT v.ID_Client) AS Clients_Actifs,
       (SELECT COUNT(*) FROM employes e WHERE e.Pays = v.Pays AND e.Statut = 'Actif') AS Effectif_Pays,
       (SELECT ROUND(AVG(Salaire_Base)) FROM employes e WHERE e.Pays = v.Pays AND e.Statut = 'Actif') AS Salaire_Moyen_Pays_FCFA,
       ROUND(SUM(v.Montant_Total) / NULLIF(
           (SELECT COUNT(*) FROM employes e WHERE e.Pays = v.Pays AND e.Statut = 'Actif'), 0)) AS CA_Par_Employe_Pays_FCFA
FROM ventes v
GROUP BY v.Pays
ORDER BY CA_Pays_FCFA DESC;
-- Exemple de résultat : Analyse géographique consolidée

-- ============================================================================
-- REQUÊTE 10 : Tendance mensuelle consolidée
-- Question métier : Comment évoluent les indicateurs clés mois par mois ?
-- Domaine : Multi-domaine
-- ============================================================================
SELECT r.Periode,
       r.Chiffre_Affaires,
       r.Resultat_Net,
       r.Marge_Nette_Pct,
       t.Solde_Fin AS Tresorerie_FCFA,
       k.Effectif_Actif,
       k.Taux_Turnover_Pct,
       k.Performance_Moyenne,
       (SELECT COUNT(DISTINCT ID_Client) FROM ventes v WHERE DATE_FORMAT(v.Date_Vente, '%Y-%m') = r.Periode) AS Clients_Actifs_Mois
FROM resultats_mensuels r
JOIN tresorerie t ON r.Periode = t.Periode
JOIN kpi_rh k ON r.Periode = k.Periode
ORDER BY r.Periode;
-- Exemple de résultat : Tendance mensuelle multi-domaine

-- ============================================================================
-- REQUÊTE 11 : Analyse de la chaîne de valeur (CA → EBITDA → RN → Trésorerie)
-- Question métier : Comment la valeur se crée-t-elle et se transforme-t-elle ?
-- Domaine : Finance + Ventes
-- ============================================================================
SELECT r.Periode,
       v.CA_Ventes,
       r.Chiffre_Affaires AS CA_Comptable,
       r.Marge_Brute,
       r.EBITDA,
       r.Resultat_Net,
       t.Flux_Net AS Flux_Tresorerie,
       t.Solde_Fin,
       ROUND(r.EBITDA * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Taux_EBITDA_Pct,
       ROUND(t.Flux_Net * 100.0 / NULLIF(r.Resultat_Net, 0), 2) AS Conversion_Tresorerie_Pct
FROM resultats_mensuels r
JOIN tresorerie t ON r.Periode = t.Periode
LEFT JOIN (
    SELECT DATE_FORMAT(Date_Vente, '%Y-%m') AS Mois, SUM(Montant_Total) AS CA_Ventes
    FROM ventes GROUP BY DATE_FORMAT(Date_Vente, '%Y-%m')
) v ON r.Periode = v.Mois
ORDER BY r.Periode;
-- Exemple de résultat : Chaîne de valeur complète

-- ============================================================================
-- REQUÊTE 12 : Impact du turnover sur la performance commerciale
-- Question métier : Le turnover affecte-t-il nos ventes ?
-- Domaine : RH + Ventes
-- ============================================================================
SELECT k.Periode,
       k.Taux_Turnover_Pct,
       k.Effectif_Actif,
       k.Nb_Departs_Mois,
       k.Nb_Recrutements_Mois,
       (SELECT SUM(Montant_Total) FROM ventes v WHERE DATE_FORMAT(v.Date_Vente, '%Y-%m') = k.Periode) AS CA_Mois_FCFA,
       (SELECT COUNT(DISTINCT ID_Client) FROM ventes v WHERE DATE_FORMAT(v.Date_Vente, '%Y-%m') = k.Periode) AS Clients_Actifs,
       k.Performance_Moyenne,
       CASE
           WHEN k.Taux_Turnover_Pct > 10 THEN 'Alerte turnover élevé'
           WHEN k.Taux_Turnover_Pct > 5 THEN 'Turnover modéré'
           ELSE 'Turnover maîtrisé'
       END AS Alerte_Turnover
FROM kpi_rh k
ORDER BY k.Periode;
-- Exemple de résultat : Corrélation turnover / performance

-- ============================================================================
-- REQUÊTE 13 : Valeur client vs coût d'acquisition (par campagne)
-- Question métier : Les clients acquis sont-ils rentables ?
-- Domaine : Clients + Finance
-- ============================================================================
SELECT cm.Type_Campagne,
       cm.ID_Campagne, cm.Nom_Campagne,
       cm.Budget_FCFA,
       cm.Nb_Conversions,
       CASE WHEN cm.Nb_Conversions > 0
            THEN ROUND(cm.Budget_FCFA / cm.Nb_Conversions, 0)
            ELSE NULL END AS Cout_Acquisition_Client_FCFA,
       cm.Revenu_Genere,
       cm.ROI_Pct,
       COALESCE((SELECT ROUND(AVG(rfm.Montant_Total)) FROM segmentation_rfm rfm
                 WHERE rfm.Segment_RFM = 'Champions'), 0) AS CLV_Champion_FCFA,
       CASE WHEN cm.Nb_Conversions > 0 AND cm.ROI_Pct > 0 THEN 'Campagne rentable' ELSE 'Campagne à optimiser' END AS Statut
FROM campagnes_marketing cm
ORDER BY cm.ROI_Pct DESC;
-- Exemple de résultat : Rentabilité des campagnes d'acquisition

-- ============================================================================
-- REQUÊTE 14 : Analyse du cycle virtuel : formation → performance → CA
-- Question métier : Investir en formation améliore-t-il le CA ?
-- Domaine : RH + Ventes + Finance
-- ============================================================================
WITH formation_mensuelle AS (
    SELECT DATE_FORMAT(f.Date_Fin, '%Y-%m') AS Mois_Formation,
           COUNT(*) AS Nb_Formations_Terminees,
           SUM(f.Cout_Unitaire) AS Cout_Formation_FCFA,
           ROUND(AVG(f.Evaluation_Pct), 2) AS Note_Moyenne_Formation
    FROM formations f
    WHERE f.Statut = 'Terminée'
    GROUP BY DATE_FORMAT(f.Date_Fin, '%Y-%m')
)
SELECT fm.Mois_Formation,
       fm.Nb_Formations_Terminees,
       fm.Cout_Formation_FCFA,
       fm.Note_Moyenne_Formation,
       k.Effectif_Actif,
       k.Performance_Moyenne,
       k.Taux_Turnover_Pct,
       r.Chiffre_Affaires,
       r.Resultat_Net
FROM formation_mensuelle fm
LEFT JOIN kpi_rh k ON fm.Mois_Formation = k.Periode
LEFT JOIN resultats_mensuels r ON fm.Mois_Formation = r.Periode
ORDER BY fm.Mois_Formation;
-- Exemple de résultat : Cycle formation → performance → CA

-- ============================================================================
-- REQUÊTE 15 : Matrice de risque entreprise
-- Question métier : Quels sont les principaux risques identifiés ?
-- Domaine : Multi-domaine
-- ============================================================================
SELECT 'Financier' AS Domaine, 'Trésorerie basse' AS Risque,
       CASE WHEN (SELECT Solde_Fin FROM tresorerie ORDER BY Periode DESC LIMIT 1) < 
                 (SELECT AVG(Solde_Fin) FROM tresorerie) * 0.8 THEN 'Élevé' ELSE 'Faible' END AS Niveau
UNION ALL
SELECT 'Financier', 'Marge nette en baisse',
       CASE WHEN (SELECT Marge_Nette_Pct FROM resultats_mensuels ORDER BY Periode DESC LIMIT 1) < 3 THEN 'Élevé' ELSE 'Faible' END
UNION ALL
SELECT 'Client', 'Taux de churn élevé',
       CASE WHEN (SELECT AVG(Prob_Churn) FROM scoring_client) > 0.3 THEN 'Élevé' ELSE 'Faible' END
UNION ALL
SELECT 'Client', 'Satisfaction en baisse',
       CASE WHEN (SELECT AVG(Score_Global) FROM satisfaction_client) < 7 THEN 'Élevé' ELSE 'Faible' END
UNION ALL
SELECT 'RH', 'Turnover élevé',
       CASE WHEN (SELECT Taux_Turnover_Pct FROM kpi_rh ORDER BY Periode DESC LIMIT 1) > 10 THEN 'Élevé' ELSE 'Faible' END
UNION ALL
SELECT 'RH', 'Absentéisme élevé',
       CASE WHEN (SELECT Taux_Absenteisme_Pct FROM kpi_rh ORDER BY Periode DESC LIMIT 1) > 8 THEN 'Élevé' ELSE 'Faible' END
UNION ALL
SELECT 'Ventes', 'CA en baisse',
       CASE WHEN (SELECT Chiffre_Affaires FROM resultats_mensuels ORDER BY Periode DESC LIMIT 1) < 
                  (SELECT AVG(Chiffre_Affaires) FROM resultats_mensuels) THEN 'Élevé' ELSE 'Faible' END
UNION ALL
SELECT 'Ventes', 'Concentration client',
       CASE WHEN (SELECT COUNT(*) FROM segmentation_rfm WHERE Segment_RFM = 'Champions') < 
                  (SELECT COUNT(*) FROM segmentation_rfm) * 0.1 THEN 'Modéré' ELSE 'Faible' END;
-- Exemple de résultat : Matrice de risques consolidée

-- ============================================================================
-- REQUÊTE 16 : Comparaison inter-pays consolidée
-- Question métier : Quel pays est le plus performant sur tous les critères ?
-- Domaine : Multi-domaine
-- ============================================================================
SELECT v.Pays,
       SUM(v.Montant_Total) AS CA_Total_FCFA,
       COUNT(DISTINCT v.ID_Client) AS Nb_Clients,
       COUNT(DISTINCT v.ID_Commercial) AS Nb_Commerciaux,
       (SELECT COUNT(*) FROM employes e WHERE e.Pays = v.Pays AND e.Statut = 'Actif') AS Effectif,
       ROUND(SUM(v.Montant_Total) / NULLIF(
           (SELECT COUNT(*) FROM employes e WHERE e.Pays = v.Pays AND e.Statut = 'Actif'), 0)) AS CA_Par_Employe_FCFA,
       ROUND(SUM(v.Montant_Total) / NULLIF(COUNT(DISTINCT v.ID_Client), 0)) AS CA_Par_Client_FCFA,
       RANK() OVER (ORDER BY SUM(v.Montant_Total) DESC) AS Rang_CA
FROM ventes v
GROUP BY v.Pays
ORDER BY CA_Total_FCFA DESC;
-- Exemple de résultat : Classement pays multi-critères

-- ============================================================================
-- REQUÊTE 17 : Analyse de l'équilibre charges / revenus
-- Question métier : Notre structure de coûts est-elle saine ?
-- Domaine : Finance + RH
-- ============================================================================
SELECT r.Periode,
       r.Chiffre_Affaires,
       r.Cout_Marchandises,
       ROUND(r.Cout_Marchandises * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Pct_Cout_March,
       r.Charges_Personnel,
       k.Masse_Salariale,
       ROUND(r.Charges_Personnel * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Pct_Charges_Pers,
       r.Charges_Operationnelles,
       ROUND(r.Charges_Operationnelles * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Pct_Charges_Ope,
       r.Resultat_Net,
       ROUND(r.Resultat_Net * 100.0 / NULLIF(r.Chiffre_Affaires, 0), 2) AS Marge_Nette_Calc_Pct,
       CASE
           WHEN r.Resultat_Net * 100.0 / NULLIF(r.Chiffre_Affaires, 0) >= 8 THEN 'Structure saine'
           WHEN r.Resultat_Net * 100.0 / NULLIF(r.Chiffre_Affaires, 0) >= 3 THEN 'Structure acceptable'
           ELSE 'Structure fragile - réduction charges nécessaire'
       END AS Diagnostic_Structure
FROM resultats_mensuels r
JOIN kpi_rh k ON r.Periode = k.Periode
ORDER BY r.Periode;
-- Exemple de résultat : Équilibre charges/revenus

-- ============================================================================
-- REQUÊTE 18 : Scoring composite de la performance entreprise
-- Question métier : Comment noter la performance globale de l'entreprise ?
-- Domaine : Multi-domaine
-- ============================================================================
WITH scores AS (
    -- Score Finance (0-25)
    SELECT 1 AS ID, 'Finance' AS Domaine,
           ROUND((SELECT Taux_EBITDA_Pct FROM ratios_financiers ORDER BY Periode DESC LIMIT 1) / 20 * 25, 0) AS Score
    UNION ALL
    -- Score Client (0-25)
    SELECT 2, 'Client',
           ROUND(LEAST((SELECT AVG(Score_Global) FROM satisfaction_client) / 10 * 25, 25), 0)
    UNION ALL
    -- Score RH (0-25)
    SELECT 3, 'RH',
           ROUND(LEAST((SELECT Performance_Moyenne FROM kpi_rh ORDER BY Periode DESC LIMIT 1) / 100 * 25, 25), 0)
    UNION ALL
    -- Score Ventes (0-25)
    SELECT 4, 'Ventes',
           ROUND(CASE WHEN (SELECT Realise_Ventes FROM budget ORDER BY Periode DESC LIMIT 1) >= 
                      (SELECT Budget_Ventes FROM budget ORDER BY Periode DESC LIMIT 1) THEN 25
                 WHEN (SELECT Realise_Ventes FROM budget ORDER BY Periode DESC LIMIT 1) >= 
                      (SELECT Budget_Ventes FROM budget ORDER BY Periode DESC LIMIT 1) * 0.9 THEN 20
                 ELSE 10 END, 0)
)
SELECT Domaine, Score,
       SUM(Score) OVER () AS Score_Total,
       ROUND(SUM(Score) OVER () / 100 * 100, 0) AS Performance_Global_Pct,
       CASE
           WHEN SUM(Score) OVER () >= 80 THEN 'Excellente'
           WHEN SUM(Score) OVER () >= 60 THEN 'Bonne'
           WHEN SUM(Score) OVER () >= 40 THEN 'Moyenne'
           ELSE 'Insuffisante'
       END AS Appreciation_Globale
FROM scores
ORDER BY ID;
-- Exemple de résultat : Scoring composite de l'entreprise

-- ============================================================================
-- REQUÊTE 19 : Rapport d'exception - alertes consolidées
-- Question métier : Quelles alertes nécessitent une attention immédiate ?
-- Domaine : Multi-domaine
-- ============================================================================
SELECT 'ALERTE' AS Type, Domaine, Indicateur, Valeur, Seuil, Niveau
FROM (
    SELECT 'Finance' AS Domaine, 'Marge nette < 3%' AS Indicateur,
           CONCAT((SELECT Marge_Nette_Pct FROM resultats_mensuels ORDER BY Periode DESC LIMIT 1), '%') AS Valeur,
           '> 3%' AS Seuil,
           CASE WHEN (SELECT Marge_Nette_Pct FROM resultats_mensuels ORDER BY Periode DESC LIMIT 1) < 3 THEN 'CRITIQUE' ELSE 'OK' END AS Niveau
    UNION ALL
    SELECT 'RH', 'Turnover > 10%',
           CONCAT((SELECT Taux_Turnover_Pct FROM kpi_rh ORDER BY Periode DESC LIMIT 1), '%'),
           '< 10%',
           CASE WHEN (SELECT Taux_Turnover_Pct FROM kpi_rh ORDER BY Periode DESC LIMIT 1) > 10 THEN 'CRITIQUE' ELSE 'OK' END
    UNION ALL
    SELECT 'Client', 'Churn > 30%',
           CONCAT(ROUND((SELECT AVG(Prob_Churn) FROM scoring_client) * 100, 1), '%'),
           '< 30%',
           CASE WHEN (SELECT AVG(Prob_Churn) FROM scoring_client) > 0.3 THEN 'CRITIQUE' ELSE 'OK' END
    UNION ALL
    SELECT 'Finance', 'Trésorerie < moyenne',
           CONCAT(FORMAT((SELECT Solde_Fin FROM tresorerie ORDER BY Periode DESC LIMIT 1), 0), ' FCFA'),
           CONCAT('Moy: ', FORMAT((SELECT ROUND(AVG(Solde_Fin)) FROM tresorerie), 0), ' FCFA'),
           CASE WHEN (SELECT Solde_Fin FROM tresorerie ORDER BY Periode DESC LIMIT 1) < (SELECT AVG(Solde_Fin) FROM tresorerie) THEN 'ATTENTION' ELSE 'OK' END
    UNION ALL
    SELECT 'RH', 'Absentéisme > 8%',
           CONCAT((SELECT Taux_Absenteisme_Pct FROM kpi_rh ORDER BY Periode DESC LIMIT 1), '%'),
           '< 8%',
           CASE WHEN (SELECT Taux_Absenteisme_Pct FROM kpi_rh ORDER BY Periode DESC LIMIT 1) > 8 THEN 'ATTENTION' ELSE 'OK' END
) alertes
WHERE Niveau != 'OK'
ORDER BY FIELD(Niveau, 'CRITIQUE', 'ATTENTION'), Domaine;
-- Exemple de résultat : Alertes consolidées nécessitant action

-- ============================================================================
-- REQUÊTE 20 : Synthèse exécutive - KPI clés du dernier mois
-- Question métier : Quel est le résumé exécutif du mois dernier ?
-- Domaine : Multi-domaine
-- ============================================================================
WITH dm AS (
    SELECT MAX(Periode) AS P FROM kpi_rh
)
SELECT
    -- VENTES
    (SELECT SUM(Montant_Total) FROM ventes WHERE DATE_FORMAT(Date_Vente, '%Y-%m') = (SELECT P FROM dm)) AS CA_Mois_FCFA,
    (SELECT COUNT(DISTINCT ID_Client) FROM ventes WHERE DATE_FORMAT(Date_Vente, '%Y-%m') = (SELECT P FROM dm)) AS Clients_Actifs,
    (SELECT ROUND(AVG(Montant_Total)) FROM ventes WHERE DATE_FORMAT(Date_Vente, '%Y-%m') = (SELECT P FROM dm)) AS Panier_Moyen_FCFA,
    -- FINANCE
    (SELECT Resultat_Net FROM resultats_mensuels WHERE Periode = (SELECT P FROM dm)) AS Resultat_Net_FCFA,
    (SELECT Marge_Nette_Pct FROM resultats_mensuels WHERE Periode = (SELECT P FROM dm)) AS Marge_Nette_Pct,
    (SELECT Solde_Fin FROM tresorerie WHERE Periode = (SELECT P FROM dm)) AS Tresorerie_FCFA,
    (SELECT Taux_EBITDA_Pct FROM ratios_financiers WHERE Periode = (SELECT P FROM dm)) AS Taux_EBITDA_Pct,
    (SELECT Ratio_Liquidite FROM ratios_financiers WHERE Periode = (SELECT P FROM dm)) AS Ratio_Liquidite,
    -- CLIENTS
    (SELECT COUNT(*) FROM segmentation_rfm WHERE Segment_RFM = 'Champions') AS Nb_Champions,
    (SELECT ROUND(AVG(Prob_Churn) * 100, 1) FROM scoring_client) AS Prob_Churn_Moy_Pct,
    (SELECT ROUND((COUNT(CASE WHEN NPS_Categorie = 'Promoteur' THEN 1 END) - COUNT(CASE WHEN NPS_Categorie = 'Détracteur' THEN 1 END)) * 100.0 / COUNT(*), 0) FROM satisfaction_client) AS NPS,
    -- RH
    (SELECT Effectif_Actif FROM kpi_rh WHERE Periode = (SELECT P FROM dm)) AS Effectif,
    (SELECT Taux_Turnover_Pct FROM kpi_rh WHERE Periode = (SELECT P FROM dm)) AS Turnover_Pct,
    (SELECT Performance_Moyenne FROM kpi_rh WHERE Periode = (SELECT P FROM dm)) AS Performance_Moy,
    (SELECT Pct_Femmes FROM kpi_rh WHERE Periode = (SELECT P FROM dm)) AS Pct_Femmes;
-- Exemple de résultat : Résumé exécutif complet du dernier mois
