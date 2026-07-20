-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 1 : ANALYSE DES VENTES
-- ============================================================================
-- Fichier : requetes_intermediaire.sql
-- Description : 15 requêtes SQL de niveau intermédiaire
-- Compétences : JOINs, sous-requêtes, CASE, agrégats avancés, DISTINCT
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- ============================================================================
-- REQUÊTE 1 : Détail complet des ventes avec noms client et produit
-- Question métier : Quel est le détail de chaque vente avec les informations client et produit ?
-- Compétence : JOIN multiples (3 tables)
-- ============================================================================
SELECT v.ID_Vente, v.Date_Vente,
       CONCAT(c.Prenom, ' ', c.Nom) AS Nom_Client,
       c.Ville AS Ville_Client,
       p.Nom_Produit, p.Categorie,
       v.Quantite, v.Prix_Unitaire, v.Remise_Pct,
       v.Montant_Total, v.Canal
FROM ventes v
JOIN clients c ON v.ID_Client = c.ID_Client
JOIN produits p ON v.ID_Produit = p.ID_Produit
ORDER BY v.Date_Vente DESC, v.Montant_Total DESC;
-- Exemple de résultat : Détail complet de chaque vente

-- ============================================================================
-- REQUÊTE 2 : Performance des commerciaux (CA et nombre de ventes)
-- Question métier : Quel est le chiffre d'affaires généré par chaque commercial ?
-- Compétence : JOIN + GROUP BY + agrégats
-- ============================================================================
SELECT e.ID_Employe,
       CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Commercial,
       e.Service, e.Ville,
       COUNT(v.ID_Vente) AS Nombre_Ventes,
       SUM(v.Montant_Total) AS CA_Total_FCFA,
       ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA,
       ROUND(AVG(v.Remise_Pct), 2) AS Remise_Moyenne_Pct
FROM employes e
JOIN ventes v ON e.ID_Employe = v.ID_Commercial
GROUP BY e.ID_Employe, e.Prenom, e.Nom, e.Service, e.Ville
ORDER BY CA_Total_FCFA DESC;
-- Exemple de résultat : Commerciaux classés par CA décroissant

-- ============================================================================
-- REQUÊTE 3 : Marge bénéficiaire par catégorie de produit
-- Question métier : Quelle est la marge bénéficiaire par catégorie ?
-- Compétence : JOIN + calculs dérivés
-- ============================================================================
SELECT p.Categorie,
       COUNT(*) AS Nombre_Ventes,
       SUM(v.Quantite * p.Cout_Unitaire) AS Cout_Total_FCFA,
       SUM(v.Montant_Total) AS CA_Total_FCFA,
       SUM(v.Montant_Total) - SUM(v.Quantite * p.Cout_Unitaire) AS Marge_Brute_FCFA,
       ROUND((SUM(v.Montant_Total) - SUM(v.Quantite * p.Cout_Unitaire)) * 100.0
             / NULLIF(SUM(v.Montant_Total), 0), 2) AS Taux_Marge_Pct
FROM ventes v
JOIN produits p ON v.ID_Produit = p.ID_Produit
GROUP BY p.Categorie
ORDER BY Taux_Marge_Pct DESC;
-- Exemple de résultat : Catégories avec marge brute et taux de marge

-- ============================================================================
-- REQUÊTE 4 : Clients ayant dépensé plus de 5 millions FCFA
-- Question métier : Quels sont nos meilleurs clients (dépenses > 5M FCFA) ?
-- Compétence : Sous-requête avec HAVING
-- ============================================================================
SELECT c.ID_Client,
       CONCAT(c.Prenom, ' ', c.Nom) AS Nom_Client,
       c.Segment, c.Ville, c.Pays,
       resume.Nombre_Ventes,
       resume.CA_Total_FCFA
FROM clients c
JOIN (
    SELECT ID_Client,
           COUNT(*) AS Nombre_Ventes,
           SUM(Montant_Total) AS CA_Total_FCFA
    FROM ventes
    GROUP BY ID_Client
    HAVING CA_Total_FCFA > 5000000
) resume ON c.ID_Client = resume.ID_Client
ORDER BY resume.CA_Total_FCFA DESC;
-- Exemple de résultat : Clients les plus dépensiers avec détail

-- ============================================================================
-- REQUÊTE 5 : Comparaison des ventes en ligne vs en magasin par mois
-- Question métier : Comment évoluent les ventes en ligne vs magasin ?
-- Compétence : CASE conditionnel + GROUP BY
-- ============================================================================
SELECT DATE_FORMAT(Date_Vente, '%Y-%m') AS Mois,
       SUM(CASE WHEN Canal = 'En ligne' THEN Montant_Total ELSE 0 END) AS CA_En_Ligne_FCFA,
       SUM(CASE WHEN Canal = 'Magasin' THEN Montant_Total ELSE 0 END) AS CA_Magasin_FCFA,
       SUM(Montant_Total) AS CA_Total_FCFA,
       ROUND(SUM(CASE WHEN Canal = 'En ligne' THEN Montant_Total ELSE 0 END) * 100.0
             / NULLIF(SUM(Montant_Total), 0), 2) AS Part_En_Ligne_Pct
FROM ventes
GROUP BY DATE_FORMAT(Date_Vente, '%Y-%m')
ORDER BY Mois;
-- Exemple de résultat : CA mensuel avec comparaison canal en ligne / magasin

-- ============================================================================
-- REQUÊTE 6 : Produits jamais vendus
-- Question métier : Quels produits du catalogue n'ont jamais été vendus ?
-- Compétence : LEFT JOIN + IS NULL
-- ============================================================================
SELECT p.ID_Produit, p.Nom_Produit, p.Categorie, p.Prix_Unitaire, p.Marque
FROM produits p
LEFT JOIN ventes v ON p.ID_Produit = v.ID_Produit
WHERE v.ID_Vente IS NULL
ORDER BY p.Categorie, p.Nom_Produit;
-- Exemple de résultat : Liste des produits sans aucune vente (invendus)

-- ============================================================================
-- REQUÊTE 7 : Évolution mensuelle du chiffre d'affaires par pays
-- Question métier : Comment évolue le CA mensuel par pays ?
-- Compétence : GROUP BY multi-niveaux
-- ============================================================================
SELECT Pays,
       DATE_FORMAT(Date_Vente, '%Y-%m') AS Mois,
       COUNT(*) AS Nombre_Ventes,
       SUM(Montant_Total) AS CA_Mensuel_FCFA,
       SUM(Montant_Total) - LAG(SUM(Montant_Total))
           OVER (PARTITION BY Pays ORDER BY DATE_FORMAT(Date_Vente, '%Y-%m')) AS Variation_FCFA
FROM ventes
GROUP BY Pays, DATE_FORMAT(Date_Vente, '%Y-%m')
ORDER BY Pays, Mois;
-- Exemple de résultat : CA mensuel par pays avec variation

-- ============================================================================
-- REQUÊTE 8 : Top 5 des villes par chiffre d'affaires
-- Question métier : Quelles sont les 5 villes qui génèrent le plus de CA ?
-- Compétence : Sous-requête dans le FROM + LIMIT
-- ============================================================================
SELECT c.Ville, c.Pays,
       COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
       COUNT(DISTINCT v.ID_Client) AS Nombre_Clients,
       SUM(v.Montant_Total) AS CA_Total_FCFA,
       ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA
FROM ventes v
JOIN clients c ON v.ID_Client = c.ID_Client
GROUP BY c.Ville, c.Pays
ORDER BY CA_Total_FCFA DESC
LIMIT 5;
-- Exemple de résultat : Top 5 des villes les plus rentables

-- ============================================================================
-- REQUÊTE 9 : Analyse des remises par catégorie
-- Question métier : Quelles catégories reçoivent les remises les plus élevées ?
-- Compétence : JOIN + GROUP BY + AVG
-- ============================================================================
SELECT p.Categorie,
       COUNT(*) AS Nombre_Ventes_Avec_Remise,
       ROUND(AVG(v.Remise_Pct), 2) AS Remise_Moyenne_Pct,
       MAX(v.Remise_Pct) AS Remise_Max_Pct,
       SUM(v.Montant_Total * v.Remise_Pct / 100) AS Montant_Remise_Total_FCFA,
       ROUND(SUM(v.Montant_Total * v.Remise_Pct / 100) * 100.0
             / NULLIF(SUM(v.Montant_Total), 0), 2) AS Taux_Remise_Global_Pct
FROM ventes v
JOIN produits p ON v.ID_Produit = p.ID_Produit
WHERE v.Remise_Pct > 0
GROUP BY p.Categorie
ORDER BY Remise_Moyenne_Pct DESC;
-- Exemple de résultat : Catégories avec analyse détaillée des remises

-- ============================================================================
-- REQUÊTE 10 : CA par segment client avec part de marché
-- Question métier : Quelle est la répartition du CA par segment client ?
-- Compétence : Sous-requête corrélée pour le pourcentage
-- ============================================================================
SELECT c.Segment,
       COUNT(DISTINCT v.ID_Client) AS Nb_Clients_Actifs,
       SUM(v.Montant_Total) AS CA_Segment_FCFA,
       ROUND(SUM(v.Montant_Total) * 100.0
             / (SELECT SUM(Montant_Total) FROM ventes), 2) AS Part_CA_Pct,
       ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA
FROM ventes v
JOIN clients c ON v.ID_Client = c.ID_Client
GROUP BY c.Segment
ORDER BY CA_Segment_FCFA DESC;
-- Exemple de résultat : Segments classés par contribution au CA

-- ============================================================================
-- REQUÊTE 11 : Performance mensuelle vs objectif (sous-requête)
-- Question métier : Quels mois dépassent le CA moyen mensuel ?
-- Compétence : Sous-requête scalaire dans HAVING
-- ============================================================================
SELECT DATE_FORMAT(Date_Vente, '%Y-%m') AS Mois,
       SUM(Montant_Total) AS CA_Mensuel_FCFA,
       COUNT(*) AS Nombre_Ventes,
       ROUND(AVG(Montant_Total)) AS Panier_Moyen_FCFA
FROM ventes
GROUP BY DATE_FORMAT(Date_Vente, '%Y-%m')
HAVING CA_Mensuel_FCFA > (SELECT AVG(CA_Mois) FROM (
    SELECT SUM(Montant_Total) AS CA_Mois
    FROM ventes
    GROUP BY DATE_FORMAT(Date_Vente, '%Y-%m')
) AS moy)
ORDER BY CA_Mensuel_FCFA DESC;
-- Exemple de résultat : Mois dont le CA dépasse la moyenne mensuelle

-- ============================================================================
-- REQUÊTE 12 : Analyse croisée catégorie x canal de vente
-- Question métier : Comment se répartissent les ventes par catégorie et canal ?
-- Compétence : CASE + agrégats conditionnels (tableau croisé)
-- ============================================================================
SELECT p.Categorie,
       COUNT(*) AS Total_Ventes,
       SUM(CASE WHEN v.Canal = 'Magasin' THEN v.Montant_Total ELSE 0 END) AS CA_Magasin_FCFA,
       SUM(CASE WHEN v.Canal = 'En ligne' THEN v.Montant_Total ELSE 0 END) AS CA_En_Ligne_FCFA,
       SUM(CASE WHEN v.Canal = 'Téléphone' THEN v.Montant_Total ELSE 0 END) AS CA_Telephone_FCFA,
       SUM(v.Montant_Total) AS CA_Total_FCFA
FROM ventes v
JOIN produits p ON v.ID_Produit = p.ID_Produit
GROUP BY p.Categorie
ORDER BY CA_Total_FCFA DESC;
-- Exemple de résultat : Tableau croisé catégorie x canal

-- ============================================================================
-- REQUÊTE 13 : Clients avec ventes au-dessus de la moyenne de leur segment
-- Question métier : Quels clients dépensent plus que la moyenne de leur segment ?
-- Compétence : Sous-requête corrélée
-- ============================================================================
SELECT c.ID_Client,
       CONCAT(c.Prenom, ' ', c.Nom) AS Nom_Client,
       c.Segment,
       resume.CA_Client_FCFA,
       moy.CA_Moyen_Segment_FCFA,
       ROUND((resume.CA_Client_FCFA - moy.CA_Moyen_Segment_FCFA) * 100.0
             / NULLIF(moy.CA_Moyen_Segment_FCFA, 0), 2) AS Ecart_Pct
FROM clients c
JOIN (
    SELECT ID_Client, SUM(Montant_Total) AS CA_Client_FCFA
    FROM ventes
    GROUP BY ID_Client
) resume ON c.ID_Client = resume.ID_Client
JOIN (
    SELECT c2.Segment, AVG(ca.CA_Client) AS CA_Moyen_Segment_FCFA
    FROM clients c2
    JOIN (SELECT ID_Client, SUM(Montant_Total) AS CA_Client FROM ventes GROUP BY ID_Client) ca
        ON c2.ID_Client = ca.ID_Client
    GROUP BY c2.Segment
) moy ON c.Segment = moy.Segment
WHERE resume.CA_Client_FCFA > moy.CA_Moyen_Segment_FCFA
ORDER BY Ecart_Pct DESC;
-- Exemple de résultat : Clients performants au sein de leur segment

-- ============================================================================
-- REQUÊTE 14 : Analyse de l'impact des remises sur le volume de ventes
-- Question métier : Les remises augmentent-elles réellement le volume des ventes ?
-- Compétence : CASE pour discrétisation + GROUP BY
-- ============================================================================
SELECT
    CASE
        WHEN Remise_Pct = 0 THEN 'Aucune remise'
        WHEN Remise_Pct BETWEEN 0.01 AND 5 THEN 'Remise faible (1-5%)'
        WHEN Remise_Pct BETWEEN 5.01 AND 10 THEN 'Remise moyenne (5-10%)'
        WHEN Remise_Pct BETWEEN 10.01 AND 20 THEN 'Remise forte (10-20%)'
        WHEN Remise_Pct > 20 THEN 'Remise très forte (>20%)'
    END AS Niveau_Remise,
    COUNT(*) AS Nombre_Ventes,
    ROUND(AVG(Quantite), 1) AS Quantite_Moyenne,
    ROUND(AVG(Montant_Total)) AS Panier_Moyen_FCFA,
    SUM(Montant_Total) AS CA_Total_FCFA
FROM ventes
GROUP BY Niveau_Remise
ORDER BY CA_Total_FCFA DESC;
-- Exemple de résultat : Impact des niveaux de remise sur les volumes

-- ============================================================================
-- REQUÊTE 15 : Rang des commerciaux par CA avec gestion des ex-aequo
-- Question métier : Quel est le classement des commerciaux par CA ?
-- Compétence : Sous-requête pour calcul du rang
-- ============================================================================
SELECT e.ID_Employe,
       CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Commercial,
       e.Ville,
       SUM(v.Montant_Total) AS CA_Total_FCFA,
       COUNT(v.ID_Vente) AS Nombre_Ventes,
       RANK() OVER (ORDER BY SUM(v.Montant_Total) DESC) AS Rang_CA
FROM employes e
JOIN ventes v ON e.ID_Employe = v.ID_Commercial
GROUP BY e.ID_Employe, e.Prenom, e.Nom, e.Ville
ORDER BY Rang_CA;
-- Exemple de résultat : Classement des commerciaux avec rang et CA
