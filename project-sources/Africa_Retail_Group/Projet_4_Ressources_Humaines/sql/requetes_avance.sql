-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 4 : RESSOURCES HUMAINES
-- ============================================================================
-- Fichier : requetes_avance.sql
-- Description : 15 requêtes SQL de niveau avancé - Module RH
-- Compétences : CTE, fonctions de fenêtre, analyse prédictive, scoring
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- ============================================================================
-- REQUÊTE 1 : Évolution de la masse salariale avec comparaison N-1
-- Question métier : Comment évolue la masse salariale d'une année à l'autre ?
-- Compétence : CTE + LAG
-- ============================================================================
WITH masse_mensuelle AS (
    SELECT Periode, Annee, Mois, Masse_Salariale, Effectif_Actif
    FROM kpi_rh
    ORDER BY Periode
)
SELECT Periode, Annee, Mois, Masse_Salariale, Effectif_Actif,
       LAG(Masse_Salariale, 12) OVER (ORDER BY Periode) AS Masse_N1_FCFA,
       Masse_Salariale - LAG(Masse_Salariale, 12) OVER (ORDER BY Periode) AS Variation_Absolue_FCFA,
       ROUND((Masse_Salariale - LAG(Masse_Salariale, 12) OVER (ORDER BY Periode))
             * 100.0 / NULLIF(LAG(Masse_Salariale, 12) OVER (ORDER BY Periode), 0), 2) AS Variation_Pct,
       ROUND(Masse_Salariale / NULLIF(Effectif_Actif, 0)) AS Salaire_Moyen_Mensuel_FCFA
FROM masse_mensuelle
ORDER BY Periode;
-- Exemple de résultat : Masse salariale avec comparaison annuelle

-- ============================================================================
-- REQUÊTE 2 : Détection des employés à risque de départ (prédiction churn RH)
-- Question métier : Quels employés risquent de quitter l'entreprise ?
-- Compétence : CTE multiples + scoring composite
-- ============================================================================
WITH profil_employe AS (
    SELECT e.ID_Employe, CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
           e.Service, e.Poste, e.Salaire_Base, e.Date_Embauche,
           FLOOR(DATEDIFF(CURDATE(), e.Date_Embauche) / 365) AS Anciennete_Annees,
           e.Niveau_Formation, e.Ville,
           (SELECT COUNT(*) FROM absenteisme a WHERE a.ID_Employe = e.ID_Employe) AS Nb_Absences,
           (SELECT AVG(Score_Global) FROM evaluations ev WHERE ev.ID_Employe = e.ID_Employe) AS Score_Perf,
           (SELECT COUNT(*) FROM formations f WHERE f.ID_Employe = e.ID_Employe AND f.Statut = 'Terminée') AS Nb_Formations
    FROM employes e
    WHERE e.Statut = 'Actif'
),
scoring_depart AS (
    SELECT *,
           -- Score de risque de départ (plus élevé = plus de risque)
           (CASE WHEN Anciennete_Annees < 2 THEN 2 WHEN Anciennete_Annees < 5 THEN 1 ELSE 0 END
          + CASE WHEN Score_Perf < 50 THEN 2 WHEN Score_Perf < 65 THEN 1 ELSE 0 END
          + CASE WHEN Nb_Absences > 5 THEN 2 WHEN Nb_Absences > 2 THEN 1 ELSE 0 END
          + CASE WHEN Nb_Formations = 0 THEN 1 ELSE 0 END
           ) AS Score_Risque_Depart
    FROM profil_employe
)
SELECT ID_Employe, Nom_Complet, Service, Poste,
       Anciennete_Annees, Salaire_Base, Score_Perf,
       Nb_Absences, Nb_Formations, Score_Risque_Depart,
       ROUND(Score_Risque_Depart * 100.0 / 7, 2) AS Prob_Depart_Estimee_Pct,
       CASE
           WHEN Score_Risque_Depart >= 5 THEN 'Risque très élevé'
           WHEN Score_Risque_Depart >= 4 THEN 'Risque élevé'
           WHEN Score_Risque_Depart >= 2 THEN 'Risque modéré'
           ELSE 'Risque faible'
       END AS Niveau_Risque
FROM scoring_depart
ORDER BY Score_Risque_Depart DESC;
-- Exemple de résultat : Employés classés par risque de départ

-- ============================================================================
-- REQUÊTE 3 : Analyse de l'impact de la formation sur la performance
-- Question métier : Les formations améliorent-elles les performances ?
-- Compétence : CTE + comparaison avant/après formation
-- ============================================================================
WITH employes_formes AS (
    SELECT f.ID_Employe, f.Theme, f.Date_Fin,
           f.Evaluation_Pct AS Note_Formation,
           ev_avant.Score_Global AS Score_Avant,
           ev_apres.Score_Global AS Score_Apres
    FROM formations f
    JOIN evaluations ev_avant ON f.ID_Employe = ev_avant.ID_Employe
         AND ev_avant.Annee_Evaluation = YEAR(f.Date_Debut) - 1
    JOIN evaluations ev_apres ON f.ID_Employe = ev_apres.ID_Employe
         AND ev_apres.Annee_Evaluation = YEAR(f.Date_Fin)
    WHERE f.Statut = 'Terminée'
      AND ev_apres.Score_Global IS NOT NULL
      AND ev_avant.Score_Global IS NOT NULL
)
SELECT Theme,
       COUNT(*) AS Nb_Employes_Concernes,
       ROUND(AVG(Score_Avant), 2) AS Score_Moyen_Avant,
       ROUND(AVG(Score_Apres), 2) AS Score_Moyen_Apres,
       ROUND(AVG(Score_Apres - Score_Avant), 2) AS Progression_Moyenne,
       ROUND(AVG(Score_Apres - Score_Avant) * 100.0 / NULLIF(AVG(Score_Avant), 0), 2) AS Progression_Pct,
       CASE
           WHEN AVG(Score_Apres - Score_Avant) > 5 THEN 'Impact positif significatif'
           WHEN AVG(Score_Apres - Score_Avant) > 0 THEN 'Impact positif modéré'
           WHEN AVG(Score_Apres - Score_Avant) > -5 THEN 'Impact neutre'
           ELSE 'Impact négatif - à investiguer'
       END AS Appreciation_Impact
FROM employes_formes
GROUP BY Theme
ORDER BY Progression_Moyenne DESC;
-- Exemple de résultat : Impact des formations sur la performance

-- ============================================================================
-- REQUÊTE 4 : Analyse de la distribution salariale avec déciles
-- Question métier : Comment se distribuent les salaires dans l'entreprise ?
-- Compétence : CTE + NTILE
-- ============================================================================
WITH salaires_employes AS (
    SELECT ID_Employe, Service, Poste, Sexe, Salaire_Base,
           NTILE(10) OVER (ORDER BY Salaire_Base) AS Decile_Salarial
    FROM employes
    WHERE Statut = 'Actif'
)
SELECT Decile_Salarial,
       MIN(Salaire_Base) AS Salaire_Min_Decile,
       MAX(Salaire_Base) AS Salaire_Max_Decile,
       ROUND(AVG(Salaire_Base)) AS Salaire_Moyen_Decile,
       COUNT(*) AS Effectif_Decile,
       COUNT(CASE WHEN Sexe = 'F' THEN 1 END) AS Nb_Femmes,
       ROUND(COUNT(CASE WHEN Sexe = 'F' THEN 1 END) * 100.0 / COUNT(*), 2) AS Pct_Femmes
FROM salaires_employes
GROUP BY Decile_Salarial
ORDER BY Decile_Salarial;
-- Exemple de résultat : Distribution salariale par décile

-- ============================================================================
-- REQUÊTE 5 : Tendance du turnover avec moyenne mobile
-- Question métier : Le turnover suit-il une tendance ?
-- Compétence : CTE + AVG() OVER
-- ============================================================================
WITH turnover_mensuel AS (
    SELECT Periode, Annee, Mois,
           Effectif_Actif, Taux_Turnover_Pct,
           Nb_Recrutements_Mois, Nb_Departs_Mois
    FROM kpi_rh
    ORDER BY Periode
)
SELECT Periode, Effectif_Actif, Taux_Turnover_Pct,
       Nb_Recrutements_Mois, Nb_Departs_Mois,
       ROUND(AVG(Taux_Turnover_Pct) OVER (
           ORDER BY Periode ROWS BETWEEN 5 PRECEDING AND CURRENT ROW
       ), 2) AS Turnover_Moy_Mobile_6M,
       ROUND(AVG(Nb_Departs_Mois) OVER (
           ORDER BY Periode ROWS BETWEEN 5 PRECEDING AND CURRENT ROW
       ), 1) AS Departs_Moy_Mobile_6M,
       CASE
           WHEN Taux_Turnover_Pct > AVG(Taux_Turnover_Pct) OVER (
               ORDER BY Periode ROWS BETWEEN 5 PRECEDING AND CURRENT ROW) * 1.2
               THEN 'Alerte - Turnover élevé'
           WHEN Taux_Turnover_Pct > AVG(Taux_Turnover_Pct) OVER (
               ORDER BY Periode ROWS BETWEEN 5 PRECEDING AND CURRENT ROW)
               THEN 'Au-dessus de la moyenne'
           ELSE 'Normal'
       END AS Alerte_Turnover
FROM turnover_mensuel
ORDER BY Periode;
-- Exemple de résultat : Tendance du turnover avec alertes

-- ============================================================================
-- REQUÊTE 6 : Benchmark salarial interne par service et niveau
-- Question métier : Comment se comparent les salaires entre services ?
-- Compétence : CTE + RANK + comparaison
-- ============================================================================
WITH salaire_service AS (
    SELECT e.Service, e.Poste,
           e.Salaire_Base,
           AVG(e.Salaire_Base) OVER (PARTITION BY e.Service) AS Moy_Service,
           AVG(e.Salaire_Base) OVER () AS Moy_Entreprise,
           RANK() OVER (PARTITION BY e.Service ORDER BY e.Salaire_Base DESC) AS Rang_Service
    FROM employes e
    WHERE e.Statut = 'Actif'
)
SELECT Service,
       COUNT(*) AS Effectif,
       ROUND(MIN(Salaire_Base)) AS Salaire_Min_FCFA,
       ROUND(MAX(Salaire_Base)) AS Salaire_Max_FCFA,
       ROUND(AVG(Salaire_Base)) AS Salaire_Moyen_FCFA,
       ROUND(Moy_Service) AS Moy_Service_Calc_FCFA,
       ROUND(Moy_Entreprise) AS Moy_Entreprise_FCFA,
       ROUND((AVG(Salaire_Base) - Moy_Entreprise) * 100.0 / NULLIF(Moy_Entreprise, 0), 2) AS Ecart_Vs_Entreprise_Pct,
       CASE
           WHEN AVG(Salaire_Base) > Moy_Entreprise * 1.15 THEN 'Au-dessus de la moyenne'
           WHEN AVG(Salaire_Base) < Moy_Entreprise * 0.85 THEN 'En dessous de la moyenne'
           ELSE 'Dans la moyenne'
       END AS Position_Salariale
FROM salaire_service
GROUP BY Service, Moy_Service, Moy_Entreprise
ORDER BY Salaire_Moyen_FCFA DESC;
-- Exemple de résultat : Benchmark salarial par service

-- ============================================================================
-- REQUÊTE 7 : Analyse du pipeline de recrutement (funnel)
-- Question métier : Quel est le taux de conversion du recrutement ?
-- Compétence : CTE + calculs séquentiels
-- ============================================================================
WITH funnel_stats AS (
    SELECT COUNT(*) AS Total_Postes,
           SUM(Nb_Candidats) AS Total_Candidats,
           SUM(Nb_Interviews) AS Total_Interviews,
           SUM(CASE WHEN Statut = 'Pourvu' THEN 1 ELSE 0 END) AS Postes_Pourvus,
           SUM(Cout_Recrutement) AS Cout_Total
    FROM recrutements
)
SELECT Total_Postes,
       Total_Candidats,
       ROUND(Total_Candidats * 1.0 / NULLIF(Total_Postes, 0), 1) AS Candidats_Par_Poste,
       Total_Interviews,
       ROUND(Total_Interviews * 100.0 / NULLIF(Total_Candidats, 0), 2) AS Taux_Selection_Pct,
       Postes_Pourvus,
       ROUND(Postes_Pourvus * 100.0 / NULLIF(Total_Postes, 0), 2) AS Taux_Pourvoir_Pct,
       ROUND(Cout_Total * 1.0 / NULLIF(Postes_Pourvus, 0), 0) AS Cout_Par_Recrutement_FCFA,
       ROUND(Cout_Total / NULLIF(Total_Candidats, 0), 0) AS Cout_Par_Candidat_FCFA
FROM funnel_stats;
-- Exemple de résultat : Funnel de recrutement complet

-- ============================================================================
-- REQUÊTE 8 : Matrice de corrélation entre indicateurs RH
-- Question métier : Quels indicateurs RH sont corrélés ?
-- Compétence : CTE + calculs statistiques
-- ============================================================================
WITH kpi_normalise AS (
    SELECT Periode,
           (Taux_Turnover_Pct - AVG(Taux_Turnover_Pct) OVER ()) / NULLIF(STDDEV(Taux_Turnover_Pct) OVER (), 0) AS Z_Turnover,
           (Taux_Absenteisme_Pct - AVG(Taux_Absenteisme_Pct) OVER ()) / NULLIF(STDDEV(Taux_Absenteisme_Pct) OVER (), 0) AS Z_Absenteisme,
           (Performance_Moyenne - AVG(Performance_Moyenne) OVER ()) / NULLIF(STDDEV(Performance_Moyenne) OVER (), 0) AS Z_Performance,
           (Pct_Femmes - AVG(Pct_Femmes) OVER ()) / NULLIF(STDDEV(Pct_Femmes) OVER (), 0) AS Z_Diversite,
           (Cout_Formation_Mois - AVG(Cout_Formation_Mois) OVER ()) / NULLIF(STDDEV(Cout_Formation_Mois) OVER (), 0) AS Z_Formation
    FROM kpi_rh
)
SELECT
    ROUND(AVG(Z_Turnover * Z_Absenteisme), 3) AS Cor_Turnover_Absenteisme,
    ROUND(AVG(Z_Turnover * Z_Performance), 3) AS Cor_Turnover_Performance,
    ROUND(AVG(Z_Formation * Z_Performance), 3) AS Cor_Formation_Performance,
    ROUND(AVG(Z_Diversite * Z_Performance), 3) AS Cor_Diversite_Performance,
    ROUND(AVG(Z_Absenteisme * Z_Performance), 3) AS Cor_Absenteisme_Performance,
    CASE
        WHEN ABS(AVG(Z_Formation * Z_Performance)) > 0.5 THEN 'Forte corrélation formation-performance'
        WHEN ABS(AVG(Z_Turnover * Z_Performance)) > 0.5 THEN 'Forte corrélation turnover-performance'
        ELSE 'Corrélations modérées ou faibles'
    END AS Insight_Principal
FROM kpi_normalise;
-- Exemple de résultat : Corrélations entre KPI RH

-- ============================================================================
-- REQUÊTE 9 : Plan de succession - identification des hauts potentiels
-- Question métier : Qui sont les futurs leaders de l'entreprise ?
-- Compétence : CTE multiples + scoring
-- ============================================================================
WITH potentiels AS (
    SELECT e.ID_Employe,
           CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
           e.Service, e.Poste,
           FLOOR(DATEDIFF(CURDATE(), e.Date_Embauche) / 365) AS Anciennete_Annees,
           e.Niveau_Formation,
           COALESCE(ev.Score_Global, 0) AS Score_Performance,
           COALESCE(ev.Leadership, 0) AS Score_Leadership,
           COALESCE(ev.Initiative, 0) AS Score_Initiative,
           COALESCE(ev.Communication, 0) AS Score_Communication,
           (SELECT COUNT(*) FROM formations f WHERE f.ID_Employe = e.ID_Employe AND f.Statut = 'Terminée') AS Nb_Formations
    FROM employes e
    LEFT JOIN evaluations ev ON e.ID_Employe = ev.ID_Employe
         AND ev.Annee_Evaluation = YEAR(CURDATE()) - 1
    WHERE e.Statut = 'Actif'
),
scoring_potentiel AS (
    SELECT *,
           (CASE WHEN Score_Performance >= 80 THEN 3 WHEN Score_Performance >= 65 THEN 2 ELSE 1 END
          + CASE WHEN Score_Leadership >= 75 THEN 3 WHEN Score_Leadership >= 60 THEN 2 ELSE 1 END
          + CASE WHEN Score_Initiative >= 75 THEN 3 WHEN Score_Initiative >= 60 THEN 2 ELSE 1 END
          + CASE WHEN Score_Communication >= 75 THEN 3 WHEN Score_Communication >= 60 THEN 2 ELSE 1 END
          + CASE WHEN Nb_Formations >= 5 THEN 2 WHEN Nb_Formations >= 3 THEN 1 ELSE 0 END
          + CASE WHEN Anciennete_Annees BETWEEN 3 AND 15 THEN 2 WHEN Anciennete_Annees >= 1 THEN 1 ELSE 0 END
           ) AS Score_Potentiel
    FROM potentiels
)
SELECT ID_Employe, Nom_Complet, Service, Poste,
       Anciennete_Annees, Niveau_Formation,
       Score_Performance, Score_Leadership, Score_Initiative, Score_Communication,
       Nb_Formations, Score_Potentiel,
       CASE
           WHEN Score_Potentiel >= 14 THEN 'Haut potentiel - Prêt pour promotion'
           WHEN Score_Potentiel >= 10 THEN 'Potentiel confirmé - À développer'
           WHEN Score_Potentiel >= 6 THEN 'Potentiel moyen - Formation recommandée'
           ELSE 'Potentiel à confirmer'
       END AS Categorie_Potentiel
FROM scoring_potentiel
ORDER BY Score_Potentiel DESC;
-- Exemple de résultat : Identification des hauts potentiels

-- ============================================================================
-- REQUÊTE 10 : Analyse de la charge de travail (congés vs absences)
-- Question métier : Quel est le taux de présence effectif par service ?
-- Compétence : CTE + calculs avancés
-- ============================================================================
WITH jours_ouvres AS (
    SELECT e.Service,
           COUNT(DISTINCT e.ID_Employe) AS Effectif,
           COUNT(DISTINCT e.ID_Employe) * 22 AS Jours_Ouvres_Theoriques_Mensuel,
           COALESCE(SAJ.Total_Jours_Conges, 0) AS Jours_Conges,
           COALESCE(SAB.Total_Jours_Absence, 0) AS Jours_Absence
    FROM employes e
    LEFT JOIN (
        SELECT ID_Employe, SUM(Duree_Jours) AS Total_Jours_Conges
        FROM conges WHERE Statut = 'Approuvé' AND YEAR(Date_Debut) = YEAR(CURDATE())
        GROUP BY ID_Employe
    ) SAJ ON e.ID_Employe = SAJ.ID_Employe
    LEFT JOIN (
        SELECT ID_Employe, SUM(Duree_Jours) AS Total_Jours_Absence
        FROM absenteisme WHERE YEAR(Date_Absence) = YEAR(CURDATE())
        GROUP BY ID_Employe
    ) SAB ON e.ID_Employe = SAB.ID_Employe
    WHERE e.Statut = 'Actif'
    GROUP BY e.Service
)
SELECT Service, Effectif,
       Jours_Ouvres_Theoriques_Mensuel,
       Jours_Conges,
       Jours_Absence,
       Jours_Conges + Jours_Absence AS Total_Jours_Indisponibles,
       Jours_Ouvres_Theoriques_Mensuel - Jours_Conges - Jours_Absence AS Jours_Presents_Theoriques,
       ROUND((Jours_Ouvres_Theoriques_Mensuel - Jours_Conges - Jours_Absence)
             * 100.0 / NULLIF(Jours_Ouvres_Theoriques_Mensuel, 0), 2) AS Taux_Presence_Pct,
       ROUND(Jours_Absence * 100.0 / NULLIF(Jours_Ouvres_Theoriques_Mensuel, 0), 2) AS Taux_Absenteisme_Calc_Pct
FROM jours_ouvres
ORDER BY Taux_Presence_Pct;
-- Exemple de résultat : Taux de présence par service

-- ============================================================================
-- REQUÊTE 11 : ROI de la formation par employé
-- Question métier : Quel est le retour sur investissement des formations ?
-- Compétence : CTE multiples + calculs financiers
-- ============================================================================
WITH invest_formation AS (
    SELECT f.ID_Employe,
           COUNT(*) AS Nb_Formations,
           SUM(f.Cout_Unitaire) AS Invest_Total_FCFA,
           AVG(f.Evaluation_Pct) AS Note_Moy_Formation
    FROM formations f
    WHERE f.Statut = 'Terminée'
    GROUP BY f.ID_Employe
),
progression_perf AS (
    SELECT ev.ID_Employe,
           ev_apres.Score_Global - ev_avant.Score_Global AS Delta_Perf
    FROM evaluations ev
    JOIN evaluations ev_avant ON ev.ID_Employe = ev_avant.ID_Employe
         AND ev_avant.Annee_Evaluation = ev.Annee_Evaluation - 1
    JOIN evaluations ev_apres ON ev.ID_Employe = ev_apres.ID_Employe
         AND ev_apres.Annee_Evaluation = ev.Annee_Evaluation
)
SELECT e.ID_Employe,
       CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
       e.Service, e.Poste, e.Salaire_Base,
       inf.Nb_Formations, inf.Invest_Total_FCFA,
       inf.Note_Moy_Formation,
       COALESCE(pp.Delta_Perf, 0) AS Progression_Performance,
       CASE
           WHEN COALESCE(pp.Delta_Perf, 0) > 0 AND inf.Invest_Total_FCFA > 0
               THEN ROUND(COALESCE(pp.Delta_Perf, 0) * e.Salaire_Base * 12 / NULLIF(inf.Invest_Total_FCFA, 0), 2)
               ELSE 0
       END AS ROI_Formation_Estime,
       CASE
           WHEN COALESCE(pp.Delta_Perf, 0) > 5 THEN 'Excellent retour'
           WHEN COALESCE(pp.Delta_Perf, 0) > 0 THEN 'Retour positif'
           WHEN COALESCE(pp.Delta_Perf, 0) = 0 THEN 'Neutre'
           ELSE 'Retour négatif'
       END AS Appreciation_ROI
FROM employes e
JOIN invest_formation inf ON e.ID_Employe = inf.ID_Employe
LEFT JOIN progression_perf pp ON e.ID_Employe = pp.ID_Employe
WHERE e.Statut = 'Actif'
ORDER BY Progression_Performance DESC;
-- Exemple de résultat : ROI formation par employé

-- ============================================================================
-- REQUÊTE 12 : Simulation de l'impact d'une augmentation générale
-- Question métier : Quel serait l'impact d'une augmentation de 5% ?
-- Compétence : CTE + simulation
-- ============================================================================
WITH masse_actuelle AS (
    SELECT Service,
           COUNT(*) AS Effectif,
           SUM(Salaire_Base) AS Masse_Salariale_Actuelle,
           SUM(Prime) AS Total_Primes
    FROM employes
    WHERE Statut = 'Actif'
    GROUP BY Service
)
SELECT Service, Effectif,
       Masse_Salariale_Actuelle,
       Total_Primes,
       Masse_Salariale_Actuelle + COALESCE(Total_Primes, 0) AS Cout_Total_Actuel_FCFA,
       ROUND(Masse_Salariale_Actuelle * 1.05) AS Masse_Apres_5Pct_FCFA,
       ROUND(Masse_Salariale_Actuelle * 0.05) AS Augmentation_5Pct_FCFA,
       ROUND(Masse_Salariale_Actuelle * 1.05 + COALESCE(Total_Primes, 0)) AS Nouveau_Cout_Total_FCFA,
       ROUND(Masse_Salariale_Actuelle * 0.05 * 100.0
             / NULLIF(Masse_Salariale_Actuelle + COALESCE(Total_Primes, 0), 0), 2) AS Impact_Budget_Pct
FROM masse_actuelle
ORDER BY Masse_Salariale_Actuelle DESC;
-- Exemple de résultat : Impact d'une augmentation de 5% par service

-- ============================================================================
-- REQUÊTE 13 : Analyse de la diversité et inclusion
-- Question métier : Quel est le niveau de diversité dans l'entreprise ?
-- Compétence : CTE multiples + scoring
-- ============================================================================
WITH diversite_service AS (
    SELECT Service,
           COUNT(*) AS Effectif,
           COUNT(CASE WHEN Sexe = 'F' THEN 1 END) AS Nb_Femmes,
           ROUND(COUNT(CASE WHEN Sexe = 'F' THEN 1 END) * 100.0 / COUNT(*), 2) AS Pct_Femmes,
           AVG(Age) AS Age_Moyen,
           COUNT(DISTINCT Niveau_Formation) AS Nb_Niveaux_Formation,
           AVG(Salaire_Base) AS Salaire_Moyen
    FROM employes
    WHERE Statut = 'Actif'
    GROUP BY Service
)
SELECT Service, Effectif, Nb_Femmes, Pct_Femmes,
       ROUND(Age_Moyen, 1) AS Age_Moyen,
       Nb_Niveaux_Formation,
       ROUND(Salaire_Moyen) AS Salaire_Moyen_FCFA,
       -- Score de diversité (0-100)
       ROUND(
           CASE WHEN Pct_Femmes BETWEEN 40 AND 60 THEN 25
                WHEN Pct_Femmes BETWEEN 30 AND 70 THEN 15
                ELSE 5 END
         + CASE WHEN Age_Moyen BETWEEN 30 AND 45 THEN 25
                WHEN Age_Moyen BETWEEN 25 AND 50 THEN 15
                ELSE 5 END
         + CASE WHEN Nb_Niveaux_Formation >= 4 THEN 25
                WHEN Nb_Niveaux_Formation >= 3 THEN 15
                ELSE 5 END
         + CASE WHEN Effectif >= 10 THEN 25
                WHEN Effectif >= 5 THEN 15
                ELSE 5 END
       , 0) AS Score_Diversite,
       CASE
           WHEN Pct_Femmes BETWEEN 40 AND 60 THEN 'Parité respectée'
           WHEN Pct_Femmes < 30 THEN 'Sous-représentation féminine'
           WHEN Pct_Femmes > 70 THEN 'Sous-représentation masculine'
           ELSE 'Équilibre partiel'
       END AS Appr_Parite
FROM diversite_service
ORDER BY Pct_Femmes;
-- Exemple de résultat : Score de diversité par service

-- ============================================================================
-- REQUÊTE 14 : Prévision des départs à la retraite
-- Question métier : Combien de départs à la retraite anticiper ?
-- Compétence : CTE + projection
-- ============================================================================
WITH projection_retraite AS (
    SELECT ID_Employe, Prenom, Nom, Service, Poste,
           Age, Date_Embauche, Salaire_Base,
           CASE
               WHEN Age >= 60 THEN 'Déjà éligible'
               WHEN Age >= 58 THEN 'Dans 1-2 ans'
               WHEN Age >= 55 THEN 'Dans 3-5 ans'
               WHEN Age >= 50 THEN 'Dans 6-10 ans'
               ELSE 'Dans plus de 10 ans'
           END AS Horizon_Retraite,
           60 - Age AS Annees_Avant_Retraite
    FROM employes
    WHERE Statut = 'Actif' AND Age IS NOT NULL
)
SELECT Horizon_Retraite,
       COUNT(*) AS Nombre_Employes,
       SUM(Salaire_Base) AS Masse_Salariale_Concernee_FCFA,
       COUNT(DISTINCT Service) AS Services_Concernes,
       GROUP_CONCAT(DISTINCT Service ORDER BY Service SEPARATOR ', ') AS Liste_Services
FROM projection_retraite
WHERE Age >= 50
GROUP BY Horizon_Retraite
ORDER BY MIN(Annees_Avant_Retraite);
-- Exemple de résultat : Projection des départs à la retraite

-- ============================================================================
-- REQUÊTE 15 : Tableau de bord RH stratégique consolidé
-- Question métier : Quelle est la santé globale de notre capital humain ?
-- Compétence : CTE multiples + KPI agrégés
-- ============================================================================
WITH kpi_courant AS (
    SELECT * FROM kpi_rh ORDER BY Periode DESC LIMIT 1
),
kpi_precedent AS (
    SELECT * FROM kpi_rh ORDER BY Periode DESC LIMIT 1 OFFSET 1
),
effectif_detail AS (
    SELECT COUNT(*) AS Total_Actifs,
           COUNT(CASE WHEN Sexe = 'F' THEN 1 END) AS Nb_Femmes,
           ROUND(AVG(Salaire_Base)) AS Salaire_Moyen,
           ROUND(AVG(DATEDIFF(CURDATE(), Date_Embauche) / 365), 1) AS Anciennete_Moy
    FROM employes WHERE Statut = 'Actif'
)
SELECT
    k.Periode AS Dernier_Mois,
    k.Effectif_Actif,
    k.Masse_Salariale,
    ROUND(k.Masse_Salariale / NULLIF(k.Effectif_Actif, 0)) AS Salaire_Moyen_KPI_FCFA,
    k.Taux_Turnover_Pct,
    kp.Taux_Turnover_Pct AS Turnover_Mois_Precedent_Pct,
    ROUND(k.Taux_Turnover_Pct - kp.Taux_Turnover_Pct, 2) AS Var_Turnover_Pct,
    k.Taux_Absenteisme_Pct,
    k.Performance_Moyenne,
    k.Pct_Femmes,
    k.Cout_Formation_Mois,
    k.Nb_Recrutements_Mois,
    k.Nb_Departs_Mois,
    e.Total_Actifs AS Effectif_Actif_Calcule,
    e.Nb_Femmes,
    ROUND(e.Nb_Femmes * 100.0 / NULLIF(e.Total_Actifs, 0), 2) AS Pct_Femmes_Calcule,
    e.Salaire_Moyen AS Salaire_Moyen_Calcule_FCFA,
    e.Anciennete_Moy,
    CASE
        WHEN k.Taux_Turnover_Pct < 5 AND k.Performance_Moyenne > 70 THEN 'Capital humain en bonne santé'
        WHEN k.Taux_Turnover_Pct < 10 AND k.Performance_Moyenne > 55 THEN 'Capital humain satisfaisant'
        WHEN k.Taux_Turnover_Pct > 10 OR k.Taux_Absenteisme_Pct > 8 THEN 'Alerte - Actions RH nécessaires'
        ELSE 'Situation à surveiller'
    END AS Diagnostic_RH
FROM kpi_courant k
CROSS JOIN kpi_precedent kp
CROSS JOIN effectif_detail e;
-- Exemple de résultat : Dashboard RH stratégique
