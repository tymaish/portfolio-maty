-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 1 : ANALYSE DES VENTES
-- ============================================================================
-- Fichier : requetes_debutant.sql
-- Description : 15 requêtes SQL de niveau débutant
-- Compétences : SELECT, WHERE, ORDER BY, GROUP BY, HAVING, fonctions d'agrégation
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- ============================================================================
-- REQUÊTE 1 : Liste complète des produits
-- Question métier : Quels sont tous les produits du catalogue ?
-- Résultat attendu : Toutes les colonnes de la table produits
-- ============================================================================
SELECT *
FROM produits;
-- Exemple de résultat :
-- P001 | Téléviseur 55" | Électronique | TV | 350000 | 280000 | Samsung

-- ============================================================================
-- REQUÊTE 2 : Produits d'une catégorie spécifique
-- Question métier : Quels sont les produits de la catégorie "Électronique" ?
-- Compétence : Filtrage avec WHERE
-- ============================================================================
SELECT ID_Produit, Nom_Produit, Prix_Unitaire, Marque
FROM produits
WHERE Categorie = 'Électronique';
-- Exemple de résultat : Liste des produits électroniques avec prix et marque

-- ============================================================================
-- REQUÊTE 3 : Produits avec prix supérieur à un seuil
-- Question métier : Quels produits coûtent plus de 100 000 FCFA ?
-- Compétence : Opérateur de comparaison
-- ============================================================================
SELECT ID_Produit, Nom_Produit, Categorie, Prix_Unitaire
FROM produits
WHERE Prix_Unitaire > 100000
ORDER BY Prix_Unitaire DESC;
-- Exemple de résultat : Produits triés du plus cher au moins cher (> 100 000 FCFA)

-- ============================================================================
-- REQUÊTE 4 : Clients par pays et segment
-- Question métier : Quels sont les clients du Sénégal de segment "Premium" ?
-- Compétence : Combinaison de conditions AND
-- ============================================================================
SELECT ID_Client, Prenom, Nom, Ville, Segment
FROM clients
WHERE Pays = 'Sénégal' AND Segment = 'Premium'
ORDER BY Nom, Prenom;
-- Exemple de résultat : Clients sénégalais premium triés par nom

-- ============================================================================
-- REQUÊTE 5 : Nombre de ventes par canal
-- Question métier : Combien de ventes ont été réalisées par chaque canal ?
-- Compétence : GROUP BY + COUNT
-- ============================================================================
SELECT Canal, COUNT(*) AS Nombre_Ventes
FROM ventes
GROUP BY Canal
ORDER BY Nombre_Ventes DESC;
-- Exemple de résultat :
-- Magasin | 1250
-- En ligne | 890
-- Téléphone | 340

-- ============================================================================
-- REQUÊTE 6 : Chiffre d'affaires total par pays
-- Question métier : Quel est le chiffre d'affaires total par pays ?
-- Compétence : GROUP BY + SUM
-- ============================================================================
SELECT Pays, SUM(Montant_Total) AS CA_Total_FCFA
FROM ventes
GROUP BY Pays
ORDER BY CA_Total_FCFA DESC;
-- Exemple de résultat :
-- Côte d'Ivoire | 1250000000
-- Sénégal | 980000000
-- Cameroun | 750000000

-- ============================================================================
-- REQUÊTE 7 : Panier moyen par canal de vente
-- Question métier : Quel est le montant moyen d'une vente par canal ?
-- Compétence : GROUP BY + AVG
-- ============================================================================
SELECT Canal, AVG(Montant_Total) AS Panier_Moyen_FCFA,
       COUNT(*) AS Nombre_Ventes
FROM ventes
GROUP BY Canal
ORDER BY Panier_Moyen_FCFA DESC;
-- Exemple de résultat : Canal avec le panier moyen le plus élevé en premier

-- ============================================================================
-- REQUÊTE 8 : Ventes d'une période donnée
-- Question métier : Quelles sont les ventes réalisées en janvier 2024 ?
-- Compétence : Filtrage sur date avec BETWEEN
-- ============================================================================
SELECT ID_Vente, Date_Vente, ID_Client, Montant_Total, Canal
FROM ventes
WHERE Date_Vente BETWEEN '2024-01-01' AND '2024-01-31'
ORDER BY Date_Vente, Montant_Total DESC;
-- Exemple de résultat : Ventes de janvier 2024 triées par date

-- ============================================================================
-- REQUÊTE 9 : Top 10 des produits les plus vendus
-- Question métier : Quels sont les 10 produits les plus vendus en quantité ?
-- Compétence : GROUP BY + SUM + ORDER BY + LIMIT
-- ============================================================================
SELECT p.ID_Produit, p.Nom_Produit, p.Categorie,
       SUM(v.Quantite) AS Quantite_Totale,
       SUM(v.Montant_Total) AS CA_Produit_FCFA
FROM ventes v
JOIN produits p ON v.ID_Produit = p.ID_Produit
GROUP BY p.ID_Produit, p.Nom_Produit, p.Categorie
ORDER BY Quantite_Totale DESC
LIMIT 10;
-- Exemple de résultat : Top 10 produits avec quantités et CA associés

-- ============================================================================
-- REQUÊTE 10 : Nombre de clients par segment
-- Question métier : Comment se répartissent les clients par segment ?
-- Compétence : GROUP BY + COUNT sur table clients
-- ============================================================================
SELECT Segment, COUNT(*) AS Nombre_Clients,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM clients), 2) AS Pourcentage
FROM clients
GROUP BY Segment
ORDER BY Nombre_Clients DESC;
-- Exemple de résultat :
-- Standard | 450 | 45.00%
-- Premium | 280 | 28.00%
-- VIP | 150 | 15.00%
-- Nouveau | 120 | 12.00%

-- ============================================================================
-- REQUÊTE 11 : Catégories avec CA supérieur à 50 millions FCFA
-- Question métier : Quelles catégories génèrent plus de 50 millions FCFA ?
-- Compétence : GROUP BY + HAVING
-- ============================================================================
SELECT p.Categorie,
       COUNT(*) AS Nombre_Ventes,
       SUM(v.Montant_Total) AS CA_Total_FCFA
FROM ventes v
JOIN produits p ON v.ID_Produit = p.ID_Produit
GROUP BY p.Categorie
HAVING CA_Total_FCFA > 50000000
ORDER BY CA_Total_FCFA DESC;
-- Exemple de résultat : Catégories dépassant le seuil de 50M FCFA

-- ============================================================================
-- REQUÊTE 12 : Ventes avec remise supérieure à 10%
-- Question métier : Combien de ventes ont bénéficié d'une remise de plus de 10% ?
-- Compétence : WHERE + agrégation
-- ============================================================================
SELECT COUNT(*) AS Nombre_Ventes_Remise,
       AVG(Remise_Pct) AS Remise_Moyenne_Pct,
       MIN(Remise_Pct) AS Remise_Min_Pct,
       MAX(Remise_Pct) AS Remise_Max_Pct,
       SUM(Montant_Total) AS CA_Avec_Remise_FCFA
FROM ventes
WHERE Remise_Pct > 10;
-- Exemple de résultat : Statistiques sur les ventes avec forte remise

-- ============================================================================
-- REQUÊTE 13 : Employés par service avec salaire moyen
-- Question métier : Quel est le salaire moyen par service ?
-- Compétence : GROUP BY + AVG + ROUND
-- ============================================================================
SELECT Service,
       COUNT(*) AS Effectif,
       ROUND(AVG(Salaire_Base)) AS Salaire_Moyen_FCFA,
       ROUND(MIN(Salaire_Base)) AS Salaire_Min_FCFA,
       ROUND(MAX(Salaire_Base)) AS Salaire_Max_FCFA
FROM employes
WHERE Statut = 'Actif'
GROUP BY Service
ORDER BY Salaire_Moyen_FCFA DESC;
-- Exemple de résultat : Services classés par salaire moyen décroissant

-- ============================================================================
-- REQUÊTE 14 : Ventes par région et année
-- Question métier : Quel est le CA annuel par région ?
-- Compétence : GROUP BY sur expressions (YEAR)
-- ============================================================================
SELECT Region,
       YEAR(Date_Vente) AS Annee,
       COUNT(*) AS Nombre_Ventes,
       SUM(Montant_Total) AS CA_Annuel_FCFA
FROM ventes
GROUP BY Region, YEAR(Date_Vente)
ORDER BY Region, Annee;
-- Exemple de résultat : CA par région et par année

-- ============================================================================
-- REQUÊTE 15 : Répartition des clients par tranche d'âge
-- Question métier : Comment se répartissent les clients par tranche d'âge ?
-- Compétence : CASE + GROUP BY
-- ============================================================================
SELECT
    CASE
        WHEN Age < 25 THEN 'Moins de 25 ans'
        WHEN Age BETWEEN 25 AND 34 THEN '25-34 ans'
        WHEN Age BETWEEN 35 AND 44 THEN '35-44 ans'
        WHEN Age BETWEEN 45 AND 54 THEN '45-54 ans'
        WHEN Age >= 55 THEN '55 ans et plus'
        ELSE 'Non renseigné'
    END AS Tranche_Age,
    COUNT(*) AS Nombre_Clients,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM clients), 1) AS Pourcentage
FROM clients
GROUP BY Tranche_Age
ORDER BY Nombre_Clients DESC;
-- Exemple de résultat :
-- 25-34 ans | 350 | 35.0%
-- 35-44 ans | 280 | 28.0%
-- 45-54 ans | 180 | 18.0%
