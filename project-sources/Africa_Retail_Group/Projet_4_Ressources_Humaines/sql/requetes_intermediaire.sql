-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 4 : RESSOURCES HUMAINES
-- ============================================================================
-- Fichier : requetes_intermediaire.sql
-- Description : 15 requêtes SQL de niveau intermédiaire - Module RH
-- Compétences : JOINs, sous-requêtes, CASE, agrégats avancés
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- ============================================================================
-- REQUÊTE 1 : Détail des congés avec informations employé
-- Question métier : Quels employés sont actuellement en congé ?
-- Compétence : JOIN + filtrage
-- ============================================================================
SELECT c.ID_Conge, c.Type_Conge, c.Date_Debut, c.Date_Fin,
       c.Duree_Jours, c.Statut,
       CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Employe,
       e.Service, e.Poste, e.Ville
FROM conges c
JOIN employes e ON c.ID_Employe = e.ID_Employe
WHERE c.Statut = 'Approuvé'
  AND CURDATE() BETWEEN c.Date_Debut AND c.Date_Fin
ORDER BY c.Date_Debut;
-- Exemple de résultat : Employés actuellement en congé

-- ============================================================================
-- REQUÊTE 2 : Taux d'absentéisme par service
-- Question métier : Quel service a le taux d'absentéisme le plus élevé ?
-- Compétence : JOIN + GROUP BY + calcul
-- ============================================================================
SELECT e.Service,
       COUNT(DISTINCT e.ID_Employe) AS Effectif_Service,
       COUNT(a.ID_Absence) AS Nombre_Absences,
       SUM(a.Duree_Jours) AS Total_Jours_Absence,
       ROUND(SUM(a.Duree_Jours) * 100.0
             / NULLIF(COUNT(DISTINCT e.ID_Employe) * 22, 0), 2) AS Taux_Absenteisme_Pct,
       SUM(CASE WHEN a.Justifiee = 'Non' THEN 1 ELSE 0 END) AS Absences_Non_Justifiees,
       ROUND(SUM(CASE WHEN a.Justifiee = 'Non' THEN 1 ELSE 0 END) * 100.0
             / NULLIF(COUNT(a.ID_Absence), 0), 2) AS Pct_Non_Justifie_Pct
FROM employes e
LEFT JOIN absenteisme a ON e.ID_Employe = a.ID_Employe
WHERE e.Statut = 'Actif'
GROUP BY e.Service
ORDER BY Taux_Absenteisme_Pct DESC;
-- Exemple de résultat : Taux d'absentéisme par service

-- ============================================================================
-- REQUÊTE 3 : Performance des employés avec détail
-- Question métier : Quels employés ont les meilleures évaluations ?
-- Compétence : JOIN + calculs dérivés
-- ============================================================================
SELECT e.ID_Employe,
       CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
       e.Service, e.Poste,
       ev.Annee_Evaluation, ev.Score_Global,
       (ev.Competence_Technique + ev.Qualite_Travail + ev.Productivite
        + ev.Esprit_Equipe + ev.Initiative + ev.Communication
        + ev.Respect_Delais + ev.Leadership) / 8 AS Moyenne_Sous_Scores,
       CASE
           WHEN ev.Score_Global >= 85 THEN 'Excellent'
           WHEN ev.Score_Global >= 70 THEN 'Bon'
           WHEN ev.Score_Global >= 55 THEN 'Satisfaisant'
           WHEN ev.Score_Global >= 40 THEN 'À améliorer'
           ELSE 'Insuffisant'
       END AS Categorie_Performance
FROM evaluations ev
JOIN employes e ON ev.ID_Employe = e.ID_Employe
WHERE ev.Annee_Evaluation = YEAR(CURDATE()) - 1
ORDER BY ev.Score_Global DESC;
-- Exemple de résultat : Évaluations avec catégorie de performance

-- ============================================================================
-- REQUÊTE 4 : Investissement formation par service
-- Question métier : Quel service investit le plus en formation ?
-- Compétence : JOIN + GROUP BY + SUM
-- ============================================================================
SELECT e.Service,
       COUNT(DISTINCT f.ID_Formation) AS Nombre_Formations,
       COUNT(DISTINCT f.ID_Employe) AS Employes_Formes,
       ROUND(COUNT(DISTINCT f.ID_Employe) * 100.0
             / NULLIF(COUNT(DISTINCT e.ID_Employe), 0), 2) AS Taux_Formation_Pct,
       SUM(f.Cout_Unitaire) AS Cout_Total_Formation_FCFA,
       ROUND(AVG(f.Evaluation_Pct), 2) AS Note_Moyenne_Formation_Pct
FROM formations f
JOIN employes e ON f.ID_Employe = e.ID_Employe
WHERE f.Statut = 'Terminée'
GROUP BY e.Service
ORDER BY Cout_Total_Formation_FCFA DESC;
-- Exemple de résultat : Investissement formation par service

-- ============================================================================
-- REQUÊTE 5 : Analyse du turnover par service
-- Question métier : Où le turnover est-il le plus préoccupant ?
-- Compétence : Sous-requête + calculs
-- ============================================================================
SELECT e.Service,
       COUNT(CASE WHEN e.Statut = 'Actif' THEN 1 END) AS Effectif_Actif,
       COUNT(CASE WHEN e.Statut IN ('Démission', 'Licenciement') THEN 1 END) AS Departs,
       ROUND(COUNT(CASE WHEN e.Statut IN ('Démission', 'Licenciement') THEN 1 END) * 100.0
             / NULLIF(COUNT(*), 0), 2) AS Taux_Turnover_Pct
FROM employes e
GROUP BY e.Service
HAVING Taux_Turnover_Pct > 0
ORDER BY Taux_Turnover_Pct DESC;
-- Exemple de résultat : Turnover par service

-- ============================================================================
-- REQUÊTE 6 : Écart salarial entre hommes et femmes par service
-- Question métier : Y a-t-il un écart salarial H/F par service ?
-- Compétence : CASE conditionnel + GROUP BY
-- ============================================================================
SELECT Service,
       COUNT(CASE WHEN Sexe = 'M' THEN 1 END) AS Nb_Hommes,
       COUNT(CASE WHEN Sexe = 'F' THEN 1 END) AS Nb_Femmes,
       ROUND(AVG(CASE WHEN Sexe = 'M' THEN Salaire_Base END)) AS Salaire_Moy_H_FCFA,
       ROUND(AVG(CASE WHEN Sexe = 'F' THEN Salaire_Base END)) AS Salaire_Moy_F_FCFA,
       ROUND(AVG(CASE WHEN Sexe = 'M' THEN Salaire_Base END)
             - AVG(CASE WHEN Sexe = 'F' THEN Salaire_Base END)) AS Ecart_H_F_FCFA,
       CASE
           WHEN AVG(CASE WHEN Sexe = 'M' THEN Salaire_Base END) > 0
           THEN ROUND((AVG(CASE WHEN Sexe = 'F' THEN Salaire_Base END)
                - AVG(CASE WHEN Sexe = 'M' THEN Salaire_Base END))
                * 100.0 / AVG(CASE WHEN Sexe = 'M' THEN Salaire_Base END), 2)
           ELSE NULL
       END AS Ecart_Pct
FROM employes
WHERE Statut = 'Actif' AND Sexe IN ('M', 'F')
GROUP BY Service
HAVING Nb_Hommes > 0 AND Nb_Femmes > 0
ORDER BY Ecart_Pct;
-- Exemple de résultat : Analyse de l'écart salarial H/F

-- ============================================================================
-- REQUÊTE 7 : Corrélation formation et performance
-- Question métier : Les employés formés performent-ils mieux ?
-- Compétence : Sous-requête corrélée
-- ============================================================================
SELECT e.ID_Employe,
       CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
       e.Service,
       (SELECT COUNT(*) FROM formations f WHERE f.ID_Employe = e.ID_Employe AND f.Statut = 'Terminée') AS Nb_Formations,
       (SELECT SUM(Cout_Unitaire) FROM formations f WHERE f.ID_Employe = e.ID_Employe AND f.Statut = 'Terminée') AS Invest_Formation_FCFA,
       ev.Score_Global,
       ev.Annee_Evaluation
FROM employes e
JOIN evaluations ev ON e.ID_Employe = ev.ID_Employe
WHERE e.Statut = 'Actif'
  AND ev.Annee_Evaluation = YEAR(CURDATE()) - 1
ORDER BY Nb_Formations DESC, Score_Global DESC;
-- Exemple de résultat : Lien entre formation et performance

-- ============================================================================
-- REQUÊTE 8 : Analyse de la pyramide des âges
-- Question métier : Quelle est la structure démographique de l'entreprise ?
-- Compétence : CASE + GROUP BY (tranches d'âge)
-- ============================================================================
SELECT
    CASE
        WHEN Age < 25 THEN 'Moins de 25 ans'
        WHEN Age BETWEEN 25 AND 34 THEN '25-34 ans'
        WHEN Age BETWEEN 35 AND 44 THEN '35-44 ans'
        WHEN Age BETWEEN 45 AND 54 THEN '45-54 ans'
        WHEN Age >= 55 THEN '55 ans et plus'
    END AS Tranche_Age,
    Sexe,
    COUNT(*) AS Effectif,
    ROUND(AVG(Salaire_Base)) AS Salaire_Moyen_FCFA,
    ROUND(AVG(DATEDIFF(CURDATE(), Date_Embauche) / 365), 1) AS Anciennete_Moy_Annees
FROM employes
WHERE Statut = 'Actif' AND Age IS NOT NULL
GROUP BY Tranche_Age, Sexe
ORDER BY Tranche_Age, Sexe;
-- Exemple de résultat : Pyramide des âges avec salaire et ancienneté

-- ============================================================================
-- REQUÊTE 9 : Efficacité des sources de recrutement
-- Question métier : Quelle source de recrutement est la plus efficace ?
-- Compétence : GROUP BY + calculs dérivés
-- ============================================================================
SELECT Source,
       COUNT(*) AS Nombre_Postes,
       SUM(Nb_Candidats) AS Total_Candidats,
       ROUND(AVG(Nb_Candidats), 0) AS Candidats_Moyens,
       SUM(Nb_Interviews) AS Total_Interviews,
       ROUND(SUM(Nb_Interviews) * 100.0 / NULLIF(SUM(Nb_Candidats), 0), 2) AS Taux_Selection_Pct,
       SUM(CASE WHEN Statut = 'Pourvu' THEN 1 ELSE 0 END) AS Postes_Pourvus,
       ROUND(AVG(Delai_Recrutement_Jours), 1) AS Delai_Moyen_Jours,
       ROUND(AVG(Cout_Recrutement)) AS Cout_Moyen_FCFA
FROM recrutements
GROUP BY Source
ORDER BY Postes_Pourvus DESC;
-- Exemple de résultat : Efficacité comparée des sources

-- ============================================================================
-- REQUÊTE 10 : Solde de congés par employé
-- Question métier : Quels employés ont pris le plus/moins de congés ?
-- Compétence : Sous-requête + agrégats
-- ============================================================================
SELECT e.ID_Employe,
       CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Complet,
       e.Service,
       COALESCE(SUM(CASE WHEN c.Type_Conge = 'Annuel' AND c.Statut = 'Approuvé' THEN c.Duree_Jours ELSE 0 END), 0) AS Conges_Annuels_Pris,
       COALESCE(SUM(CASE WHEN c.Type_Conge = 'Maladie' AND c.Statut = 'Approuvé' THEN c.Duree_Jours ELSE 0 END), 0) AS Conges_Maladie_Pris,
       COALESCE(SUM(CASE WHEN c.Statut = 'Approuvé' THEN c.Duree_Jours ELSE 0 END), 0) AS Total_Conges_Pris
FROM employes e
LEFT JOIN conges c ON e.ID_Employe = c.ID_Employe
WHERE e.Statut = 'Actif'
GROUP BY e.ID_Employe, e.Prenom, e.Nom, e.Service
ORDER BY Total_Conges_Pris;
-- Exemple de résultat : Solde de congés par employé

-- ============================================================================
-- REQUÊTE 11 : Analyse des départs par motif et service
-- Question métier : Pourquoi les employés quittent-ils et d'où ?
-- Compétence : GROUP BY multi-niveaux
-- ============================================================================
SELECT Service, Statut AS Motif_Depart,
       COUNT(*) AS Nombre_Departs,
       ROUND(AVG(Salaire_Base)) AS Dernier_Salaire_Moyen_FCFA,
       ROUND(AVG(DATEDIFF(CURDATE(), Date_Embauche) / 365), 1) AS Anciennete_Moy_Annees
FROM employes
WHERE Statut IN ('Démission', 'Licenciement')
GROUP BY Service, Statut
ORDER BY Service, Nombre_Departs DESC;
-- Exemple de résultat : Départs par service et motif

-- ============================================================================
-- REQUÊTE 12 : Comparaison masse salariale vs budget formation
-- Question métier : L'investissement formation est-il proportionnel à la masse salariale ?
-- Compétence : JOIN entre kpi_rh et agrégats formations
-- ============================================================================
SELECT k.Periode, k.Annee, k.Mois,
       k.Effectif_Actif,
       k.Masse_Salariale,
       k.Cout_Formation_Mois,
       ROUND(k.Cout_Formation_Mois * 100.0 / NULLIF(k.Masse_Salariale, 0), 2) AS Part_Formation_Pct,
       CASE
           WHEN k.Cout_Formation_Mois * 100.0 / NULLIF(k.Masse_Salariale, 0) >= 3 THEN 'Conforme recommandations'
           WHEN k.Cout_Formation_Mois * 100.0 / NULLIF(k.Masse_Salariale, 0) >= 1.5 THEN 'Acceptable'
           ELSE 'Insuffisant'
       END AS Appr_Invest_Formation
FROM kpi_rh k
ORDER BY k.Periode;
-- Exemple de résultat : Ratio formation / masse salariale

-- ============================================================================
-- REQUÊTE 13 : Évolution de la diversité dans le temps
-- Question métier : La diversité genre progresse-t-elle ?
-- Compétence : GROUP BY année
-- ============================================================================
SELECT Annee,
       AVG(Effectif_Actif) AS Effectif_Moyen,
       AVG(Pct_Femmes) AS Pct_Femmes_Moyen,
       AVG(Taux_Turnover_Pct) AS Turnover_Moyen,
       AVG(Anciennete_Moy_Annees) AS Anciennete_Moyenne,
       AVG(Performance_Moyenne) AS Performance_Moyenne
FROM kpi_rh
GROUP BY Annee
ORDER BY Annee;
-- Exemple de résultat : Évolution des indicateurs de diversité

-- ============================================================================
-- REQUÊTE 14 : Matrice de compétences par service
-- Question métier : Quelles sont les forces et faiblesses par service ?
-- Compétence : CASE + agrégats conditionnels
-- ============================================================================
SELECT e.Service,
       COUNT(DISTINCT ev.ID_Employe) AS Nb_Evalues,
       ROUND(AVG(ev.Competence_Technique), 2) AS Moy_Technique,
       ROUND(AVG(ev.Qualite_Travail), 2) AS Moy_Qualite,
       ROUND(AVG(ev.Productivite), 2) AS Moy_Productivite,
       ROUND(AVG(ev.Esprit_Equipe), 2) AS Moy_Equipe,
       ROUND(AVG(ev.Communication), 2) AS Moy_Communication,
       ROUND(AVG(ev.Leadership), 2) AS Moy_Leadership,
       ROUND(AVG(ev.Score_Global), 2) AS Score_Global_Moyen
FROM evaluations ev
JOIN employes e ON ev.ID_Employe = e.ID_Employe
WHERE ev.Annee_Evaluation = YEAR(CURDATE()) - 1
GROUP BY e.Service
ORDER BY Score_Global_Moyen DESC;
-- Exemple de résultat : Matrice de compétences par service

-- ============================================================================
-- REQUÊTE 15 : Tableau de bord RH mensuel
-- Question métier : Quels sont les KPI RH clés du mois dernier ?
-- Compétence : Sélection multi-tables avec calculs
-- ============================================================================
SELECT k.Periode, k.Effectif_Actif, k.Masse_Salariale,
       k.Taux_Turnover_Pct, k.Taux_Absenteisme_Pct,
       k.Pct_Femmes, k.Cout_Formation_Mois,
       k.Nb_Recrutements_Mois, k.Nb_Departs_Mois,
       k.Nb_Recrutements_Mois - k.Nb_Departs_Mois AS Solde_Net_Effectif,
       ROUND(k.Masse_Salariale / NULLIF(k.Effectif_Actif, 0)) AS Salaire_Moyen_FCFA,
       ROUND(k.Cout_Formation_Mois * 100.0 / NULLIF(k.Masse_Salariale, 0), 2) AS Ratio_Formation_Pct
FROM kpi_rh k
ORDER BY k.Periode DESC
LIMIT 12;
-- Exemple de résultat : Dashboard RH des 12 derniers mois
