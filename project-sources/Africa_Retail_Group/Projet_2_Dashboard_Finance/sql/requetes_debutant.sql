-- ============================================================================
-- AFRICA RETAIL GROUP - PROJET 2 : DASHBOARD FINANCE
-- ============================================================================
-- Fichier : requetes_debutant.sql
-- Description : 15 requêtes SQL de niveau débutant - Module Finance
-- Compétences : SELECT, WHERE, ORDER BY, GROUP BY, HAVING, fonctions d'agrégation
-- SGBD : MySQL 8.0+
-- Devise : FCFA (Franc CFA)
-- ============================================================================

-- ============================================================================
-- REQUÊTE 1 : Liste de tous les comptes du plan comptable
-- Question métier : Quels sont tous les comptes du plan comptable ?
-- ============================================================================
SELECT ID_Compte, Libelle, Type, Classe
FROM comptes
ORDER BY ID_Compte;
-- Exemple de résultat : 101 | Capital social | Passif | 1

-- ============================================================================
-- REQUÊTE 2 : Comptes par classe
-- Question métier : Quels sont les comptes de la classe 6 (Charges) ?
-- Compétence : Filtrage WHERE
-- ============================================================================
SELECT ID_Compte, Libelle, Type
FROM comptes
WHERE Classe = '6'
ORDER BY ID_Compte;
-- Exemple de résultat : Comptes de charges classés par numéro

-- ============================================================================
-- REQUÊTE 3 : Total des débits et crédits par journal
-- Question métier : Quel est le volume d'écritures par journal ?
-- Compétence : GROUP BY + SUM
-- ============================================================================
SELECT Journal,
       COUNT(*) AS Nombre_Ecritures,
       SUM(Debit) AS Total_Debit_FCFA,
       SUM(Credit) AS Total_Credit_FCFA,
       SUM(Debit) - SUM(Credit) AS Solde_FCFA
FROM ecritures_comptables
GROUP BY Journal
ORDER BY Total_Debit_FCFA DESC;
-- Exemple de résultat : ACH | 2500 | 850000000 | 0 | 850000000

-- ============================================================================
-- REQUÊTE 4 : Écritures d'une période donnée
-- Question métier : Quelles sont les écritures du mois de mars 2024 ?
-- Compétence : Filtrage de date
-- ============================================================================
SELECT ID_Ecriture, Date_Ecriture, Numero_Piece, Journal,
       ID_Compte, Libelle_Ecriture, Debit, Credit
FROM ecritures_comptables
WHERE Date_Ecriture BETWEEN '2024-03-01' AND '2024-03-31'
ORDER BY Date_Ecriture, Journal;
-- Exemple de résultat : Écritures de mars 2024 triées par date

-- ============================================================================
-- REQUÊTE 5 : Chiffre d'affaires mensuel
-- Question métier : Quel est le chiffre d'affaires par mois ?
-- Compétence : GROUP BY sur table resultats_mensuels
-- ============================================================================
SELECT Periode, Annee, Mois,
       Chiffre_Affaires,
       Cout_Marchandises,
       Marge_Brute,
       Resultat_Net
FROM resultats_mensuels
ORDER BY Periode;
-- Exemple de résultat : 2024-01 | 2024 | 1 | 250000000 | 150000000 | 100000000 | 15000000

-- ============================================================================
-- REQUÊTE 6 : Mois avec résultat net positif
-- Question métier : Quels mois ont un résultat net positif ?
-- Compétence : WHERE + ORDER BY
-- ============================================================================
SELECT Periode, Annee, Mois,
       Chiffre_Affaires,
       Resultat_Net,
       Marge_Nette_Pct
FROM resultats_mensuels
WHERE Resultat_Net > 0
ORDER BY Resultat_Net DESC;
-- Exemple de résultat : Mois les plus rentables en premier

-- ============================================================================
-- REQUÊTE 7 : Évolution de la trésorerie
-- Question métier : Comment évolue la trésorerie mois par mois ?
-- Compétence : Sélection ordonnée
-- ============================================================================
SELECT Periode, Annee, Mois,
       Solde_Debut,
       Encaissements,
       Decaissements,
       Flux_Net,
       Solde_Fin
FROM tresorerie
ORDER BY Periode;
-- Exemple de résultat : 2024-01 | 2024 | 1 | 500000000 | 300000000 | 250000000 | 50000000 | 550000000

-- ============================================================================
-- REQUÊTE 8 : Écarts budget vs réalisé
-- Question métier : Quels sont les écarts entre budget et réalisé ?
-- Compétence : Calculs dérivés
-- ============================================================================
SELECT Periode, Annee, Mois,
       Budget_Ventes,
       Realise_Ventes,
       Realise_Ventes - Budget_Ventes AS Ecart_Ventes_FCFA,
       ROUND((Realise_Ventes - Budget_Ventes) * 100.0 / NULLIF(Budget_Ventes, 0), 2) AS Ecart_Ventes_Pct,
       Budget_EBITDA,
       Realise_EBITDA,
       Realise_EBITDA - Budget_EBITDA AS Ecart_EBITDA_FCFA
FROM budget
ORDER BY Periode;
-- Exemple de résultat : Écarts budgétaires mensuels

-- ============================================================================
-- REQUÊTE 9 : Comptes avec mouvement sur une période
-- Question métier : Quels comptes ont été mouvementés en janvier 2024 ?
-- Compétence : GROUP BY + HAVING
-- ============================================================================
SELECT b.ID_Compte, c.Libelle, c.Type,
       b.Total_Debit, b.Total_Credit, b.Solde
FROM balance b
JOIN comptes c ON b.ID_Compte = c.ID_Compte
WHERE b.Periode = '2024-01'
ORDER BY ABS(b.Solde) DESC;
-- Exemple de résultat : Comptes mouvementés classés par solde absolu

-- ============================================================================
-- REQUÊTE 10 : Total des charges par type de compte
-- Question métier : Quel est le montant total des charges par catégorie ?
-- Compétence : GROUP BY + SUM sur écritures
-- ============================================================================
SELECT c.Type AS Type_Compte,
       COUNT(*) AS Nombre_Ecritures,
       SUM(e.Debit) AS Total_Debit_FCFA,
       SUM(e.Credit) AS Total_Credit_FCFA,
       SUM(e.Debit) - SUM(e.Credit) AS Solde_FCFA
FROM ecritures_comptables e
JOIN comptes c ON e.ID_Compte = c.ID_Compte
GROUP BY c.Type
ORDER BY Solde_FCFA DESC;
-- Exemple de résultat : Types de comptes classés par solde

-- ============================================================================
-- REQUÊTE 11 : Ratios financiers par mois
-- Question métier : Comment évoluent les ratios financiers clés ?
-- Compétence : Sélection simple avec ORDER BY
-- ============================================================================
SELECT Periode, Annee, Mois,
       Ratio_Liquidite,
       Ratio_Endettement,
       ROE_Pct,
       Marge_Brute_Pct,
       Marge_Nette_Pct,
       Taux_EBITDA_Pct
FROM ratios_financiers
ORDER BY Periode;
-- Exemple de résultat : Ratios financiers mensuels

-- ============================================================================
-- REQUÊTE 12 : Mois avec EBITDA supérieur à la moyenne
-- Question métier : Quels mois ont un EBITDA supérieur à la moyenne ?
-- Compétence : Sous-requête scalaire
-- ============================================================================
SELECT Periode, Annee, Mois,
       Chiffre_Affaires,
       EBITDA,
       Taux_EBITDA_Pct,
       Resultat_Net
FROM resultats_mensuels
WHERE EBITDA > (SELECT AVG(EBITDA) FROM resultats_mensuels)
ORDER BY EBITDA DESC;
-- Exemple de résultat : Mois les plus performants en EBITDA

-- ============================================================================
-- REQUÊTE 13 : Répartition des écritures par pays
-- Question métier : Comment se répartissent les écritures comptables par pays ?
-- Compétence : GROUP BY + pourcentage
-- ============================================================================
SELECT Pays,
       COUNT(*) AS Nombre_Ecritures,
       SUM(Debit) AS Total_Debit_FCFA,
       SUM(Credit) AS Total_Credit_FCFA,
       ROUND(SUM(Debit) * 100.0 / (SELECT SUM(Debit) FROM ecritures_comptables), 2) AS Part_Debit_Pct
FROM ecritures_comptables
WHERE Pays IS NOT NULL
GROUP BY Pays
ORDER BY Total_Debit_FCFA DESC;
-- Exemple de résultat : Répartition géographique des écritures

-- ============================================================================
-- REQUÊTE 14 : Mois avec flux de trésorerie négatif
-- Question métier : Quels mois ont un flux de trésorerie négatif ?
-- Compétence : WHERE + calcul
-- ============================================================================
SELECT Periode, Annee, Mois,
       Solde_Debut,
       Encaissements,
       Decaissements,
       Flux_Net,
       Solde_Fin,
       ROUND(Flux_Net * 100.0 / NULLIF(Encaissements, 0), 2) AS Taux_Flux_Pct
FROM tresorerie
WHERE Flux_Net < 0
ORDER BY Flux_Net ASC;
-- Exemple de résultat : Mois avec sorties de trésorerie nettes

-- ============================================================================
-- REQUÊTE 15 : Top 5 des comptes les plus mouvementés
-- Question métier : Quels sont les 5 comptes avec le plus grand volume de mouvements ?
-- Compétence : GROUP BY + ORDER BY + LIMIT
-- ============================================================================
SELECT e.ID_Compte,
       c.Libelle,
       c.Type,
       c.Classe,
       COUNT(*) AS Nombre_Ecritures,
       SUM(e.Debit) AS Total_Debit_FCFA,
       SUM(e.Credit) AS Total_Credit_FCFA,
       SUM(e.Debit) + SUM(e.Credit) AS Volume_Total_FCFA
FROM ecritures_comptables e
JOIN comptes c ON e.ID_Compte = c.ID_Compte
GROUP BY e.ID_Compte, c.Libelle, c.Type, c.Classe
ORDER BY Volume_Total_FCFA DESC
LIMIT 5;
-- Exemple de résultat : Top 5 comptes les plus actifs
