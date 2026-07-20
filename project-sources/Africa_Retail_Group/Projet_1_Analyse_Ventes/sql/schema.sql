-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 1 : ANALYSE DES VENTES
-- ============================================================================
-- Fichier : schema.sql
-- Description : Création des tables pour l'analyse des ventes
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- Auteur : Équipe Data Africa Retail Group
-- Date : 2024
-- ============================================================================

-- Suppression des tables si elles existent (ordre inverse des dépendances)
DROP TABLE IF EXISTS ventes;
DROP TABLE IF EXISTS employes;
DROP TABLE IF EXISTS clients;
DROP TABLE IF EXISTS produits;

-- ============================================================================
-- TABLE : produits
-- Description : Catalogue des produits commercialisés par Africa Retail Group
-- ============================================================================
CREATE TABLE produits (
    ID_Produit       VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique du produit',
    Nom_Produit      VARCHAR(150)  NOT NULL COMMENT 'Nom commercial du produit',
    Categorie        VARCHAR(80)   NOT NULL COMMENT 'Catégorie principale du produit',
    Sous_Categorie   VARCHAR(80)   DEFAULT NULL COMMENT 'Sous-catégorie du produit',
    Prix_Unitaire    INT           NOT NULL COMMENT 'Prix unitaire de vente en FCFA',
    Cout_Unitaire    INT           NOT NULL COMMENT 'Coût unitaire d\'achat en FCFA',
    Marque           VARCHAR(100)  DEFAULT NULL COMMENT 'Marque du produit',

    PRIMARY KEY (ID_Produit),
    INDEX idx_produits_categorie (Categorie),
    INDEX idx_produits_sous_categorie (Sous_Categorie),
    INDEX idx_produits_marque (Marque),
    INDEX idx_produits_prix (Prix_Unitaire)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Catalogue des produits Africa Retail Group';

-- ============================================================================
-- TABLE : clients
-- Description : Base de données clients d'Africa Retail Group
-- ============================================================================
CREATE TABLE clients (
    ID_Client        VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique du client',
    Prenom           VARCHAR(80)   NOT NULL COMMENT 'Prénom du client',
    Nom              VARCHAR(80)   NOT NULL COMMENT 'Nom de famille du client',
    Sexe             VARCHAR(10)   DEFAULT NULL COMMENT 'Sexe du client (M/F)',
    Age              INT           DEFAULT NULL COMMENT 'Âge du client',
    Ville            VARCHAR(80)   DEFAULT NULL COMMENT 'Ville de résidence',
    Pays             VARCHAR(80)   DEFAULT NULL COMMENT 'Pays de résidence',
    Region           VARCHAR(80)   DEFAULT NULL COMMENT 'Région géographique',
    Segment          VARCHAR(50)   DEFAULT NULL COMMENT 'Segment client (Premium, Standard, etc.)',
    Date_Inscription DATE          DEFAULT NULL COMMENT 'Date d\'inscription du client',

    PRIMARY KEY (ID_Client),
    INDEX idx_clients_nom (Nom, Prenom),
    INDEX idx_clients_ville (Ville),
    INDEX idx_clients_pays (Pays),
    INDEX idx_clients_region (Region),
    INDEX idx_clients_segment (Segment),
    INDEX idx_clients_age (Age),
    INDEX idx_clients_date_inscription (Date_Inscription)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Base de données clients Africa Retail Group';

-- ============================================================================
-- TABLE : employes
-- Description : Répertoire des employés / commerciaux d'Africa Retail Group
-- ============================================================================
CREATE TABLE employes (
    ID_Employe       VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique de l\'employé',
    Prenom           VARCHAR(80)   NOT NULL COMMENT 'Prénom de l\'employé',
    Nom              VARCHAR(80)   NOT NULL COMMENT 'Nom de famille de l\'employé',
    Sexe             VARCHAR(10)   DEFAULT NULL COMMENT 'Sexe de l\'employé (M/F)',
    Age              INT           DEFAULT NULL COMMENT 'Âge de l\'employé',
    Date_Embauche    DATE          DEFAULT NULL COMMENT 'Date d\'embauche',
    Service          VARCHAR(80)   DEFAULT NULL COMMENT 'Service / Département',
    Poste            VARCHAR(100)  DEFAULT NULL COMMENT 'Intitulé du poste',
    Salaire_Base     INT           DEFAULT NULL COMMENT 'Salaire de base mensuel en FCFA',
    Prime            INT           DEFAULT NULL COMMENT 'Prime mensuelle en FCFA',
    Ville            VARCHAR(80)   DEFAULT NULL COMMENT 'Ville d\'affectation',
    Pays             VARCHAR(80)   DEFAULT NULL COMMENT 'Pays d\'affectation',
    Statut           VARCHAR(30)   DEFAULT NULL COMMENT 'Statut de l\'employé (Actif, Inactif)',
    Niveau_Formation VARCHAR(50)   DEFAULT NULL COMMENT 'Niveau de formation (Bac, Licence, Master, etc.)',

    PRIMARY KEY (ID_Employe),
    INDEX idx_employes_nom (Nom, Prenom),
    INDEX idx_employes_service (Service),
    INDEX idx_employes_poste (Poste),
    INDEX idx_employes_ville (Ville),
    INDEX idx_employes_pays (Pays),
    INDEX idx_employes_statut (Statut),
    INDEX idx_employes_date_embauche (Date_Embauche)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Répertoire des employés Africa Retail Group';

-- ============================================================================
-- TABLE : ventes
-- Description : Historique des transactions de vente
-- ============================================================================
CREATE TABLE ventes (
    ID_Vente         VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique de la vente',
    Date_Vente       DATE          NOT NULL COMMENT 'Date de la transaction',
    ID_Client        VARCHAR(20)   NOT NULL COMMENT 'Référence vers le client',
    ID_Produit       VARCHAR(20)   NOT NULL COMMENT 'Référence vers le produit',
    ID_Commercial    VARCHAR(20)   DEFAULT NULL COMMENT 'Référence vers le commercial (employé)',
    Quantite         INT           NOT NULL COMMENT 'Quantité vendue',
    Prix_Unitaire    INT           NOT NULL COMMENT 'Prix unitaire appliqué en FCFA',
    Remise_Pct       FLOAT         DEFAULT 0 COMMENT 'Pourcentage de remise accordé',
    Prix_Vente       INT           NOT NULL COMMENT 'Prix après remise en FCFA',
    Montant_Total    INT           NOT NULL COMMENT 'Montant total de la ligne en FCFA',
    Canal            VARCHAR(50)   DEFAULT NULL COMMENT 'Canal de vente (Magasin, En ligne, etc.)',
    Region           VARCHAR(80)   DEFAULT NULL COMMENT 'Région de la vente',
    Pays             VARCHAR(80)   DEFAULT NULL COMMENT 'Pays de la vente',

    PRIMARY KEY (ID_Vente),
    INDEX idx_ventes_date (Date_Vente),
    INDEX idx_ventes_client (ID_Client),
    INDEX idx_ventes_produit (ID_Produit),
    INDEX idx_ventes_commercial (ID_Commercial),
    INDEX idx_ventes_canal (Canal),
    INDEX idx_ventes_region (Region),
    INDEX idx_ventes_pays (Pays),
    INDEX idx_ventes_montant (Montant_Total),
    INDEX idx_ventes_date_montant (Date_Vente, Montant_Total),

    CONSTRAINT fk_ventes_client
        FOREIGN KEY (ID_Client) REFERENCES clients(ID_Client)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_ventes_produit
        FOREIGN KEY (ID_Produit) REFERENCES produits(ID_Produit)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_ventes_commercial
        FOREIGN KEY (ID_Commercial) REFERENCES employes(ID_Employe)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Historique des ventes Africa Retail Group';

-- ============================================================================
-- VÉRIFICATION DES TABLES CRÉÉES
-- ============================================================================
-- SHOW TABLES;
-- DESCRIBE produits;
-- DESCRIBE clients;
-- DESCRIBE employes;
-- DESCRIBE ventes;
