-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 4 : RESSOURCES HUMAINES
-- ============================================================================
-- Fichier : vues.sql
-- Description : 10 vues utiles pour le reporting RH
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- Suppression des vues existantes
DROP VIEW IF EXISTS v_effectif_par_service;
DROP VIEW IF EXISTS v_performance_employes;
DROP VIEW IF EXISTS v_absenteisme_service;
DROP VIEW IF EXISTS v_formation_investissement;
DROP VIEW IF EXISTS v_recrutement_funnel;
DROP VIEW IF EXISTS v_conges_synthese;
DROP VIEW IF EXISTS v_masse_salariale_mensuelle;
DROP VIEW IF EXISTS v_diversite_service;
DROP VIEW IF EXISTS v_risque_depart;
DROP VIEW IF EXISTS v_tableau_bord_rh;

-- ============================================================================
-- VUE 1 : Effectif par service avec KPI
-- Description : Vue synthétique des effectifs et indicateurs par service
-- ============================================================================
CREATE VIEW v_effectif_par_service AS
SELECT e.Service,
       COUNT(*) AS Effectif,
       COUNT(CASE WHEN e.Sexe = 'M' THEN 1 END) AS Nb_Hommes,
       COUNT(CASE WHEN e.Sexe = 'F' THEN 1 END) AS Nb_Femmes,
       ROUND(COUNT(CASE WHEN e.Sexe = 'F' THEN 1 END) * 100.0 / COUNT(*), 2) AS Pct_Femmes,
       ROUND(AVG(e.Age), 1) AS Age_Moyen,
       ROUND(AVG(e.Salaire_Base)) AS Salaire_Moyen_FCFA,
       SUM(e.Salaire_Base) AS Masse_Salariale_FCFA,
       ROUND(AVG(DATEDIFF(CURDATE(), e.Date_Embauche) / 365), 1) AS Anciennete_Moy_Annees
FROM employes e
WHERE e.Statut = 'Actif'
GROUP BY e.Service
ORDER BY Effectif DESC;
-- Utilisation : SELECT * FROM v_effectif_par_service;

-- ============================================================================
-- VUE 2 : Performance des employés avec catégorie
-- Description : Vue des évaluations avec classification
-- ============================================================================
CREATE VIEW v_performance_employes AS
SELECT e.ID_Employe,
       CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
       e.Service, e.Poste,
       ev.Annee_Evaluation,
       ev.Score_Global,
       ev.Competence_Technique,
       ev.Qualite_Travail,
       ev.Productivite,
       ev.Esprit_Equipe,
       ev.Initiative,
       ev.Communication,
       ev.Respect_Delais,
       ev.Leadership,
       CASE
           WHEN ev.Score_Global >= 85 THEN 'Excellent'
           WHEN ev.Score_Global >= 70 THEN 'Bon'
           WHEN ev.Score_Global >= 55 THEN 'Satisfaisant'
           WHEN ev.Score_Global >= 40 THEN 'À améliorer'
           ELSE 'Insuffisant'
       END AS Categorie_Performance
FROM employes e
JOIN evaluations ev ON e.ID_Employe = ev.ID_Employe
WHERE e.Statut = 'Actif'
ORDER BY ev.Score_Global DESC;
-- Utilisation : SELECT * FROM v_performance_employes WHERE Categorie_Performance = 'Excellent';

-- ============================================================================
-- VUE 3 : Absentéisme par service
-- Description : Vue de l'absentéisme agrégé par service
-- ============================================================================
CREATE VIEW v_absenteisme_service AS
SELECT e.Service,
       COUNT(DISTINCT e.ID_Employe) AS Effectif,
       COUNT(a.ID_Absence) AS Nombre_Absences,
       SUM(a.Duree_Jours) AS Total_Jours_Absence,
       ROUND(SUM(a.Duree_Jours) * 100.0 / NULLIF(COUNT(DISTINCT e.ID_Employe) * 22, 0), 2) AS Taux_Absenteisme_Pct,
       SUM(CASE WHEN a.Justifiee = 'Non' THEN 1 ELSE 0 END) AS Absences_Non_Justifiees,
       ROUND(SUM(CASE WHEN a.Justifiee = 'Non' THEN 1 ELSE 0 END) * 100.0
             / NULLIF(COUNT(a.ID_Absence), 0), 2) AS Pct_Non_Justifie,
       ROUND(AVG(a.Heures_Absence), 1) AS Heures_Absence_Moyennes
FROM employes e
LEFT JOIN absenteisme a ON e.ID_Employe = a.ID_Employe
WHERE e.Statut = 'Actif'
GROUP BY e.Service
ORDER BY Taux_Absenteisme_Pct DESC;
-- Utilisation : SELECT * FROM v_absenteisme_service WHERE Taux_Absenteisme_Pct > 5;

-- ============================================================================
-- VUE 4 : Investissement formation par employé
-- Description : Vue de l'investissement formation par employé
-- ============================================================================
CREATE VIEW v_formation_investissement AS
SELECT f.ID_Employe,
       CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
       e.Service, e.Poste,
       COUNT(f.ID_Formation) AS Nb_Formations,
       SUM(f.Cout_Unitaire) AS Invest_Total_FCFA,
       ROUND(AVG(f.Evaluation_Pct), 2) AS Note_Moyenne_Pct,
       SUM(f.Duree_Jours) AS Total_Jours_Formation,
       MAX(f.Date_Fin) AS Derniere_Formation
FROM formations f
JOIN employes e ON f.ID_Employe = e.ID_Employe
WHERE f.Statut = 'Terminée'
GROUP BY f.ID_Employe, e.Prenom, e.Nom, e.Service, e.Poste
ORDER BY Invest_Total_FCFA DESC;
-- Utilisation : SELECT * FROM v_formation_investissement LIMIT 20;

-- ============================================================================
-- VUE 5 : Funnel de recrutement par source
-- Description : Vue du pipeline de recrutement
-- ============================================================================
CREATE VIEW v_recrutement_funnel AS
SELECT Source,
       COUNT(*) AS Postes_Ouverts,
       SUM(Nb_Candidats) AS Total_Candidats,
       ROUND(AVG(Nb_Candidats), 0) AS Candidats_Moyens,
       SUM(Nb_Interviews) AS Total_Interviews,
       ROUND(SUM(Nb_Interviews) * 100.0 / NULLIF(SUM(Nb_Candidats), 0), 2) AS Taux_Selection_Pct,
       SUM(CASE WHEN Statut = 'Pourvu' THEN 1 ELSE 0 END) AS Postes_Pourvus,
       ROUND(SUM(CASE WHEN Statut = 'Pourvu' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Taux_Pourvoir_Pct,
       ROUND(AVG(CASE WHEN Statut = 'Pourvu' THEN Delai_Recrutement_Jours END), 1) AS Delai_Moyen_Jours,
       SUM(Cout_Recrutement) AS Cout_Total_FCFA,
       ROUND(SUM(Cout_Recrutement) / NULLIF(SUM(CASE WHEN Statut = 'Pourvu' THEN 1 ELSE 0 END), 0), 0) AS Cout_Par_Recrutement_FCFA
FROM recrutements
GROUP BY Source
ORDER BY Postes_Pourvus DESC;
-- Utilisation : SELECT * FROM v_recrutement_funnel;

-- ============================================================================
-- VUE 6 : Synthèse des congés
-- Description : Vue des congés par employé
-- ============================================================================
CREATE VIEW v_conges_synthese AS
SELECT e.ID_Employe,
       CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
       e.Service,
       COALESCE(SUM(CASE WHEN c.Type_Conge = 'Annuel' AND c.Statut = 'Approuvé' THEN c.Duree_Jours ELSE 0 END), 0) AS Conges_Annuels_Pris,
       COALESCE(SUM(CASE WHEN c.Type_Conge = 'Maladie' AND c.Statut = 'Approuvé' THEN c.Duree_Jours ELSE 0 END), 0) AS Conges_Maladie_Pris,
       COALESCE(SUM(CASE WHEN c.Statut = 'Approuvé' THEN c.Duree_Jours ELSE 0 END), 0) AS Total_Conges_Pris,
       COALESCE(SUM(CASE WHEN c.Statut = 'En attente' THEN 1 ELSE 0 END), 0) AS Demandes_En_Attente
FROM employes e
LEFT JOIN conges c ON e.ID_Employe = c.ID_Employe
WHERE e.Statut = 'Actif'
GROUP BY e.ID_Employe, e.Prenom, e.Nom, e.Service
ORDER BY Total_Conges_Pris;
-- Utilisation : SELECT * FROM v_conges_synthese WHERE Demandes_En_Attente > 0;

-- ============================================================================
-- VUE 7 : Masse salariale mensuelle
-- Description : Vue de la masse salariale avec tendances
-- ============================================================================
CREATE VIEW v_masse_salariale_mensuelle AS
SELECT Periode, Annee, Mois,
       Effectif_Actif,
       Masse_Salariale,
       ROUND(Masse_Salariale / NULLIF(Effectif_Actif, 0)) AS Salaire_Moyen_Mensuel_FCFA,
       Cout_Formation_Mois,
       ROUND(Cout_Formation_Mois * 100.0 / NULLIF(Masse_Salariale, 0), 2) AS Ratio_Formation_Pct,
       Nb_Recrutements_Mois,
       Nb_Departs_Mois,
       Nb_Recrutements_Mois - Nb_Departs_Mois AS Solde_Net_Effectif
FROM kpi_rh
ORDER BY Periode;
-- Utilisation : SELECT * FROM v_masse_salariale_mensuelle WHERE Annee = 2024;

-- ============================================================================
-- VUE 8 : Diversité par service
-- Description : Vue des indicateurs de diversité et inclusion
-- ============================================================================
CREATE VIEW v_diversite_service AS
SELECT e.Service,
       COUNT(*) AS Effectif,
       COUNT(CASE WHEN e.Sexe = 'F' THEN 1 END) AS Nb_Femmes,
       ROUND(COUNT(CASE WHEN e.Sexe = 'F' THEN 1 END) * 100.0 / COUNT(*), 2) AS Pct_Femmes,
       ROUND(AVG(e.Age), 1) AS Age_Moyen,
       MIN(e.Age) AS Age_Min,
       MAX(e.Age) AS Age_Max,
       COUNT(DISTINCT e.Niveau_Formation) AS Nb_Niveaux_Formation,
       ROUND(AVG(e.Salaire_Base)) AS Salaire_Moyen_FCFA,
       ROUND(AVG(CASE WHEN e.Sexe = 'M' THEN e.Salaire_Base END)) AS Salaire_Moy_H_FCFA,
       ROUND(AVG(CASE WHEN e.Sexe = 'F' THEN e.Salaire_Base END)) AS Salaire_Moy_F_FCFA,
       ROUND(AVG(CASE WHEN e.Sexe = 'F' THEN e.Salaire_Base END)
             - AVG(CASE WHEN e.Sexe = 'M' THEN e.Salaire_Base END)) AS Ecart_Salarial_H_F_FCFA
FROM employes e
WHERE e.Statut = 'Actif'
GROUP BY e.Service
ORDER BY Pct_Femmes DESC;
-- Utilisation : SELECT * FROM v_diversite_service;

-- ============================================================================
-- VUE 9 : Risque de départ par employé
-- Description : Vue des employés à risque de départ
-- ============================================================================
CREATE VIEW v_risque_depart AS
SELECT e.ID_Employe,
       CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
       e.Service, e.Poste,
       FLOOR(DATEDIFF(CURDATE(), e.Date_Embauche) / 365) AS Anciennete_Annees,
       e.Salaire_Base,
       (SELECT COUNT(*) FROM absenteisme a WHERE a.ID_Employe = e.ID_Employe) AS Nb_Absences,
       (SELECT AVG(Score_Global) FROM evaluations ev WHERE ev.ID_Employe = e.ID_Employe) AS Score_Perf,
       (SELECT COUNT(*) FROM formations f WHERE f.ID_Employe = e.ID_Employe AND f.Statut = 'Terminée') AS Nb_Formations,
       CASE
           WHEN (SELECT AVG(Score_Global) FROM evaluations ev WHERE ev.ID_Employe = e.ID_Employe) < 50 THEN 'Élevé'
           WHEN (SELECT COUNT(*) FROM absenteisme a WHERE a.ID_Employe = e.ID_Employe) > 5 THEN 'Élevé'
           WHEN FLOOR(DATEDIFF(CURDATE(), e.Date_Embauche) / 365) < 2 THEN 'Modéré'
           ELSE 'Faible'
       END AS Niveau_Risque_Depart
FROM employes e
WHERE e.Statut = 'Actif'
ORDER BY Niveau_Risque_Depart, Score_Perf;
-- Utilisation : SELECT * FROM v_risque_depart WHERE Niveau_Risque_Depart = 'Élevé';

-- ============================================================================
-- VUE 10 : Tableau de bord RH consolidé
-- Description : Vue récapitulative pour le dashboard direction RH
-- ============================================================================
CREATE VIEW v_tableau_bord_rh AS
SELECT k.Periode, k.Annee, k.Mois,
       k.Effectif_Actif,
       k.Masse_Salariale,
       ROUND(k.Masse_Salariale / NULLIF(k.Effectif_Actif, 0)) AS Salaire_Moyen_FCFA,
       k.Taux_Turnover_Pct,
       k.Taux_Absenteisme_Pct,
       k.Anciennete_Moy_Annees,
       k.Performance_Moyenne,
       k.Pct_Femmes,
       k.Cout_Formation_Mois,
       k.Nb_Recrutements_Mois,
       k.Nb_Departs_Mois,
       k.Nb_Recrutements_Mois - k.Nb_Departs_Mois AS Solde_Net_Effectif,
       CASE
           WHEN k.Taux_Turnover_Pct > 10 THEN 'Alerte turnover'
           WHEN k.Taux_Absenteisme_Pct > 8 THEN 'Alerte absentéisme'
           WHEN k.Performance_Moyenne < 55 THEN 'Alerte performance'
           ELSE 'Normal'
       END AS Alerte_RH
FROM kpi_rh k
ORDER BY k.Periode DESC;
-- Utilisation : SELECT * FROM v_tableau_bord_rh WHERE Alerte_RH != 'Normal';
