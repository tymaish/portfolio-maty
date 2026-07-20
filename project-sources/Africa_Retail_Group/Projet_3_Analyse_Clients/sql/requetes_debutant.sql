-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 3 : ANALYSE CLIENTS
-- ============================================================================
-- Fichier : requetes_debutant.sql
-- Description : 15 requêtes SQL de niveau débutant - Module Analyse Clients
-- Compétences : SELECT, WHERE, ORDER BY, GROUP BY, HAVING, fonctions d'agrégation
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- ============================================================================
-- REQUÊTE 1 : Nombre total de transactions
-- Question métier : Combien de transactions avons-nous enregistrées ?
-- ============================================================================
SELECT COUNT(*) AS Nombre_Total_Transactions,
       SUM(Montant_Net) AS Montant_Total_FCFA,
       ROUND(AVG(Montant_Net)) AS Panier_Moyen_FCFA
FROM transactions_clients;
-- Exemple de résultat : 15000 | 3500000000 | 233333

-- ============================================================================
-- REQUÊTE 2 : Transactions par mode de paiement
-- Question métier : Comment se répartissent les transactions par mode de paiement ?
-- Compétence : GROUP BY + COUNT
-- ============================================================================
SELECT Mode_Paiement,
       COUNT(*) AS Nombre_Transactions,
       SUM(Montant_Net) AS Montant_Total_FCFA,
       ROUND(AVG(Montant_Net)) AS Panier_Moyen_FCFA
FROM transactions_clients
GROUP BY Mode_Paiement
ORDER BY Nombre_Transactions DESC;
-- Exemple de résultat : Carte | 6000 | 1500000000 | 250000

-- ============================================================================
-- REQUÊTE 3 : Clients par segment RFM
-- Question métier : Comment se répartissent les clients par segment RFM ?
-- Compétence : GROUP BY + COUNT sur segmentation_rfm
-- ============================================================================
SELECT Segment_RFM,
       COUNT(*) AS Nombre_Clients,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM segmentation_rfm), 2) AS Pourcentage
FROM segmentation_rfm
GROUP BY Segment_RFM
ORDER BY Nombre_Clients DESC;
-- Exemple de résultat : Champions | 250 | 25.0%

-- ============================================================================
-- REQUÊTE 4 : Transactions d'un client spécifique
-- Question métier : Quelles sont les transactions d'un client donné ?
-- Compétence : Filtrage WHERE
-- ============================================================================
SELECT ID_Transaction, Date_Transaction, ID_Produit,
       Type_Transaction, Quantite, Montant_Net, Mode_Paiement, Statut_Commande
FROM transactions_clients
WHERE ID_Client = 'C001'
ORDER BY Date_Transaction DESC;
-- Exemple de résultat : Historique des transactions du client C001

-- ============================================================================
-- REQUÊTE 5 : Clients avec score de fidélité élevé
-- Question métier : Quels sont nos clients les plus fidèles ?
-- Compétence : WHERE + ORDER BY
-- ============================================================================
SELECT ID_Client, Score_Global, Niveau_Fidelite, Prob_Churn
FROM scoring_client
WHERE Niveau_Fidelite = 'Très fidèle'
ORDER BY Score_Global DESC;
-- Exemple de résultat : Clients très fidèles classés par score

-- ============================================================================
-- REQUÊTE 6 : Campagnes marketing par type
-- Question métier : Quels types de campagnes avons-nous réalisés ?
-- Compétence : GROUP BY + agrégats
-- ============================================================================
SELECT Type_Campagne,
       COUNT(*) AS Nombre_Campagnes,
       SUM(Budget_FCFA) AS Budget_Total_FCFA,
       SUM(Nb_Conversions) AS Total_Conversions,
       ROUND(AVG(ROI_Pct), 2) AS ROI_Moyen_Pct
FROM campagnes_marketing
GROUP BY Type_Campagne
ORDER BY ROI_Moyen_Pct DESC;
-- Exemple de résultat : Types de campagnes classés par ROI

-- ============================================================================
-- REQUÊTE 7 : Score NPS (Net Promoter Score)
-- Question métier : Quel est notre score NPS ?
-- Compétence : SUM conditionnel
-- ============================================================================
SELECT
    COUNT(CASE WHEN NPS_Categorie = 'Promoteur' THEN 1 END) AS Nb_Promoteurs,
    COUNT(CASE WHEN NPS_Categorie = 'Passif' THEN 1 END) AS Nb_Passifs,
    COUNT(CASE WHEN NPS_Categorie = 'Détracteur' THEN 1 END) AS Nb_Detracteurs,
    COUNT(*) AS Total_Reponses,
    ROUND((COUNT(CASE WHEN NPS_Categorie = 'Promoteur' THEN 1 END)
         - COUNT(CASE WHEN NPS_Categorie = 'Détracteur' THEN 1 END))
         * 100.0 / COUNT(*), 2) AS NPS_Score
FROM satisfaction_client;
-- Exemple de résultat : NPS = Promoteurs% - Détracteurs%

-- ============================================================================
-- REQUÊTE 8 : Retours par motif
-- Question métier : Quels sont les motifs de retour les plus fréquents ?
-- Compétence : GROUP BY + ORDER BY
-- ============================================================================
SELECT Motif,
       COUNT(*) AS Nombre_Retours,
       SUM(Quantite) AS Quantite_Retournee,
       SUM(Montant_Remboursement) AS Montant_Remourse_FCFA,
       ROUND(AVG(Delai_Traitement_Jours), 1) AS Delai_Moyen_Traitement_Jours
FROM retours_produits
GROUP BY Motif
ORDER BY Nombre_Retours DESC;
-- Exemple de résultat : Défectueux | 150 | 200 | 25000000 | 5.2

-- ============================================================================
-- REQUÊTE 9 : Transactions par statut de commande
-- Question métier : Quelle est la répartition des statuts de commande ?
-- Compétence : GROUP BY + pourcentage
-- ============================================================================
SELECT Statut_Commande,
       COUNT(*) AS Nombre_Commandes,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM transactions_clients), 2) AS Pourcentage,
       SUM(Montant_Net) AS Montant_Total_FCFA
FROM transactions_clients
GROUP BY Statut_Commande
ORDER BY Nombre_Commandes DESC;
-- Exemple de résultat : Livrée | 12000 | 80.0% | 2800000000

-- ============================================================================
-- REQUÊTE 10 : Top 10 des clients par montant total d'achat
-- Question métier : Qui sont nos 10 meilleurs clients en valeur ?
-- Compétence : GROUP BY + ORDER BY + LIMIT
-- ============================================================================
SELECT rfm.ID_Client, rfm.Segment_RFM,
       rfm.Frequence, rfm.Montant_Total, rfm.Panier_Moyen,
       rfm.Recence_Jours, rfm.Score_RFM
FROM segmentation_rfm rfm
ORDER BY rfm.Montant_Total DESC
LIMIT 10;
-- Exemple de résultat : Top 10 clients par CA

-- ============================================================================
-- REQUÊTE 11 : Score de satisfaction moyen par canal de sondage
-- Question métier : Comment varie la satisfaction selon le canal de sondage ?
-- Compétence : GROUP BY + AVG
-- ============================================================================
SELECT Canal_Sondage,
       COUNT(*) AS Nombre_Reponses,
       ROUND(AVG(Score_Global), 2) AS Score_Moyen_Global,
       ROUND(AVG(Score_Qualite), 2) AS Score_Moyen_Qualite,
       ROUND(AVG(Score_Prix), 2) AS Score_Moyen_Prix,
       ROUND(AVG(Score_Service), 2) AS Score_Moyen_Service,
       ROUND(AVG(Score_Livraison), 2) AS Score_Moyen_Livraison
FROM satisfaction_client
GROUP BY Canal_Sondage
ORDER BY Score_Moyen_Global DESC;
-- Exemple de résultat : Satisfaction par canal d'enquête

-- ============================================================================
-- REQUÊTE 12 : Campagnes avec ROI positif
-- Question métier : Quelles campagnes ont généré un ROI positif ?
-- Compétence : WHERE + ORDER BY
-- ============================================================================
SELECT ID_Campagne, Nom_Campagne, Type_Campagne,
       Budget_FCFA, Revenu_Genere,
       Taux_Reponse_Pct, Taux_Conversion_Pct, ROI_Pct
FROM campagnes_marketing
WHERE ROI_Pct > 0
ORDER BY ROI_Pct DESC;
-- Exemple de résultat : Campagnes rentables classées par ROI

-- ============================================================================
-- REQUÊTE 13 : Clients à risque de churn
-- Question métier : Combien de clients ont une probabilité de churn élevée ?
-- Compétence : WHERE + COUNT
-- ============================================================================
SELECT Niveau_Fidelite,
       COUNT(*) AS Nombre_Clients,
       ROUND(AVG(Prob_Churn) * 100, 2) AS Prob_Churn_Moyenne_Pct,
       ROUND(AVG(Score_Global), 2) AS Score_Moyen
FROM scoring_client
GROUP BY Niveau_Fidelite
ORDER BY Prob_Churn_Moyenne_Pct DESC;
-- Exemple de résultat : Segments par risque de churn

-- ============================================================================
-- REQUÊTE 14 : Transactions du mois en cours
-- Question métier : Combien de transactions ce mois-ci ?
-- Compétence : Filtrage de date
-- ============================================================================
SELECT COUNT(*) AS Nombre_Transactions_Mois,
       SUM(Montant_Net) AS CA_Mois_FCFA,
       COUNT(DISTINCT ID_Client) AS Clients_Actifs_Mois,
       ROUND(AVG(Montant_Net)) AS Panier_Moyen_Mois_FCFA
FROM transactions_clients
WHERE DATE_FORMAT(Date_Transaction, '%Y-%m') = DATE_FORMAT(CURDATE(), '%Y-%m');
-- Exemple de résultat : KPI du mois en cours

-- ============================================================================
-- REQUÊTE 15 : Répartition des retours par statut
-- Question métier : Quel est le taux de résolution des retours ?
-- Compétence : GROUP BY + CASE
-- ============================================================================
SELECT Statut,
       COUNT(*) AS Nombre_Retours,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM retours_produits), 2) AS Pourcentage,
       ROUND(AVG(Delai_Traitement_Jours), 1) AS Delai_Moyen_Jours,
       SUM(Montant_Remboursement) AS Total_Remourse_FCFA
FROM retours_produits
GROUP BY Statut
ORDER BY Nombre_Retours DESC;
-- Exemple de résultat : Remboursé | 800 | 80.0% | 4.5 | 50000000
