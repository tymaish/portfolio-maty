-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 2 : DASHBOARD FINANCE
-- ============================================================================
-- Fichier : requetes_intermediaire.sql
-- Description : 15 requêtes SQL de niveau intermédiaire - Module Finance
-- Compétences : JOINs, sous-requêtes, CASE, agrégats avancés
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- ============================================================================
-- REQUÊTE 1 : Grand livre avec libellé des comptes
-- Question métier : Quel est le détail des écritures avec les noms de comptes ?
-- Compétence : JOIN + sélection multi-tables
-- ============================================================================
SELECT e.ID_Ecriture, e.Date_Ecriture, e.Journal,
       e.ID_Compte, c.Libelle AS Libelle_Compte, c.Type,
       e.Libelle_Ecriture, e.Debit, e.Credit,
       e.Debit - e.Credit AS Solde_Ecriture_FCFA
FROM ecritures_comptables e
JOIN comptes c ON e.ID_Compte = c.ID_Compte
ORDER BY e.Date_Ecriture, e.Journal, e.ID_Compte;
-- Exemple de résultat : Grand livre avec intitulés des comptes

-- ============================================================================
-- REQUÊTE 2 : Balance générale avec libellés
-- Question métier : Quelle est la balance générale avec les noms de comptes ?
-- Compétence : JOIN entre balance et comptes
-- ============================================================================
SELECT b.Periode, b.ID_Compte, c.Libelle, c.Type, c.Classe,
       b.Total_Debit, b.Total_Credit, b.Solde,
       CASE
           WHEN b.Solde > 0 THEN 'Solde débiteur'
           WHEN b.Solde < 0 THEN 'Solde créditeur'
           ELSE 'Solde nul'
       END AS Nature_Solde
FROM balance b
JOIN comptes c ON b.ID_Compte = c.ID_Compte
ORDER BY b.Periode, c.Classe, b.ID_Compte;
-- Exemple de résultat : Balance avec nature du solde

-- ============================================================================
-- REQUÊTE 3 : Compte de résultat mensuel avec calculs dérivés
-- Question métier : Quel est le compte de résultat avec les taux de marge ?
-- Compétence : CASE + calculs dérivés
-- ============================================================================
SELECT Periode, Annee, Mois,
       Chiffre_Affaires,
       Cout_Marchandises,
       Marge_Brute,
       ROUND(Marge_Brute * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Taux_Marge_Brute_Calc_Pct,
       Charges_Personnel,
       Charges_Operationnelles,
       EBITDA,
       ROUND(EBITDA * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Taux_EBITDA_Calc_Pct,
       Resultat_Net,
       ROUND(Resultat_Net * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Taux_Marge_Nette_Calc_Pct
FROM resultats_mensuels
ORDER BY Periode;
-- Exemple de résultat : Compte de résultat avec ratios calculés

-- ============================================================================
-- REQUÊTE 4 : Écarts budget vs réalisé avec analyse
-- Question métier : Quelles sont les catégories budgétaires en dépassement ?
-- Compétence : CASE + calculs conditionnels
-- ============================================================================
SELECT Periode, Annee, Mois,
       Budget_Ventes, Realise_Ventes,
       Realise_Ventes - Budget_Ventes AS Ecart_Ventes_FCFA,
       CASE
           WHEN Realise_Ventes >= Budget_Ventes THEN 'Objectif atteint'
           WHEN Realise_Ventes >= Budget_Ventes * 0.9 THEN 'Proche de l\'objectif'
           ELSE 'Sous-objectif'
       END AS Statut_Ventes,
       Budget_EBITDA, Realise_EBITDA,
       Realise_EBITDA - Budget_EBITDA AS Ecart_EBITDA_FCFA,
       CASE
           WHEN Realise_EBITDA >= Budget_EBITDA THEN 'EBITDA conforme'
           ELSE 'EBITDA en dessous'
       END AS Statut_EBITDA
FROM budget
ORDER BY Periode;
-- Exemple de résultat : Analyse budgétaire avec statuts

-- ============================================================================
-- REQUÊTE 5 : Flux de trésorerie cumulé
-- Question métier : Comment évolue la trésorerie cumulée sur l'année ?
-- Compétence : Sous-requête pour cumul
-- ============================================================================
SELECT t1.Periode, t1.Annee, t1.Mois,
       t1.Solde_Debut, t1.Encaissements, t1.Decaissements,
       t1.Flux_Net, t1.Solde_Fin,
       (SELECT SUM(t2.Flux_Net)
        FROM tresorerie t2
        WHERE t2.Annee = t1.Annee
          AND t2.Mois <= t1.Mois) AS Flux_Cumul_Annee_FCFA
FROM tresorerie t1
ORDER BY t1.Periode;
-- Exemple de résultat : Trésorerie avec flux cumulé annuel

-- ============================================================================
-- REQUÊTE 6 : Comparaison des résultats mensuels entre deux années
-- Question métier : Comment les résultats comparent-ils d'une année à l'autre ?
-- Compétence : Auto-jointure sur table resultats_mensuels
-- ============================================================================
SELECT r1.Mois,
       r1.Chiffre_Affaires AS CA_Annee_N_FCFA,
       r2.Chiffre_Affaires AS CA_Annee_N1_FCFA,
       r1.Chiffre_Affaires - r2.Chiffre_Affaires AS Variation_CA_FCFA,
       ROUND((r1.Chiffre_Affaires - r2.Chiffre_Affaires) * 100.0
             / NULLIF(r2.Chiffre_Affaires, 0), 2) AS Croissance_CA_Pct,
       r1.Resultat_Net AS RN_Annee_N_FCFA,
       r2.Resultat_Net AS RN_Annee_N1_FCFA,
       ROUND((r1.Resultat_Net - r2.Resultat_Net) * 100.0
             / NULLIF(ABS(r2.Resultat_Net), 0), 2) AS Variation_RN_Pct
FROM resultats_mensuels r1
JOIN resultats_mensuels r2 ON r1.Mois = r2.Mois AND r1.Annee = r2.Annee + 1
ORDER BY r1.Mois;
-- Exemple de résultat : Comparaison N vs N-1 avec taux de croissance

-- ============================================================================
-- REQUÊTE 7 : Ventilation des charges par classe comptable
-- Question métier : Comment se répartissent les charges par classe ?
-- Compétence : JOIN + GROUP BY + filtrage
-- ============================================================================
SELECT c.Classe, c.Type,
       COUNT(*) AS Nombre_Ecritures,
       SUM(e.Debit) AS Total_Charges_Debit_FCFA,
       SUM(e.Credit) AS Total_Charges_Credit_FCFA,
       SUM(e.Debit) - SUM(e.Credit) AS Net_Charges_FCFA
FROM ecritures_comptables e
JOIN comptes c ON e.ID_Compte = c.ID_Compte
WHERE c.Classe IN ('6', '7')
GROUP BY c.Classe, c.Type
ORDER BY c.Classe;
-- Exemple de résultat : Ventilation charges/produits par classe

-- ============================================================================
-- REQUÊTE 8 : Analyse de la structure des coûts
-- Question métier : Quelle est la structure des coûts de l'entreprise ?
-- Compétence : CASE + agrégats conditionnels
-- ============================================================================
SELECT Periode,
       Chiffre_Affaires,
       Cout_Marchandises,
       ROUND(Cout_Marchandises * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Part_Cout_March_Pct,
       Charges_Personnel,
       ROUND(Charges_Personnel * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Part_Charges_Pers_Pct,
       Charges_Operationnelles,
       ROUND(Charges_Operationnelles * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Part_Charges_Ope_Pct,
       Amortissements,
       ROUND(Amortissements * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Part_Amort_Pct,
       Charges_Financieres,
       ROUND(Charges_Financieres * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Part_Charges_Fin_Pct
FROM resultats_mensuels
ORDER BY Periode;
-- Exemple de résultat : Structure des coûts en % du CA

-- ============================================================================
-- REQUÊTE 9 : Balance âgée des comptes clients
-- Question métier : Quelle est la balance âgée des créances clients ?
-- Compétence : Sous-requête avec agrégats
-- ============================================================================
SELECT c.ID_Compte, c.Libelle,
       SUM(CASE WHEN DATEDIFF(CURDATE(), e.Date_Ecriture) <= 30 THEN e.Debit - e.Credit ELSE 0 END) AS Moins_30_Jours_FCFA,
       SUM(CASE WHEN DATEDIFF(CURDATE(), e.Date_Ecriture) BETWEEN 31 AND 60 THEN e.Debit - e.Credit ELSE 0 END) AS Entre_31_60_Jours_FCFA,
       SUM(CASE WHEN DATEDIFF(CURDATE(), e.Date_Ecriture) BETWEEN 61 AND 90 THEN e.Debit - e.Credit ELSE 0 END) AS Entre_61_90_Jours_FCFA,
       SUM(CASE WHEN DATEDIFF(CURDATE(), e.Date_Ecriture) > 90 THEN e.Debit - e.Credit ELSE 0 END) AS Plus_90_Jours_FCFA,
       SUM(e.Debit - e.Credit) AS Total_Outstanding_FCFA
FROM ecritures_comptables e
JOIN comptes c ON e.ID_Compte = c.ID_Compte
WHERE c.ID_Compte LIKE '411%'
  AND e.Debit > e.Credit
GROUP BY c.ID_Compte, c.Libelle
HAVING Total_Outstanding_FCFA > 0
ORDER BY Total_Outstanding_FCFA DESC;
-- Exemple de résultat : Balance âgée des créances clients

-- ============================================================================
-- REQUÊTE 10 : Analyse de la rentabilité par période
-- Question métier : Quelle est la rentabilité opérationnelle mensuelle ?
-- Compétence : Calculs dérivés multi-niveaux
-- ============================================================================
SELECT Periode, Annee, Mois,
       Chiffre_Affaires,
       Marge_Brute,
       Marge_Brute - Charges_Personnel AS VA_Apres_Personnel_FCFA,
       EBITDA,
       ROUND(EBITDA * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Taux_EBITDA_Calc_Pct,
       Resultat_Exploitation,
       ROUND(Resultat_Exploitation * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Taux_RE_Calc_Pct,
       Resultat_Net,
       ROUND(Resultat_Net * 100.0 / NULLIF(Chiffre_Affaires, 0), 2) AS Taux_RN_Calc_Pct,
       CASE
           WHEN Resultat_Net > 0 AND EBITDA > Chiffre_Affaires * 0.1 THEN 'Très rentable'
           WHEN Resultat_Net > 0 AND EBITDA > 0 THEN 'Rentable'
           WHEN EBITDA > 0 AND Resultat_Net <= 0 THEN 'Perte après charges financières'
           ELSE 'Perte opérationnelle'
       END AS Niveau_Rentabilite
FROM resultats_mensuels
ORDER BY Periode;
-- Exemple de résultat : Analyse de rentabilité avec classification

-- ============================================================================
-- REQUÊTE 11 : Rapprochement trésorerie vs résultat
-- Question métier : Pourquoi la trésorerie diffère-t-elle du résultat net ?
-- Compétence : JOIN entre tresorerie et resultats_mensuels
-- ============================================================================
SELECT t.Periode, t.Annee, t.Mois,
       r.Resultat_Net,
       t.Flux_Net AS Flux_Tresorerie_FCFA,
       t.Flux_Net - r.Resultat_Net AS Ecart_Tresorerie_Resultat_FCFA,
       t.Encaissements,
       t.Decaissements,
       r.Amortissements,
       t.Flux_Net - r.Resultat_Net + r.Amortissements AS Ecart_Apres_Amort_FCFA
FROM tresorerie t
JOIN resultats_mensuels r ON t.Periode = r.Periode
ORDER BY t.Periode;
-- Exemple de résultat : Rapprochement entre flux de trésorerie et résultat

-- ============================================================================
-- REQUÊTE 12 : Détail des écritures par journal et période
-- Question métier : Quel est le détail des écritures du journal des ventes ?
-- Compétence : JOIN + filtrage multi-critères
-- ============================================================================
SELECT e.ID_Ecriture, e.Date_Ecriture, e.Numero_Piece,
       e.ID_Compte, c.Libelle AS Libelle_Compte,
       e.Libelle_Ecriture, e.Debit, e.Credit,
       e.Pays
FROM ecritures_comptables e
JOIN comptes c ON e.ID_Compte = c.ID_Compte
WHERE e.Journal = 'VTE'
ORDER BY e.Date_Ecriture DESC, e.ID_Compte;
-- Exemple de résultat : Détail du journal des ventes

-- ============================================================================
-- REQUÊTE 13 : Analyse des variations de ratio
-- Question métier : Comment les ratios financiers évoluent-ils dans le temps ?
-- Compétence : Calculs de variation
-- ============================================================================
SELECT r1.Periode,
       r1.Ratio_Liquide AS Ratio_Liquidite_Courant,
       r2.Ratio_Liquidite AS Ratio_Liquidite_Precedent,
       r1.Ratio_Liquidite - r2.Ratio_Liquidite AS Var_Ratio_Liquidite,
       r1.ROE_Pct AS ROE_Courant_Pct,
       r2.ROE_Pct AS ROE_Precedent_Pct,
       r1.ROE_Pct - r2.ROE_Pct AS Var_ROE_Pct,
       r1.Marge_Nette_Pct AS Marge_Nette_Courante_Pct,
       r2.Marge_Nette_Pct AS Marge_Nette_Precedente_Pct,
       r1.Marge_Nette_Pct - r2.Marge_Nette_Pct AS Var_Marge_Nette_Pct
FROM ratios_financiers r1
JOIN ratios_financiers r2 ON r1.Mois = r2.Mois + 1
     OR (r1.Mois = 1 AND r2.Mois = 12 AND r1.Annee = r2.Annee + 1)
ORDER BY r1.Periode;
-- Exemple de résultat : Variation mensuelle des ratios financiers

-- ============================================================================
-- REQUÊTE 14 : Budget consolidé par année
-- Question métier : Quel est le bilan budget vs réalisé sur l'année ?
-- Compétence : GROUP BY année + agrégats
-- ============================================================================
SELECT Annee,
       SUM(Budget_Ventes) AS Budget_Ventes_Annuel_FCFA,
       SUM(Realise_Ventes) AS Realise_Ventes_Annuel_FCFA,
       SUM(Realise_Ventes) - SUM(Budget_Ventes) AS Ecart_Ventes_Annuel_FCFA,
       ROUND((SUM(Realise_Ventes) - SUM(Budget_Ventes)) * 100.0
             / NULLIF(SUM(Budget_Ventes), 0), 2) AS Taux_Realisation_Ventes_Pct,
       SUM(Budget_EBITDA) AS Budget_EBITDA_Annuel_FCFA,
       SUM(Realise_EBITDA) AS Realise_EBITDA_Annuel_FCFA,
       SUM(Realise_EBITDA) - SUM(Budget_EBITDA) AS Ecart_EBITDA_Annuel_FCFA,
       ROUND((SUM(Realise_EBITDA) - SUM(Budget_EBITDA)) * 100.0
             / NULLIF(SUM(Budget_EBITDA), 0), 2) AS Taux_Realisation_EBITDA_Pct
FROM budget
GROUP BY Annee
ORDER BY Annee;
-- Exemple de résultat : Bilan annuel budget vs réalisé

-- ============================================================================
-- REQUÊTE 15 : Tableau croisé des charges par mois et par type
-- Question métier : Comment évoluent les différentes catégories de charges ?
-- Compétence : CASE + agrégats conditionnels (tableau croisé)
-- ============================================================================
SELECT Annee,
       SUM(CASE WHEN Mois = 1 THEN Charges_Personnel ELSE 0 END) AS Pers_Jan,
       SUM(CASE WHEN Mois = 2 THEN Charges_Personnel ELSE 0 END) AS Pers_Fev,
       SUM(CASE WHEN Mois = 3 THEN Charges_Personnel ELSE 0 END) AS Pers_Mar,
       SUM(CASE WHEN Mois = 4 THEN Charges_Personnel ELSE 0 END) AS Pers_Avr,
       SUM(CASE WHEN Mois = 1 THEN Charges_Operationnelles ELSE 0 END) AS Ope_Jan,
       SUM(CASE WHEN Mois = 2 THEN Charges_Operationnelles ELSE 0 END) AS Ope_Fev,
       SUM(CASE WHEN Mois = 3 THEN Charges_Operationnelles ELSE 0 END) AS Ope_Mar,
       SUM(CASE WHEN Mois = 4 THEN Charges_Operationnelles ELSE 0 END) AS Ope_Avr,
       SUM(Charges_Personnel) AS Total_Pers_FCFA,
       SUM(Charges_Operationnelles) AS Total_Ope_FCFA
FROM resultats_mensuels
GROUP BY Annee
ORDER BY Annee;
-- Exemple de résultat : Tableau croisé charges par mois et type
