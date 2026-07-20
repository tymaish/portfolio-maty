-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 4 : RESSOURCES HUMAINES
-- ============================================================================
-- Fichier : requetes_debutant.sql
-- Description : 15 requêtes SQL de niveau débutant - Module RH
-- Compétences : SELECT, WHERE, ORDER BY, GROUP BY, HAVING, fonctions d'agrégation
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- ============================================================================
-- REQUÊTE 1 : Liste de tous les employés actifs
-- Question métier : Combien d'employés actifs avons-nous ?
-- ============================================================================
SELECT ID_Employe, Prenom, Nom, Sexe, Service, Poste, Ville, Pays, Date_Embauche
FROM employes
WHERE Statut = 'Actif'
ORDER BY Nom, Prenom;
-- Exemple de résultat : Liste des employés actifs

-- ============================================================================
-- REQUÊTE 2 : Nombre d'employés par service
-- Question métier : Comment se répartissent les effectifs par service ?
-- Compétence : GROUP BY + COUNT
-- ============================================================================
SELECT Service,
       COUNT(*) AS Effectif,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM employes WHERE Statut = 'Actif'), 2) AS Pourcentage
FROM employes
WHERE Statut = 'Actif'
GROUP BY Service
ORDER BY Effectif DESC;
-- Exemple de résultat : Commercial | 45 | 30.0%

-- ============================================================================
-- REQUÊTE 3 : Salaire moyen par service
-- Question métier : Quel est le salaire moyen par service ?
-- Compétence : GROUP BY + AVG
-- ============================================================================
SELECT Service,
       COUNT(*) AS Effectif,
       ROUND(AVG(Salaire_Base)) AS Salaire_Moyen_FCFA,
       MIN(Salaire_Base) AS Salaire_Min_FCFA,
       MAX(Salaire_Base) AS Salaire_Max_FCFA
FROM employes
WHERE Statut = 'Actif'
GROUP BY Service
ORDER BY Salaire_Moyen_FCFA DESC;
-- Exemple de résultat : Direction | 15 | 850000 | 500000 | 1500000

-- ============================================================================
-- REQUÊTE 4 : Employés embauchés cette année
-- Question métier : Combien de nouvelles embauches cette année ?
-- Compétence : WHERE + YEAR
-- ============================================================================
SELECT ID_Employe, Prenom, Nom, Service, Poste, Date_Embauche, Salaire_Base
FROM employes
WHERE YEAR(Date_Embauche) = YEAR(CURDATE())
ORDER BY Date_Embauche DESC;
-- Exemple de résultat : Nouveaux employés de l'année en cours

-- ============================================================================
-- REQUÊTE 5 : Congés par type
-- Question métier : Comment se répartissent les congés par type ?
-- Compétence : GROUP BY + SUM
-- ============================================================================
SELECT Type_Conge,
       COUNT(*) AS Nombre_Demandes,
       SUM(Duree_Jours) AS Total_Jours_Conges,
       ROUND(AVG(Duree_Jours), 1) AS Duree_Moyenne_Jours
FROM conges
WHERE Statut = 'Approuvé'
GROUP BY Type_Conge
ORDER BY Nombre_Demandes DESC;
-- Exemple de résultat : Annuel | 250 | 1750 | 7.0

-- ============================================================================
-- REQUÊTE 6 : Absentéisme par motif
-- Question métier : Quels sont les motifs d'absence les plus fréquents ?
-- Compétence : GROUP BY + COUNT
-- ============================================================================
SELECT Motif,
       COUNT(*) AS Nombre_Absences,
       SUM(Duree_Jours) AS Total_Jours,
       ROUND(AVG(Heures_Absence), 1) AS Heures_Moyennes,
       SUM(CASE WHEN Justifiee = 'Non' THEN 1 ELSE 0 END) AS Absences_Non_Justifiees
FROM absenteisme
GROUP BY Motif
ORDER BY Nombre_Absences DESC;
-- Exemple de résultat : Maladie | 150 | 200 | 7.5 | 20

-- ============================================================================
-- REQUÊTE 7 : Formations par statut
-- Question métier : Combien de formations sont planifiées, en cours, terminées ?
-- Compétence : GROUP BY + agrégats
-- ============================================================================
SELECT Statut,
       COUNT(*) AS Nombre_Formations,
       SUM(Duree_Jours) AS Total_Jours_Formation,
       SUM(Cout_Unitaire) AS Cout_Total_FCFA,
       ROUND(AVG(Evaluation_Pct), 2) AS Note_Moyenne_Pct
FROM formations
GROUP BY Statut
ORDER BY Nombre_Formations DESC;
-- Exemple de résultat : Terminée | 120 | 360 | 18000000 | 82.5

-- ============================================================================
-- REQUÊTE 8 : Top 10 des employés avec le meilleur score d'évaluation
-- Question métier : Qui sont nos meilleurs performeurs ?
-- Compétence : ORDER BY + LIMIT
-- ============================================================================
SELECT e.ID_Employe, CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
       e.Service, e.Poste,
       ev.Score_Global, ev.Annee_Evaluation,
       ev.Competence_Technique, ev.Qualite_Travail, ev.Productivite
FROM evaluations ev
JOIN employes e ON ev.ID_Employe = e.ID_Employe
WHERE ev.Annee_Evaluation = YEAR(CURDATE()) - 1
ORDER BY ev.Score_Global DESC
LIMIT 10;
-- Exemple de résultat : Top 10 performeurs de l'année précédente

-- ============================================================================
-- REQUÊTE 9 : Recrutements par source
-- Question métier : Quelles sources de recrutement sont les plus utilisées ?
-- Compétence : GROUP BY + COUNT
-- ============================================================================
SELECT Source,
       COUNT(*) AS Nombre_Postes,
       SUM(Nb_Candidats) AS Total_Candidats,
       ROUND(AVG(Nb_Candidats), 0) AS Candidats_Moyens,
       SUM(Nb_Interviews) AS Total_Interviews,
       SUM(Cout_Recrutement) AS Cout_Total_FCFA
FROM recrutements
GROUP BY Source
ORDER BY Nombre_Postes DESC;
-- Exemple de résultat : LinkedIn | 25 | 750 | 30 | 200 | 12500000

-- ============================================================================
-- REQUÊTE 10 : KPI RH mensuels
-- Question métier : Quels sont les indicateurs RH clés par mois ?
-- Compétence : Sélection ordonnée
-- ============================================================================
SELECT Periode, Annee, Mois,
       Effectif_Actif, Masse_Salariale,
       Taux_Turnover_Pct, Taux_Absenteisme_Pct,
       Anciennete_Moy_Annees, Performance_Moyenne,
       Pct_Femmes, Cout_Formation_Mois,
       Nb_Recrutements_Mois, Nb_Departs_Mois
FROM kpi_rh
ORDER BY Periode;
-- Exemple de résultat : KPI RH mensuels complets

-- ============================================================================
-- REQUÊTE 11 : Répartition par genre
-- Question métier : Quelle est la part des femmes dans l'entreprise ?
-- Compétence : CASE + GROUP BY
-- ============================================================================
SELECT Sexe,
       COUNT(*) AS Effectif,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM employes WHERE Statut = 'Actif'), 2) AS Pourcentage,
       ROUND(AVG(Salaire_Base)) AS Salaire_Moyen_FCFA,
       ROUND(AVG(Age), 1) AS Age_Moyen
FROM employes
WHERE Statut = 'Actif' AND Sexe IS NOT NULL
GROUP BY Sexe
ORDER BY Effectif DESC;
-- Exemple de résultat : F | 60 | 40.0% | 350000 | 32.5

-- ============================================================================
-- REQUÊTE 12 : Employés avec 10+ ans d'ancienneté
-- Question métier : Quels employés ont une forte ancienneté ?
-- Compétence : WHERE + DATEDIFF
-- ============================================================================
SELECT ID_Employe, Prenom, Nom, Service, Poste,
       Date_Embauche,
       FLOOR(DATEDIFF(CURDATE(), Date_Embauche) / 365) AS Anciennete_Annees,
       Salaire_Base
FROM employes
WHERE Statut = 'Actif'
  AND DATEDIFF(CURDATE(), Date_Embauche) >= 3650
ORDER BY Anciennete_Annees DESC;
-- Exemple de résultat : Employés avec 10+ ans d'ancienneté

-- ============================================================================
-- REQUÊTE 13 : Formations les plus coûteuses
-- Question métier : Quelles formations coûtent le plus ?
-- Compétence : ORDER BY + LIMIT
-- ============================================================================
SELECT Theme, Formateur,
       Duree_Jours, Cout_Unitaire,
       Statut, ROUND(Evaluation_Pct, 2) AS Note_Pct
FROM formations
WHERE Statut = 'Terminée'
ORDER BY Cout_Unitaire DESC
LIMIT 10;
-- Exemple de résultat : Top 10 des formations les plus coûteuses

-- ============================================================================
-- REQUÊTE 14 : Délai moyen de recrutement par service
-- Question métier : Quel service recrute le plus rapidement ?
-- Compétence : GROUP BY + AVG + WHERE
-- ============================================================================
SELECT Service,
       COUNT(*) AS Postes_Pourvus,
       ROUND(AVG(Delai_Recrutement_Jours), 1) AS Delai_Moyen_Jours,
       MIN(Delai_Recrutement_Jours) AS Delai_Min_Jours,
       MAX(Delai_Recrutement_Jours) AS Delai_Max_Jours,
       ROUND(AVG(Cout_Recrutement)) AS Cout_Moyen_FCFA
FROM recrutements
WHERE Statut = 'Pourvu'
GROUP BY Service
ORDER BY Delai_Moyen_Jours;
-- Exemple de résultat : Délais de recrutement par service

-- ============================================================================
-- REQUÊTE 15 : Évolution de l'effectif par année
-- Question métier : Comment évolue l'effectif moyen annuel ?
-- Compétence : GROUP BY année + agrégats
-- ============================================================================
SELECT Annee,
       AVG(Effectif_Actif) AS Effectif_Moyen,
       SUM(Nb_Recrutements_Mois) AS Total_Recrutements,
       SUM(Nb_Departs_Mois) AS Total_Departs,
       SUM(Nb_Recrutements_Mois) - SUM(Nb_Departs_Mois) AS Solde_Net,
       AVG(Masse_Salariale) AS Masse_Salariale_Moy_Mensuelle_FCFA,
       AVG(Taux_Turnover_Pct) AS Taux_Turnover_Moy_Pct
FROM kpi_rh
GROUP BY Annee
ORDER BY Annee;
-- Exemple de résultat : Évolution annuelle des effectifs
