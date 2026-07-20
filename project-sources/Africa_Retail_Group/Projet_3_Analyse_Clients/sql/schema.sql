-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 3 : ANALYSE CLIENTS
-- ============================================================================
-- Fichier : schema.sql
-- Description : Création des tables pour l'analyse client (RFM, scoring, etc.)
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- Auteur : Équipe Data Africa Retail Group
-- Date : 2024
-- ============================================================================

-- Suppression des tables si elles existent (ordre inverse des dépendances)
DROP TABLE IF EXISTS retours_produits;
DROP TABLE IF EXISTS satisfaction_client;
DROP TABLE IF EXISTS campagnes_marketing;
DROP TABLE IF EXISTS scoring_client;
DROP TABLE IF EXISTS segmentation_rfm;
DROP TABLE IF EXISTS transactions_clients;

-- ============================================================================
-- TABLE : transactions_clients
-- Description : Historique complet des transactions clients
-- ============================================================================
CREATE TABLE transactions_clients (
    ID_Transaction     VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique de la transaction',
    Date_Transaction   DATE          NOT NULL COMMENT 'Date de la transaction',
    ID_Client          VARCHAR(20)   NOT NULL COMMENT 'Référence vers le client',
    ID_Produit         VARCHAR(20)   NOT NULL COMMENT 'Référence vers le produit',
    Type_Transaction   VARCHAR(30)   DEFAULT 'Achat' COMMENT 'Type de transaction (Achat, Retour, Échange)',
    Quantite           INT           NOT NULL COMMENT 'Quantité concernée',
    Prix_Unitaire      INT           NOT NULL COMMENT 'Prix unitaire en FCFA',
    Remise_Pct         FLOAT         DEFAULT 0 COMMENT 'Pourcentage de remise',
    Montant_Brut       INT           NOT NULL COMMENT 'Montant brut en FCFA',
    Montant_Net        INT           NOT NULL COMMENT 'Montant net en FCFA',
    Mode_Paiement      VARCHAR(30)   DEFAULT NULL COMMENT 'Mode de paiement (Espèces, Carte, Mobile, etc.)',
    Statut_Commande    VARCHAR(30)   DEFAULT 'Livrée' COMMENT 'Statut (Livrée, En cours, Annulée, etc.)',

    PRIMARY KEY (ID_Transaction),
    INDEX idx_transactions_date (Date_Transaction),
    INDEX idx_transactions_client (ID_Client),
    INDEX idx_transactions_produit (ID_Produit),
    INDEX idx_transactions_type (Type_Transaction),
    INDEX idx_transactions_paiement (Mode_Paiement),
    INDEX idx_transactions_statut (Statut_Commande),
    INDEX idx_transactions_client_date (ID_Client, Date_Transaction)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Historique des transactions clients Africa Retail Group';

-- ============================================================================
-- TABLE : segmentation_rfm
-- Description : Segmentation RFM (Récence, Fréquence, Montant) des clients
-- ============================================================================
CREATE TABLE segmentation_rfm (
    ID_Client       VARCHAR(20)   NOT NULL COMMENT 'Référence vers le client',
    Dernier_Achat   DATE          DEFAULT NULL COMMENT 'Date du dernier achat',
    Frequence       INT           DEFAULT 0 COMMENT 'Nombre d\'achats sur la période',
    Montant_Total   BIGINT        DEFAULT 0 COMMENT 'Montant total des achats en FCFA',
    Recence_Jours   INT           DEFAULT NULL COMMENT 'Nombre de jours depuis le dernier achat',
    Score_Recence   INT           DEFAULT 0 COMMENT 'Score de récence (1-5, 5 = le plus récent)',
    Score_Frequence INT           DEFAULT 0 COMMENT 'Score de fréquence (1-5, 5 = le plus fréquent)',
    Score_Montant   INT           DEFAULT 0 COMMENT 'Score de montant (1-5, 5 = le plus élevé)',
    Score_RFM       INT           DEFAULT 0 COMMENT 'Score RFM global (somme des 3 scores)',
    Segment_RFM     VARCHAR(50)   DEFAULT NULL COMMENT 'Segment RFM (Champions, Fidèles, etc.)',
    Panier_Moyen    BIGINT        DEFAULT 0 COMMENT 'Panier moyen en FCFA',

    PRIMARY KEY (ID_Client),
    INDEX idx_rfm_segment (Segment_RFM),
    INDEX idx_rfm_score (Score_RFM),
    INDEX idx_rfm_recence (Recence_Jours),
    INDEX idx_rfm_frequence (Frequence),
    INDEX idx_rfm_montant (Montant_Total)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Segmentation RFM des clients Africa Retail Group';

-- ============================================================================
-- TABLE : scoring_client
-- Description : Scoring de fidélité et probabilité de churn
-- ============================================================================
CREATE TABLE scoring_client (
    ID_Client         VARCHAR(20)   NOT NULL COMMENT 'Référence vers le client',
    Score_Recence     INT           DEFAULT 0 COMMENT 'Score de récence (1-5)',
    Score_Frequence   INT           DEFAULT 0 COMMENT 'Score de fréquence (1-5)',
    Score_Montant     INT           DEFAULT 0 COMMENT 'Score de montant (1-5)',
    Score_Global      DECIMAL(5,2)  DEFAULT 0 COMMENT 'Score global de fidélité (0-100)',
    Niveau_Fidelite   VARCHAR(30)   DEFAULT NULL COMMENT 'Niveau (Très fidèle, Fidèle, Moyen, Risque, Perdu)',
    Prob_Churn        DECIMAL(5,4)  DEFAULT 0 COMMENT 'Probabilité de churn (0-1)',

    PRIMARY KEY (ID_Client),
    INDEX idx_scoring_niveau (Niveau_Fidelite),
    INDEX idx_scoring_global (Score_Global),
    INDEX idx_scoring_churn (Prob_Churn)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Scoring de fidélité clients Africa Retail Group';

-- ============================================================================
-- TABLE : campagnes_marketing
-- Description : Suivi des campagnes marketing et de leur efficacité
-- ============================================================================
CREATE TABLE campagnes_marketing (
    ID_Campagne         VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique de la campagne',
    Nom_Campagne        VARCHAR(200)  NOT NULL COMMENT 'Nom de la campagne',
    Date_Debut          DATE          NOT NULL COMMENT 'Date de début de la campagne',
    Date_Fin            DATE          DEFAULT NULL COMMENT 'Date de fin de la campagne',
    Type_Campagne       VARCHAR(50)   DEFAULT NULL COMMENT 'Type (Email, SMS, Réseaux sociaux, etc.)',
    Objectif            VARCHAR(200)  DEFAULT NULL COMMENT 'Objectif de la campagne',
    Budget_FCFA         BIGINT        DEFAULT 0 COMMENT 'Budget alloué en FCFA',
    Nb_Cibles           INT           DEFAULT 0 COMMENT 'Nombre de clients ciblés',
    Nb_Reponses         INT           DEFAULT 0 COMMENT 'Nombre de réponses obtenues',
    Nb_Conversions      INT           DEFAULT 0 COMMENT 'Nombre de conversions (ventes)',
    Revenu_Genere       BIGINT        DEFAULT 0 COMMENT 'Revenu généré en FCFA',
    Taux_Reponse_Pct    DECIMAL(6,2)  DEFAULT 0 COMMENT 'Taux de réponse en %',
    Taux_Conversion_Pct DECIMAL(6,2)  DEFAULT 0 COMMENT 'Taux de conversion en %',
    ROI_Pct             DECIMAL(8,2)  DEFAULT 0 COMMENT 'Retour sur investissement en %',

    PRIMARY KEY (ID_Campagne),
    INDEX idx_campagnes_type (Type_Campagne),
    INDEX idx_campagnes_dates (Date_Debut, Date_Fin),
    INDEX idx_campagnes_roi (ROI_Pct)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Suivi des campagnes marketing Africa Retail Group';

-- ============================================================================
-- TABLE : satisfaction_client
-- Description : Résultats des enquêtes de satisfaction
-- ============================================================================
CREATE TABLE satisfaction_client (
    ID_Sondage        VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique du sondage',
    Date_Sondage      DATE          NOT NULL COMMENT 'Date du sondage',
    ID_Client         VARCHAR(20)   NOT NULL COMMENT 'Référence vers le client',
    Canal_Sondage     VARCHAR(30)   DEFAULT NULL COMMENT 'Canal (Email, Téléphone, En magasin)',
    Score_Global      INT           DEFAULT NULL COMMENT 'Score global de satisfaction (1-10)',
    Score_Qualite     INT           DEFAULT NULL COMMENT 'Score qualité des produits (1-10)',
    Score_Prix        INT           DEFAULT NULL COMMENT 'Score compétitivité des prix (1-10)',
    Score_Service     INT           DEFAULT NULL COMMENT 'Score service client (1-10)',
    Score_Livraison   INT           DEFAULT NULL COMMENT 'Score livraison (1-10)',
    NPS_Categorie     VARCHAR(20)   DEFAULT NULL COMMENT 'Catégorie NPS (Promoteur, Passif, Détracteur)',
    Recommande        VARCHAR(3)    DEFAULT NULL COMMENT 'Recommande l\'enseigne (Oui/Non)',
    Commentaire       TEXT          DEFAULT NULL COMMENT 'Commentaire libre du client',

    PRIMARY KEY (ID_Sondage),
    INDEX idx_satisfaction_date (Date_Sondage),
    INDEX idx_satisfaction_client (ID_Client),
    INDEX idx_satisfaction_nps (NPS_Categorie),
    INDEX idx_satisfaction_score (Score_Global)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Enquêtes de satisfaction client Africa Retail Group';

-- ============================================================================
-- TABLE : retours_produits
-- Description : Suivi des retours de produits
-- ============================================================================
CREATE TABLE retours_produits (
    ID_Retour              VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique du retour',
    Date_Retour            DATE          NOT NULL COMMENT 'Date du retour',
    ID_Client              VARCHAR(20)   NOT NULL COMMENT 'Référence vers le client',
    ID_Produit             VARCHAR(20)   NOT NULL COMMENT 'Référence vers le produit',
    Motif                  VARCHAR(100)  DEFAULT NULL COMMENT 'Motif du retour (Défectueux, Mauvaise taille, etc.)',
    Quantite               INT           DEFAULT 1 COMMENT 'Quantité retournée',
    Montant_Remboursement  BIGINT        DEFAULT 0 COMMENT 'Montant du remboursement en FCFA',
    Statut                 VARCHAR(30)   DEFAULT 'En cours' COMMENT 'Statut (En cours, Remboursé, Refusé)',
    Delai_Traitement_Jours INT           DEFAULT NULL COMMENT 'Délai de traitement en jours',

    PRIMARY KEY (ID_Retour),
    INDEX idx_retours_date (Date_Retour),
    INDEX idx_retours_client (ID_Client),
    INDEX idx_retours_produit (ID_Produit),
    INDEX idx_retours_motif (Motif),
    INDEX idx_retours_statut (Statut)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Suivi des retours de produits Africa Retail Group';

-- ============================================================================
-- VÉRIFICATION DES TABLES CRÉÉES
-- ============================================================================
-- SHOW TABLES;
-- DESCRIBE transactions_clients;
-- DESCRIBE segmentation_rfm;
-- DESCRIBE scoring_client;
-- DESCRIBE campagnes_marketing;
-- DESCRIBE satisfaction_client;
-- DESCRIBE retours_produits;
