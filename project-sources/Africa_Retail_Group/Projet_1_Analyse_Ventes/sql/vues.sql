-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 1 : ANALYSE DES VENTES
-- ============================================================================
-- Fichier : vues.sql
-- Description : 10 vues utiles pour le reporting des ventes
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- Suppression des vues existantes
DROP VIEW IF EXISTS v_ca_mensuel;
DROP VIEW IF EXISTS v_ca_par_categorie;
DROP VIEW IF EXISTS v_top_clients;
DROP VIEW IF EXISTS v_performance_commerciaux;
DROP VIEW IF EXISTS v_ventes_par_canal;
DROP VIEW IF EXISTS v_marge_par_produit;
DROP VIEW IF EXISTS v_ca_par_region;
DROP VIEW IF EXISTS v_analyse_remises;
DROP VIEW IF EXISTS v_clients_par_segment;
DROP VIEW IF EXISTS v_tableau_bord_ventes;

-- ============================================================================
-- VUE 1 : Chiffre d'affaires mensuel global
-- Description : Vue synthétique du CA par mois avec indicateurs clés
-- ============================================================================
CREATE VIEW v_ca_mensuel AS
SELECT
    DATE_FORMAT(v.Date_Vente, '%Y-%m') AS Mois,
    YEAR(v.Date_Vente) AS Annee,
    MONTH(v.Date_Vente) AS Mois_Num,
    COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
    COUNT(DISTINCT v.ID_Client) AS Nombre_Clients_Actifs,
    SUM(v.Montant_Total) AS CA_Mensuel_FCFA,
    ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA,
    SUM(v.Quantite) AS Quantite_Totale_Vendue
FROM ventes v
GROUP BY DATE_FORMAT(v.Date_Vente, '%Y-%m'), YEAR(v.Date_Vente), MONTH(v.Date_Vente)
ORDER BY Mois;
-- Utilisation : SELECT * FROM v_ca_mensuel WHERE Annee = 2024;

-- ============================================================================
-- VUE 2 : Chiffre d'affaires par catégorie de produit
-- Description : Vue d'analyse du CA et de la marge par catégorie
-- ============================================================================
CREATE VIEW v_ca_par_categorie AS
SELECT
    p.Categorie,
    COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
    SUM(v.Quantite) AS Quantite_Vendue,
    SUM(v.Montant_Total) AS CA_Categorie_FCFA,
    SUM(v.Quantite * p.Cout_Unitaire) AS Cout_Total_FCFA,
    SUM(v.Montant_Total) - SUM(v.Quantite * p.Cout_Unitaire) AS Marge_Brute_FCFA,
    ROUND((SUM(v.Montant_Total) - SUM(v.Quantite * p.Cout_Unitaire)) * 100.0
          / NULLIF(SUM(v.Montant_Total), 0), 2) AS Taux_Marge_Pct,
    ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA
FROM ventes v
JOIN produits p ON v.ID_Produit = p.ID_Produit
GROUP BY p.Categorie
ORDER BY CA_Categorie_FCFA DESC;
-- Utilisation : SELECT * FROM v_ca_par_categorie WHERE Taux_Marge_Pct > 30;

-- ============================================================================
-- VUE 3 : Top clients par chiffre d'affaires
-- Description : Vue des meilleurs clients avec détails d'achat
-- ============================================================================
CREATE VIEW v_top_clients AS
SELECT
    c.ID_Client,
    CONCAT(c.Prenom, ' ', c.Nom) AS Nom_Complet,
    c.Segment,
    c.Ville,
    c.Pays,
    c.Date_Inscription,
    COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
    SUM(v.Montant_Total) AS CA_Total_FCFA,
    ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA,
    MAX(v.Date_Vente) AS Derniere_Vente,
    MIN(v.Date_Vente) AS Premiere_Vente,
    DATEDIFF(MAX(v.Date_Vente), MIN(v.Date_Vente)) AS Anciennete_Jours
FROM clients c
JOIN ventes v ON c.ID_Client = v.ID_Client
GROUP BY c.ID_Client, c.Prenom, c.Nom, c.Segment, c.Ville, c.Pays, c.Date_Inscription
ORDER BY CA_Total_FCFA DESC;
-- Utilisation : SELECT * FROM v_top_clients LIMIT 20;

-- ============================================================================
-- VUE 4 : Performance des commerciaux
-- Description : Vue d'évaluation des performances commerciales
-- ============================================================================
CREATE VIEW v_performance_commerciaux AS
SELECT
    e.ID_Employe,
    CONCAT(e.Prenom, ' ', e.Nom) AS Nom_Commercial,
    e.Service,
    e.Poste,
    e.Ville,
    e.Salaire_Base,
    COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
    SUM(v.Montant_Total) AS CA_Total_FCFA,
    ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA,
    COUNT(DISTINCT v.ID_Client) AS Nb_Clients_Prospectes,
    ROUND(AVG(v.Remise_Pct), 2) AS Remise_Moyenne_Pct,
    ROUND(SUM(v.Montant_Total) / NULLIF(COUNT(DISTINCT v.ID_Client), 0)) AS CA_Par_Client_FCFA
FROM employes e
JOIN ventes v ON e.ID_Employe = v.ID_Commercial
WHERE e.Statut = 'Actif'
GROUP BY e.ID_Employe, e.Prenom, e.Nom, e.Service, e.Poste, e.Ville, e.Salaire_Base
ORDER BY CA_Total_FCFA DESC;
-- Utilisation : SELECT * FROM v_performance_commerciaux WHERE Service = 'Commercial';

-- ============================================================================
-- VUE 5 : Ventes par canal de distribution
-- Description : Vue analytique des performances par canal
-- ============================================================================
CREATE VIEW v_ventes_par_canal AS
SELECT
    v.Canal,
    DATE_FORMAT(v.Date_Vente, '%Y-%m') AS Mois,
    COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
    COUNT(DISTINCT v.ID_Client) AS Nombre_Clients,
    SUM(v.Montant_Total) AS CA_Canal_FCFA,
    ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA,
    SUM(v.Quantite) AS Quantite_Vendue,
    ROUND(AVG(v.Remise_Pct), 2) AS Remise_Moyenne_Pct,
    SUM(v.Montant_Total * v.Remise_Pct / 100) AS Montant_Remise_FCFA
FROM ventes v
GROUP BY v.Canal, DATE_FORMAT(v.Date_Vente, '%Y-%m')
ORDER BY v.Canal, Mois;
-- Utilisation : SELECT * FROM v_ventes_par_canal WHERE Canal = 'En ligne';

-- ============================================================================
-- VUE 6 : Marge bénéficiaire par produit
-- Description : Vue de la rentabilité détaillée par produit
-- ============================================================================
CREATE VIEW v_marge_par_produit AS
SELECT
    p.ID_Produit,
    p.Nom_Produit,
    p.Categorie,
    p.Sous_Categorie,
    p.Marque,
    p.Prix_Unitaire AS Prix_Catalogue_FCFA,
    p.Cout_Unitaire AS Cout_Achat_FCFA,
    p.Prix_Unitaire - p.Cout_Unitaire AS Marge_Unitaire_FCFA,
    ROUND((p.Prix_Unitaire - p.Cout_Unitaire) * 100.0 / NULLIF(p.Prix_Unitaire, 0), 2) AS Taux_Marge_Unitaire_Pct,
    COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
    SUM(v.Quantite) AS Quantite_Vendue,
    SUM(v.Montant_Total) AS CA_Produit_FCFA,
    SUM(v.Quantite * p.Cout_Unitaire) AS Cout_Total_FCFA,
    SUM(v.Montant_Total) - SUM(v.Quantite * p.Cout_Unitaire) AS Marge_Totale_FCFA
FROM produits p
JOIN ventes v ON p.ID_Produit = v.ID_Produit
GROUP BY p.ID_Produit, p.Nom_Produit, p.Categorie, p.Sous_Categorie,
         p.Marque, p.Prix_Unitaire, p.Cout_Unitaire
ORDER BY Marge_Totale_FCFA DESC;
-- Utilisation : SELECT * FROM v_marge_par_produit WHERE Taux_Marge_Unitaire_Pct < 20;

-- ============================================================================
-- VUE 7 : Chiffre d'affaires par région et pays
-- Description : Vue géographique du chiffre d'affaires
-- ============================================================================
CREATE VIEW v_ca_par_region AS
SELECT
    v.Pays,
    v.Region,
    COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
    COUNT(DISTINCT v.ID_Client) AS Nombre_Clients,
    SUM(v.Montant_Total) AS CA_Total_FCFA,
    ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA,
    SUM(v.Quantite) AS Quantite_Vendue,
    ROUND(AVG(v.Remise_Pct), 2) AS Remise_Moyenne_Pct
FROM ventes v
GROUP BY v.Pays, v.Region
ORDER BY CA_Total_FCFA DESC;
-- Utilisation : SELECT * FROM v_ca_par_region WHERE Pays = 'Côte d\'Ivoire';

-- ============================================================================
-- VUE 8 : Analyse des remises
-- Description : Vue d'analyse détaillée des politiques de remise
-- ============================================================================
CREATE VIEW v_analyse_remises AS
SELECT
    DATE_FORMAT(v.Date_Vente, '%Y-%m') AS Mois,
    v.Canal,
    p.Categorie,
    COUNT(*) AS Nombre_Ventes,
    SUM(CASE WHEN v.Remise_Pct > 0 THEN 1 ELSE 0 END) AS Ventes_Avec_Remise,
    ROUND(SUM(CASE WHEN v.Remise_Pct > 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Taux_Ventes_Remise_Pct,
    ROUND(AVG(v.Remise_Pct), 2) AS Remise_Moyenne_Pct,
    MAX(v.Remise_Pct) AS Remise_Max_Pct,
    SUM(v.Montant_Total) AS CA_Brut_FCFA,
    SUM(ROUND(v.Montant_Total * v.Remise_Pct / 100)) AS Montant_Remise_FCFA,
    SUM(v.Montant_Total) - SUM(ROUND(v.Montant_Total * v.Remise_Pct / 100)) AS CA_Net_Remise_FCFA
FROM ventes v
JOIN produits p ON v.ID_Produit = p.ID_Produit
GROUP BY DATE_FORMAT(v.Date_Vente, '%Y-%m'), v.Canal, p.Categorie
ORDER BY Mois, Canal, Categorie;
-- Utilisation : SELECT * FROM v_analyse_remises WHERE Remise_Moyenne_Pct > 10;

-- ============================================================================
-- VUE 9 : Clients par segment avec KPI
-- Description : Vue de la segmentation client avec indicateurs clés
-- ============================================================================
CREATE VIEW v_clients_par_segment AS
SELECT
    c.Segment,
    c.Pays,
    COUNT(DISTINCT c.ID_Client) AS Nombre_Clients_Total,
    COUNT(DISTINCT v.ID_Client) AS Clients_Actifs,
    ROUND(COUNT(DISTINCT v.ID_Client) * 100.0 / NULLIF(COUNT(DISTINCT c.ID_Client), 0), 2) AS Taux_Activite_Pct,
    COALESCE(SUM(v.Montant_Total), 0) AS CA_Segment_FCFA,
    COALESCE(ROUND(AVG(v.Montant_Total)), 0) AS Panier_Moyen_FCFA,
    COALESCE(COUNT(DISTINCT v.ID_Vente), 0) AS Nombre_Ventes,
    COALESCE(ROUND(SUM(v.Montant_Total) / NULLIF(COUNT(DISTINCT v.ID_Client), 0)), 0) AS CA_Par_Client_FCFA
FROM clients c
LEFT JOIN ventes v ON c.ID_Client = v.ID_Client
GROUP BY c.Segment, c.Pays
ORDER BY CA_Segment_FCFA DESC;
-- Utilisation : SELECT * FROM v_clients_par_segment WHERE Segment = 'Premium';

-- ============================================================================
-- VUE 10 : Tableau de bord synthétique des ventes
-- Description : Vue récapitulative pour le tableau de bord direction
-- ============================================================================
CREATE VIEW v_tableau_bord_ventes AS
SELECT
    YEAR(v.Date_Vente) AS Annee,
    MONTH(v.Date_Vente) AS Mois,
    v.Pays,
    v.Canal,
    COUNT(DISTINCT v.ID_Vente) AS Nombre_Ventes,
    COUNT(DISTINCT v.ID_Client) AS Nombre_Clients,
    COUNT(DISTINCT v.ID_Commercial) AS Nombre_Commerciaux,
    SUM(v.Montant_Total) AS CA_Total_FCFA,
    ROUND(AVG(v.Montant_Total)) AS Panier_Moyen_FCFA,
    SUM(v.Quantite) AS Quantite_Vendue,
    ROUND(AVG(v.Remise_Pct), 2) AS Remise_Moyenne_Pct,
    SUM(CASE WHEN v.Remise_Pct > 0 THEN v.Montant_Total * v.Remise_Pct / 100 ELSE 0 END) AS Montant_Total_Remise_FCFA,
    SUM(v.Montant_Total) - SUM(CASE WHEN v.Remise_Pct > 0 THEN v.Montant_Total * v.Remise_Pct / 100 ELSE 0 END) AS CA_Net_FCFA
FROM ventes v
GROUP BY YEAR(v.Date_Vente), MONTH(v.Date_Vente), v.Pays, v.Canal
ORDER BY Annee DESC, Mois DESC, CA_Total_FCFA DESC;
-- Utilisation : SELECT * FROM v_tableau_bord_ventes WHERE Annee = 2024 AND Pays = 'Sénégal';
