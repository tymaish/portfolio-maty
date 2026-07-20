-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 3 : ANALYSE CLIENTS
-- ============================================================================
-- Fichier : requetes_intermediaire.sql
-- Description : 15 requêtes SQL de niveau intermédiaire - Module Analyse Clients
-- Compétences : JOINs, sous-requêtes, CASE, agrégats avancés
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- ============================================================================
-- REQUÊTE 1 : Détail des transactions avec segmentation RFM
-- Question métier : Quelles sont les transactions par segment RFM ?
-- Compétence : JOIN + GROUP BY
-- ============================================================================
SELECT rfm.Segment_RFM,
       COUNT(t.ID_Transaction) AS Nombre_Transactions,
       SUM(t.Montant_Net) AS CA_Total_FCFA,
       ROUND(AVG(t.Montant_Net)) AS Panier_Moyen_FCFA,
       COUNT(DISTINCT t.ID_Client) AS Nombre_Clients
FROM transactions_clients t
JOIN segmentation_rfm rfm ON t.ID_Client = rfm.ID_Client
GROUP BY rfm.Segment_RFM
ORDER BY CA_Total_FCFA DESC;
-- Exemple de résultat : CA par segment RFM

-- ============================================================================
-- REQUÊTE 2 : Analyse des modes de paiement par segment
-- Question métier : Les segments utilisent-ils des modes de paiement différents ?
-- Compétence : JOIN + tableau croisé
-- ============================================================================
SELECT rfm.Segment_RFM,
       COUNT(*) AS Total_Transactions,
       SUM(CASE WHEN t.Mode_Paiement = 'Espèces' THEN 1 ELSE 0 END) AS Nb_Especes,
       SUM(CASE WHEN t.Mode_Paiement = 'Carte' THEN 1 ELSE 0 END) AS Nb_Carte,
       SUM(CASE WHEN t.Mode_Paiement = 'Mobile Money' THEN 1 ELSE 0 END) AS Nb_Mobile,
       ROUND(SUM(CASE WHEN t.Mode_Paiement = 'Carte' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Pct_Carte
FROM transactions_clients t
JOIN segmentation_rfm rfm ON t.ID_Client = rfm.ID_Client
GROUP BY rfm.Segment_RFM
ORDER BY Total_Transactions DESC;
-- Exemple de résultat : Modes de paiement par segment

-- ============================================================================
-- REQUÊTE 3 : Satisfaction client par segment RFM
-- Question métier : La satisfaction varie-t-elle selon le segment ?
-- Compétence : JOIN multiples
-- ============================================================================
SELECT rfm.Segment_RFM,
       COUNT(s.ID_Sondage) AS Nombre_Reponses,
       ROUND(AVG(s.Score_Global), 2) AS Score_Satisfaction_Moyen,
       ROUND(AVG(s.Score_Qualite), 2) AS Score_Qualite_Moyen,
       ROUND(AVG(s.Score_Service), 2) AS Score_Service_Moyen,
       COUNT(CASE WHEN s.NPS_Categorie = 'Promoteur' THEN 1 END) AS Nb_Promoteurs,
       COUNT(CASE WHEN s.NPS_Categorie = 'Détracteur' THEN 1 END) AS Nb_Detracteurs
FROM segmentation_rfm rfm
JOIN satisfaction_client s ON rfm.ID_Client = s.ID_Client
GROUP BY rfm.Segment_RFM
ORDER BY Score_Satisfaction_Moyen DESC;
-- Exemple de résultat : Satisfaction par segment RFM

-- ============================================================================
-- REQUÊTE 4 : Efficacité des campagnes par type
-- Question métier : Quel type de campagne est le plus efficace ?
-- Compétence : GROUP BY + calculs dérivés
-- ============================================================================
SELECT Type_Campagne,
       COUNT(*) AS Nombre_Campagnes,
       SUM(Budget_FCFA) AS Budget_Total_FCFA,
       SUM(Revenu_Genere) AS Revenu_Total_FCFA,
       SUM(Revenu_Genere) - SUM(Budget_FCFA) AS Profit_Net_FCFA,
       ROUND(AVG(Taux_Reponse_Pct), 2) AS Taux_Reponse_Moyen_Pct,
       ROUND(AVG(Taux_Conversion_Pct), 2) AS Taux_Conversion_Moyen_Pct,
       ROUND(AVG(ROI_Pct), 2) AS ROI_Moyen_Pct
FROM campagnes_marketing
GROUP BY Type_Campagne
ORDER BY ROI_Moyen_Pct DESC;
-- Exemple de résultat : Types de campagnes classés par ROI

-- ============================================================================
-- REQUÊTE 5 : Taux de retour par produit
-- Question métier : Quels produits ont le taux de retour le plus élevé ?
-- Compétence : Sous-requête + calcul de taux
-- ============================================================================
SELECT r.ID_Produit,
       COUNT(DISTINCT r.ID_Retour) AS Nombre_Retours,
       SUM(r.Quantite) AS Quantite_Retournee,
       SUM(r.Montant_Remboursement) AS Montant_Remourse_FCFA,
       ROUND(AVG(r.Delai_Traitement_Jours), 1) AS Delai_Moyen_Jours,
       (SELECT COUNT(*) FROM transactions_clients t
        WHERE t.ID_Produit = r.ID_Produit AND t.Type_Transaction = 'Achat') AS Nb_Ventes,
       ROUND(COUNT(DISTINCT r.ID_Retour) * 100.0 / NULLIF(
           (SELECT COUNT(*) FROM transactions_clients t
            WHERE t.ID_Produit = r.ID_Produit AND t.Type_Transaction = 'Achat'), 0), 2) AS Taux_Retour_Pct
FROM retours_produits r
GROUP BY r.ID_Produit
ORDER BY Taux_Retour_Pct DESC
LIMIT 10;
-- Exemple de résultat : Top 10 produits par taux de retour

-- ============================================================================
-- REQUÊTE 6 : Clients ayant effectué des retours ET des achats récents
-- Question métier : Quels clients mécontents continuent d'acheter ?
-- Compétence : INTERSECT logique via JOIN
-- ============================================================================
SELECT DISTINCT r.ID_Client,
       (SELECT COUNT(*) FROM retours_produits r2 WHERE r2.ID_Client = r.ID_Client) AS Nb_Retours,
       (SELECT MAX(Date_Transaction) FROM transactions_clients t
        WHERE t.ID_Client = r.ID_Client AND t.Type_Transaction = 'Achat') AS Dernier_Achat,
       DATEDIFF(CURDATE(), (SELECT MAX(Date_Transaction) FROM transactions_clients t
                            WHERE t.ID_Client = r.ID_Client AND t.Type_Transaction = 'Achat')) AS Jours_Depuis_Achat
FROM retours_produits r
WHERE (SELECT MAX(Date_Transaction) FROM transactions_clients t
       WHERE t.ID_Client = r.ID_Client AND t.Type_Transaction = 'Achat') > r.Date_Retour
ORDER BY Nb_Retours DESC;
-- Exemple de résultat : Clients qui ont continué à acheter malgré des retours

-- ============================================================================
-- REQUÊTE 7 : Analyse du panier moyen par mode de paiement
-- Question métier : Le panier moyen varie-t-il selon le mode de paiement ?
-- Compétence : GROUP BY + AVG + ROUND
-- ============================================================================
SELECT Mode_Paiement,
       COUNT(*) AS Nombre_Transactions,
       ROUND(AVG(Montant_Net)) AS Panier_Moyen_FCFA,
       MIN(Montant_Net) AS Panier_Min_FCFA,
       MAX(Montant_Net) AS Panier_Max_FCFA,
       SUM(Montant_Net) AS CA_Total_FCFA,
       ROUND(STDDEV(Montant_Net)) AS Ecart_Type_Panier_FCFA
FROM transactions_clients
WHERE Type_Transaction = 'Achat' AND Statut_Commande = 'Livrée'
GROUP BY Mode_Paiement
ORDER BY Panier_Moyen_FCFA DESC;
-- Exemple de résultat : Analyse du panier par mode de paiement

-- ============================================================================
-- REQUÊTE 8 : Relation entre score de fidélité et montant des achats
-- Question métier : Les clients fidèles dépensent-ils plus ?
-- Compétence : JOIN + GROUP BY sur scoring
-- ============================================================================
SELECT sc.Niveau_Fidelite,
       COUNT(DISTINCT rfm.ID_Client) AS Nombre_Clients,
       ROUND(AVG(rfm.Montant_Total)) AS CA_Moyen_Client_FCFA,
       ROUND(AVG(rfm.Panier_Moyen)) AS Panier_Moyen_Client_FCFA,
       ROUND(AVG(rfm.Frequence), 1) AS Frequence_Moyenne,
       ROUND(AVG(sc.Score_Global), 2) AS Score_Moyen
FROM scoring_client sc
JOIN segmentation_rfm rfm ON sc.ID_Client = rfm.ID_Client
GROUP BY sc.Niveau_Fidelite
ORDER BY CA_Moyen_Client_FCFA DESC;
-- Exemple de résultat : Corrélation fidélité / dépenses

-- ============================================================================
-- REQUÊTE 9 : Impact des campagnes sur les segments RFM
-- Question métier : Les campagnes ciblent-elles les bons segments ?
-- Compétence : CASE + agrégats conditionnels
-- ============================================================================
SELECT Nom_Campagne, Type_Campagne,
       Nb_Cibles,
       Nb_Reponses,
       ROUND(Nb_Reponses * 100.0 / NULLIF(Nb_Cibles, 0), 2) AS Taux_Reponse_Calc_Pct,
       Nb_Conversions,
       ROUND(Nb_Conversions * 100.0 / NULLIF(Nb_Cibles, 0), 2) AS Taux_Conversion_Calc_Pct,
       Budget_FCFA,
       Revenu_Genere,
       CASE
           WHEN Revenu_Genere > Budget_FCFA THEN 'Rentable'
           ELSE 'Non rentable'
       END AS Statut_Campagne
FROM campagnes_marketing
ORDER BY Revenu_Genere DESC;
-- Exemple de résultat : Analyse de rentabilité de chaque campagne

-- ============================================================================
-- REQUÊTE 10 : Tendance mensuelle des retours
-- Question métier : Les retours augmentent-ils dans le temps ?
-- Compétence : GROUP BY sur date
-- ============================================================================
SELECT DATE_FORMAT(Date_Retour, '%Y-%m') AS Mois,
       COUNT(*) AS Nombre_Retours,
       SUM(Quantite) AS Quantite_Retournee,
       SUM(Montant_Remboursement) AS Montant_Remourse_FCFA,
       ROUND(AVG(Delai_Traitement_Jours), 1) AS Delai_Moyen_Jours,
       COUNT(DISTINCT ID_Client) AS Clients_Concernes
FROM retours_produits
GROUP BY DATE_FORMAT(Date_Retour, '%Y-%m')
ORDER BY Mois;
-- Exemple de résultat : Évolution mensuelle des retours

-- ============================================================================
-- REQUÊTE 11 : Profil des détracteurs NPS
-- Question métier : Que disent nos détracteurs ?
-- Compétence : WHERE + agrégats
-- ============================================================================
SELECT NPS_Categorie,
       COUNT(*) AS Nombre_Reponses,
       ROUND(AVG(Score_Global), 2) AS Score_Global_Moyen,
       ROUND(AVG(Score_Qualite), 2) AS Score_Qualite,
       ROUND(AVG(Score_Prix), 2) AS Score_Prix,
       ROUND(AVG(Score_Service), 2) AS Score_Service,
       ROUND(AVG(Score_Livraison), 2) AS Score_Livraison,
       COUNT(CASE WHEN Recommande = 'Oui' THEN 1 END) AS Recommandent
FROM satisfaction_client
GROUP BY NPS_Categorie
ORDER BY Score_Global_Moyen;
-- Exemple de résultat : Profil détaillé par catégorie NPS

-- ============================================================================
-- REQUÊTE 12 : Comparaison des segments par taux de churn
-- Question métier : Quels segments ont le plus de risque de churn ?
-- Compétence : JOIN + GROUP BY + calculs
-- ============================================================================
SELECT rfm.Segment_RFM,
       COUNT(*) AS Nombre_Clients,
       ROUND(AVG(sc.Prob_Churn) * 100, 2) AS Prob_Churn_Moy_Pct,
       ROUND(AVG(sc.Score_Global), 2) AS Score_Fidelite_Moyen,
       ROUND(AVG(rfm.Recence_Jours), 0) AS Recence_Moy_Jours,
       ROUND(AVG(rfm.Frequence), 1) AS Frequence_Moy,
       SUM(CASE WHEN sc.Prob_Churn > 0.5 THEN 1 ELSE 0 END) AS Clients_Haut_Risque,
       ROUND(SUM(CASE WHEN sc.Prob_Churn > 0.5 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Pct_Haut_Risque
FROM segmentation_rfm rfm
JOIN scoring_client sc ON rfm.ID_Client = sc.ID_Client
GROUP BY rfm.Segment_RFM
ORDER BY Prob_Churn_Moy_Pct DESC;
-- Exemple de résultat : Risque de churn par segment

-- ============================================================================
-- REQUÊTE 13 : Valeur vie client par segment (CLV simplifié)
-- Question métier : Quelle est la valeur vie estimée par segment ?
-- Compétence : Calculs dérivés multi-niveaux
-- ============================================================================
SELECT rfm.Segment_RFM,
       COUNT(*) AS Nombre_Clients,
       ROUND(AVG(rfm.Panier_Moyen)) AS Panier_Moyen_FCFA,
       ROUND(AVG(rfm.Frequence), 1) AS Frequence_Moy_Achats,
       ROUND(AVG(rfm.Montant_Total)) AS CA_Moyen_Client_FCFA,
       ROUND(AVG(rfm.Montant_Total) * (1 - AVG(sc.Prob_Churn)), 0) AS CLV_Estimee_FCFA,
       ROUND(AVG(rfm.Montant_Total) * (1 - AVG(sc.Prob_Churn)) * COUNT(*), 0) AS Valeur_Totale_Segment_FCFA
FROM segmentation_rfm rfm
JOIN scoring_client sc ON rfm.ID_Client = sc.ID_Client
GROUP BY rfm.Segment_RFM
ORDER BY CLV_Estimee_FCFA DESC;
-- Exemple de résultat : Valeur vie client par segment

-- ============================================================================
-- REQUÊTE 14 : Analyse des motifs de retour par satisfaction
-- Question métier : Y a-t-il un lien entre satisfaction et retours ?
-- Compétence : Sous-requête corrélée
-- ============================================================================
SELECT r.Motif,
       COUNT(DISTINCT r.ID_Client) AS Clients_Avec_Retour,
       (SELECT ROUND(AVG(s.Score_Global), 2)
        FROM satisfaction_client s
        WHERE s.ID_Client IN (SELECT DISTINCT r2.ID_Client FROM retours_produits r2 WHERE r2.Motif = r.Motif)
       ) AS Score_Satisfaction_Moyen,
       SUM(r.Montant_Remboursement) AS Cout_Total_FCFA
FROM retours_produits r
GROUP BY r.Motif
ORDER BY Cout_Total_FCFA DESC;
-- Exemple de résultat : Motifs de retour avec satisfaction associée

-- ============================================================================
-- REQUÊTE 15 : Efficacité des campagnes par trimestre
-- Question métier : Comment évolue l'efficacité marketing au fil du temps ?
-- Compétence : GROUP BY sur expression de date
-- ============================================================================
SELECT YEAR(Date_Debut) AS Annee,
       QUARTER(Date_Debut) AS Trimestre,
       COUNT(*) AS Nombre_Campagnes,
       SUM(Budget_FCFA) AS Budget_Trimestriel_FCFA,
       SUM(Revenu_Genere) AS Revenu_Trimestriel_FCFA,
       ROUND(AVG(Taux_Conversion_Pct), 2) AS Taux_Conversion_Moyen_Pct,
       ROUND(AVG(ROI_Pct), 2) AS ROI_Moyen_Pct,
       ROUND(SUM(Revenu_Genere) * 100.0 / NULLIF(SUM(Budget_FCFA), 0), 2) AS ROI_Global_Pct
FROM campagnes_marketing
GROUP BY YEAR(Date_Debut), QUARTER(Date_Debut)
ORDER BY Annee, Trimestre;
-- Exemple de résultat : Efficacité marketing trimestrielle
