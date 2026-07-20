# AFRICA RETAIL GROUP — Projet 2 : Dashboard Finance

> **Version :** 2.0  
> **Date :** Mars 2025  
> **Auteur :** Équipe Data Africa Retail Group  
> **Domaine :** Finance et Comptabilité  
> **Devise :** FCFA (Franc CFA)

---

## Table des matières

1. [Contexte et Problématique](#1-contexte-et-problématique)
2. [Objectifs](#2-objectifs)
3. [Dictionnaire des Données](#3-dictionnaire-des-données)
4. [Questions Métier](#4-questions-métier)
5. [KPIs](#5-kpis)
6. [Tableaux de Bord Attendus](#6-tableaux-de-bord-attendus)
7. [Mesures DAX](#7-mesures-dax)
8. [Recommandations Business](#8-recommandations-business)
9. [Exercices Excel](#9-exercices-excel)

---

## 1. Contexte et Problématique

### Présentation d'AFRICA RETAIL GROUP

AFRICA RETAIL GROUP est un groupe de distribution panafricain de premier plan, opérant dans cinq pays d'Afrique de l'Ouest et du Nord. Avec un chiffre d'affaires consolidé dépassant 8 milliards de FCFA et une présence dans plus de 120 points de vente, le groupe gère des opérations financières complexes impliquant des flux de trésorerie multi-devises, des plans comptables par pays et des obligations réglementaires locales spécifiques. La direction financière, basée à Dakar, supervise l'ensemble des opérations comptables et financières du groupe à travers ses filiales au Sénégal, en Côte d'Ivoire, au Mali, au Cameroun et au Maroc.

### Contexte spécifique du projet

Le développement rapide d'AFRICA RETAIL GROUP sur de nouveaux marchés a considérablement complexifié la gestion financière du groupe. Les équipes financières doivent consolider les données comptables de cinq filiales, chacune avec ses propres spécificités réglementaires et fiscales. Actuellement, la clôture mensuelle prend en moyenne 15 jours ouvrés, et la production des états financiers consolidés nécessite de nombreuses manipulations manuelles dans des fichiers Excel disparate. L'absence d'un tableau de bord financier unifié empêche la direction générale d'avoir une vision en temps réel de la santé financière du groupe, retardant ainsi la prise de décision stratégique. Par ailleurs, le suivi budgétaire est réalisé de manière fragmentée et les écarts entre budget et réalisé sont souvent identifiés trop tardivement pour permettre des actions correctives.

### Problématique business

La direction financière d'AFRICA RETAIL GROUP est confrontée à plusieurs défis critiques : Comment consolider rapidement les états financiers des cinq filiales ? Comment surveiller la trésorerie en temps réel pour éviter les tensions de liquidité ? Comment analyser les écarts budgétaires de manière proactive et non réactive ? Quels sont les leviers d'amélioration de la rentabilité opérationnelle ? Comment les ratios financiers du groupe se comparent-ils aux standards du secteur de la distribution en Afrique ? Sans un dashboard financier intégré et interactif, la direction prend des décisions avec une visibilité partielle et retardée, ce qui expose le groupe à des risques de liquidité, de non-respect des covenants bancaires et de dégradation de la rentabilité.

---

## 2. Objectifs

### Objectif principal

Déployer un dashboard financier interactif et unifié permettant à la direction financière d'AFRICA RETAIL GROUP de piloter en temps réel la performance financière du groupe, de surveiller la trésorerie, d'analyser les écarts budgétaires et de suivre les ratios financiers clés pour garantir la santé financière à long terme.

### Sous-objectifs

1. **Compte de résultat interactif** : Permettre l'analyse du compte de résultat mensuel et consolidé avec navigation drill-down du CA jusqu'au résultat net, en identifiant chaque poste de charge et de produit.
2. **Suivi de trésorerie** : Surveiller les flux de trésorerie en temps réel avec alertes sur les risques de liquidité, les baisses de solde et les besoins de financement.
3. **Analyse budgétaire** : Comparer systématiquement les montants budgétés et réalisés pour chaque poste (ventes, achats, personnel, charges opérationnelles, EBITDA) avec calcul et visualisation des écarts.
4. **Pilotage par ratios** : Calculer et suivre les ratios financiers clés (liquidité, endettement, rentabilité, rotation) par rapport aux objectifs et aux benchmarks sectoriels.
5. **Analyse des écritures comptables** : Offrir une vue détaillée sur le grand livre et la balance générale pour faciliter les contrôles et les réconciliations comptables.

### Critères de succès

| Critère | Objectif | Mesure |
|---------|----------|--------|
| Réduction du temps de clôture | < 5 jours ouvrés | Jours entre la fin du mois et la clôture |
| Visibilité en temps réel | Trésorerie actualisée quotidiennement | Fréquence de mise à jour |
| Couverture des écarts budgétaires | 100% des postes suivis | Postes avec analyse budget/réalisé |
| Nombre de ratios suivis | ≥ 10 ratios financiers | Ratios calculés automatiquement |
| Adoption par la direction | 100% du COMEX | Taux d'utilisation mensuel |

---

## 3. Dictionnaire des Données

### Table : `comptes`

**Description :** Plan comptable d'AFRICA RETAIL GROUP conforme au SYSCOA (Système Comptable Ouest Africain) pour les filiales de la zone UEMOA et aux normes marocaines pour la filiale marocaine. La table contient l'ensemble des comptes utilisés dans les écritures comptables.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Compte | VARCHAR(20) | NON | Numéro de compte comptable | Clé primaire | 101 |
| Libelle | VARCHAR(200) | NON | Intitulé du compte | — | Capital social |
| Type | VARCHAR(50) | NON | Type de compte | Actif, Passif, Charge, Produit | Passif |
| Classe | VARCHAR(10) | NON | Classe comptable (1 à 7) | Valeurs : 1,2,3,4,5,6,7 | 1 |

**Classes comptables :**
- Classe 1 : Comptes de capitaux (Passif)
- Classe 2 : Comptes d'immobilisations (Actif)
- Classe 3 : Comptes de stocks (Actif)
- Classe 4 : Comptes de tiers (Actif/Passif)
- Classe 5 : Comptes de trésorerie (Actif/Passif)
- Classe 6 : Comptes de charges
- Classe 7 : Comptes de produits

---

### Table : `ecritures_comptables`

**Description :** Journal central de toutes les écritures comptables du groupe. Chaque mouvement financier (vente, achat, règlement, opération diverse) génère au moins une écriture au débit et une au crédit, conformément au principe de la partie double. Volume estimé : ~120 000 lignes.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Ecriture | VARCHAR(20) | NON | Identifiant unique de l'écriture | Clé primaire | ECR-000001 |
| Date_Ecriture | DATE | NON | Date de l'écriture comptable | — | 2023-01-05 |
| Numero_Piece | VARCHAR(30) | OUI | Numéro de pièce justificative | — | FAC-2023-001 |
| Journal | VARCHAR(30) | OUI | Journal comptable | ACH, VTE, BQ, OD, Caisse | VTE |
| ID_Compte | VARCHAR(20) | NON | Référence vers le compte | FK → comptes | 706 |
| Libelle_Ecriture | VARCHAR(300) | OUI | Libellé de l'écriture | — | Vente marchandise |
| Debit | BIGINT | OUI (défaut 0) | Montant au débit en FCFA | ≥ 0 | 0 |
| Credit | BIGINT | OUI (défaut 0) | Montant au crédit en FCFA | ≥ 0 | 1500000 |
| Pays | VARCHAR(80) | OUI | Pays de l'opération | — | Sénégal |

**Journaux comptables :**
- **ACH** : Journal des achats
- **VTE** : Journal des ventes
- **BQ** : Journal de banque
- **OD** : Opérations diverses
- **Caisse** : Journal de caisse

---

### Table : `balance`

**Description :** Balance générale par période, présentant pour chaque compte le total des mouvements débiteurs et créditeurs ainsi que le solde. Utilisée pour les contrôles de cohérence et la production des états financiers.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| Periode | VARCHAR(10) | NON | Période (format AAAA-MM) | Partie de clé primaire | 2023-01 |
| ID_Compte | VARCHAR(20) | NON | Référence vers le compte | FK → comptes, Partie de clé primaire | 706 |
| Total_Debit | BIGINT | OUI (défaut 0) | Total des débits du compte pour la période | ≥ 0 | 5000000 |
| Total_Credit | BIGINT | OUI (défaut 0) | Total des crédits du compte pour la période | ≥ 0 | 8500000 |
| Solde | BIGINT | OUI (défaut 0) | Solde du compte (Débit - Crédit) | — | -3500000 |

**Clé primaire :** (`Periode`, `ID_Compte`)

---

### Table : `budget`

**Description :** Table de suivi budgétaire mensuel, comparant les montants budgétés et réalisés pour les principaux postes financiers. Elle constitue un outil essentiel de pilotage pour la direction financière.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| Periode | VARCHAR(10) | NON | Période (format AAAA-MM) | Clé primaire | 2023-01 |
| Annee | INT | NON | Année budgétaire | — | 2023 |
| Mois | INT | NON | Mois (1-12) | 1-12 | 1 |
| Budget_Ventes | BIGINT | OUI (défaut 0) | Budget des ventes en FCFA | ≥ 0 | 800000000 |
| Realise_Ventes | BIGINT | OUI (défaut 0) | Ventes réalisées en FCFA | ≥ 0 | 741220172 |
| Budget_Achats | BIGINT | OUI (défaut 0) | Budget des achats en FCFA | ≥ 0 | 550000000 |
| Realise_Achats | BIGINT | OUI (défaut 0) | Achats réalisés en FCFA | ≥ 0 | 517666344 |
| Budget_Personnel | BIGINT | OUI (défaut 0) | Budget charges de personnel | ≥ 0 | 110000000 |
| Realise_Personnel | BIGINT | OUI (défaut 0) | Charges de personnel réalisées | ≥ 0 | 105841942 |
| Budget_Charges_Ope | BIGINT | OUI (défaut 0) | Budget charges opérationnelles | ≥ 0 | 140000000 |
| Realise_Charges_Ope | BIGINT | OUI (défaut 0) | Charges opérationnelles réalisées | ≥ 0 | 134930575 |
| Budget_EBITDA | BIGINT | OUI (défaut 0) | Budget EBITDA en FCFA | — | 150000000 |
| Realise_EBITDA | BIGINT | OUI (défaut 0) | EBITDA réalisé en FCFA | — | -17218689 |

---

### Table : `tresorerie`

**Description :** Suivi mensuel de la position de trésorerie du groupe. Cette table est critique pour la gestion du risque de liquidité et la planification des besoins de financement.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| Periode | VARCHAR(10) | NON | Période (format AAAA-MM) | Clé primaire | 2023-01 |
| Annee | INT | NON | Année | — | 2023 |
| Mois | INT | NON | Mois (1-12) | 1-12 | 1 |
| Solde_Debut | BIGINT | NON | Solde de trésorerie en début de mois | — | 2500000000 |
| Encaissements | BIGINT | OUI (défaut 0) | Total des encaissements du mois | ≥ 0 | 780000000 |
| Decaissements | BIGINT | OUI (défaut 0) | Total des décaissements du mois | ≥ 0 | 720000000 |
| Flux_Net | BIGINT | OUI (défaut 0) | Flux net du mois | = Encaissements - Decaissements | 60000000 |
| Solde_Fin | BIGINT | NON | Solde de trésorerie en fin de mois | = Solde_Debut + Flux_Net | 2560000000 |

---

### Table : `resultats_mensuels`

**Description :** Compte de résultat mensuel consolidé du groupe, depuis le chiffre d'affaires jusqu'au résultat net. Cette table constitue la base de l'analyse de rentabilité et de la production des états financiers.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| Periode | VARCHAR(10) | NON | Période (format AAAA-MM) | Clé primaire | 2023-01 |
| Annee | INT | NON | Année | — | 2023 |
| Mois | INT | NON | Mois (1-12) | 1-12 | 1 |
| Chiffre_Affaires | BIGINT | OUI (défaut 0) | Chiffre d'affaires en FCFA | ≥ 0 | 741220172 |
| Cout_Marchandises | BIGINT | OUI (défaut 0) | Coût des marchandises vendues | ≥ 0 | 517666344 |
| Marge_Brute | BIGINT | OUI (défaut 0) | Marge brute en FCFA | = CA - Cout_Marchandises | 223553828 |
| Charges_Personnel | BIGINT | OUI (défaut 0) | Charges de personnel en FCFA | ≥ 0 | 105841942 |
| Charges_Operationnelles | BIGINT | OUI (défaut 0) | Charges opérationnelles en FCFA | ≥ 0 | 134930575 |
| EBITDA | BIGINT | OUI (défaut 0) | EBITDA en FCFA | = Marge_Brute - Charges | -17218689 |
| Amortissements | BIGINT | OUI (défaut 0) | Dotation aux amortissements | ≥ 0 | 12437116 |
| Resultat_Exploitation | BIGINT | OUI (défaut 0) | Résultat d'exploitation | = EBITDA - Amortissements | -29655805 |
| Charges_Financieres | BIGINT | OUI (défaut 0) | Charges financières | ≥ 0 | 7427098 |
| Resultat_Avant_Impot | BIGINT | OUI (défaut 0) | Résultat avant impôt | — | -37082903 |
| Impot_Societe | BIGINT | OUI (défaut 0) | Impôt sur les sociétés | ≥ 0 | 0 |
| Resultat_Net | BIGINT | OUI (défaut 0) | Résultat net en FCFA | — | -37082903 |
| Marge_Brute_Pct | DECIMAL(6,2) | OUI (défaut 0) | Taux de marge brute % | — | 30.2 |
| Marge_Nette_Pct | DECIMAL(6,2) | OUI (défaut 0) | Taux de marge nette % | — | -5.0 |
| Taux_EBITDA_Pct | DECIMAL(6,2) | OUI (défaut 0) | Taux d'EBITDA % | — | -2.3 |

---

### Table : `ratios_financiers`

**Description :** Ratios financiers mensuels calculés pour le pilotage de la santé financière du groupe. Ces ratios permettent de comparer la performance du groupe avec les benchmarks du secteur de la distribution en Afrique.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| Periode | VARCHAR(10) | NON | Période (format AAAA-MM) | Clé primaire | 2023-01 |
| Annee | INT | NON | Année | — | 2023 |
| Mois | INT | NON | Mois (1-12) | 1-12 | 1 |
| Ratio_Liquidite | DECIMAL(8,4) | OUI | Ratio de liquidité générale | > 1 souhaité | 1.25 |
| Ratio_Endettement | DECIMAL(8,4) | OUI | Ratio d'endettement | < 1 souhaité | 0.65 |
| ROE_Pct | DECIMAL(8,2) | OUI | Rentabilité des capitaux propres % | > 15% souhaité | 12.5 |
| Marge_Brute_Pct | DECIMAL(8,2) | OUI | Marge brute % | > 30% souhaité | 30.2 |
| Marge_Nette_Pct | DECIMAL(8,2) | OUI | Marge nette % | > 5% souhaité | -5.0 |
| Taux_EBITDA_Pct | DECIMAL(8,2) | OUI | Taux d'EBITDA % | > 10% souhaité | -2.3 |
| Rotation_Stocks_Jours | DECIMAL(8,2) | OUI | Rotation des stocks en jours | < 60 jours souhaité | 45.5 |
| Delai_Client_Jours | DECIMAL(8,2) | OUI | Délai de paiement clients en jours | < 45 jours souhaité | 32.0 |
| Delai_Fournisseur_Jours | DECIMAL(8,2) | OUI | Délai de paiement fournisseurs | > 60 jours souhaité | 60.0 |

---

## 4. Questions Métier

### Questions simples (10)

1. Quel est le chiffre d'affaires mensuel du groupe ?
2. Quel est le résultat net du mois en cours ?
3. Quelle est la marge brute mensuelle en FCFA et en pourcentage ?
4. Quel est le solde de trésorerie en fin de mois ?
5. Quelle est la masse des charges de personnel mensuelles ?
6. Quel est le montant des amortissements mensuels ?
7. Le ratio de liquidité est-il supérieur à 1 ?
8. Quel est le taux d'EBITDA du mois ?
9. Quel est le délai moyen de paiement des clients ?
10. Quel est le montant des charges financières du mois ?

### Questions intermédiaires (10)

11. Quelle est l'évolution mensuelle du chiffre d'affaires sur les 3 dernières années ?
12. Comment la marge brute évolue-t-elle mois par mois ?
13. Quels sont les mois où le résultat net est négatif et quels en sont les causes principales ?
14. Quelle est la tendance de la trésorerie sur 12 mois glissants ?
15. Quels postes budgétaires présentent les écarts les plus significatifs (budget vs réalisé) ?
16. Comment le ratio d'endettement a-t-il évolué sur la période analysée ?
17. Quelle est la structure des charges (personnel, opérationnelles, financières) en pourcentage du CA ?
18. Quel est le cycle de conversion du cash (CCC) en jours ?
19. Comment les encaissements et décaissements se comparent-ils mensuellement ?
20. Quelle est la saisonnalité de l'EBITDA ?

### Questions avancées (10+)

21. Quelle est la sensibilité du résultat net à une variation de 1% du chiffre d'affaires ?
22. Comment une hausse de 10% des charges de personnel impacterait-elle le taux d'EBITDA ?
23. Quel est le seuil de rentabilité mensuel du groupe en termes de CA ?
24. Quelle est la probabilité que la trésorerie passe en négatif dans les 3 prochains mois ?
25. Comment optimiser le BFR (Besoin en Fonds de Roulement) en jouant sur les délais clients et fournisseurs ?
26. Quelle est la contribution de chaque type de charge à la dégradation ou l'amélioration du résultat net d'un mois à l'autre (analyse waterfall) ?
27. Peut-on identifier une corrélation entre le ratio de liquidité et le délai fournisseur ?
28. Quel est l'impact d'un retard de 15 jours dans les encaissements clients sur la trésorerie ?
29. Comment les écarts budgétaires cumulés sur l'année impactent-ils les prévisions de résultat annuel ?
30. Quel est le coût de revient complet par pays et comment peut-on l'optimiser ?
31. Quelle est la part des charges fixes vs charges variables et comment réduire la part des charges fixes ?
32. Comment la rotation des stocks impacte-t-elle directement le BFR et la trésorerie ?

---

## 5. KPIs

| # | Nom du KPI | Formule | Unité | Cible | Interprétation |
|---|-----------|---------|-------|-------|----------------|
| 1 | Chiffre d'affaires | SUM(Chiffre_Affaires) | FCFA | > 8 Mrd FCFA/an | Performance commerciale |
| 2 | Marge brute | SUM(Marge_Brute) | FCFA | > 2,5 Mrd FCFA/an | Rentabilité directe |
| 3 | Taux de marge brute | Marge_Brute / CA × 100 | % | > 30% | Efficacité de la politique de prix |
| 4 | EBITDA | SUM(EBITDA) | FCFA | > 1 Mrd FCFA/an | Rentabilité opérationnelle |
| 5 | Taux d'EBITDA | EBITDA / CA × 100 | % | > 10% | Qualité de la gestion opérationnelle |
| 6 | Résultat net | SUM(Resultat_Net) | FCFA | > 500 M FCFA/an | Rentabilité finale |
| 7 | Taux de marge nette | Resultat_Net / CA × 100 | % | > 5% | Rentabilité après toutes charges |
| 8 | Solde de trésorerie | SUM(Solde_Fin) | FCFA | > 2 Mrd FCFA | Santé de la trésorerie |
| 9 | Flux net de trésorerie | SUM(Flux_Net) | FCFA | > 0 | Capacité d'autofinancement |
| 10 | Ratio de liquidité | Actif circulant / Passif circulant | Ratio | > 1.2 | Capacité à honorer ses dettes |
| 11 | Ratio d'endettement | Dettes / Capitaux propres | Ratio | < 0.8 | Niveau de risque financier |
| 12 | ROE | Resultat_Net / Capitaux propres × 100 | % | > 15% | Rentabilité des capitaux investis |
| 13 | Rotation des stocks | (Stock moyen / Cout_Marchandises) × 360 | Jours | < 60 | Efficacité de gestion des stocks |
| 14 | Délai client | (Créances clients / CA) × 360 | Jours | < 45 | Vitesse d'encaissement |
| 15 | Délai fournisseur | (Dettes fournisseur / Achats) × 360 | Jours | > 60 | Conditions de paiement négociées |
| 16 | CCC | Délai client + Rotation stocks - Délai fournisseur | Jours | < 30 | Cycle de conversion du cash |
| 17 | Écart budget ventes | (Realise_Ventes - Budget_Ventes) / Budget_Ventes × 100 | % | > 0% | Atteinte des objectifs commerciaux |
| 18 | Écart budget EBITDA | (Realise_EBITDA - Budget_EBITDA) / Budget_EBITDA × 100 | % | > 0% | Atteinte de l'objectif de rentabilité |
| 19 | Taux de charges de personnel | Charges_Personnel / CA × 100 | % | < 15% | Poids des charges sociales |
| 20 | Couverture de trésorerie | Solde_Fin / Charges_mensuelles | Mois | > 3 mois | Marge de sécurité financière |

---

## 6. Tableaux de Bord Attendus

### Dashboard 1 : Compte de résultat interactif (Waterfall)

**Objectif :** Visualiser la décomposition du compte de résultat du CA jusqu'au résultat net.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| KPI CA | Carte | CA du mois, variation N/N-1 |
| KPI Résultat net | Carte | Résultat net, variation N/N-1 |
| Waterfall PL | Graphique en cascade | Décomposition CA → Marge brute → EBITDA → Résultat net |
| Tendance PL | Graphique en courbes | Évolution mensuelle des postes du PL |
| Structure des charges | Graphique en donuts | Répartition Charges perso / Charges opé / Financières |
| Taux de marge | Jauge | Marge brute %, EBITDA %, Marge nette % |

**Filtres :** Période, Année, Pays  
**Interactions :** Clic sur un poste du waterfall filtre le détail ; sélection de période met à jour le waterfall

---

### Dashboard 2 : Trésorerie et liquidités

**Objectif :** Surveiller la position de trésorerie et anticiper les besoins de financement.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Solde actuel | Carte KPI | Solde fin de mois en FCFA |
| Flux net | Carte KPI | Flux net du mois, variation |
| Tendance trésorerie | Graphique en aires empilées | Solde début, encaissements, décaissements, solde fin |
| Encaissements vs Décaissements | Graphique en barres groupées | Comparaison mensuelle |
| Ratio de couverture | Jauge | Nombre de mois de charges couverts |
| Flux cumulé | Graphique en courbes | Flux net cumulé sur 12 mois |

**Filtres :** Période, Année, Trimestre  
**Interactions :** Zoom sur une période ; alerte visuelle si solde < seuil critique

---

### Dashboard 3 : Budget vs Réalisé

**Objectif :** Analyser les écarts budgétaires pour chaque poste financier.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Écart ventes | Carte KPI | % écart budget/réalisé |
| Écart EBITDA | Carte KPI | % écart budget/réalisé |
| Budget vs Réalisé par poste | Graphique en barres groupées | Comparaison visuelle |
| Écarts en waterfall | Graphique en cascade | Décomposition des écarts |
| Tendance des écarts | Graphique en courbes | Écarts cumulés sur l'année |
| Détail par poste | Tableau | Budget, Réalisé, Écart, % pour chaque poste |

**Filtres :** Période, Année, Poste budgétaire  
**Interactions :** Sélection d'un poste affiche le détail mensuel ; code couleur vert/rouge

---

### Dashboard 4 : Ratios financiers et benchmarks

**Objectif :** Suivre les ratios financiers clés et les comparer aux objectifs et benchmarks sectoriels.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Radar des ratios | Graphique radar | Position vs cible sur 6 ratios |
| Tendance liquidité | Graphique en courbes | Ratio de liquidité mensuel |
| Tendance endettement | Graphique en courbes | Ratio d'endettement mensuel |
| ROE trend | Graphique en courbes | ROE mensuel avec cible 15% |
| CCC | Jauge composée | Délai client + Rotation stocks - Délai fournisseur |
| Tableau de bord ratios | Tableau | Tous les ratios avec cible et statut |

**Filtres :** Période, Année  
**Interactions :** Sélection d'un ratio affiche sa décomposition et son historique

---

### Dashboard 5 : Grand livre et Balance

**Objectif :** Permettre les contrôles comptables et la réconciliation des écritures.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Balance générale | Tableau | Compte, Libellé, Débit, Crédit, Solde |
| Écritures du mois | Tableau | Détail des écritures filtrées |
| Contrôle équilibre | Carte KPI | Total débit vs Total crédit (doit être équilibré) |
| Ventilation par journal | Graphique en barres | Volume par journal comptable |
| Top 10 comptes mouvementés | Graphique en barres | Comptes avec les plus forts mouvements |

**Filtres :** Période, Journal, Compte, Pays  
**Interactions :** Clic sur un compte filtre les écritures ; recherche dynamique

---

## 7. Mesures DAX

### Mesures de base

```dax
-- 1. Chiffre d'affaires total
CA_Total = SUM(resultats_mensuels[Chiffre_Affaires])

-- 2. Coût des marchandises vendues
Cout_Marchandises = SUM(resultats_mensuels[Cout_Marchandises])

-- 3. Marge brute
Marge_Brute = SUM(resultats_mensuels[Marge_Brute])

-- 4. Charges de personnel
Charges_Personnel = SUM(resultats_mensuels[Charges_Personnel])

-- 5. Charges opérationnelles
Charges_Operationnelles = SUM(resultats_mensuels[Charges_Operationnelles])

-- 6. EBITDA
EBITDA = SUM(resultats_mensuels[EBITDA])

-- 7. Amortissements
Amortissements = SUM(resultats_mensuels[Amortissements])

-- 8. Résultat d'exploitation
Resultat_Exploitation = SUM(resultats_mensuels[Resultat_Exploitation])

-- 9. Charges financières
Charges_Financieres = SUM(resultats_mensuels[Charges_Financieres])

-- 10. Résultat net
Resultat_Net = SUM(resultats_mensuels[Resultat_Net])
```

### Mesures de ratio

```dax
-- 11. Taux de marge brute
Taux_Marge_Brute = DIVIDE([Marge_Brute], [CA_Total], 0)

-- 12. Taux de marge nette
Taux_Marge_Nette = DIVIDE([Resultat_Net], [CA_Total], 0)

-- 13. Taux d'EBITDA
Taux_EBITDA = DIVIDE([EBITDA], [CA_Total], 0)

-- 14. Taux de charges de personnel
Taux_Charges_Personnel = DIVIDE([Charges_Personnel], [CA_Total], 0)

-- 15. Ratio de liquidité
Ratio_Liquidite = AVERAGE(ratios_financiers[Ratio_Liquidite])

-- 16. Ratio d'endettement
Ratio_Endettement = AVERAGE(ratios_financiers[Ratio_Endettement])

-- 17. ROE
ROE_Pct = AVERAGE(ratios_financiers[ROE_Pct])

-- 18. Rotation des stocks (jours)
Rotation_Stocks_Jours = AVERAGE(ratios_financiers[Rotation_Stocks_Jours])

-- 19. Délai client (jours)
Delai_Client_Jours = AVERAGE(ratios_financiers[Delai_Client_Jours])

-- 20. Délai fournisseur (jours)
Delai_Fournisseur_Jours = AVERAGE(ratios_financiers[Delai_Fournisseur_Jours])
```

### Mesures d'intelligence temporelle

```dax
-- 21. CA mois précédent
CA_Mois_Precedent = CALCULATE(
    [CA_Total],
    DATEADD(Calendrier[Date], -1, MONTH)
)

-- 22. CA même mois N-1
CA_Meme_Mois_N1 = CALCULATE(
    [CA_Total],
    SAMEPERIODLASTYEAR(Calendrier[Date])
)

-- 23. Croissance CA mensuelle
Croissance_CA_Mensuelle = DIVIDE(
    [CA_Total] - [CA_Mois_Precedent],
    [CA_Mois_Precedent],
    0
)

-- 24. Croissance CA annuelle
Croissance_CA_Annuelle = DIVIDE(
    [CA_Total] - [CA_Meme_Mois_N1],
    [CA_Meme_Mois_N1],
    0
)

-- 25. EBITDA cumulé YTD
EBITDA_YTD = TOTALYTD(
    [EBITDA],
    Calendrier[Date]
)

-- 26. Résultat net cumulé YTD
Resultat_Net_YTD = TOTALYTD(
    [Resultat_Net],
    Calendrier[Date]
)

-- 27. Marge brute YTD N-1
Marge_Brute_YTD_N1 = TOTALYTD(
    CALCULATE([Marge_Brute], SAMEPERIODLASTYEAR(Calendrier[Date])),
    Calendrier[Date]
)
```

### Mesures budgétaires

```dax
-- 28. Écart ventes budget/réalisé
Ecart_Ventes = SUM(budget[Realise_Ventes]) - SUM(budget[Budget_Ventes])

-- 29. Taux de réalisation ventes
Taux_Realisation_Ventes = DIVIDE(
    SUM(budget[Realise_Ventes]),
    SUM(budget[Budget_Ventes]),
    0
)

-- 30. Écart EBITDA budget/réalisé
Ecart_EBITDA = SUM(budget[Realise_EBITDA]) - SUM(budget[Budget_EBITDA])

-- 31. Taux de réalisation EBITDA
Taux_Realisation_EBITDA = DIVIDE(
    SUM(budget[Realise_EBITDA]),
    SUM(budget[Budget_EBITDA]),
    0
)

-- 32. Écart personnel budget/réalisé
Ecart_Personnel = SUM(budget[Realise_Personnel]) - SUM(budget[Budget_Personnel])

-- 33. Écart charges opé budget/réalisé
Ecart_Charges_Ope = SUM(budget[Realise_Charges_Ope]) - SUM(budget[Budget_Charges_Ope])
```

### Mesures avancées

```dax
-- 34. Cycle de conversion du cash (CCC)
CCC_Jours = [Delai_Client_Jours] + [Rotation_Stocks_Jours] - [Delai_Fournisseur_Jours]

-- 35. Couverture de trésorerie (mois)
Couverture_Tresorerie = DIVIDE(
    SUM(tresorerie[Solde_Fin]),
    ([Charges_Personnel] + [Charges_Operationnelles]),
    0
)

-- 36. Flux net de trésorerie
Flux_Net_Tresorerie = SUM(tresorerie[Flux_Net])

-- 37. Encaissements totaux
Encaissements_Totaux = SUM(tresorerie[Encaissements])

-- 38. Décaissements totaux
Decaissements_Totaux = SUM(tresorerie[Decaissements])

-- 39. Sensibilité résultat net à 1% de CA
Sensibilite_Resultat_1pct_CA = DIVIDE(
    [Resultat_Net],
    [CA_Total],
    0
) * 0.01 * [CA_Total]

-- 40. Seuil de rentabilité mensuel (CA minimum pour EBITDA = 0)
Seuil_Rentabilite = DIVIDE(
    [Charges_Personnel] + [Charges_Operationnelles],
    [Taux_Marge_Brute],
    0
)
```

---

## 8. Recommandations Business

### Priorité Haute

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 1 | **Réduire les charges opérationnelles de 10%** en négociant les contrats fournisseurs de services (logistique, maintenance, IT). Ces charges représentent 18% du CA et disposent d'une marge de négociation significative. | +1,8 pt de taux d'EBITDA | 3 mois |
| 2 | **Plafonner les délais clients à 30 jours** en mettant en place des relances automatisées et des incitations au paiement anticipé (escompte de 2%). Le délai moyen actuel de 32 jours masque des écarts importants par pays. | +200 M FCFA de BFR | 2 mois |
| 3 | **Mettre en place un plan de trésorerie glissante à 13 semaines** pour anticiper les tensions de liquidité et optimiser le placement des excédents. Certains mois montrent des soldes négatifs qui pourraient être évités. | Élimination des risques de liquidité | 1 mois |
| 4 | **Renégocier la dette bancaire** pour réduire les charges financières de 15%. Le ratio d'endettement à 0,65 permet d'envisager des conditions plus favorables auprès des banques partenaires. | -15% de charges financières | 4 mois |

### Priorité Moyenne

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 5 | **Optimiser le BFR en allongeant les délais fournisseurs** de 60 à 75 jours sur les achats non stratégiques. Cette mesure libérerait du cash sans impact sur la qualité des approvisionnements. | +300 M FCFA de trésorerie | 6 mois |
| 6 | **Automatiser le processus de clôture mensuelle** pour réduire le délai de 15 à 5 jours ouvrés, en standardisant les procédures comptables entre filiales et en déployant un outil de consolidation automatisé. | -10 jours de délai de clôture | 6 mois |
| 7 | **Implémenter un contrôle budgétaire hebdomadaire** au lieu de mensuel pour détecter les dérives plus rapidement et permettre des actions correctives en cours de période. | -50% d'écarts budgétaires non détectés | 3 mois |
| 8 | **Lancer un programme de réduction des stocks dormants** pour améliorer la rotation des stocks de 45 à 35 jours. Les stocks dormants représentent environ 15% de la valeur totale des stocks. | -10 jours de rotation des stocks | 6 mois |

### Priorité Basse

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 9 | **Mettre en place un système de prévision financière** basé sur des modèles statistiques pour projeter le CA, l'EBITDA et la trésorerie sur les 6 à 12 prochains mois. | Amélioration de la planification financière | 12 mois |
| 10 | **Standardiser le plan comptable** entre les 5 filiales pour faciliter la consolidation et les comparaisons inter-pays. Actuellement, les différences de structure comptable complexifient l'analyse consolidée. | -30% de temps de consolidation | 9 mois |
| 11 | **Développer un tableau de bord de gestion des risques financiers** intégrant les risques de change (pour les filiales hors zone FCFA), les risques de contrepartie et les risques de taux. | Couverture des risques financiers | 12 mois |
| 12 | **Étudier la faisabilité d'un financement par obligations** pour diversifier les sources de financement et réduire la dépendance aux banques, tout en profitant du rating favorable du groupe. | Réduction du coût du capital | 18 mois |

---

## 9. Exercices Excel

### Exercice 1 : Compte de résultat mensuel

**Description :** À partir des données de la table resultats_mensuels, construire un compte de résultat formaté professionnellement avec les postes du CA jusqu'au résultat net, les montants mensuels et les pourcentages du CA. Ajouter une colonne de variation N/N-1.

**Fonctions/ fonctionnalités requises :** Mise en forme conditionnelle, Format nombre personnalisé, Calcul de pourcentage, Formules de variation

**Résultat attendu :** Un état financier professionnel avec calculs automatiques, couleurs alternées et code couleur vert/rouge pour les variations positives/négatives.

**Niveau :** Débutant

---

### Exercice 2 : Graphique waterfall du compte de résultat

**Description :** Créer un graphique en cascade (waterfall) montrant la décomposition du CA en marge brute, EBITDA, résultat d'exploitation et résultat net, avec les charges en négatif et les produits en positif.

**Fonctions/ fonctionnalités requises :** Graphique en barres empilées invisibles, Barres de données, Étiquettes personnalisées

**Résultat attendu :** Un graphique waterfall professionnel montrant clairement l'impact de chaque poste sur le passage du CA au résultat net.

**Niveau :** Intermédiaire

---

### Exercice 3 : SOMME.SI.ENS — Agrégation budgétaire

**Description :** Calculer le total des budgets et des réalisés pour chaque poste (Ventes, Achats, Personnel, Charges Ope, EBITDA) sur l'année 2024 avec SOMME.SI.ENS. Calculer les écarts en valeur et en pourcentage.

**Fonctions/ fonctionnalités requises :** SOMME.SI.ENS, Calcul d'écart, Format conditionnel

**Résultat attendu :** Un tableau de suivi budgétaire annuel avec colonnes Budget, Réalisé, Écart valeur, Écart % et code couleur.

**Niveau :** Débutant

---

### Exercice 4 : Suivi de trésorerie avec graphique en aires

**Description :** Créer un tableau de suivi de trésorerie mensuel avec les colonnes Solde Début, Encaissements, Décaissements, Flux Net et Solde Fin. Construire un graphique en aires empilées montrant l'évolution de la trésorerie sur 12 mois.

**Fonctions/ fonctionnalités requises :** Graphique en aires empilées, Calculs cumulatifs, Barres d'erreur

**Résultat attendu :** Un graphique montrant la composition de la trésorerie mois par mois avec la ligne de solde final en surbrillance.

**Niveau :** Intermédiaire

---

### Exercice 5 : Calcul des ratios financiers

**Description :** Calculer l'ensemble des ratios financiers mensuels (liquidité, endettement, ROE, marges, rotation stocks, délais client/fournisseur) à partir des tables resultats_mensuels et ratios_financiers. Créer un tableau de bord avec indicateurs visuels.

**Fonctions/ fonctionnalités requises :** Formules de division, Mise en forme conditionnelle (icônes), Format pourcentage

**Résultat attendu :** Un tableau avec les ratios calculés, les cibles et des indicateurs visuels (flèches vertes/rouges) montrant l'atteinte des objectifs.

**Niveau :** Intermédiaire

---

### Exercice 6 : Analyse de la balance comptable

**Description :** À partir des données de la table balance, vérifier l'équilibre comptable (Total Débit = Total Crédit) pour chaque période. Identifier les comptes avec les soldes les plus importants et créer un rapport de contrôle.

**Fonctions/ fonctionnalités requises :** SOMME.SI, Test logique (SI), Mise en forme conditionnelle

**Résultat attendu :** Un rapport de contrôle avec la vérification de l'équilibre, la liste des comptes déséquilibrés (le cas échéant) et les soldes principaux.

**Niveau :** Intermédiaire

---

### Exercice 7 : Power Query — Consolidation multi-tables financières

**Description :** Utiliser Power Query pour importer les tables resultats_mensuels, budget, tresorerie et ratios_financiers depuis les fichiers CSV. Créer des jointures sur la clé Periode, nettoyer les données et charger le modèle de données.

**Fonctions/ fonctionnalités requises :** Power Query, Fusion de requêtes, Colonnes conditionnelles, Types de données

**Résultat attendu :** Un modèle de données avec 4 tables liées sur la clé Periode, prêt pour l'analyse croisée.

**Niveau :** Avancé

---

### Exercice 8 : Dashboard budget vs réalisé interactif

**Description :** Créer un dashboard interactif comparant le budget et le réalisé pour tous les postes financiers. Utiliser des segments pour filtrer par période et des graphiques en barres groupées. Ajouter un waterfall des écarts.

**Fonctions/ fonctionnalités requises :** Tableaux croisés dynamiques, Segments, Graphiques combinés, Calculs de champ

**Résultat attendu :** Un dashboard d'une page avec vue synthétique et vue détaillée des écarts budgétaires.

**Niveau :** Avancé

---

### Exercice 9 : Analyse de sensibilité (Data Table)

**Description :** Créer un tableau de sensibilité (Data Table Excel) montrant l'impact sur le résultat net de variations simultanées du CA (-10% à +10%) et des charges opérationnelles (-10% à +10%). Utiliser une table bidimensionnelle.

**Fonctions/ fonctionnalités requises :** Table de données (Data Table), Scénarios, Formules sensibles

**Résultat attendu :** Une matrice 11×11 montrant le résultat net pour chaque combinaison de variation du CA et des charges, avec code couleur en dégradé.

**Niveau :** Avancé

---

### Exercice 10 : Modèle de prévision de trésorerie

**Description :** Construire un modèle de prévision de trésorerie à 6 mois en utilisant les moyennes mobiles des encaissements et décaissements passés. Intégrer des hypothèses de croissance et de saisonnalité. Créer un graphique avec les flux historiques et prévisionnels.

**Fonctions/ fonctionnalités requises :** MOYENNE.GLISSANTE, TENDANCE, Scénarios, Graphique avec deux zones (historique/prévision)

**Résultat attendu :** Un tableau de prévisions avec les 6 mois à venir et un graphique distinguant clairement les données historiques des prévisions, avec des bandes de confiance.

**Niveau :** Avancé

---

*Document généré par l'Équipe Data Africa Retail Group — Tous droits réservés*
