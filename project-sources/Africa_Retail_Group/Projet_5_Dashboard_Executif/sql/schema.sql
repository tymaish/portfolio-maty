-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 5 : DASHBOARD EXÉCUTIF
-- ============================================================================
-- Fichier : schema.sql
-- Description : Création de toutes les tables consolidées pour le dashboard exécutif
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- Auteur : Équipe Data Africa Retail Group
-- Date : 2024
-- ============================================================================

-- ============================================================================
-- Ce schéma consolide les tables de tous les domaines métier pour le
-- dashboard exécutif : Ventes, Finance, Clients, RH
-- ============================================================================

-- Suppression des tables (ordre inverse des dépendances)
DROP TABLE IF EXISTS ratios_financiers;
DROP TABLE IF EXISTS resultats_mensuels;
DROP TABLE IF EXISTS tresorerie;
DROP TABLE IF EXISTS budget;
DROP TABLE IF EXISTS balance;
DROP TABLE IF EXISTS ecritures_comptables;
DROP TABLE IF EXISTS comptes;
DROP TABLE IF EXISTS retours_produits;
DROP TABLE IF EXISTS satisfaction_client;
DROP TABLE IF EXISTS campagnes_marketing;
DROP TABLE IF EXISTS scoring_client;
DROP TABLE IF EXISTS segmentation_rfm;
DROP TABLE IF EXISTS transactions_clients;
DROP TABLE IF EXISTS kpi_rh;
DROP TABLE IF EXISTS recrutements;
DROP TABLE IF EXISTS evaluations;
DROP TABLE IF EXISTS formations;
DROP TABLE IF EXISTS absenteisme;
DROP TABLE IF EXISTS conges;
DROP TABLE IF EXISTS ventes;
DROP TABLE IF EXISTS employes;
DROP TABLE IF EXISTS clients;
DROP TABLE IF EXISTS produits;

-- ============================================================================
-- DOMAIN : VENTES
-- ============================================================================

CREATE TABLE produits (
    ID_Produit       VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique du produit',
    Nom_Produit      VARCHAR(150)  NOT NULL COMMENT 'Nom commercial du produit',
    Categorie        VARCHAR(80)   NOT NULL COMMENT 'Catégorie principale',
    Sous_Categorie   VARCHAR(80)   DEFAULT NULL COMMENT 'Sous-catégorie',
    Prix_Unitaire    INT           NOT NULL COMMENT 'Prix unitaire de vente en FCFA',
    Cout_Unitaire    INT           NOT NULL COMMENT 'Coût unitaire d\'achat en FCFA',
    Marque           VARCHAR(100)  DEFAULT NULL COMMENT 'Marque du produit',
    PRIMARY KEY (ID_Produit),
    INDEX idx_prod_categorie (Categorie),
    INDEX idx_prod_marque (Marque)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Catalogue produits';

CREATE TABLE clients (
    ID_Client        VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique du client',
    Prenom           VARCHAR(80)   NOT NULL COMMENT 'Prénom',
    Nom              VARCHAR(80)   NOT NULL COMMENT 'Nom de famille',
    Sexe             VARCHAR(10)   DEFAULT NULL COMMENT 'Sexe (M/F)',
    Age              INT           DEFAULT NULL COMMENT 'Âge',
    Ville            VARCHAR(80)   DEFAULT NULL COMMENT 'Ville',
    Pays             VARCHAR(80)   DEFAULT NULL COMMENT 'Pays',
    Region           VARCHAR(80)   DEFAULT NULL COMMENT 'Région',
    Segment          VARCHAR(50)   DEFAULT NULL COMMENT 'Segment client',
    Date_Inscription DATE          DEFAULT NULL COMMENT 'Date d\'inscription',
    PRIMARY KEY (ID_Client),
    INDEX idx_cli_pays (Pays),
    INDEX idx_cli_segment (Segment)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Base clients';

CREATE TABLE employes (
    ID_Employe       VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique de l\'employé',
    Prenom           VARCHAR(80)   NOT NULL COMMENT 'Prénom',
    Nom              VARCHAR(80)   NOT NULL COMMENT 'Nom',
    Sexe             VARCHAR(10)   DEFAULT NULL COMMENT 'Sexe (M/F)',
    Age              INT           DEFAULT NULL COMMENT 'Âge',
    Date_Embauche    DATE          DEFAULT NULL COMMENT 'Date d\'embauche',
    Service          VARCHAR(80)   DEFAULT NULL COMMENT 'Service',
    Poste            VARCHAR(100)  DEFAULT NULL COMMENT 'Poste',
    Salaire_Base     INT           DEFAULT NULL COMMENT 'Salaire de base en FCFA',
    Prime            INT           DEFAULT NULL COMMENT 'Prime en FCFA',
    Ville            VARCHAR(80)   DEFAULT NULL COMMENT 'Ville',
    Pays             VARCHAR(80)   DEFAULT NULL COMMENT 'Pays',
    Statut           VARCHAR(30)   DEFAULT 'Actif' COMMENT 'Statut',
    Niveau_Formation VARCHAR(50)   DEFAULT NULL COMMENT 'Niveau de formation',
    PRIMARY KEY (ID_Employe),
    INDEX idx_emp_service (Service),
    INDEX idx_emp_statut (Statut)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Répertoire employés';

CREATE TABLE ventes (
    ID_Vente         VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique de la vente',
    Date_Vente       DATE          NOT NULL COMMENT 'Date de la vente',
    ID_Client        VARCHAR(20)   NOT NULL COMMENT 'Référence client',
    ID_Produit       VARCHAR(20)   NOT NULL COMMENT 'Référence produit',
    ID_Commercial    VARCHAR(20)   DEFAULT NULL COMMENT 'Référence commercial',
    Quantite         INT           NOT NULL COMMENT 'Quantité vendue',
    Prix_Unitaire    INT           NOT NULL COMMENT 'Prix unitaire en FCFA',
    Remise_Pct       FLOAT         DEFAULT 0 COMMENT 'Remise en %',
    Prix_Vente       INT           NOT NULL COMMENT 'Prix après remise en FCFA',
    Montant_Total    INT           NOT NULL COMMENT 'Montant total en FCFA',
    Canal            VARCHAR(50)   DEFAULT NULL COMMENT 'Canal de vente',
    Region           VARCHAR(80)   DEFAULT NULL COMMENT 'Région',
    Pays             VARCHAR(80)   DEFAULT NULL COMMENT 'Pays',
    PRIMARY KEY (ID_Vente),
    INDEX idx_ventes_date (Date_Vente),
    INDEX idx_ventes_client (ID_Client),
    INDEX idx_ventes_produit (ID_Produit),
    INDEX idx_ventes_canal (Canal),
    INDEX idx_ventes_pays (Pays),
    CONSTRAINT fk_ventes_client FOREIGN KEY (ID_Client) REFERENCES clients(ID_Client) ON UPDATE CASCADE,
    CONSTRAINT fk_ventes_produit FOREIGN KEY (ID_Produit) REFERENCES produits(ID_Produit) ON UPDATE CASCADE,
    CONSTRAINT fk_ventes_commercial FOREIGN KEY (ID_Commercial) REFERENCES employes(ID_Employe) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Historique des ventes';

-- ============================================================================
-- DOMAIN : FINANCE
-- ============================================================================

CREATE TABLE comptes (
    ID_Compte    VARCHAR(20)   NOT NULL COMMENT 'Numéro de compte',
    Libelle      VARCHAR(200)  NOT NULL COMMENT 'Intitulé du compte',
    Type         VARCHAR(50)   NOT NULL COMMENT 'Type (Actif, Passif, Charge, Produit)',
    Classe       VARCHAR(10)   NOT NULL COMMENT 'Classe comptable (1-7)',
    PRIMARY KEY (ID_Compte)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Plan comptable';

CREATE TABLE ecritures_comptables (
    ID_Ecriture      VARCHAR(20)   NOT NULL COMMENT 'Identifiant de l\'écriture',
    Date_Ecriture    DATE          NOT NULL COMMENT 'Date de l\'écriture',
    Numero_Piece     VARCHAR(30)   DEFAULT NULL COMMENT 'Numéro de pièce',
    Journal          VARCHAR(30)   DEFAULT NULL COMMENT 'Journal comptable',
    ID_Compte        VARCHAR(20)   NOT NULL COMMENT 'Référence compte',
    Libelle_Ecriture VARCHAR(300)  DEFAULT NULL COMMENT 'Libellé',
    Debit            BIGINT        DEFAULT 0 COMMENT 'Montant débit en FCFA',
    Credit           BIGINT        DEFAULT 0 COMMENT 'Montant crédit en FCFA',
    Pays             VARCHAR(80)   DEFAULT NULL COMMENT 'Pays',
    PRIMARY KEY (ID_Ecriture),
    INDEX idx_ecr_date (Date_Ecriture),
    INDEX idx_ecr_compte (ID_Compte),
    INDEX idx_ecr_journal (Journal),
    CONSTRAINT fk_ecr_compte FOREIGN KEY (ID_Compte) REFERENCES comptes(ID_Compte) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Écritures comptables';

CREATE TABLE balance (
    Periode      VARCHAR(10)   NOT NULL COMMENT 'Période (AAAA-MM)',
    ID_Compte    VARCHAR(20)   NOT NULL COMMENT 'Référence compte',
    Total_Debit  BIGINT        DEFAULT 0 COMMENT 'Total débit en FCFA',
    Total_Credit BIGINT        DEFAULT 0 COMMENT 'Total crédit en FCFA',
    Solde        BIGINT        DEFAULT 0 COMMENT 'Solde en FCFA',
    PRIMARY KEY (Periode, ID_Compte),
    CONSTRAINT fk_bal_compte FOREIGN KEY (ID_Compte) REFERENCES comptes(ID_Compte) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Balance générale';

CREATE TABLE budget (
    Periode            VARCHAR(10)   NOT NULL COMMENT 'Période (AAAA-MM)',
    Annee              INT           NOT NULL COMMENT 'Année',
    Mois               INT           NOT NULL COMMENT 'Mois (1-12)',
    Budget_Ventes      BIGINT        DEFAULT 0 COMMENT 'Budget ventes en FCFA',
    Realise_Ventes     BIGINT        DEFAULT 0 COMMENT 'Ventes réalisées en FCFA',
    Budget_Achats      BIGINT        DEFAULT 0 COMMENT 'Budget achats en FCFA',
    Realise_Achats     BIGINT        DEFAULT 0 COMMENT 'Achats réalisés en FCFA',
    Budget_Personnel   BIGINT        DEFAULT 0 COMMENT 'Budget personnel en FCFA',
    Realise_Personnel  BIGINT        DEFAULT 0 COMMENT 'Personnel réalisé en FCFA',
    Budget_Charges_Ope BIGINT        DEFAULT 0 COMMENT 'Budget charges opé en FCFA',
    Realise_Charges_Ope BIGINT       DEFAULT 0 COMMENT 'Charges opé réalisées en FCFA',
    Budget_EBITDA      BIGINT        DEFAULT 0 COMMENT 'Budget EBITDA en FCFA',
    Realise_EBITDA     BIGINT        DEFAULT 0 COMMENT 'EBITDA réalisé en FCFA',
    PRIMARY KEY (Periode)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Budget vs Réalisé';

CREATE TABLE tresorerie (
    Periode        VARCHAR(10)   NOT NULL COMMENT 'Période (AAAA-MM)',
    Annee          INT           NOT NULL COMMENT 'Année',
    Mois           INT           NOT NULL COMMENT 'Mois (1-12)',
    Solde_Debut    BIGINT        NOT NULL COMMENT 'Solde début en FCFA',
    Encaissements  BIGINT        DEFAULT 0 COMMENT 'Encaissements en FCFA',
    Decaissements  BIGINT        DEFAULT 0 COMMENT 'Décaissements en FCFA',
    Flux_Net       BIGINT        DEFAULT 0 COMMENT 'Flux net en FCFA',
    Solde_Fin      BIGINT        NOT NULL COMMENT 'Solde fin en FCFA',
    PRIMARY KEY (Periode)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Trésorerie';

CREATE TABLE resultats_mensuels (
    Periode                 VARCHAR(10)   NOT NULL COMMENT 'Période (AAAA-MM)',
    Annee                   INT           NOT NULL COMMENT 'Année',
    Mois                    INT           NOT NULL COMMENT 'Mois (1-12)',
    Chiffre_Affaires        BIGINT        DEFAULT 0 COMMENT 'CA en FCFA',
    Cout_Marchandises       BIGINT        DEFAULT 0 COMMENT 'Coût marchandises en FCFA',
    Marge_Brute             BIGINT        DEFAULT 0 COMMENT 'Marge brute en FCFA',
    Charges_Personnel       BIGINT        DEFAULT 0 COMMENT 'Charges personnel en FCFA',
    Charges_Operationnelles BIGINT        DEFAULT 0 COMMENT 'Charges opé en FCFA',
    EBITDA                  BIGINT        DEFAULT 0 COMMENT 'EBITDA en FCFA',
    Amortissements          BIGINT        DEFAULT 0 COMMENT 'Amortissements en FCFA',
    Resultat_Exploitation   BIGINT        DEFAULT 0 COMMENT 'Résultat exploitation en FCFA',
    Charges_Financieres     BIGINT        DEFAULT 0 COMMENT 'Charges financières en FCFA',
    Resultat_Avant_Impot    BIGINT        DEFAULT 0 COMMENT 'Résultat avant impôt en FCFA',
    Impot_Societe           BIGINT        DEFAULT 0 COMMENT 'Impôt société en FCFA',
    Resultat_Net            BIGINT        DEFAULT 0 COMMENT 'Résultat net en FCFA',
    Marge_Brute_Pct         DECIMAL(6,2)  DEFAULT 0 COMMENT 'Taux marge brute %',
    Marge_Nette_Pct         DECIMAL(6,2)  DEFAULT 0 COMMENT 'Taux marge nette %',
    Taux_EBITDA_Pct         DECIMAL(6,2)  DEFAULT 0 COMMENT 'Taux EBITDA %',
    PRIMARY KEY (Periode)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Compte de résultat mensuel';

CREATE TABLE ratios_financiers (
    Periode                VARCHAR(10)    NOT NULL COMMENT 'Période (AAAA-MM)',
    Annee                  INT            NOT NULL COMMENT 'Année',
    Mois                   INT            NOT NULL COMMENT 'Mois (1-12)',
    Ratio_Liquidite        DECIMAL(8,4)   DEFAULT NULL COMMENT 'Ratio liquidité',
    Ratio_Endettement      DECIMAL(8,4)   DEFAULT NULL COMMENT 'Ratio endettement',
    ROE_Pct                DECIMAL(8,2)   DEFAULT NULL COMMENT 'ROE en %',
    Marge_Brute_Pct        DECIMAL(8,2)   DEFAULT NULL COMMENT 'Marge brute %',
    Marge_Nette_Pct        DECIMAL(8,2)   DEFAULT NULL COMMENT 'Marge nette %',
    Taux_EBITDA_Pct        DECIMAL(8,2)   DEFAULT NULL COMMENT 'Taux EBITDA %',
    Rotation_Stocks_Jours  DECIMAL(8,2)   DEFAULT NULL COMMENT 'Rotation stocks (jours)',
    Delai_Client_Jours     DECIMAL(8,2)   DEFAULT NULL COMMENT 'Délai client (jours)',
    Delai_Fournisseur_Jours DECIMAL(8,2)  DEFAULT NULL COMMENT 'Délai fournisseur (jours)',
    PRIMARY KEY (Periode)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Ratios financiers';

-- ============================================================================
-- DOMAIN : CLIENTS
-- ============================================================================

CREATE TABLE transactions_clients (
    ID_Transaction     VARCHAR(20)   NOT NULL COMMENT 'Identifiant transaction',
    Date_Transaction   DATE          NOT NULL COMMENT 'Date transaction',
    ID_Client          VARCHAR(20)   NOT NULL COMMENT 'Référence client',
    ID_Produit         VARCHAR(20)   NOT NULL COMMENT 'Référence produit',
    Type_Transaction   VARCHAR(30)   DEFAULT 'Achat' COMMENT 'Type (Achat, Retour, Échange)',
    Quantite           INT           NOT NULL COMMENT 'Quantité',
    Prix_Unitaire      INT           NOT NULL COMMENT 'Prix unitaire en FCFA',
    Remise_Pct         FLOAT         DEFAULT 0 COMMENT 'Remise %',
    Montant_Brut       INT           NOT NULL COMMENT 'Montant brut en FCFA',
    Montant_Net        INT           NOT NULL COMMENT 'Montant net en FCFA',
    Mode_Paiement      VARCHAR(30)   DEFAULT NULL COMMENT 'Mode de paiement',
    Statut_Commande    VARCHAR(30)   DEFAULT 'Livrée' COMMENT 'Statut commande',
    PRIMARY KEY (ID_Transaction),
    INDEX idx_tc_date (Date_Transaction),
    INDEX idx_tc_client (ID_Client),
    INDEX idx_tc_produit (ID_Produit)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Transactions clients';

CREATE TABLE segmentation_rfm (
    ID_Client       VARCHAR(20)   NOT NULL COMMENT 'Référence client',
    Dernier_Achat   DATE          DEFAULT NULL COMMENT 'Date dernier achat',
    Frequence       INT           DEFAULT 0 COMMENT 'Fréquence d\'achat',
    Montant_Total   BIGINT        DEFAULT 0 COMMENT 'Montant total en FCFA',
    Recence_Jours   INT           DEFAULT NULL COMMENT 'Jours depuis dernier achat',
    Score_Recence   INT           DEFAULT 0 COMMENT 'Score récence (1-5)',
    Score_Frequence INT           DEFAULT 0 COMMENT 'Score fréquence (1-5)',
    Score_Montant   INT           DEFAULT 0 COMMENT 'Score montant (1-5)',
    Score_RFM       INT           DEFAULT 0 COMMENT 'Score RFM global',
    Segment_RFM     VARCHAR(50)   DEFAULT NULL COMMENT 'Segment RFM',
    Panier_Moyen    BIGINT        DEFAULT 0 COMMENT 'Panier moyen en FCFA',
    PRIMARY KEY (ID_Client),
    INDEX idx_rfm_seg (Segment_RFM)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Segmentation RFM';

CREATE TABLE scoring_client (
    ID_Client         VARCHAR(20)   NOT NULL COMMENT 'Référence client',
    Score_Recence     INT           DEFAULT 0 COMMENT 'Score récence (1-5)',
    Score_Frequence   INT           DEFAULT 0 COMMENT 'Score fréquence (1-5)',
    Score_Montant     INT           DEFAULT 0 COMMENT 'Score montant (1-5)',
    Score_Global      DECIMAL(5,2)  DEFAULT 0 COMMENT 'Score global (0-100)',
    Niveau_Fidelite   VARCHAR(30)   DEFAULT NULL COMMENT 'Niveau fidélité',
    Prob_Churn        DECIMAL(5,4)  DEFAULT 0 COMMENT 'Probabilité churn (0-1)',
    PRIMARY KEY (ID_Client),
    INDEX idx_sc_niveau (Niveau_Fidelite)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Scoring fidélité';

CREATE TABLE campagnes_marketing (
    ID_Campagne         VARCHAR(20)   NOT NULL COMMENT 'Identifiant campagne',
    Nom_Campagne        VARCHAR(200)  NOT NULL COMMENT 'Nom campagne',
    Date_Debut          DATE          NOT NULL COMMENT 'Date début',
    Date_Fin            DATE          DEFAULT NULL COMMENT 'Date fin',
    Type_Campagne       VARCHAR(50)   DEFAULT NULL COMMENT 'Type campagne',
    Objectif            VARCHAR(200)  DEFAULT NULL COMMENT 'Objectif',
    Budget_FCFA         BIGINT        DEFAULT 0 COMMENT 'Budget en FCFA',
    Nb_Cibles           INT           DEFAULT 0 COMMENT 'Nombre ciblés',
    Nb_Reponses         INT           DEFAULT 0 COMMENT 'Nombre réponses',
    Nb_Conversions      INT           DEFAULT 0 COMMENT 'Nombre conversions',
    Revenu_Genere       BIGINT        DEFAULT 0 COMMENT 'Revenu généré en FCFA',
    Taux_Reponse_Pct    DECIMAL(6,2)  DEFAULT 0 COMMENT 'Taux réponse %',
    Taux_Conversion_Pct DECIMAL(6,2)  DEFAULT 0 COMMENT 'Taux conversion %',
    ROI_Pct             DECIMAL(8,2)  DEFAULT 0 COMMENT 'ROI %',
    PRIMARY KEY (ID_Campagne)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Campagnes marketing';

CREATE TABLE satisfaction_client (
    ID_Sondage        VARCHAR(20)   NOT NULL COMMENT 'Identifiant sondage',
    Date_Sondage      DATE          NOT NULL COMMENT 'Date sondage',
    ID_Client         VARCHAR(20)   NOT NULL COMMENT 'Référence client',
    Canal_Sondage     VARCHAR(30)   DEFAULT NULL COMMENT 'Canal sondage',
    Score_Global      INT           DEFAULT NULL COMMENT 'Score global (1-10)',
    Score_Qualite     INT           DEFAULT NULL COMMENT 'Score qualité (1-10)',
    Score_Prix        INT           DEFAULT NULL COMMENT 'Score prix (1-10)',
    Score_Service     INT           DEFAULT NULL COMMENT 'Score service (1-10)',
    Score_Livraison   INT           DEFAULT NULL COMMENT 'Score livraison (1-10)',
    NPS_Categorie     VARCHAR(20)   DEFAULT NULL COMMENT 'Catégorie NPS',
    Recommande        VARCHAR(3)    DEFAULT NULL COMMENT 'Recommande (Oui/Non)',
    Commentaire       TEXT          DEFAULT NULL COMMENT 'Commentaire',
    PRIMARY KEY (ID_Sondage),
    INDEX idx_sat_nps (NPS_Categorie)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Satisfaction client';

CREATE TABLE retours_produits (
    ID_Retour              VARCHAR(20)   NOT NULL COMMENT 'Identifiant retour',
    Date_Retour            DATE          NOT NULL COMMENT 'Date retour',
    ID_Client              VARCHAR(20)   NOT NULL COMMENT 'Référence client',
    ID_Produit             VARCHAR(20)   NOT NULL COMMENT 'Référence produit',
    Motif                  VARCHAR(100)  DEFAULT NULL COMMENT 'Motif retour',
    Quantite               INT           DEFAULT 1 COMMENT 'Quantité retournée',
    Montant_Remboursement  BIGINT        DEFAULT 0 COMMENT 'Montant remboursement en FCFA',
    Statut                 VARCHAR(30)   DEFAULT 'En cours' COMMENT 'Statut',
    Delai_Traitement_Jours INT           DEFAULT NULL COMMENT 'Délai traitement (jours)',
    PRIMARY KEY (ID_Retour)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Retours produits';

-- ============================================================================
-- DOMAIN : RESSOURCES HUMAINES
-- ============================================================================

CREATE TABLE conges (
    ID_Conge      VARCHAR(20)   NOT NULL COMMENT 'Identifiant congé',
    ID_Employe    VARCHAR(20)   NOT NULL COMMENT 'Référence employé',
    Type_Conge    VARCHAR(50)   NOT NULL COMMENT 'Type de congé',
    Date_Debut    DATE          NOT NULL COMMENT 'Date début',
    Date_Fin      DATE          DEFAULT NULL COMMENT 'Date fin',
    Duree_Jours   INT           DEFAULT 0 COMMENT 'Durée en jours',
    Statut        VARCHAR(30)   DEFAULT 'En attente' COMMENT 'Statut',
    PRIMARY KEY (ID_Conge),
    INDEX idx_cong_emp (ID_Employe),
    CONSTRAINT fk_cong_emp FOREIGN KEY (ID_Employe) REFERENCES employes(ID_Employe) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Congés';

CREATE TABLE absenteisme (
    ID_Absence      VARCHAR(20)   NOT NULL COMMENT 'Identifiant absence',
    ID_Employe      VARCHAR(20)   NOT NULL COMMENT 'Référence employé',
    Date_Absence    DATE          NOT NULL COMMENT 'Date absence',
    Motif           VARCHAR(100)  DEFAULT NULL COMMENT 'Motif',
    Duree_Jours     INT           DEFAULT 1 COMMENT 'Durée jours',
    Heures_Absence  DECIMAL(5,2)  DEFAULT 0 COMMENT 'Heures absence',
    Justifiee       VARCHAR(3)    DEFAULT 'Non' COMMENT 'Justifiée (Oui/Non)',
    PRIMARY KEY (ID_Absence),
    INDEX idx_abs_emp (ID_Employe),
    CONSTRAINT fk_abs_emp FOREIGN KEY (ID_Employe) REFERENCES employes(ID_Employe) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Absentéisme';

CREATE TABLE formations (
    ID_Formation      VARCHAR(20)   NOT NULL COMMENT 'Identifiant formation',
    ID_Employe        VARCHAR(20)   NOT NULL COMMENT 'Référence employé',
    Theme             VARCHAR(200)  NOT NULL COMMENT 'Thème',
    Date_Debut        DATE          NOT NULL COMMENT 'Date début',
    Date_Fin          DATE          DEFAULT NULL COMMENT 'Date fin',
    Duree_Jours       INT           DEFAULT 0 COMMENT 'Durée jours',
    Formateur         VARCHAR(100)  DEFAULT NULL COMMENT 'Formateur',
    Cout_Unitaire     INT           DEFAULT 0 COMMENT 'Coût en FCFA',
    Statut            VARCHAR(30)   DEFAULT 'Planifiée' COMMENT 'Statut',
    Evaluation_Pct    DECIMAL(5,2)  DEFAULT NULL COMMENT 'Note (0-100)',
    PRIMARY KEY (ID_Formation),
    INDEX idx_form_emp (ID_Employe),
    CONSTRAINT fk_form_emp FOREIGN KEY (ID_Employe) REFERENCES employes(ID_Employe) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Formations';

CREATE TABLE evaluations (
    ID_Evaluation        VARCHAR(20)   NOT NULL COMMENT 'Identifiant évaluation',
    ID_Employe           VARCHAR(20)   NOT NULL COMMENT 'Référence employé',
    Annee_Evaluation     INT           NOT NULL COMMENT 'Année évaluation',
    Score_Global         DECIMAL(5,2)  DEFAULT NULL COMMENT 'Score global (0-100)',
    Competence_Technique DECIMAL(5,2)  DEFAULT NULL COMMENT 'Compétence technique (0-100)',
    Qualite_Travail      DECIMAL(5,2)  DEFAULT NULL COMMENT 'Qualité travail (0-100)',
    Productivite         DECIMAL(5,2)  DEFAULT NULL COMMENT 'Productivité (0-100)',
    Esprit_Equipe        DECIMAL(5,2)  DEFAULT NULL COMMENT 'Esprit équipe (0-100)',
    Initiative           DECIMAL(5,2)  DEFAULT NULL COMMENT 'Initiative (0-100)',
    Communication        DECIMAL(5,2)  DEFAULT NULL COMMENT 'Communication (0-100)',
    Respect_Delais       DECIMAL(5,2)  DEFAULT NULL COMMENT 'Respect délais (0-100)',
    Leadership           DECIMAL(5,2)  DEFAULT NULL COMMENT 'Leadership (0-100)',
    Commentaire_Manager  TEXT          DEFAULT NULL COMMENT 'Commentaire manager',
    Objectif_Annee_Suivante TEXT       DEFAULT NULL COMMENT 'Objectifs année suivante',
    PRIMARY KEY (ID_Evaluation),
    UNIQUE INDEX idx_eval_emp_ann (ID_Employe, Annee_Evaluation),
    CONSTRAINT fk_eval_emp FOREIGN KEY (ID_Employe) REFERENCES employes(ID_Employe) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Évaluations performance';

CREATE TABLE recrutements (
    ID_Recrutement           VARCHAR(20)   NOT NULL COMMENT 'Identifiant recrutement',
    Date_Publication         DATE          DEFAULT NULL COMMENT 'Date publication',
    Service                  VARCHAR(80)   DEFAULT NULL COMMENT 'Service',
    Poste                    VARCHAR(100)  DEFAULT NULL COMMENT 'Poste',
    Source                   VARCHAR(80)   DEFAULT NULL COMMENT 'Source recrutement',
    Nb_Candidats             INT           DEFAULT 0 COMMENT 'Nombre candidats',
    Nb_Interviews            INT           DEFAULT 0 COMMENT 'Nombre interviews',
    Statut                   VARCHAR(30)   DEFAULT 'Ouvert' COMMENT 'Statut',
    Date_Pourvu              DATE          DEFAULT NULL COMMENT 'Date pourvu',
    Delai_Recrutement_Jours  INT           DEFAULT NULL COMMENT 'Délai jours',
    Cout_Recrutement         INT           DEFAULT 0 COMMENT 'Coût en FCFA',
    PRIMARY KEY (ID_Recrutement)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Recrutements';

CREATE TABLE kpi_rh (
    Periode                VARCHAR(10)    NOT NULL COMMENT 'Période (AAAA-MM)',
    Annee                  INT            NOT NULL COMMENT 'Année',
    Mois                   INT            NOT NULL COMMENT 'Mois (1-12)',
    Effectif_Actif         INT            DEFAULT 0 COMMENT 'Effectif actif',
    Masse_Salariale        BIGINT         DEFAULT 0 COMMENT 'Masse salariale en FCFA',
    Taux_Turnover_Pct      DECIMAL(6,2)   DEFAULT 0 COMMENT 'Taux turnover %',
    Taux_Absenteisme_Pct   DECIMAL(6,2)   DEFAULT 0 COMMENT 'Taux absentéisme %',
    Anciennete_Moy_Annees  DECIMAL(5,2)   DEFAULT 0 COMMENT 'Ancienneté moyenne (années)',
    Performance_Moyenne    DECIMAL(5,2)   DEFAULT 0 COMMENT 'Performance moyenne (0-100)',
    Pct_Femmes             DECIMAL(6,2)   DEFAULT 0 COMMENT 'Pourcentage femmes',
    Cout_Formation_Mois    BIGINT         DEFAULT 0 COMMENT 'Coût formation en FCFA',
    Nb_Recrutements_Mois   INT            DEFAULT 0 COMMENT 'Recrutements du mois',
    Nb_Departs_Mois        INT            DEFAULT 0 COMMENT 'Départs du mois',
    PRIMARY KEY (Periode)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='KPI RH mensuels';

-- ============================================================================
-- VÉRIFICATION
-- ============================================================================
-- SHOW TABLES;
