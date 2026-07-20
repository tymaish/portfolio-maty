-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 2 : DASHBOARD FINANCE
-- ============================================================================
-- Fichier : schema.sql
-- Description : Création des tables pour le dashboard financier
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- Auteur : Équipe Data Africa Retail Group
-- Date : 2024
-- ============================================================================

-- Suppression des tables si elles existent (ordre inverse des dépendances)
DROP TABLE IF EXISTS ratios_financiers;
DROP TABLE IF EXISTS resultats_mensuels;
DROP TABLE IF EXISTS tresorerie;
DROP TABLE IF EXISTS budget;
DROP TABLE IF EXISTS balance;
DROP TABLE IF EXISTS ecritures_comptables;
DROP TABLE IF EXISTS comptes;

-- ============================================================================
-- TABLE : comptes
-- Description : Plan comptable d'Africa Retail Group
-- ============================================================================
CREATE TABLE comptes (
    ID_Compte    VARCHAR(20)   NOT NULL COMMENT 'Numéro de compte (ex: 101, 401, 706)',
    Libelle      VARCHAR(200)  NOT NULL COMMENT 'Intitulé du compte',
    Type         VARCHAR(50)   NOT NULL COMMENT 'Type de compte (Actif, Passif, Charge, Produit)',
    Classe       VARCHAR(10)   NOT NULL COMMENT 'Classe comptable (1 à 7)',

    PRIMARY KEY (ID_Compte),
    INDEX idx_comptes_type (Type),
    INDEX idx_comptes_classe (Classe)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Plan comptable Africa Retail Group';

-- ============================================================================
-- TABLE : ecritures_comptables
-- Description : Journal des écritures comptables (grand livre)
-- ============================================================================
CREATE TABLE ecritures_comptables (
    ID_Ecriture      VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique de l\'écriture',
    Date_Ecriture    DATE          NOT NULL COMMENT 'Date de l\'écriture comptable',
    Numero_Piece     VARCHAR(30)   DEFAULT NULL COMMENT 'Numéro de pièce justificative',
    Journal          VARCHAR(30)   DEFAULT NULL COMMENT 'Journal comptable (ACH, VTE, BQ, OD, etc.)',
    ID_Compte        VARCHAR(20)   NOT NULL COMMENT 'Référence vers le compte',
    Libelle_Ecriture VARCHAR(300)  DEFAULT NULL COMMENT 'Libellé de l\'écriture',
    Debit            BIGINT        DEFAULT 0 COMMENT 'Montant au débit en FCFA',
    Credit           BIGINT        DEFAULT 0 COMMENT 'Montant au crédit en FCFA',
    Pays             VARCHAR(80)   DEFAULT NULL COMMENT 'Pays de l\'opération',

    PRIMARY KEY (ID_Ecriture),
    INDEX idx_ecritures_date (Date_Ecriture),
    INDEX idx_ecritures_compte (ID_Compte),
    INDEX idx_ecritures_journal (Journal),
    INDEX idx_ecritures_piece (Numero_Piece),
    INDEX idx_ecritures_pays (Pays),
    INDEX idx_ecritures_date_compte (Date_Ecriture, ID_Compte),

    CONSTRAINT fk_ecritures_compte
        FOREIGN KEY (ID_Compte) REFERENCES comptes(ID_Compte)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Journal des écritures comptables Africa Retail Group';

-- ============================================================================
-- TABLE : balance
-- Description : Balance générale par période
-- ============================================================================
CREATE TABLE balance (
    Periode      VARCHAR(10)   NOT NULL COMMENT 'Période (format AAAA-MM)',
    ID_Compte    VARCHAR(20)   NOT NULL COMMENT 'Référence vers le compte',
    Total_Debit  BIGINT        DEFAULT 0 COMMENT 'Total des débits du compte pour la période en FCFA',
    Total_Credit BIGINT        DEFAULT 0 COMMENT 'Total des crédits du compte pour la période en FCFA',
    Solde        BIGINT        DEFAULT 0 COMMENT 'Solde du compte (Débit - Crédit) en FCFA',

    PRIMARY KEY (Periode, ID_Compte),
    INDEX idx_balance_periode (Periode),
    INDEX idx_balance_compte (ID_Compte),

    CONSTRAINT fk_balance_compte
        FOREIGN KEY (ID_Compte) REFERENCES comptes(ID_Compte)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Balance générale Africa Retail Group';

-- ============================================================================
-- TABLE : budget
-- Description : Budget vs Réalisé pour le suivi des écarts
-- ============================================================================
CREATE TABLE budget (
    Periode            VARCHAR(10)   NOT NULL COMMENT 'Période (format AAAA-MM)',
    Annee              INT           NOT NULL COMMENT 'Année budgétaire',
    Mois               INT           NOT NULL COMMENT 'Mois (1-12)',
    Budget_Ventes      BIGINT        DEFAULT 0 COMMENT 'Budget des ventes en FCFA',
    Realise_Ventes     BIGINT        DEFAULT 0 COMMENT 'Ventes réalisées en FCFA',
    Budget_Achats      BIGINT        DEFAULT 0 COMMENT 'Budget des achats en FCFA',
    Realise_Achats     BIGINT        DEFAULT 0 COMMENT 'Achats réalisés en FCFA',
    Budget_Personnel   BIGINT        DEFAULT 0 COMMENT 'Budget charges de personnel en FCFA',
    Realise_Personnel  BIGINT        DEFAULT 0 COMMENT 'Charges de personnel réalisées en FCFA',
    Budget_Charges_Ope BIGINT        DEFAULT 0 COMMENT 'Budget charges opérationnelles en FCFA',
    Realise_Charges_Ope BIGINT       DEFAULT 0 COMMENT 'Charges opérationnelles réalisées en FCFA',
    Budget_EBITDA      BIGINT        DEFAULT 0 COMMENT 'Budget EBITDA en FCFA',
    Realise_EBITDA     BIGINT        DEFAULT 0 COMMENT 'EBITDA réalisé en FCFA',

    PRIMARY KEY (Periode),
    INDEX idx_budget_annee (Annee),
    INDEX idx_budget_mois (Mois, Annee)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Budget vs Réalisé Africa Retail Group';

-- ============================================================================
-- TABLE : tresorerie
-- Description : Suivi de la trésorerie mensuelle
-- ============================================================================
CREATE TABLE tresorerie (
    Periode        VARCHAR(10)   NOT NULL COMMENT 'Période (format AAAA-MM)',
    Annee          INT           NOT NULL COMMENT 'Année',
    Mois           INT           NOT NULL COMMENT 'Mois (1-12)',
    Solde_Debut    BIGINT        NOT NULL COMMENT 'Solde de trésorerie en début de mois en FCFA',
    Encaissements  BIGINT        DEFAULT 0 COMMENT 'Total des encaissements du mois en FCFA',
    Decaissements  BIGINT        DEFAULT 0 COMMENT 'Total des décaissements du mois en FCFA',
    Flux_Net       BIGINT        DEFAULT 0 COMMENT 'Flux net du mois (Encaissements - Décaissements) en FCFA',
    Solde_Fin      BIGINT        NOT NULL COMMENT 'Solde de trésorerie en fin de mois en FCFA',

    PRIMARY KEY (Periode),
    INDEX idx_tresorerie_annee (Annee),
    INDEX idx_tresorerie_mois (Mois, Annee)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Suivi de la trésorerie Africa Retail Group';

-- ============================================================================
-- TABLE : resultats_mensuels
-- Description : Compte de résultat mensuel
-- ============================================================================
CREATE TABLE resultats_mensuels (
    Periode                 VARCHAR(10)   NOT NULL COMMENT 'Période (format AAAA-MM)',
    Annee                   INT           NOT NULL COMMENT 'Année',
    Mois                    INT           NOT NULL COMMENT 'Mois (1-12)',
    Chiffre_Affaires        BIGINT        DEFAULT 0 COMMENT 'Chiffre d\'affaires en FCFA',
    Cout_Marchandises       BIGINT        DEFAULT 0 COMMENT 'Coût des marchandises vendues en FCFA',
    Marge_Brute             BIGINT        DEFAULT 0 COMMENT 'Marge brute en FCFA',
    Charges_Personnel       BIGINT        DEFAULT 0 COMMENT 'Charges de personnel en FCFA',
    Charges_Operationnelles BIGINT        DEFAULT 0 COMMENT 'Charges opérationnelles en FCFA',
    EBITDA                  BIGINT        DEFAULT 0 COMMENT 'EBITDA en FCFA',
    Amortissements          BIGINT        DEFAULT 0 COMMENT 'Dotation aux amortissements en FCFA',
    Resultat_Exploitation   BIGINT        DEFAULT 0 COMMENT 'Résultat d\'exploitation en FCFA',
    Charges_Financieres     BIGINT        DEFAULT 0 COMMENT 'Charges financières en FCFA',
    Resultat_Avant_Impot    BIGINT        DEFAULT 0 COMMENT 'Résultat avant impôt en FCFA',
    Impot_Societe           BIGINT        DEFAULT 0 COMMENT 'Impôt sur les sociétés en FCFA',
    Resultat_Net            BIGINT        DEFAULT 0 COMMENT 'Résultat net en FCFA',
    Marge_Brute_Pct         DECIMAL(6,2)  DEFAULT 0 COMMENT 'Taux de marge brute en %',
    Marge_Nette_Pct         DECIMAL(6,2)  DEFAULT 0 COMMENT 'Taux de marge nette en %',
    Taux_EBITDA_Pct         DECIMAL(6,2)  DEFAULT 0 COMMENT 'Taux d\'EBITDA en %',

    PRIMARY KEY (Periode),
    INDEX idx_resultats_annee (Annee),
    INDEX idx_resultats_mois (Mois, Annee)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Compte de résultat mensuel Africa Retail Group';

-- ============================================================================
-- TABLE : ratios_financiers
-- Description : Ratios financiers mensuels pour le pilotage
-- ============================================================================
CREATE TABLE ratios_financiers (
    Periode                VARCHAR(10)    NOT NULL COMMENT 'Période (format AAAA-MM)',
    Annee                  INT            NOT NULL COMMENT 'Année',
    Mois                   INT            NOT NULL COMMENT 'Mois (1-12)',
    Ratio_Liquidite        DECIMAL(8,4)   DEFAULT NULL COMMENT 'Ratio de liquidité générale',
    Ratio_Endettement      DECIMAL(8,4)   DEFAULT NULL COMMENT 'Ratio d\'endettement',
    ROE_Pct                DECIMAL(8,2)   DEFAULT NULL COMMENT 'Rentabilité des capitaux propres en %',
    Marge_Brute_Pct        DECIMAL(8,2)   DEFAULT NULL COMMENT 'Marge brute en %',
    Marge_Nette_Pct        DECIMAL(8,2)   DEFAULT NULL COMMENT 'Marge nette en %',
    Taux_EBITDA_Pct        DECIMAL(8,2)   DEFAULT NULL COMMENT 'Taux d\'EBITDA en %',
    Rotation_Stocks_Jours  DECIMAL(8,2)   DEFAULT NULL COMMENT 'Rotation des stocks en jours',
    Delai_Client_Jours     DECIMAL(8,2)   DEFAULT NULL COMMENT 'Délai de paiement clients en jours',
    Delai_Fournisseur_Jours DECIMAL(8,2)  DEFAULT NULL COMMENT 'Délai de paiement fournisseurs en jours',

    PRIMARY KEY (Periode),
    INDEX idx_ratios_annee (Annee),
    INDEX idx_ratios_mois (Mois, Annee)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Ratios financiers mensuels Africa Retail Group';

-- ============================================================================
-- VÉRIFICATION DES TABLES CRÉÉES
-- ============================================================================
-- SHOW TABLES;
-- DESCRIBE comptes;
-- DESCRIBE ecritures_comptables;
-- DESCRIBE balance;
-- DESCRIBE budget;
-- DESCRIBE tresorerie;
-- DESCRIBE resultats_mensuels;
-- DESCRIBE ratios_financiers;
