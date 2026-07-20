-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 3 : ANALYSE CLIENTS
-- ============================================================================
-- Fichier : requetes_avance.sql
-- Description : 15 requêtes SQL de niveau avancé - Module Analyse Clients
-- Compétences : CTE, fonctions de fenêtre, analyse RFM avancée, scoring, prédiction
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- ============================================================================
-- REQUÊTE 1 : Recalcul dynamique de la segmentation RFM
-- Question métier : Quelle serait la segmentation RFM si on la recalculait aujourd'hui ?
-- Compétence : CTE + NTILE + classement
-- ============================================================================
WITH rfm_brut AS (
    SELECT ID_Client,
           DATEDIFF(CURDATE(), MAX(Date_Transaction)) AS Recence_Jours,
           COUNT(DISTINCT ID_Transaction) AS Frequence,
           SUM(Montant_Net) AS Montant_Total_FCFA
    FROM transactions_clients
    WHERE Type_Transaction = 'Achat' AND Statut_Commande = 'Livrée'
    GROUP BY ID_Client
),
rfm_scores AS (
    SELECT ID_Client, Recence_Jours, Frequence, Montant_Total_FCFA,
           NTILE(5) OVER (ORDER BY Recence_Jours DESC) AS Score_Recence,
           NTILE(5) OVER (ORDER BY Frequence) AS Score_Frequence,
           NTILE(5) OVER (ORDER BY Montant_Total_FCFA) AS Score_Montant
    FROM rfm_brut
)
SELECT ID_Client, Recence_Jours, Frequence, Montant_Total_FCFA,
       Score_Recence, Score_Frequence, Score_Montant,
       Score_Recence + Score_Frequence + Score_Montant AS Score_RFM,
       CASE
           WHEN Score_Recence + Score_Frequence + Score_Montant >= 13 THEN 'Champions'
           WHEN Score_Recence >= 4 AND Score_Frequence >= 3 THEN 'Clients fidèles'
           WHEN Score_Recence >= 4 AND Score_Montant >= 3 THEN 'Dépensiers récents'
           WHEN Score_Frequence >= 4 AND Score_Montant >= 3 THEN 'Clients loyaux à risque'
           WHEN Score_Recence <= 2 AND Score_Frequence >= 3 THEN 'Clients à réactiver'
           WHEN Score_Recence <= 2 AND Score_Montant >= 4 THEN 'Grands clients perdus'
           WHEN Score_Recence + Score_Frequence + Score_Montant <= 4 THEN 'Clients perdus'
           ELSE 'Clients moyens'
       END AS Segment_Calcule
FROM rfm_scores
ORDER BY Score_RFM DESC;
-- Exemple de résultat : Segmentation RFM recalculée dynamiquement

-- ============================================================================
-- REQUÊTE 2 : Courbe de Lorenz - concentration des achats
-- Question métier : Les achats sont-ils concentrés sur quelques clients ?
-- Compétence : CTE + somme cumulée
-- ============================================================================
WITH ca_client AS (
    SELECT ID_Client, SUM(Montant_Net) AS CA_Client_FCFA
    FROM transactions_clients
    WHERE Type_Transaction = 'Achat'
    GROUP BY ID_Client
),
ca_classe AS (
    SELECT ID_Client, CA_Client_FCFA,
           ROW_NUMBER() OVER (ORDER BY CA_Client_FCFA) AS Rang,
           COUNT(*) OVER () AS Total_Clients,
           SUM(CA_Client_FCFA) OVER () AS CA_Total,
           SUM(CA_Client_FCFA) OVER (ORDER BY CA_Client_FCFA) AS CA_Cumul
    FROM ca_client
)
SELECT ROUND(Rang * 100.0 / Total_Clients, 2) AS Pct_Clients_Cumule,
       ROUND(CA_Cumul * 100.0 / CA_Total, 2) AS Pct_CA_Cumule,
       CASE
           WHEN CA_Cumul * 100.0 / CA_Total <= 20 THEN 'Quintile 1 (20% clients les plus faibles)'
           WHEN CA_Cumul * 100.0 / CA_Total <= 40 THEN 'Quintile 2'
           WHEN CA_Cumul * 100.0 / CA_Total <= 60 THEN 'Quintile 3'
           WHEN CA_Cumul * 100.0 / CA_Total <= 80 THEN 'Quintile 4'
           ELSE 'Quintile 5 (20% clients les plus forts)'
       END AS Quintile
FROM ca_classe
WHERE Rang IN (
    SELECT FLOOR(COUNT(*) * 0.2) FROM ca_client
    UNION ALL SELECT FLOOR(COUNT(*) * 0.4) FROM ca_client
    UNION ALL SELECT FLOOR(COUNT(*) * 0.6) FROM ca_client
    UNION ALL SELECT FLOOR(COUNT(*) * 0.8) FROM ca_client
    UNION ALL SELECT COUNT(*) FROM ca_client
);
-- Exemple de résultat : Concentration des revenus par quintile

-- ============================================================================
-- REQUÊTE 3 : Analyse de cohorte client (rétention mensuelle)
-- Question métier : Quel est le taux de rétention par cohorte d'inscription ?
-- Compétence : CTE multiples + agrégats conditionnels
-- ============================================================================
WITH premiere_transaction AS (
    SELECT ID_Client, MIN(DATE_FORMAT(Date_Transaction, '%Y-%m')) AS Cohorte
    FROM transactions_clients
    WHERE Type_Transaction = 'Achat'
    GROUP BY ID_Client
),
activite_mois AS (
    SELECT t.ID_Client,
           DATE_FORMAT(t.Date_Transaction, '%Y-%m') AS Mois_Activite,
           PERIOD_DIFF(
               EXTRACT(YEAR_MONTH FROM t.Date_Transaction),
               EXTRACT(YEAR_MONTH FROM STR_TO_DATE(CONCAT(p.Cohorte, '-01'), '%Y-%m-%d'))
           ) AS Mois_DeDepuis_Cohorte
    FROM transactions_clients t
    JOIN premiere_transaction p ON t.ID_Client = p.ID_Client
    WHERE t.Type_Transaction = 'Achat'
)
SELECT p.Cohorte,
       COUNT(DISTINCT p.ID_Client) AS Taille_Cohorte,
       COUNT(DISTINCT CASE WHEN a.Mois_DeDepuis_Cohorte = 0 THEN a.ID_Client END) AS M0,
       COUNT(DISTINCT CASE WHEN a.Mois_DeDepuis_Cohorte = 1 THEN a.ID_Client END) AS M1,
       COUNT(DISTINCT CASE WHEN a.Mois_DeDepuis_Cohorte = 3 THEN a.ID_Client END) AS M3,
       COUNT(DISTINCT CASE WHEN a.Mois_DeDepuis_Cohorte = 6 THEN a.ID_Client END) AS M6,
       COUNT(DISTINCT CASE WHEN a.Mois_DeDepuis_Cohorte = 12 THEN a.ID_Client END) AS M12,
       ROUND(COUNT(DISTINCT CASE WHEN a.Mois_DeDepuis_Cohorte = 3 THEN a.ID_Client END)
             * 100.0 / COUNT(DISTINCT p.ID_Client), 2) AS Taux_Retention_M3_Pct
FROM premiere_transaction p
LEFT JOIN activite_mois a ON p.ID_Client = a.ID_Client
GROUP BY p.Cohorte
ORDER BY p.Cohorte;
-- Exemple de résultat : Taux de rétention par cohorte

-- ============================================================================
-- REQUÊTE 4 : Modèle de prédiction de churn simplifié
-- Question métier : Quels clients vont probablement churner le mois prochain ?
-- Compétence : CTE multiples + scoring composite
-- ============================================================================
WITH indicateurs_client AS (
    SELECT t.ID_Client,
           MAX(t.Date_Transaction) AS Derniere_Activite,
           DATEDIFF(CURDATE(), MAX(t.Date_Transaction)) AS Recence_Jours,
           COUNT(DISTINCT t.ID_Transaction) AS Frequence,
           SUM(t.Montant_Net) AS Montant_Total_FCFA,
           AVG(t.Montant_Net) AS Panier_Moyen_FCFA,
           COUNT(DISTINCT DATE_FORMAT(t.Date_Transaction, '%Y-%m')) AS Nb_Mois_Actifs
    FROM transactions_clients t
    WHERE t.Type_Transaction = 'Achat'
    GROUP BY t.ID_Client
),
retours_client AS (
    SELECT ID_Client, COUNT(*) AS Nb_Retours
    FROM retours_produits
    GROUP BY ID_Client
),
scoring_churn AS (
    SELECT i.ID_Client,
           i.Recence_Jours,
           i.Frequence,
           i.Montant_Total_FCFA,
           i.Panier_Moyen_FCFA,
           COALESCE(r.Nb_Retours, 0) AS Nb_Retours,
           COALESCE(sc.Score_Global, 0) AS Score_Fidelite,
           COALESCE(sc.Prob_Churn, 0) AS Prob_Churn_Existante,
           -- Score de risque composite
           (CASE WHEN i.Recence_Jours > 180 THEN 3 WHEN i.Recence_Jours > 90 THEN 2 WHEN i.Recence_Jours > 60 THEN 1 ELSE 0 END
          + CASE WHEN i.Frequence < 3 THEN 2 WHEN i.Frequence < 5 THEN 1 ELSE 0 END
          + CASE WHEN COALESCE(r.Nb_Retours, 0) > 2 THEN 2 WHEN COALESCE(r.Nb_Retours, 0) > 0 THEN 1 ELSE 0 END
          + CASE WHEN COALESCE(sc.Score_Global, 0) < 30 THEN 2 WHEN COALESCE(sc.Score_Global, 0) < 50 THEN 1 ELSE 0 END
           ) AS Score_Risque_Churn
    FROM indicateurs_client i
    LEFT JOIN retours_client r ON i.ID_Client = r.ID_Client
    LEFT JOIN scoring_client sc ON i.ID_Client = sc.ID_Client
)
SELECT ID_Client, Recence_Jours, Frequence, Montant_Total_FCFA,
       Nb_Retours, Score_Fidelite, Score_Risque_Churn,
       ROUND(Score_Risque_Churn * 100.0 / 9, 2) AS Prob_Churn_Estimee_Pct,
       CASE
           WHEN Score_Risque_Churn >= 7 THEN 'Risque très élevé - Action urgente'
           WHEN Score_Risque_Churn >= 5 THEN 'Risque élevé - Surveillance'
           WHEN Score_Risque_Churn >= 3 THEN 'Risque modéré'
           ELSE 'Risque faible'
       END AS Niveau_Risque
FROM scoring_churn
ORDER BY Score_Risque_Churn DESC;
-- Exemple de résultat : Clients classés par risque de churn

-- ============================================================================
-- REQUÊTE 5 : Analyse du parcours client (premier achat → réachat)
-- Question métier : Combien de temps avant le premier réachat ?
-- Compétence : CTE + LAG + DATEDIFF
-- ============================================================================
WITH premier_achat AS (
    SELECT ID_Client, MIN(Date_Transaction) AS Date_Premier_Achat
    FROM transactions_clients
    WHERE Type_Transaction = 'Achat' AND Statut_Commande = 'Livrée'
    GROUP BY ID_Client
),
achats_suivants AS (
    SELECT t.ID_Client, t.Date_Transaction,
           p.Date_Premier_Achat,
           DATEDIFF(t.Date_Transaction, p.Date_Premier_Achat) AS Jours_Depuis_Premier,
           ROW_NUMBER() OVER (PARTITION BY t.ID_Client ORDER BY t.Date_Transaction) AS Rang_Achat
    FROM transactions_clients t
    JOIN premier_achat p ON t.ID_Client = p.ID_Client
    WHERE t.Type_Transaction = 'Achat' AND t.Statut_Commande = 'Livrée'
      AND t.Date_Transaction > p.Date_Premier_Achat
)
SELECT
    CASE
        WHEN Jours_Depuis_Premier <= 7 THEN '0-7 jours'
        WHEN Jours_Depuis_Premier <= 14 THEN '8-14 jours'
        WHEN Jours_Depuis_Premier <= 30 THEN '15-30 jours'
        WHEN Jours_Depuis_Premier <= 60 THEN '31-60 jours'
        WHEN Jours_Depuis_Premier <= 90 THEN '61-90 jours'
        ELSE 'Plus de 90 jours'
    END AS Delai_Premier_Reachat,
    COUNT(DISTINCT ID_Client) AS Nombre_Clients,
    ROUND(COUNT(DISTINCT ID_Client) * 100.0 / (SELECT COUNT(DISTINCT ID_Client) FROM achats_suivants WHERE Rang_Achat = 1), 2) AS Pourcentage
FROM achats_suivants
WHERE Rang_Achat = 1
GROUP BY Delai_Premier_Reachat
ORDER BY MIN(Jours_Depuis_Premier);
-- Exemple de résultat : Délai avant premier réachat

-- ============================================================================
-- REQUÊTE 6 : Analyse de la valeur client dans le temps (CLV dynamique)
-- Question métier : Comment la valeur client évolue-t-elle mois après mois ?
-- Compétence : CTE + SUM() OVER cumulatif
-- ============================================================================
WITH ca_mensuel_client AS (
    SELECT ID_Client,
           DATE_FORMAT(Date_Transaction, '%Y-%m') AS Mois,
           SUM(Montant_Net) AS CA_Mois_FCFA
    FROM transactions_clients
    WHERE Type_Transaction = 'Achat' AND Statut_Commande = 'Livrée'
    GROUP BY ID_Client, DATE_FORMAT(Date_Transaction, '%Y-%m')
)
SELECT ID_Client, Mois, CA_Mois_FCFA,
       SUM(CA_Mois_FCFA) OVER (PARTITION BY ID_Client ORDER BY Mois) AS CLV_Cumulee_FCFA,
       AVG(CA_Mois_FCFA) OVER (PARTITION BY ID_Client ORDER BY Mois
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS Panier_Moyen_Glisse_FCFA,
       COUNT(*) OVER (PARTITION BY ID_Client ORDER BY Mois
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS Nb_Mois_Actifs
FROM ca_mensuel_client
ORDER BY ID_Client, Mois;
-- Exemple de résultat : CLV cumulative par client et mois

-- ============================================================================
-- REQUÊTE 7 : Analyse de l'attribution marketing (avant/après campagne)
-- Question métier : Les campagnes augmentent-elles les achats des clients ciblés ?
-- Compétence : CTE + comparaison avant/après
-- ============================================================================
WITH periode_campagne AS (
    SELECT ID_Campagne, Nom_Campagne, Date_Debut, Date_Fin,
           DATE_SUB(Date_Debut, INTERVAL 30 DAY) AS Debut_Avant,
           DATE_ADD(Date_Fin, INTERVAL 30 DAY) AS Fin_Apres
    FROM campagnes_marketing
    WHERE ROI_Pct > 0
    LIMIT 5
)
SELECT pc.ID_Campagne, pc.Nom_Campagne,
       pc.Date_Debut, pc.Date_Fin,
       (SELECT COUNT(DISTINCT t.ID_Client)
        FROM transactions_clients t
        WHERE t.Date_Transaction BETWEEN pc.Debut_Avant AND pc.Date_Debut) AS Clients_Actifs_Avant,
       (SELECT COUNT(DISTINCT t.ID_Client)
        FROM transactions_clients t
        WHERE t.Date_Transaction BETWEEN pc.Date_Fin AND pc.Fin_Apres) AS Clients_Actifs_Apres,
       (SELECT COALESCE(SUM(t.Montant_Net), 0)
        FROM transactions_clients t
        WHERE t.Date_Transaction BETWEEN pc.Debut_Avant AND pc.Date_Debut) AS CA_Periode_Avant_FCFA,
       (SELECT COALESCE(SUM(t.Montant_Net), 0)
        FROM transactions_clients t
        WHERE t.Date_Transaction BETWEEN pc.Date_Fin AND pc.Fin_Apres) AS CA_Periode_Apres_FCFA
FROM periode_campagne pc
ORDER BY pc.Date_Debut;
-- Exemple de résultat : Impact des campagnes sur les ventes

-- ============================================================================
-- REQUÊTE 8 : Matrice de corrélation des scores de satisfaction
-- Question métier : Quels scores de satisfaction sont corrélés entre eux ?
-- Compétence : CTE + calculs statistiques
-- ============================================================================
WITH scores AS (
    SELECT Score_Qualite, Score_Prix, Score_Service, Score_Livraison, Score_Global
    FROM satisfaction_client
    WHERE Score_Qualite IS NOT NULL AND Score_Prix IS NOT NULL
      AND Score_Service IS NOT NULL AND Score_Livraison IS NOT NULL
),
stats AS (
    SELECT AVG(Score_Qualite) AS m_q, AVG(Score_Prix) AS m_p,
           AVG(Score_Service) AS m_s, AVG(Score_Livraison) AS m_l, AVG(Score_Global) AS m_g,
           STDDEV(Score_Qualite) AS sd_q, STDDEV(Score_Prix) AS sd_p,
           STDDEV(Score_Service) AS sd_s, STDDEV(Score_Livraison) AS sd_l, STDDEV(Score_Global) AS sd_g
    FROM scores
)
SELECT
    ROUND(AVG((s.Score_Qualite - st.m_q) * (s.Score_Global - st.m_g))
          / NULLIF(st.sd_q * st.sd_g, 0), 3) AS Cor_Qualite_Global,
    ROUND(AVG((s.Score_Prix - st.m_p) * (s.Score_Global - st.m_g))
          / NULLIF(st.sd_p * st.sd_g, 0), 3) AS Cor_Prix_Global,
    ROUND(AVG((s.Score_Service - st.m_s) * (s.Score_Global - st.m_g))
          / NULLIF(st.sd_s * st.sd_g, 0), 3) AS Cor_Service_Global,
    ROUND(AVG((s.Score_Livraison - st.m_l) * (s.Score_Global - st.m_g))
          / NULLIF(st.sd_l * st.sd_g, 0), 3) AS Cor_Livraison_Global,
    CASE
        WHEN ABS(AVG((s.Score_Service - st.m_s) * (s.Score_Global - st.m_g))
             / NULLIF(st.sd_s * st.sd_g, 0)) >
             ABS(AVG((s.Score_Prix - st.m_p) * (s.Score_Global - st.m_g))
             / NULLIF(st.sd_p * st.sd_g, 0)) THEN 'Service plus impactant que le prix'
        ELSE 'Prix plus impactant que le service'
    END AS Insight_Principal
FROM scores s
CROSS JOIN stats st;
-- Exemple de résultat : Corrélations entre scores de satisfaction

-- ============================================================================
-- REQUÊTE 9 : Analyse de la fréquence d'achat avec courbe d'apprentissage
-- Question métier : La fréquence d'achat augmente-t-elle avec l'ancienneté ?
-- Compétence : CTE + GROUP BY multi-niveaux
-- ============================================================================
WITH premiere_transaction AS (
    SELECT ID_Client, MIN(Date_Transaction) AS Date_Premier
    FROM transactions_clients
    WHERE Type_Transaction = 'Achat'
    GROUP BY ID_Client
),
age_client AS (
    SELECT t.ID_Client,
           FLOOR(DATEDIFF(t.Date_Transaction, p.Date_Premier) / 30) AS Age_Mois
    FROM transactions_clients t
    JOIN premiere_transaction p ON t.ID_Client = p.ID_Client
    WHERE t.Type_Transaction = 'Achat'
)
SELECT Age_Mois,
       COUNT(DISTINCT ID_Client) AS Nb_Clients_Actifs,
       COUNT(*) AS Nb_Transactions,
       ROUND(COUNT(*) * 1.0 / COUNT(DISTINCT ID_Client), 2) AS Tx_Achat_Moyen
FROM age_client
WHERE Age_Mois BETWEEN 0 AND 24
GROUP BY Age_Mois
ORDER BY Age_Mois;
-- Exemple de résultat : Fréquence d'achat par ancienneté client

-- ============================================================================
-- REQUÊTE 10 : Segmentation multi-critères (RFM + Satisfaction + Churn)
-- Question métier : Comment combiner RFM, satisfaction et churn pour une segmentation riche ?
-- Compétence : CTE multiples + JOIN + scoring composite
-- ============================================================================
WITH segmentation_enrichie AS (
    SELECT rfm.ID_Client, rfm.Segment_RFM, rfm.Score_RFM,
           sc.Niveau_Fidelite, sc.Score_Global AS Score_Fidelite, sc.Prob_Churn,
           COALESCE(sat.Score_Global, 0) AS Score_Satisfaction
    FROM segmentation_rfm rfm
    JOIN scoring_client sc ON rfm.ID_Client = sc.ID_Client
    LEFT JOIN (
        SELECT ID_Client, AVG(Score_Global) AS Score_Global
        FROM satisfaction_client
        GROUP BY ID_Client
    ) sat ON rfm.ID_Client = sat.ID_Client
)
SELECT ID_Client, Segment_RFM, Score_RFM, Niveau_Fidelite,
       Score_Fidelite, Score_Satisfaction, Prob_Churn,
       -- Score composite (0-100)
       ROUND((Score_RFM * 2.5) + (Score_Fidelite * 0.3) + (Score_Satisfaction * 2.5) + ((1 - Prob_Churn) * 20), 2) AS Score_Composite,
       CASE
           WHEN Score_RFM >= 13 AND Score_Satisfaction >= 8 AND Prob_Churn < 0.2 THEN 'Ambassadeur'
           WHEN Score_RFM >= 10 AND Score_Satisfaction >= 7 THEN 'Client Premium'
           WHEN Score_RFM >= 7 AND Prob_Churn < 0.4 THEN 'Client Croissance'
           WHEN Score_RFM >= 4 AND Prob_Churn >= 0.4 AND Prob_Churn < 0.6 THEN 'Client à Risque'
           WHEN Prob_Churn >= 0.6 OR (Score_RFM <= 3 AND Score_Satisfaction < 5) THEN 'Client Perdu'
           ELSE 'Client Standard'
       END AS Segment_Enrichi
FROM segmentation_enrichie
ORDER BY Score_Composite DESC;
-- Exemple de résultat : Segmentation multi-critères enrichie

-- ============================================================================
-- REQUÊTE 11 : Analyse du panier moyen avec décomposition
-- Question métier : Comment se décompose le panier moyen dans le temps ?
-- Compétence : CTE + window functions
-- ============================================================================
WITH panier_mensuel AS (
    SELECT DATE_FORMAT(Date_Transaction, '%Y-%m') AS Mois,
           COUNT(DISTINCT ID_Client) AS Nb_Clients,
           COUNT(*) AS Nb_Transactions,
           SUM(Montant_Net) AS CA_Total_FCFA,
           AVG(Montant_Net) AS Panier_Moyen_FCFA
    FROM transactions_clients
    WHERE Type_Transaction = 'Achat' AND Statut_Commande = 'Livrée'
    GROUP BY DATE_FORMAT(Date_Transaction, '%Y-%m')
)
SELECT Mois, Nb_Clients, Nb_Transactions, CA_Total_FCFA, Panier_Moyen_FCFA,
       LAG(Panier_Moyen_FCFA) OVER (ORDER BY Mois) AS Panier_Precedent,
       ROUND((Panier_Moyen_FCFA - LAG(Panier_Moyen_FCFA) OVER (ORDER BY Mois))
             * 100.0 / NULLIF(LAG(Panier_Moyen_FCFA) OVER (ORDER BY Mois), 0), 2) AS Evolution_Pct,
       ROUND(AVG(Panier_Moyen_FCFA) OVER (ORDER BY Mois ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)) AS Moy_Mobile_3M
FROM panier_mensuel
ORDER BY Mois;
-- Exemple de résultat : Panier moyen avec tendance

-- ============================================================================
-- REQUÊTE 12 : Analyse des clients à potentiel inexploité
-- Question métier : Quels clients pourraient acheter plus ?
-- Compétence : CTE + détection d'opportunités
-- ============================================================================
WITH profil_client AS (
    SELECT rfm.ID_Client, rfm.Segment_RFM, rfm.Score_RFM,
           rfm.Panier_Moyen, rfm.Frequence, rfm.Montant_Total,
           sc.Score_Global AS Score_Fidelite, sc.Prob_Churn,
           COALESCE(sat.Score_Sat, 0) AS Score_Satisfaction
    FROM segmentation_rfm rfm
    JOIN scoring_client sc ON rfm.ID_Client = sc.ID_Client
    LEFT JOIN (SELECT ID_Client, AVG(Score_Global) AS Score_Sat FROM satisfaction_client GROUP BY ID_Client) sat
        ON rfm.ID_Client = sat.ID_Client
)
SELECT ID_Client, Segment_RFM, Score_RFM, Panier_Moyen, Frequence,
       Montant_Total, Score_Fidelite, Prob_Churn, Score_Satisfaction,
       CASE
           -- Score élevé mais fréquence faible → potentiel d'augmentation de fréquence
           WHEN Score_RFM >= 10 AND Frequence < 5 THEN 'Potentiel fréquence'
           -- Bon score mais panier moyen faible → potentiel upselling
           WHEN Score_RFM >= 7 AND Panier_Moyen < (SELECT AVG(Panier_Moyen) FROM segmentation_rfm) THEN 'Potentiel upselling'
           -- Satisfaction élevée mais achats faibles → potentiel cross-selling
           WHEN Score_Satisfaction >= 8 AND Montant_Total < (SELECT AVG(Montant_Total) FROM segmentation_rfm) THEN 'Potentiel cross-selling'
           -- Risque churn mais haute valeur → priorité rétention
           WHEN Prob_Churn > 0.5 AND Montant_Total > (SELECT AVG(Montant_Total) FROM segmentation_rfm) THEN 'Priorité rétention'
           ELSE 'Pas d\'opportunité identifiée'
       END AS Opportunite,
       CASE
           WHEN Score_RFM >= 10 AND Frequence < 5 THEN ROUND(Montant_Total * 0.3, 0)
           WHEN Score_RFM >= 7 AND Panier_Moyen < (SELECT AVG(Panier_Moyen) FROM segmentation_rfm)
               THEN ROUND((SELECT AVG(Panier_Moyen) FROM segmentation_rfm) - Panier_Moyen, 0)
           ELSE 0
       END AS Potentiel_Revenu_Estime_FCFA
FROM profil_client
HAVING Opportunite != 'Pas d\'opportunité identifiée'
ORDER BY Potentiel_Revenu_Estime_FCFA DESC;
-- Exemple de résultat : Clients avec potentiel inexploité

-- ============================================================================
-- REQUÊTE 13 : Analyse de la saisonnalité des comportements d'achat
-- Question métier : Les comportements d'achat varient-ils selon la saison ?
-- Compétence : CTE + GROUP BY mois + comparaison
-- ============================================================================
WITH comportement_mensuel AS (
    SELECT MONTH(Date_Transaction) AS Mois,
           COUNT(DISTINCT ID_Client) AS Nb_Clients_Actifs,
           COUNT(*) AS Nb_Transactions,
           SUM(Montant_Net) AS CA_Mensuel_FCFA,
           AVG(Montant_Net) AS Panier_Moyen_FCFA,
           COUNT(DISTINCT ID_Produit) AS Nb_Produits_Differents,
           AVG(Quantite) AS Quantite_Moyenne
    FROM transactions_clients
    WHERE Type_Transaction = 'Achat' AND Statut_Commande = 'Livrée'
    GROUP BY MONTH(Date_Transaction)
)
SELECT Mois,
       Nb_Clients_Actifs, Nb_Transactions, CA_Mensuel_FCFA,
       ROUND(Panier_Moyen_FCFA) AS Panier_Moyen_FCFA,
       ROUND(Nb_Transactions * 1.0 / NULLIF(Nb_Clients_Actifs, 0), 2) AS Frequence_Moyenne,
       CASE
           WHEN CA_Mensuel_FCFA > (SELECT AVG(CA_Mensuel_FCFA) FROM comportement_mensuel) * 1.15 THEN 'Haute saison'
           WHEN CA_Mensuel_FCFA < (SELECT AVG(CA_Mensuel_FCFA) FROM comportement_mensuel) * 0.85 THEN 'Basse saison'
           ELSE 'Saison normale'
       END AS Type_Saison
FROM comportement_mensuel
ORDER BY Mois;
-- Exemple de résultat : Saisonnalité des comportements d'achat

-- ============================================================================
-- REQUÊTE 14 : Analyse du parcours retour (taux de retour par étape)
-- Question métier : Quel est le funnel de retour complet ?
-- Compétence : CTE + calculs séquentiels
-- ============================================================================
WITH stats_retours AS (
    SELECT
        COUNT(*) AS Total_Retours,
        SUM(CASE WHEN Statut = 'Remboursé' THEN 1 ELSE 0 END) AS Retours_Remourses,
        SUM(CASE WHEN Statut = 'Refusé' THEN 1 ELSE 0 END) AS Retours_Refuses,
        SUM(CASE WHEN Statut = 'En cours' THEN 1 ELSE 0 END) AS Retours_En_Cours,
        AVG(Delai_Traitement_Jours) AS Delai_Moyen_Traitement,
        SUM(Montant_Remboursement) AS Total_Remoursement_FCFA
    FROM retours_produits
),
taux_resolution AS (
    SELECT
        Total_Retours,
        Retours_Remourses,
        ROUND(Retours_Remourses * 100.0 / NULLIF(Total_Retours, 0), 2) AS Taux_Resolution_Pct,
        Retours_Refuses,
        ROUND(Retours_Refuses * 100.0 / NULLIF(Total_Retours, 0), 2) AS Taux_Refus_Pct,
        Retours_En_Cours,
        ROUND(Retours_En_Cours * 100.0 / NULLIF(Total_Retours, 0), 2) AS Taux_En_Cours_Pct,
        ROUND(Delai_Moyen_Traitement, 1) AS Delai_Moyen_Jours,
        Total_Remoursement_FCFA
    FROM stats_retours
)
SELECT *,
       CASE
           WHEN Taux_Resolution_Pct >= 90 THEN 'Excellent - Traitement rapide'
           WHEN Taux_Resolution_Pct >= 75 THEN 'Bon - Traitement acceptable'
           WHEN Taux_Resolution_Pct >= 50 THEN 'Moyen - Amélioration nécessaire'
           ELSE 'Insuffisant - Processus à revoir'
       END AS Qualite_Processus_Retour
FROM taux_resolution;
-- Exemple de résultat : Funnel de retour avec qualité du processus

-- ============================================================================
-- REQUÊTE 15 : Dashboard client consolidé
-- Question métier : Quel est le tableau de bord synthétique client ?
-- Compétence : CTE multiples + KPI agrégés
-- ============================================================================
WITH kpi_clients AS (
    SELECT COUNT(DISTINCT ID_Client) AS Total_Clients_Actifs
    FROM transactions_clients
    WHERE Type_Transaction = 'Achat' AND DATE_FORMAT(Date_Transaction, '%Y-%m') = DATE_FORMAT(CURDATE(), '%Y-%m')
),
kpi_rfm AS (
    SELECT Segment_RFM, COUNT(*) AS Nb
    FROM segmentation_rfm
    GROUP BY Segment_RFM
),
kpi_satisfaction AS (
    SELECT ROUND(AVG(Score_Global), 2) AS Score_Moyen,
           COUNT(CASE WHEN NPS_Categorie = 'Promoteur' THEN 1 END) AS Promoteurs,
           COUNT(CASE WHEN NPS_Categorie = 'Détracteur' THEN 1 END) AS Detracteurs,
           COUNT(*) AS Total,
           ROUND((COUNT(CASE WHEN NPS_Categorie = 'Promoteur' THEN 1 END)
                - COUNT(CASE WHEN NPS_Categorie = 'Détracteur' THEN 1 END))
                * 100.0 / COUNT(*), 2) AS NPS
    FROM satisfaction_client
),
kpi_churn AS (
    SELECT ROUND(AVG(Prob_Churn) * 100, 2) AS Prob_Churn_Moy_Pct,
           COUNT(CASE WHEN Prob_Churn > 0.5 THEN 1 END) AS Clients_Haut_Risque,
           COUNT(*) AS Total_Scores
    FROM scoring_client
)
SELECT
    (SELECT Total_Clients_Actifs FROM kpi_clients) AS Clients_Actifs_Mois,
    (SELECT Score_Moyen FROM kpi_satisfaction) AS Satisfaction_Moyenne,
    (SELECT NPS FROM kpi_satisfaction) AS NPS_Score,
    (SELECT Prob_Churn_Moy_Pct FROM kpi_churn) AS Prob_Churn_Moy_Pct,
    (SELECT Clients_Haut_Risque FROM kpi_churn) AS Nb_Clients_Haut_Risque,
    (SELECT ROUND(AVG(Panier_Moyen)) FROM segmentation_rfm) AS Panier_Moyen_Global_FCFA,
    (SELECT ROUND(AVG(Montant_Total)) FROM segmentation_rfm) AS CA_Moyen_Client_FCFA,
    (SELECT COUNT(*) FROM campagnes_marketing WHERE ROI_Pct > 0) AS Campagnes_Rentables,
    (SELECT ROUND(AVG(Delai_Traitement_Jours), 1) FROM retours_produits) AS Delai_Moyen_Retour_Jours;
-- Exemple de résultat : Dashboard client consolidé
