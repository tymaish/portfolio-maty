-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 1 : ANALYSE DES VENTES
-- ============================================================================
-- Fichier : requetes_avance.sql
-- Description : 15 requêtes SQL de niveau avancé
-- Compétences : CTE, fonctions de fenêtre, procédures stockées, vues, optimisation
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- ============================================================================
-- REQUÊTE 1 : Évolution du CA avec comparaison mois précédent (CTE + Window)
-- Question métier : Comment évolue le CA d'un mois à l'autre ?
-- Compétence : CTE + LAG()
-- ============================================================================
WITH ca_mensuel AS (
    SELECT DATE_FORMAT(Date_Vente, '%Y-%m') AS Mois,
           SUM(Montant_Total) AS CA_Mensuel_FCFA
    FROM ventes
    GROUP BY DATE_FORMAT(Date_Vente, '%Y-%m')
)
SELECT Mois,
       CA_Mensuel_FCFA,
       LAG(CA_Mensuel_FCFA) OVER (ORDER BY Mois) AS CA_Mois_Precedent_FCFA,
       CA_Mensuel_FCFA - LAG(CA_Mensuel_FCFA) OVER (ORDER BY Mois) AS Variation_Absolue_FCFA,
       ROUND((CA_Mensuel_FCFA - LAG(CA_Mensuel_FCFA) OVER (ORDER BY Mois))
             * 100.0 / NULLIF(LAG(CA_Mensuel_FCFA) OVER (ORDER BY Mois), 0), 2) AS Variation_Pct
FROM ca_mensuel
ORDER BY Mois;
-- Exemple de résultat : CA mensuel avec variation vs mois précédent

-- ============================================================================
-- REQUÊTE 2 : Top 3 produits par catégorie (CTE + ROW_NUMBER)
-- Question métier : Quels sont les 3 meilleurs produits de chaque catégorie ?
-- Compétence : CTE + ROW_NUMBER() PARTITION BY
-- ============================================================================
WITH classement_produits AS (
    SELECT p.Categorie, p.ID_Produit, p.Nom_Produit,
           SUM(v.Quantite) AS Quantite_Vendue,
           SUM(v.Montant_Total) AS CA_Produit_FCFA,
           ROW_NUMBER() OVER (PARTITION BY p.Categorie ORDER BY SUM(v.Montant_Total) DESC) AS Rang
    FROM ventes v
    JOIN produits p ON v.ID_Produit = p.ID_Produit
    GROUP BY p.Categorie, p.ID_Produit, p.Nom_Produit
)
SELECT Categorie, Rang, ID_Produit, Nom_Produit,
       Quantite_Vendue, CA_Produit_FCFA
FROM classement_produits
WHERE Rang <= 3
ORDER BY Categorie, Rang;
-- Exemple de résultat : Top 3 produits par catégorie

-- ============================================================================
-- REQUÊTE 3 : Courbe de Pareto des clients (CA cumulé)
-- Question métier : Quels clients représentent 80% du chiffre d'affaires ?
-- Compétence : CTE + somme cumulée + fenêtre glissante
-- ============================================================================
WITH ca_client AS (
    SELECT v.ID_Client,
           CONCAT(c.Prenom, ' ', c.Nom) AS Nom_Client,
           c.Segment,
           SUM(v.Montant_Total) AS CA_Client_FCFA
    FROM ventes v
    JOIN clients c ON v.ID_Client = c.ID_Client
    GROUP BY v.ID_Client, c.Prenom, c.Nom, c.Segment
),
ca_classe AS (
    SELECT *,
           SUM(CA_Client_FCFA) OVER (ORDER BY CA_Client_FCFA DESC) AS CA_Cumul_FCFA,
           SUM(CA_Client_FCFA) OVER () AS CA_Total_FCFA,
           ROW_NUMBER() OVER (ORDER BY CA_Client_FCFA DESC) AS Rang
    FROM ca_client
)
SELECT Rang, ID_Client, Nom_Client, Segment, CA_Client_FCFA,
       CA_Cumul_FCFA,
       ROUND(CA_Cumul_FCFA * 100.0 / CA_Total_FCFA, 2) AS Part_Cumulee_Pct
FROM ca_classe
WHERE CA_Cumul_FCFA * 100.0 / CA_Total_FCFA <= 80
ORDER BY Rang;
-- Exemple de résultat : Clients contribuant à 80% du CA (Pareto)

-- ============================================================================
-- REQUÊTE 4 : Analyse de la rétention client par cohorte d'inscription
-- Question métier : Quel est le taux de rétention des clients par cohorte ?
-- Compétence : CTE multiples + agrégats conditionnels
-- ============================================================================
WITH cohortes AS (
    SELECT ID_Client,
           DATE_FORMAT(Date_Inscription, '%Y-%m') AS Cohorte
    FROM clients
),
activite_mensuelle AS (
    SELECT v.ID_Client,
           DATE_FORMAT(v.Date_Vente, '%Y-%m') AS Mois_Activite
    FROM ventes v
    GROUP BY v.ID_Client, DATE_FORMAT(v.Date_Vente, '%Y-%m')
)
SELECT c.Cohorte,
       COUNT(DISTINCT c.ID_Client) AS Nb_Clients_Cohorte,
       COUNT(DISTINCT CASE WHEN a.Mois_Activite = DATE_ADD(STR_TO_DATE(CONCAT(c.Cohorte, '-01'), '%Y-%m-%d'), INTERVAL 1 MONTH)
                    THEN a.ID_Client END) AS Actifs_Mois_1,
       COUNT(DISTINCT CASE WHEN a.Mois_Activite = DATE_ADD(STR_TO_DATE(CONCAT(c.Cohorte, '-01'), '%Y-%m-%d'), INTERVAL 3 MONTH)
                    THEN a.ID_Client END) AS Actifs_Mois_3,
       COUNT(DISTINCT CASE WHEN a.Mois_Activite = DATE_ADD(STR_TO_DATE(CONCAT(c.Cohorte, '-01'), '%Y-%m-%d'), INTERVAL 6 MONTH)
                    THEN a.ID_Client END) AS Actifs_Mois_6,
       ROUND(COUNT(DISTINCT CASE WHEN a.Mois_Activite = DATE_ADD(STR_TO_DATE(CONCAT(c.Cohorte, '-01'), '%Y-%m-%d'), INTERVAL 3 MONTH)
                    THEN a.ID_Client END) * 100.0 / COUNT(DISTINCT c.ID_Client), 2) AS Taux_Retention_M3_Pct
FROM cohortes c
LEFT JOIN activite_mensuelle a ON c.ID_Client = a.ID_Client
GROUP BY c.Cohorte
ORDER BY c.Cohorte;
-- Exemple de résultat : Taux de rétention par cohorte d'inscription

-- ============================================================================
-- REQUÊTE 5 : Moyenne mobile sur 3 mois du CA par pays
-- Question métier : Quelle est la tendance lissée du CA par pays ?
-- Compétence : Window Function - AVG() OVER (ROWS BETWEEN)
-- ============================================================================
WITH ca_mensuel_pays AS (
    SELECT Pays,
           DATE_FORMAT(Date_Vente, '%Y-%m') AS Mois,
           SUM(Montant_Total) AS CA_Mensuel_FCFA
    FROM ventes
    GROUP BY Pays, DATE_FORMAT(Date_Vente, '%Y-%m')
)
SELECT Pays, Mois, CA_Mensuel_FCFA,
       ROUND(AVG(CA_Mensuel_FCFA) OVER (
           PARTITION BY Pays
           ORDER BY Mois
           ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING
       )) AS Moyenne_Mobile_3M_FCFA,
       CA_Mensuel_FCFA - LAG(CA_Mensuel_FCFA) OVER (PARTITION BY Pays ORDER BY Mois) AS Variation_Mois_Precedent_FCFA
FROM ca_mensuel_pays
ORDER BY Pays, Mois;
-- Exemple de résultat : CA mensuel avec moyenne mobile sur 3 mois

-- ============================================================================
-- REQUÊTE 6 : Analyse de la saisonnalité des ventes
-- Question métier : Y a-t-il une saisonnalité dans nos ventes ?
-- Compétence : CTE + fonctions de fenêtre pour désaisonnalisation
-- ============================================================================
WITH ventes_mensuelles AS (
    SELECT YEAR(Date_Vente) AS Annee,
           MONTH(Date_Vente) AS Mois_Num,
           MONTHNAME(Date_Vente) AS Mois_Nom,
           SUM(Montant_Total) AS CA_Mensuel_FCFA
    FROM ventes
    GROUP BY YEAR(Date_Vente), MONTH(Date_Vente)
),
moyennes AS (
    SELECT Mois_Num, Mois_Nom,
           AVG(CA_Mensuel_FCFA) AS CA_Moyen_Mois_FCFA,
           SUM(CA_Mensuel_FCFA) / COUNT(*) AS Moyenne_Generale
    FROM ventes_mensuelles
    GROUP BY Mois_Num, Mois_Nom
)
SELECT m.Mois_Num, m.Mois_Nom,
       m.CA_Moyen_Mois_FCFA,
       (SELECT AVG(CA_Mensuel_FCFA) FROM ventes_mensuelles) AS CA_Moyen_Global_FCFA,
       ROUND(m.CA_Moyen_Mois_FCFA / (SELECT AVG(CA_Mensuel_FCFA) FROM ventes_mensuelles), 3) AS Indice_Saisonnalite,
       CASE
           WHEN m.CA_Moyen_Mois_FCFA > (SELECT AVG(CA_Mensuel_FCFA) FROM ventes_mensuelles) * 1.1 THEN 'Haute saison'
           WHEN m.CA_Moyen_Mois_FCFA < (SELECT AVG(CA_Mensuel_FCFA) FROM ventes_mensuelles) * 0.9 THEN 'Basse saison'
           ELSE 'Saison normale'
       END AS Type_Saison
FROM moyennes m
ORDER BY m.Mois_Num;
-- Exemple de résultat : Indice de saisonnalité par mois

-- ============================================================================
-- REQUÊTE 7 : Contribution cumulée de chaque catégorie au CA (Pareto catégories)
-- Question métier : Quelles catégories contribuent le plus au CA ?
-- Compétence : CTE + somme cumulée
-- ============================================================================
WITH ca_categorie AS (
    SELECT p.Categorie,
           SUM(v.Montant_Total) AS CA_Categorie_FCFA
    FROM ventes v
    JOIN produits p ON v.ID_Produit = p.ID_Produit
    GROUP BY p.Categorie
),
ca_cumul AS (
    SELECT Categorie, CA_Categorie_FCFA,
           SUM(CA_Categorie_FCFA) OVER () AS CA_Total_General_FCFA,
           SUM(CA_Categorie_FCFA) OVER (ORDER BY CA_Categorie_FCFA DESC) AS CA_Cumul_FCFA
    FROM ca_categorie
)
SELECT Categorie,
       CA_Categorie_FCFA,
       ROUND(CA_Categorie_FCFA * 100.0 / CA_Total_General_FCFA, 2) AS Part_Pct,
       ROUND(CA_Cumul_FCFA * 100.0 / CA_Total_General_FCFA, 2) AS Part_Cumulee_Pct
FROM ca_cumul
ORDER BY Part_Cumulee_Pct;
-- Exemple de résultat : Analyse de Pareto par catégorie

-- ============================================================================
-- REQUÊTE 8 : Détection des anomalies de prix (écart-type)
-- Question métier : Y a-t-il des ventes avec des prix anormaux ?
-- Compétence : CTE + fonctions statistiques de fenêtre
-- ============================================================================
WITH stats_prix AS (
    SELECT v.ID_Vente, v.Date_Vente, v.ID_Produit, p.Nom_Produit,
           v.Prix_Unitaire, v.Quantite, v.Montant_Total,
           AVG(v.Prix_Unitaire) OVER (PARTITION BY v.ID_Produit) AS Prix_Moyen_Produit,
           STDDEV(v.Prix_Unitaire) OVER (PARTITION BY v.ID_Produit) AS Ecart_Type_Prix
    FROM ventes v
    JOIN produits p ON v.ID_Produit = p.ID_Produit
)
SELECT ID_Vente, Date_Vente, ID_Produit, Nom_Produit,
       Prix_Unitaire, Prix_Moyen_Produit,
       ROUND(Ecart_Type_Prix, 2) AS Ecart_Type,
       ROUND(ABS(Prix_Unitaire - Prix_Moyen_Produit) / NULLIF(Ecart_Type_Prix, 0), 2) AS Nb_Ecarts_Types,
       CASE
           WHEN ABS(Prix_Unitaire - Prix_Moyen_Produit) > 2 * Ecart_Type_Prix THEN 'Anomalie'
           ELSE 'Normal'
       END AS Statut_Prix
FROM stats_prix
WHERE Ecart_Type_Prix > 0
HAVING Statut_Prix = 'Anomalie'
ORDER BY Nb_Ecarts_Types DESC;
-- Exemple de résultat : Ventes avec prix anormaux (> 2 écarts-types)

-- ============================================================================
-- REQUÊTE 9 : Analyse RFM simplifiée (Récence, Fréquence, Montant)
-- Question métier : Comment segmenter nos clients selon RFM ?
-- Compétence : CTE + NTILE + classement quintile
-- ============================================================================
WITH rfm_base AS (
    SELECT v.ID_Client,
           DATEDIFF(CURDATE(), MAX(v.Date_Vente)) AS Recence_Jours,
           COUNT(DISTINCT v.ID_Vente) AS Frequence,
           SUM(v.Montant_Total) AS Montant_Total_FCFA
    FROM ventes v
    GROUP BY v.ID_Client
),
rfm_scores AS (
    SELECT ID_Client, Recence_Jours, Frequence, Montant_Total_FCFA,
           NTILE(5) OVER (ORDER BY Recence_Jours DESC) AS Score_Recence,
           NTILE(5) OVER (ORDER BY Frequence) AS Score_Frequence,
           NTILE(5) OVER (ORDER BY Montant_Total_FCFA) AS Score_Montant
    FROM rfm_base
)
SELECT ID_Client, Recence_Jours, Frequence, Montant_Total_FCFA,
       Score_Recence, Score_Frequence, Score_Montant,
       (Score_Recence + Score_Frequence + Score_Montant) AS Score_RFM,
       CASE
           WHEN (Score_Recence + Score_Frequence + Score_Montant) >= 13 THEN 'Champions'
           WHEN (Score_Recence + Score_Frequence + Score_Montant) >= 10 THEN 'Clients fidèles'
           WHEN (Score_Recence + Score_Frequence + Score_Montant) >= 7 THEN 'Clients potentiels'
           WHEN (Score_Recence + Score_Frequence + Score_Montant) >= 4 THEN 'Clients à risque'
           ELSE 'Clients perdus'
       END AS Segment_RFM
FROM rfm_scores
ORDER BY Score_RFM DESC;
-- Exemple de résultat : Segmentation RFM de chaque client

-- ============================================================================
-- REQUÊTE 10 : Analyse de la performance commerciale avec comparaison pair
-- Question métier : Comment chaque commercial se compare-t-il à la moyenne de son service ?
-- Compétence : CTE + AVG() OVER (PARTITION BY)
-- ============================================================================
WITH perf_commercial AS (
    SELECT e.ID_Employe, CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Commercial,
           e.Service, e.Ville,
           SUM(v.Montant_Total) AS CA_Commercial_FCFA,
           COUNT(v.ID_Vente) AS Nb_Ventes
    FROM employes e
    JOIN ventes v ON e.ID_Employe = v.ID_Commercial
    GROUP BY e.ID_Employe, e.Prenom, e.Nom, e.Service, e.Ville
)
SELECT ID_Employe, Nom_Commercial, Service,
       CA_Commercial_FCFA,
       AVG(CA_Commercial_FCFA) OVER (PARTITION BY Service) AS CA_Moyen_Service_FCFA,
       Nb_Ventes,
       AVG(Nb_Ventes) OVER (PARTITION BY Service) AS Nb_Ventes_Moyen_Service,
       ROUND((CA_Commercial_FCFA - AVG(CA_Commercial_FCFA) OVER (PARTITION BY Service))
             * 100.0 / NULLIF(AVG(CA_Commercial_FCFA) OVER (PARTITION BY Service), 0), 2) AS Ecart_Vs_Service_Pct,
       CASE
           WHEN CA_Commercial_FCFA > AVG(CA_Commercial_FCFA) OVER (PARTITION BY Service) * 1.2 THEN 'Surperformeur'
           WHEN CA_Commercial_FCFA > AVG(CA_Commercial_FCFA) OVER (PARTITION BY Service) THEN 'Au-dessus de la moyenne'
           WHEN CA_Commercial_FCFA > AVG(CA_Commercial_FCFA) OVER (PARTITION BY Service) * 0.8 THEN 'Dans la moyenne'
           ELSE 'Sous-performeur'
       END AS Niveau_Performance
FROM perf_commercial
ORDER BY Service, CA_Commercial_FCFA DESC;
-- Exemple de résultat : Performance relative de chaque commercial vs son service

-- ============================================================================
-- REQUÊTE 11 : Taux de croissance annuel composé (TCAC) par pays
-- Question métier : Quel est le taux de croissance annuel composé par pays ?
-- Compétence : CTE récursive + calculs financiers
-- ============================================================================
WITH ca_annuel AS (
    SELECT Pays, YEAR(Date_Vente) AS Annee,
           SUM(Montant_Total) AS CA_Annuel_FCFA
    FROM ventes
    GROUP BY Pays, YEAR(Date_Vente)
),
bornes AS (
    SELECT Pays,
           MIN(Annee) AS Annee_Debut,
           MAX(Annee) AS Annee_Fin,
           MIN(CA_Annuel_FCFA) AS CA_Debut_FCFA,
           MAX(CA_Annuel_FCFA) AS CA_Fin_FCFA,
           MAX(Annee) - MIN(Annee) AS Nb_Annees
    FROM ca_annuel
    GROUP BY Pays
)
SELECT b.Pays, b.Annee_Debut, b.Annee_Fin,
       b.CA_Debut_FCFA, b.CA_Fin_FCFA, b.Nb_Annees,
       CASE WHEN b.Nb_Annees > 0 AND b.CA_Debut_FCFA > 0
            THEN ROUND((POWER(b.CA_Fin_FCFA * 1.0 / b.CA_Debut_FCFA, 1.0 / b.Nb_Annees) - 1) * 100, 2)
            ELSE NULL
       END AS TCAC_Pct
FROM bornes b
ORDER BY TCAC_Pct DESC;
-- Exemple de résultat : TCAC par pays sur la période analysée

-- ============================================================================
-- REQUÊTE 12 : Identification des clients à risque de départ (churn)
-- Question métier : Quels clients risquent de nous quitter ?
-- Compétence : CTE multiples + critères composites
-- ============================================================================
WITH derniere_activite AS (
    SELECT ID_Client,
           MAX(Date_Vente) AS Derniere_Vente,
           COUNT(*) AS Nb_Ventes_Total,
           SUM(Montant_Total) AS CA_Total_FCFA,
           AVG(Montant_Total) AS Panier_Moyen_FCFA
    FROM ventes
    GROUP BY ID_Client
),
frequence_achat AS (
    SELECT ID_Client,
           COUNT(DISTINCT DATE_FORMAT(Date_Vente, '%Y-%m')) AS Nb_Mois_Achat
    FROM ventes
    GROUP BY ID_Client
)
SELECT c.ID_Client,
       CONCAT(c.Prenom, ' ', c.Nom) AS Nom_Client,
       c.Segment, c.Pays,
       d.Derniere_Vente,
       DATEDIFF(CURDATE(), d.Derniere_Vente) AS Jours_Depuis_Dernier_Achat,
       d.Nb_Ventes_Total,
       d.CA_Total_FCFA,
       f.Nb_Mois_Achat,
       CASE
           WHEN DATEDIFF(CURDATE(), d.Derniere_Vente) > 180 AND d.Nb_Ventes_Total <= 2 THEN 'Risque très élevé'
           WHEN DATEDIFF(CURDATE(), d.Derniere_Vente) > 120 THEN 'Risque élevé'
           WHEN DATEDIFF(CURDATE(), d.Derniere_Vente) > 90 THEN 'Risque modéré'
           ELSE 'Client actif'
       END AS Niveau_Risque_Churn
FROM clients c
JOIN derniere_activite d ON c.ID_Client = d.ID_Client
JOIN frequence_achat f ON c.ID_Client = f.ID_Client
ORDER BY Niveau_Risque_Churn, Jours_Depuis_Dernier_Achat DESC;
-- Exemple de résultat : Clients classés par risque de churn

-- ============================================================================
-- REQUÊTE 13 : Analyse de la concentration géographique (Indice de Herfindahl)
-- Question métier : Nos ventes sont-elles concentrées sur quelques villes ?
-- Compétence : CTE + calcul d'indice de concentration
-- ============================================================================
WITH ca_ville AS (
    SELECT c.Ville, c.Pays,
           SUM(v.Montant_Total) AS CA_Ville_FCFA
    FROM ventes v
    JOIN clients c ON v.ID_Client = c.ID_Client
    GROUP BY c.Ville, c.Pays
),
parts_marche AS (
    SELECT Ville, Pays, CA_Ville_FCFA,
           CA_Ville_FCFA * 1.0 / SUM(CA_Ville_FCFA) OVER () AS Part_Marche,
           RANK() OVER (ORDER BY CA_Ville_FCFA DESC) AS Rang
    FROM ca_ville
)
SELECT COUNT(*) AS Nb_Villes,
       SUM(Part_Marche * Part_Marche) AS Indice_Herfindahl,
       ROUND(SUM(Part_Marche * Part_Marche) * 10000, 2) AS IHH_Scale,
       CASE
           WHEN SUM(Part_Marche * Part_Marche) * 10000 > 2500 THEN 'Concentration élevée'
           WHEN SUM(Part_Marche * Part_Marche) * 10000 > 1500 THEN 'Concentration modérée'
           ELSE 'Concentration faible'
       END AS Niveau_Concentration,
       (SELECT SUM(Part_Marche) FROM parts_marche WHERE Rang <= 5) * 100 AS Top5_Part_Pct
FROM parts_marche;
-- Exemple de résultat : Indice de concentration géographique des ventes

-- ============================================================================
-- REQUÊTE 14 : Analyse du panier moyen par décile d'âge et genre
-- Question métier : Comment le panier moyen varie-t-il selon l'âge et le sexe ?
-- Compétence : CTE + NTILE + agrégats groupés
-- ============================================================================
WITH ventes_client AS (
    SELECT v.ID_Vente, v.ID_Client, v.Montant_Total,
           c.Age, c.Sexe
    FROM ventes v
    JOIN clients c ON v.ID_Client = c.ID_Client
),
deciles_age AS (
    SELECT ID_Client, Age, Sexe,
           NTILE(10) OVER (ORDER BY Age) AS Decile_Age
    FROM clients
    WHERE Age IS NOT NULL
)
SELECT d.Decile_Age,
       MIN(d.Age) AS Age_Min,
       MAX(d.Age) AS Age_Max,
       d.Sexe,
       COUNT(v.ID_Vente) AS Nombre_Ventes,
       ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA,
       SUM(v.Montant_Total) AS CA_Total_FCFA
FROM deciles_age d
JOIN ventes_client v ON d.ID_Client = v.ID_Client
GROUP BY d.Decile_Age, d.Sexe
ORDER BY d.Decile_Age, d.Sexe;
-- Exemple de résultat : Panier moyen par décile d'âge et sexe

-- ============================================================================
-- REQUÊTE 15 : Tableau de bord synthétique des KPI de vente
-- Question métier : Quels sont les KPI clés des ventes pour le management ?
-- Compétence : CTE multiples + agrégats avancés
-- ============================================================================
WITH kpi_ventes AS (
    SELECT
        COUNT(DISTINCT ID_Vente) AS Total_Ventes,
        SUM(Montant_Total) AS CA_Total_FCFA,
        COUNT(DISTINCT ID_Client) AS Nb_Clients_Actifs,
        COUNT(DISTINCT ID_Commercial) AS Nb_Commerciaux_Actifs,
        AVG(Montant_Total) AS Panier_Moyen_FCFA,
        AVG(Remise_Pct) AS Remise_Moyenne_Pct
    FROM ventes
),
kpi_periode_precedente AS (
    SELECT
        SUM(Montant_Total) AS CA_Precedent_FCFA
    FROM ventes
    WHERE Date_Vente BETWEEN DATE_SUB(DATE_SUB(CURDATE(), INTERVAL DAY(CURDATE())-1 DAY), INTERVAL 1 MONTH)
                         AND DATE_SUB(CURDATE(), INTERVAL DAY(CURDATE()) DAY)
)
SELECT
    k.Total_Ventes,
    k.CA_Total_FCFA,
    k.Nb_Clients_Actifs,
    k.Nb_Commerciaux_Actifs,
    ROUND(k.Panier_Moyen_FCFA) AS Panier_Moyen_FCFA,
    ROUND(k.Remise_Moyenne_Pct, 2) AS Remise_Moyenne_Pct,
    ROUND(k.CA_Total_FCFA / NULLIF(k.Nb_Clients_Actifs, 0)) AS CA_Par_Client_FCFA,
    ROUND(k.CA_Total_FCFA / NULLIF(k.Nb_Commerciaux_Actifs, 0)) AS CA_Par_Commercial_FCFA,
    p.CA_Precedent_FCFA,
    ROUND((k.CA_Total_FCFA - p.CA_Precedent_FCFA) * 100.0
          / NULLIF(p.CA_Precedent_FCFA, 0), 2) AS Evolution_CA_Pct
FROM kpi_ventes k
CROSS JOIN kpi_periode_precedente p;
-- Exemple de résultat : Tableau de bord KPI avec comparaison période précédente
