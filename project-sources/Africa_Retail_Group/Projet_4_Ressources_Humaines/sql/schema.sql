-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 4 : RESSOURCES HUMAINES
-- ============================================================================
-- Fichier : schema.sql
-- Description : Création des tables pour le module Ressources Humaines
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- Auteur : Équipe Data Africa Retail Group
-- Date : 2024
-- ============================================================================

-- Suppression des tables si elles existent (ordre inverse des dépendances)
DROP TABLE IF EXISTS kpi_rh;
DROP TABLE IF EXISTS recrutements;
DROP TABLE IF EXISTS evaluations;
DROP TABLE IF EXISTS formations;
DROP TABLE IF EXISTS absenteisme;
DROP TABLE IF EXISTS conges;
DROP TABLE IF EXISTS employes;

-- ============================================================================
-- TABLE : employes
-- Description : Répertoire principal des employés
-- ============================================================================
CREATE TABLE employes (
    ID_Employe       VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique de l\'employé',
    Prenom           VARCHAR(80)   NOT NULL COMMENT 'Prénom de l\'employé',
    Nom              VARCHAR(80)   NOT NULL COMMENT 'Nom de famille de l\'employé',
    Sexe             VARCHAR(10)   DEFAULT NULL COMMENT 'Sexe (M/F)',
    Age              INT           DEFAULT NULL COMMENT 'Âge de l\'employé',
    Date_Embauche    DATE          DEFAULT NULL COMMENT 'Date d\'embauche',
    Service          VARCHAR(80)   DEFAULT NULL COMMENT 'Service / Département',
    Poste            VARCHAR(100)  DEFAULT NULL COMMENT 'Intitulé du poste',
    Salaire_Base     INT           DEFAULT NULL COMMENT 'Salaire de base mensuel en FCFA',
    Prime            INT           DEFAULT NULL COMMENT 'Prime mensuelle en FCFA',
    Ville            VARCHAR(80)   DEFAULT NULL COMMENT 'Ville d\'affectation',
    Pays             VARCHAR(80)   DEFAULT NULL COMMENT 'Pays d\'affectation',
    Statut           VARCHAR(30)   DEFAULT 'Actif' COMMENT 'Statut (Actif, Inactif, Démission, Licenciement)',
    Niveau_Formation VARCHAR(50)   DEFAULT NULL COMMENT 'Niveau de formation (Bac, Licence, Master, etc.)',

    PRIMARY KEY (ID_Employe),
    INDEX idx_employes_nom (Nom, Prenom),
    INDEX idx_employes_service (Service),
    INDEX idx_employes_poste (Poste),
    INDEX idx_employes_ville (Ville),
    INDEX idx_employes_pays (Pays),
    INDEX idx_employes_statut (Statut),
    INDEX idx_employes_date_embauche (Date_Embauche),
    INDEX idx_employes_sexe (Sexe)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Répertoire des employés Africa Retail Group';

-- ============================================================================
-- TABLE : conges
-- Description : Suivi des demandes et autorisations de congé
-- ============================================================================
CREATE TABLE conges (
    ID_Conge      VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique du congé',
    ID_Employe    VARCHAR(20)   NOT NULL COMMENT 'Référence vers l\'employé',
    Type_Conge    VARCHAR(50)   NOT NULL COMMENT 'Type de congé (Annuel, Maladie, Maternité, etc.)',
    Date_Debut    DATE          NOT NULL COMMENT 'Date de début du congé',
    Date_Fin      DATE          DEFAULT NULL COMMENT 'Date de fin du congé',
    Duree_Jours   INT           DEFAULT 0 COMMENT 'Durée en jours ouvrables',
    Statut        VARCHAR(30)   DEFAULT 'En attente' COMMENT 'Statut (En attente, Approuvé, Refusé, Annulé)',

    PRIMARY KEY (ID_Conge),
    INDEX idx_conges_employe (ID_Employe),
    INDEX idx_conges_type (Type_Conge),
    INDEX idx_conges_dates (Date_Debut, Date_Fin),
    INDEX idx_conges_statut (Statut),

    CONSTRAINT fk_conges_employe
        FOREIGN KEY (ID_Employe) REFERENCES employes(ID_Employe)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Suivi des congés Africa Retail Group';

-- ============================================================================
-- TABLE : absenteisme
-- Description : Suivi de l'absentéisme (non-planifié)
-- ============================================================================
CREATE TABLE absenteisme (
    ID_Absence      VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique de l\'absence',
    ID_Employe      VARCHAR(20)   NOT NULL COMMENT 'Référence vers l\'employé',
    Date_Absence    DATE          NOT NULL COMMENT 'Date de l\'absence',
    Motif           VARCHAR(100)  DEFAULT NULL COMMENT 'Motif de l\'absence (Maladie, Personnel, etc.)',
    Duree_Jours     INT           DEFAULT 1 COMMENT 'Durée en jours',
    Heures_Absence  DECIMAL(5,2)  DEFAULT 0 COMMENT 'Nombre d\'heures d\'absence',
    Justifiee       VARCHAR(3)    DEFAULT 'Non' COMMENT 'Absence justifiée (Oui/Non)',

    PRIMARY KEY (ID_Absence),
    INDEX idx_absence_employe (ID_Employe),
    INDEX idx_absence_date (Date_Absence),
    INDEX idx_absence_motif (Motif),
    INDEX idx_absence_justifiee (Justifiee),

    CONSTRAINT fk_absence_employe
        FOREIGN KEY (ID_Employe) REFERENCES employes(ID_Employe)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Suivi de l\'absentéisme Africa Retail Group';

-- ============================================================================
-- TABLE : formations
-- Description : Suivi des formations suivies par les employés
-- ============================================================================
CREATE TABLE formations (
    ID_Formation      VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique de la formation',
    ID_Employe        VARCHAR(20)   NOT NULL COMMENT 'Référence vers l\'employé',
    Theme             VARCHAR(200)  NOT NULL COMMENT 'Thème de la formation',
    Date_Debut        DATE          NOT NULL COMMENT 'Date de début de la formation',
    Date_Fin          DATE          DEFAULT NULL COMMENT 'Date de fin de la formation',
    Duree_Jours       INT           DEFAULT 0 COMMENT 'Durée en jours',
    Formateur         VARCHAR(100)  DEFAULT NULL COMMENT 'Nom du formateur / organisme',
    Cout_Unitaire     INT           DEFAULT 0 COMMENT 'Coût de la formation en FCFA',
    Statut            VARCHAR(30)   DEFAULT 'Planifiée' COMMENT 'Statut (Planifiée, En cours, Terminée, Annulée)',
    Evaluation_Pct    DECIMAL(5,2)  DEFAULT NULL COMMENT 'Note d\'évaluation de la formation (0-100)',

    PRIMARY KEY (ID_Formation),
    INDEX idx_formations_employe (ID_Employe),
    INDEX idx_formations_theme (Theme),
    INDEX idx_formations_dates (Date_Debut, Date_Fin),
    INDEX idx_formations_statut (Statut),
    INDEX idx_formations_cout (Cout_Unitaire),

    CONSTRAINT fk_formations_employe
        FOREIGN KEY (ID_Employe) REFERENCES employes(ID_Employe)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Suivi des formations Africa Retail Group';

-- ============================================================================
-- TABLE : evaluations
-- Description : Évaluations annuelles de performance
-- ============================================================================
CREATE TABLE evaluations (
    ID_Evaluation        VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique de l\'évaluation',
    ID_Employe           VARCHAR(20)   NOT NULL COMMENT 'Référence vers l\'employé',
    Annee_Evaluation     INT           NOT NULL COMMENT 'Année de l\'évaluation',
    Score_Global         DECIMAL(5,2)  DEFAULT NULL COMMENT 'Score global (0-100)',
    Competence_Technique DECIMAL(5,2)  DEFAULT NULL COMMENT 'Score compétence technique (0-100)',
    Qualite_Travail      DECIMAL(5,2)  DEFAULT NULL COMMENT 'Score qualité du travail (0-100)',
    Productivite         DECIMAL(5,2)  DEFAULT NULL COMMENT 'Score productivité (0-100)',
    Esprit_Equipe        DECIMAL(5,2)  DEFAULT NULL COMMENT 'Score esprit d\'équipe (0-100)',
    Initiative           DECIMAL(5,2)  DEFAULT NULL COMMENT 'Score initiative (0-100)',
    Communication        DECIMAL(5,2)  DEFAULT NULL COMMENT 'Score communication (0-100)',
    Respect_Delais       DECIMAL(5,2)  DEFAULT NULL COMMENT 'Score respect des délais (0-100)',
    Leadership           DECIMAL(5,2)  DEFAULT NULL COMMENT 'Score leadership (0-100)',
    Commentaire_Manager  TEXT          DEFAULT NULL COMMENT 'Commentaire du manager',
    Objectif_Annee_Suivante TEXT       DEFAULT NULL COMMENT 'Objectifs pour l\'année suivante',

    PRIMARY KEY (ID_Evaluation),
    INDEX idx_eval_employe (ID_Employe),
    INDEX idx_eval_annee (Annee_Evaluation),
    INDEX idx_eval_score (Score_Global),
    UNIQUE INDEX idx_eval_employe_annee (ID_Employe, Annee_Evaluation),

    CONSTRAINT fk_eval_employe
        FOREIGN KEY (ID_Employe) REFERENCES employes(ID_Employe)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Évaluations de performance Africa Retail Group';

-- ============================================================================
-- TABLE : recrutements
-- Description : Suivi du processus de recrutement
-- ============================================================================
CREATE TABLE recrutements (
    ID_Recrutement           VARCHAR(20)   NOT NULL COMMENT 'Identifiant unique du recrutement',
    Date_Publication         DATE          DEFAULT NULL COMMENT 'Date de publication de l\'offre',
    Service                  VARCHAR(80)   DEFAULT NULL COMMENT 'Service concerné',
    Poste                    VARCHAR(100)  DEFAULT NULL COMMENT 'Poste à pourvoir',
    Source                   VARCHAR(80)   DEFAULT NULL COMMENT 'Source de recrutement (LinkedIn, Site web, etc.)',
    Nb_Candidats             INT           DEFAULT 0 COMMENT 'Nombre de candidats reçus',
    Nb_Interviews            INT           DEFAULT 0 COMMENT 'Nombre d\'entretiens réalisés',
    Statut                   VARCHAR(30)   DEFAULT 'Ouvert' COMMENT 'Statut (Ouvert, En cours, Pourvu, Annulé)',
    Date_Pourvu              DATE          DEFAULT NULL COMMENT 'Date à laquelle le poste a été pourvu',
    Delai_Recrutement_Jours  INT           DEFAULT NULL COMMENT 'Délai de recrutement en jours',
    Cout_Recrutement         INT           DEFAULT 0 COMMENT 'Coût total du recrutement en FCFA',

    PRIMARY KEY (ID_Recrutement),
    INDEX idx_recrut_service (Service),
    INDEX idx_recrut_poste (Poste),
    INDEX idx_recrut_source (Source),
    INDEX idx_recrut_statut (Statut),
    INDEX idx_recrut_dates (Date_Publication, Date_Pourvu)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Suivi des recrutements Africa Retail Group';

-- ============================================================================
-- TABLE : kpi_rh
-- Description : Indicateurs clés RH mensuels
-- ============================================================================
CREATE TABLE kpi_rh (
    Periode                VARCHAR(10)    NOT NULL COMMENT 'Période (format AAAA-MM)',
    Annee                  INT            NOT NULL COMMENT 'Année',
    Mois                   INT            NOT NULL COMMENT 'Mois (1-12)',
    Effectif_Actif         INT            DEFAULT 0 COMMENT 'Nombre d\'employés actifs',
    Masse_Salariale        BIGINT         DEFAULT 0 COMMENT 'Masse salariale totale en FCFA',
    Taux_Turnover_Pct      DECIMAL(6,2)   DEFAULT 0 COMMENT 'Taux de turnover en %',
    Taux_Absenteisme_Pct   DECIMAL(6,2)   DEFAULT 0 COMMENT 'Taux d\'absentéisme en %',
    Anciennete_Moy_Annees  DECIMAL(5,2)   DEFAULT 0 COMMENT 'Ancienneté moyenne en années',
    Performance_Moyenne    DECIMAL(5,2)   DEFAULT 0 COMMENT 'Performance moyenne (0-100)',
    Pct_Femmes             DECIMAL(6,2)   DEFAULT 0 COMMENT 'Pourcentage de femmes dans l\'effectif',
    Cout_Formation_Mois    BIGINT         DEFAULT 0 COMMENT 'Coût des formations du mois en FCFA',
    Nb_Recrutements_Mois   INT            DEFAULT 0 COMMENT 'Nombre de recrutements du mois',
    Nb_Departs_Mois        INT            DEFAULT 0 COMMENT 'Nombre de départs du mois',

    PRIMARY KEY (Periode),
    INDEX idx_kpi_annee (Annee),
    INDEX idx_kpi_mois (Mois, Annee)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='KPI RH mensuels Africa Retail Group';

-- ============================================================================
-- VÉRIFICATION DES TABLES CRÉÉES
-- ============================================================================
-- SHOW TABLES;
-- DESCRIBE employes;
-- DESCRIBE conges;
-- DESCRIBE absenteisme;
-- DESCRIBE formations;
-- DESCRIBE evaluations;
-- DESCRIBE recrutements;
-- DESCRIBE kpi_rh;
