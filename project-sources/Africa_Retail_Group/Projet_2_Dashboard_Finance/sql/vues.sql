-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 2 : DASHBOARD FINANCE
-- ============================================================================
-- Fichier : vues.sql
-- Description : 10 vues utiles pour le reporting financier
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- Suppression des vues existantes
DROP VIEW IF EXISTS v_compte_resultat;
DROP VIEW IF EXISTS v_bilan_simplifie;
DROP VIEW IF EXISTS v_tresorerie_mensuelle;
DROP VIEW IF EXISTS v_ecarts_budget;
DROP VIEW IF EXISTS v_ratios_financiers_mensuels;
DROP VIEW IF EXISTS v_grand_livre;
DROP VIEW IF EXISTS v_balance_generale;
DROP VIEW IF EXISTS v_structure_charges;
DROP VIEW IF EXISTS v_flux_tresorerie_cumule;
DROP VIEW IF EXISTS v_tableau_bord_finance;

-- ============================================================================
-- VUE 1 : Compte de résultat synthétique
-- Description : Vue du compte de résultat avec calculs de taux
-- ============================================================================
CREATE VIEW v_compte_resultat AS
SELECT Periode, Annee, Mois,
       Chiffre_Affaires,
       Cout_Marchandises,
       Marge_Brute,
       ROUND(Marge_Brute * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Taux_Marge_Brute_Pct,
       Charges_Personnel,
       Charges_Operationnelles,
       EBITDA,
       ROUND(EBITDA * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Taux_EBITDA_Calc_Pct,
       Amortissements,
       Resultat_Exploitation,
       Charges_Financieres,
       Resultat_Avant_Impot,
       Impot_Societe,
       Resultat_Net,
       ROUND(Resultat_Net * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Taux_Marge_Nette_Calc_Pct
FROM resultats_mensuels
ORDER BY Periode;
-- Utilisation : SELECT * FROM v_compte_resultat WHERE Annee = 2024;

-- ============================================================================
-- VUE 2 : Bilan simplifié (à partir des écritures et balance)
-- Description : Vue des soldes de comptes de bilan par période
-- ============================================================================
CREATE VIEW v_bilan_simplifie AS
SELECT b.Periode,
       c.Classe,
       c.Type,
       b.ID_Compte,
       c.Libelle,
       b.Total_Debit,
       b.Total_Credit,
       b.Solde,
       CASE
           WHEN c.Classe IN ('1', '2', '3', '4') AND b.Solde > 0 THEN 'Net débiteur'
           WHEN c.Classe IN ('1', '4', '5') AND b.Solde < 0 THEN 'Net créditeur'
           ELSE 'Autre'
       END AS Position_Bilan
FROM balance b
JOIN comptes c ON b.ID_Compte = c.ID_Compte
WHERE c.Classe IN ('1', '2', '3', '4', '5')
ORDER BY b.Periode, c.Classe, b.ID_Compte;
-- Utilisation : SELECT * FROM v_bilan_simplifie WHERE Periode = '2024-06';

-- ============================================================================
-- VUE 3 : Trésorerie mensuelle avec indicateurs
-- Description : Vue de suivi de trésorerie avec calculs dérivés
-- ============================================================================
CREATE VIEW v_tresorerie_mensuelle AS
SELECT Periode, Annee, Mois,
       Solde_Debut,
       Encaissements,
       Decaissements,
       Flux_Net,
       Solde_Fin,
       ROUND(Encaissements * 100.0 / NULLIF(Encaissements + Decaissements, 0), 2) AS Taux_Encaissement_Pct,
       ROUND(Flux_Net * 100.0 / NULLIF(Solde_Debut, 0), 2) AS Variation_Tresorerie_Pct,
       CASE
           WHEN Flux_Net > 0 THEN 'Excédent'
           WHEN Flux_Net = 0 THEN 'Équilibre'
           ELSE 'Déficit'
       END AS Statut_Flux
FROM tresorerie
ORDER BY Periode;
-- Utilisation : SELECT * FROM v_tresorerie_mensuelle WHERE Statut_Flux = 'Déficit';

-- ============================================================================
-- VUE 4 : Écarts budget vs réalisé
-- Description : Vue des écarts budgétaires avec analyse
-- ============================================================================
CREATE VIEW v_ecarts_budget AS
SELECT Periode, Annee, Mois,
       Budget_Ventes, Realise_Ventes,
       Realise_Ventes - Budget_Ventes AS Ecart_Ventes_FCFA,
       ROUND((Realise_Ventes - Budget_Ventes) * 100.0 / NULLIF(Budget_Ventes, 0), 2) AS Ecart_Ventes_Pct,
       Budget_Achats, Realise_Achats,
       Realise_Achats - Budget_Achats AS Ecart_Achats_FCFA,
       ROUND((Realise_Achats - Budget_Achats) * 100.0 / NULLIF(Budget_Achats, 0), 2) AS Ecart_Achats_Pct,
       Budget_Personnel, Realise_Personnel,
       Realise_Personnel - Budget_Personnel AS Ecart_Personnel_FCFA,
       Budget_EBITDA, Realise_EBITDA,
       Realise_EBITDA - Budget_EBITDA AS Ecart_EBITDA_FCFA,
       ROUND((Realise_EBITDA - Budget_EBITDA) * 100.0 / NULLIF(Budget_EBITDA, 0), 2) AS Ecart_EBITDA_Pct
FROM budget
ORDER BY Periode;
-- Utilisation : SELECT * FROM v_ecarts_budget WHERE Ecart_EBITDA_Pct < -5;

-- ============================================================================
-- VUE 5 : Ratios financiers mensuels
-- Description : Vue des ratios avec appréciations
-- ============================================================================
CREATE VIEW v_ratios_financiers_mensuels AS
SELECT Periode, Annee, Mois,
       Ratio_Liquidite,
       CASE
           WHEN Ratio_Liquidite >= 1.5 THEN 'Bon'
           WHEN Ratio_Liquidite >= 1.0 THEN 'Acceptable'
           ELSE 'Insuffisant'
       END AS Appr_Liquidite,
       Ratio_Endettement,
       CASE
           WHEN Ratio_Endettement <= 0.5 THEN 'Faible'
           WHEN Ratio_Endettement <= 0.75 THEN 'Modéré'
           ELSE 'Élevé'
       END AS Appr_Endettement,
       ROE_Pct,
       Marge_Brute_Pct,
       Marge_Nette_Pct,
       Taux_EBITDA_Pct,
       Rotation_Stocks_Jours,
       Delai_Client_Jours,
       Delai_Fournisseur_Jours,
       Rotation_Stocks_Jours + Delai_Client_Jours - Delai_Fournisseur_Jours AS CCC_Jours
FROM ratios_financiers
ORDER BY Periode;
-- Utilisation : SELECT * FROM v_ratios_financiers_mensuels WHERE Appr_Liquidite = 'Insuffisant';

-- ============================================================================
-- VUE 6 : Grand livre avec libellés
-- Description : Vue du grand livre avec détails complets
-- ============================================================================
CREATE VIEW v_grand_livre AS
SELECT e.ID_Ecriture, e.Date_Ecriture, e.Numero_Piece, e.Journal,
       e.ID_Compte, c.Libelle AS Libelle_Compte, c.Type AS Type_Compte, c.Classe,
       e.Libelle_Ecriture, e.Debit, e.Credit,
       e.Debit - e.Credit AS Montant_Net_FCFA,
       e.Pays
FROM ecritures_comptables e
JOIN comptes c ON e.ID_Compte = c.ID_Compte
ORDER BY e.Date_Ecriture, e.Journal, e.ID_Compte;
-- Utilisation : SELECT * FROM v_grand_livre WHERE Journal = 'VTE' AND Classe = '7';

-- ============================================================================
-- VUE 7 : Balance générale avec totaux
-- Description : Vue de la balance générale avec cumuls
-- ============================================================================
CREATE VIEW v_balance_generale AS
SELECT b.Periode, b.ID_Compte, c.Libelle, c.Type, c.Classe,
       b.Total_Debit, b.Total_Credit, b.Solde,
       CASE
           WHEN b.Solde > 0 THEN 'Débiteur'
           WHEN b.Solde < 0 THEN 'Créditeur'
           ELSE 'Nul'
       END AS Nature_Solde,
       ROUND(b.Solde * 100.0 / NULLIF(SUM(ABS(b.Solde)) OVER (PARTITION BY b.Periode), 0), 2) AS Poids_Pct
FROM balance b
JOIN comptes c ON b.ID_Compte = c.ID_Compte
ORDER BY b.Periode, c.Classe, b.ID_Compte;
-- Utilisation : SELECT * FROM v_balance_generale WHERE Periode = '2024-03' AND Classe = '7';

-- ============================================================================
-- VUE 8 : Structure des charges
-- Description : Vue de la structure des charges en % du CA
-- ============================================================================
CREATE VIEW v_structure_charges AS
SELECT Periode, Annee, Mois,
       Chiffre_Affaires,
       Cout_Marchandises,
       ROUND(Cout_Marchandises * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Pct_Cout_March,
       Charges_Personnel,
       ROUND(Charges_Personnel * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Pct_Charges_Pers,
       Charges_Operationnelles,
       ROUND(Charges_Operationnelles * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Pct_Charges_Ope,
       Amortissements,
       ROUND(Amortissements * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Pct_Amort,
       Charges_Financieres,
       ROUND(Charges_Financieres * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Pct_Charges_Fin,
       Impot_Societe,
       ROUND(Impot_Societe * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Pct_Impot
FROM resultats_mensuels
ORDER BY Periode;
-- Utilisation : SELECT * FROM v_structure_charges WHERE Annee = 2024;

-- ============================================================================
-- VUE 9 : Flux de trésorerie cumulé
-- Description : Vue des flux de trésorerie avec cumuls annuels
-- ============================================================================
CREATE VIEW v_flux_tresorerie_cumule AS
SELECT t.Periode, t.Annee, t.Mois,
       t.Solde_Debut, t.Encaissements, t.Decaissements, t.Flux_Net, t.Solde_Fin,
       (SELECT SUM(t2.Flux_Net)
        FROM tresorerie t2
        WHERE t2.Annee = t.Annee AND t2.Mois <= t.Mois) AS Flux_Cumul_Annuel_FCFA,
       (SELECT SUM(t2.Encaissements)
        FROM tresorerie t2
        WHERE t2.Annee = t.Annee AND t2.Mois <= t.Mois) AS Encaissements_Cumules_FCFA,
       (SELECT SUM(t2.Decaissements)
        FROM tresorerie t2
        WHERE t2.Annee = t.Annee AND t2.Mois <= t.Mois) AS Decaissements_Cumules_FCFA
FROM tresorerie t
ORDER BY t.Periode;
-- Utilisation : SELECT * FROM v_flux_tresorerie_cumule WHERE Annee = 2024;

-- ============================================================================
-- VUE 10 : Tableau de bord financier consolidé
-- Description : Vue récapitulative pour le dashboard direction
-- ============================================================================
CREATE VIEW v_tableau_bord_finance AS
SELECT r.Periode, r.Annee, r.Mois,
       r.Chiffre_Affaires,
       r.Marge_Brute,
       r.Marge_Brute_Pct,
       r.EBITDA,
       r.Taux_EBITDA_Pct,
       r.Resultat_Net,
       r.Marge_Nette_Pct,
       t.Solde_Fin AS Tresorerie_FCFA,
       t.Flux_Net AS Flux_Tresorerie_Mois_FCFA,
       b.Budget_Ventes,
       b.Realise_Ventes,
       ROUND((b.Realise_Ventes - b.Budget_Ventes) * 100.0 / NULLIF(b.Budget_Ventes, 0), 2) AS Realisation_Budget_Pct,
       rf.Ratio_Liquidite,
       rf.Ratio_Endettement,
       rf.ROE_Pct,
       rf.Delai_Client_Jours,
       rf.Delai_Fournisseur_Jours,
       rf.Rotation_Stocks_Jours
FROM resultats_mensuels r
JOIN tresorerie t ON r.Periode = t.Periode
JOIN budget b ON r.Periode = b.Periode
JOIN ratios_financiers rf ON r.Periode = rf.Periode
ORDER BY r.Periode;
-- Utilisation : SELECT * FROM v_tableau_bord_finance WHERE Annee = 2024;
