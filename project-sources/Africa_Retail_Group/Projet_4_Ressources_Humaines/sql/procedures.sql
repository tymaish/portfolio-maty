-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 4 : RESSOURCES HUMAINES
-- ============================================================================
-- Fichier : procedures.sql
-- Description : 5 procédures stockées pour le module RH
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- Suppression des procédures existantes
DROP PROCEDURE IF EXISTS sp_rapport_employe;
DROP PROCEDURE IF EXISTS sp_analyse_turnover;
DROP PROCEDURE IF EXISTS sp_plan_formation;
DROP PROCEDURE IF EXISTS sp_benchmark_salarial;
DROP PROCEDURE IF EXISTS sp_dashboard_rh;

-- ============================================================================
-- PROCÉDURE 1 : Rapport détaillé d'un employé
-- Description : Génère un rapport complet pour un employé donné
-- Paramètres : p_id_employe (VARCHAR) - Identifiant de l'employé
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_rapport_employe(
    IN p_id_employe VARCHAR(20)
)
BEGIN
    IF p_id_employe IS NULL THEN
        SELECT 'Erreur : Le paramètre p_id_employe est obligatoire' AS Message;
    ELSE
        -- Fiche employé
        SELECT ID_Employe, Prenom, Nom, Sexe, Age,
               Date_Embauche, Service, Poste,
               Salaire_Base, Prime, Ville, Pays,
               Statut, Niveau_Formation,
               FLOOR(DATEDIFF(CURDATE(), Date_Embauche) / 365) AS Anciennete_Annees
        FROM employes
        WHERE ID_Employe = p_id_employe;

        -- Évaluations
        SELECT Annee_Evaluation, Score_Global,
               Competence_Technique, Qualite_Travail, Productivite,
               Esprit_Equipe, Initiative, Communication, Respect_Delais, Leadership,
               CASE
                   WHEN Score_Global >= 85 THEN 'Excellent'
                   WHEN Score_Global >= 70 THEN 'Bon'
                   WHEN Score_Global >= 55 THEN 'Satisfaisant'
                   ELSE 'À améliorer'
               END AS Categorie
        FROM evaluations
        WHERE ID_Employe = p_id_employe
        ORDER BY Annee_Evaluation DESC;

        -- Formations
        SELECT Theme, Date_Debut, Date_Fin, Duree_Jours,
               Formateur, Cout_Unitaire, Statut, Evaluation_Pct
        FROM formations
        WHERE ID_Employe = p_id_employe
        ORDER BY Date_Debut DESC;

        -- Congés de l'année
        SELECT Type_Conge, Date_Debut, Date_Fin, Duree_Jours, Statut
        FROM conges
        WHERE ID_Employe = p_id_employe
          AND YEAR(Date_Debut) = YEAR(CURDATE())
        ORDER BY Date_Debut DESC;

        -- Absences de l'année
        SELECT Date_Absence, Motif, Duree_Jours, Heures_Absence, Justifiee
        FROM absenteisme
        WHERE ID_Employe = p_id_employe
          AND YEAR(Date_Absence) = YEAR(CURDATE())
        ORDER BY Date_Absence DESC;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_rapport_employe('E001');

-- ============================================================================
-- PROCÉDURE 2 : Analyse du turnover
-- Description : Analyse détaillée du turnover par service et période
-- Paramètres : p_annee (INT) - Année d'analyse
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_analyse_turnover(
    IN p_annee INT
)
BEGIN
    IF p_annee IS NULL THEN
        SELECT 'Erreur : Le paramètre p_annee est obligatoire' AS Message;
    ELSE
        -- Turnover mensuel
        SELECT Mois,
               Effectif_Actif,
               Taux_Turnover_Pct,
               Nb_Recrutements_Mois,
               Nb_Departs_Mois,
               Nb_Recrutements_Mois - Nb_Departs_Mois AS Solde_Net
        FROM kpi_rh
        WHERE Annee = p_annee
        ORDER BY Mois;

        -- Synthèse annuelle
        SELECT p_annee AS Annee,
               AVG(Effectif_Actif) AS Effectif_Moyen,
               AVG(Taux_Turnover_Pct) AS Turnover_Moyen_Pct,
               SUM(Nb_Recrutements_Mois) AS Total_Recrutements,
               SUM(Nb_Departs_Mois) AS Total_Departs,
               SUM(Nb_Recrutements_Mois) - SUM(Nb_Departs_Mois) AS Solde_Net_Annuel,
               CASE
                   WHEN AVG(Taux_Turnover_Pct) < 5 THEN 'Turnover très faible - Bonne rétention'
                   WHEN AVG(Taux_Turnover_Pct) < 10 THEN 'Turnover acceptable'
                   WHEN AVG(Taux_Turnover_Pct) < 15 THEN 'Turnover élevé - Surveiller'
                   ELSE 'Turnover critique - Action urgente'
               END AS Diagnostic_Turnover
        FROM kpi_rh
        WHERE Annee = p_annee;

        -- Départs par motif
        SELECT Statut AS Motif_Depart,
               COUNT(*) AS Nombre_Departs,
               ROUND(COUNT(*) * 100.0 / NULLIF(SUM(COUNT(*)) OVER (), 0), 2) AS Pourcentage
        FROM employes
        WHERE Statut IN ('Démission', 'Licenciement')
          AND YEAR(Date_Embauche) <= p_annee
        GROUP BY Statut
        ORDER BY Nombre_Departs DESC;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_analyse_turnover(2024);

-- ============================================================================
-- PROCÉDURE 3 : Plan de formation recommandé
-- Description : Identifie les besoins de formation par service
-- Paramètres : p_service (VARCHAR) - Service à analyser (NULL = tous)
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_plan_formation(
    IN p_service VARCHAR(80)
)
BEGIN
    IF p_service IS NULL THEN
        -- Besoins de formation globaux
        SELECT e.Service,
               COUNT(DISTINCT e.ID_Employe) AS Effectif,
               COUNT(DISTINCT f.ID_Formation) AS Formations_Suivies,
               ROUND(AVG(ev.Score_Global), 2) AS Perf_Moyenne,
               ROUND(AVG(ev.Competence_Technique), 2) AS Score_Technique_Moyen,
               ROUND(AVG(ev.Communication), 2) AS Score_Communication_Moyen,
               ROUND(AVG(ev.Leadership), 2) AS Score_Leadership_Moyen,
               CASE
                   WHEN AVG(ev.Competence_Technique) < 60 THEN 'Formation technique prioritaire'
                   WHEN AVG(ev.Communication) < 60 THEN 'Formation communication recommandée'
                   WHEN AVG(ev.Leadership) < 60 THEN 'Formation leadership recommandée'
                   ELSE 'Niveau global acceptable'
               END AS Recommandation_Principale
        FROM employes e
        LEFT JOIN formations f ON e.ID_Employe = f.ID_Employe AND f.Statut = 'Terminée'
        LEFT JOIN evaluations ev ON e.ID_Employe = ev.ID_Employe
             AND ev.Annee_Evaluation = YEAR(CURDATE()) - 1
        WHERE e.Statut = 'Actif'
        GROUP BY e.Service
        ORDER BY Perf_Moyenne;
    ELSE
        -- Besoins de formation par employé du service
        SELECT e.ID_Employe,
               CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
               e.Poste,
               COALESCE(ev.Score_Global, 0) AS Score_Perf,
               COALESCE(ev.Competence_Technique, 0) AS Technique,
               COALESCE(ev.Communication, 0) AS Communication,
               COALESCE(ev.Leadership, 0) AS Leadership,
               COALESCE(ev.Productivite, 0) AS Productivite,
               (SELECT COUNT(*) FROM formations f2 WHERE f2.ID_Employe = e.ID_Employe AND f2.Statut = 'Terminée') AS Nb_Formations_Suivies,
               CASE
                   WHEN COALESCE(ev.Competence_Technique, 0) < 55 THEN 'Formation technique urgente'
                   WHEN COALESCE(ev.Score_Global, 0) < 50 THEN 'Plan d\'accompagnement global'
                   WHEN COALESCE(ev.Communication, 0) < 55 THEN 'Formation communication'
                   WHEN COALESCE(ev.Leadership, 0) < 55 THEN 'Formation leadership'
                   ELSE 'Formation d\'entretien suffisante'
               END AS Besoin_Formation
        FROM employes e
        LEFT JOIN evaluations ev ON e.ID_Employe = ev.ID_Employe
             AND ev.Annee_Evaluation = YEAR(CURDATE()) - 1
        WHERE e.Statut = 'Actif' AND e.Service = p_service
        ORDER BY ev.Score_Global;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_plan_formation('Commercial');
-- Exécution : CALL sp_plan_formation(NULL);  -- Tous les services

-- ============================================================================
-- PROCÉDURE 4 : Benchmark salarial
-- Description : Compare les salaires d'un service avec la moyenne entreprise
-- Paramètres : p_service (VARCHAR) - Service à analyser
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_benchmark_salarial(
    IN p_service VARCHAR(80)
)
BEGIN
    DECLARE v_moy_entreprise INT;
    DECLARE v_moy_service INT;

    -- Moyenne entreprise
    SELECT ROUND(AVG(Salaire_Base)) INTO v_moy_entreprise
    FROM employes WHERE Statut = 'Actif';

    -- Moyenne service
    SELECT ROUND(AVG(Salaire_Base)) INTO v_moy_service
    FROM employes WHERE Statut = 'Actif' AND Service = p_service;

    -- Détail du service
    SELECT e.ID_Employe,
           CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
           e.Poste, e.Salaire_Base, e.Prime,
           e.Salaire_Base + COALESCE(e.Prime, 0) AS Remuneration_Totale_FCFA,
           v_moy_service AS Moyenne_Service_FCFA,
           v_moy_entreprise AS Moyenne_Entreprise_FCFA,
           ROUND((e.Salaire_Base - v_moy_service) * 100.0 / NULLIF(v_moy_service, 0), 2) AS Ecart_Vs_Service_Pct,
           ROUND((e.Salaire_Base - v_moy_entreprise) * 100.0 / NULLIF(v_moy_entreprise, 0), 2) AS Ecart_Vs_Entreprise_Pct,
           FLOOR(DATEDIFF(CURDATE(), e.Date_Embauche) / 365) AS Anciennete_Annees
    FROM employes e
    WHERE e.Statut = 'Actif' AND e.Service = p_service
    ORDER BY e.Salaire_Base DESC;

    -- Résumé benchmark
    SELECT p_service AS Service,
           COUNT(*) AS Effectif,
           v_moy_service AS Salaire_Moyen_Service_FCFA,
           v_moy_entreprise AS Salaire_Moyen_Entreprise_FCFA,
           v_moy_service - v_moy_entreprise AS Ecart_Absolu_FCFA,
           ROUND((v_moy_service - v_moy_entreprise) * 100.0 / NULLIF(v_moy_entreprise, 0), 2) AS Ecart_Pct,
           CASE
               WHEN v_moy_service > v_moy_entreprise * 1.1 THEN 'Au-dessus de la moyenne entreprise'
               WHEN v_moy_service < v_moy_entreprise * 0.9 THEN 'En dessous de la moyenne entreprise'
               ELSE 'Dans la moyenne entreprise'
           END AS Position_Salariale;
END //

DELIMITER ;
-- Exécution : CALL sp_benchmark_salarial('Commercial');

-- ============================================================================
-- PROCÉDURE 5 : Dashboard RH mensuel
-- Description : Génère le dashboard RH pour un mois donné
-- Paramètres : p_periode (VARCHAR) - Période au format AAAA-MM
-- ============================================================================
DELIMITER //

CREATE PROCEDURE sp_dashboard_rh(
    IN p_periode VARCHAR(10)
)
BEGIN
    IF p_periode IS NULL THEN
        SELECT 'Erreur : Le paramètre p_periode est obligatoire (format AAAA-MM)' AS Message;
    ELSE
        -- KPI principaux du mois
        SELECT 'KPI PRINCIPAUX' AS Section,
               Periode, Effectif_Actif, Masse_Salariale,
               ROUND(Masse_Salariale / NULLIF(Effectif_Actif, 0)) AS Salaire_Moyen_FCFA,
               Taux_Turnover_Pct, Taux_Absenteisme_Pct,
               Anciennete_Moy_Annees, Performance_Moyenne,
               Pct_Femmes, Cout_Formation_Mois,
               Nb_Recrutements_Mois, Nb_Departs_Mois
        FROM kpi_rh
        WHERE Periode = p_periode;

        -- Effectif par service
        SELECT Service,
               COUNT(*) AS Effectif,
               COUNT(CASE WHEN Sexe = 'F' THEN 1 END) AS Nb_Femmes,
               ROUND(AVG(Salaire_Base)) AS Salaire_Moyen_FCFA
        FROM employes
        WHERE Statut = 'Actif'
        GROUP BY Service
        ORDER BY Effectif DESC;

        -- Alerte : employés sans formation
        SELECT 'ALERTE FORMATION' AS Section,
               e.ID_Employe,
               CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
               e.Service, e.Poste
        FROM employes e
        WHERE e.Statut = 'Actif'
          AND NOT EXISTS (
              SELECT 1 FROM formations f
              WHERE f.ID_Employe = e.ID_Employe
                AND f.Statut = 'Terminée'
                AND YEAR(f.Date_Fin) = YEAR(CURDATE())
          )
        ORDER BY e.Service
        LIMIT 20;

        -- Alerte : congés en attente
        SELECT 'CONGÉS EN ATTENTE' AS Section,
               c.ID_Conge, c.Type_Conge, c.Date_Debut, c.Duree_Jours,
               CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet, e.Service
        FROM conges c
        JOIN employes e ON c.ID_Employe = e.ID_Employe
        WHERE c.Statut = 'En attente'
        ORDER BY c.Date_Debut;
    END IF;
END //

DELIMITER ;
-- Exécution : CALL sp_dashboard_rh('2024-06');
