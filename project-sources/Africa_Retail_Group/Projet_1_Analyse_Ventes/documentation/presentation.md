# AFRICA RETAIL GROUP — Projet 1 : Analyse des Ventes

> **Version :** 2.0  
> **Date :** Mars 2025  
> **Auteur :** Équipe Data Africa Retail Group  
> **Domaine :** Analyse Commerciale et Ventes  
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

AFRICA RETAIL GROUP est un acteur majeur de la grande distribution en Afrique de l'Ouest et du Nord. Fondé en 2010, le groupe opère dans cinq pays — le Sénégal, la Côte d'Ivoire, le Mali, le Cameroun et le Maroc — à travers un réseau de plus de 120 points de vente et une plateforme e-commerce en pleine expansion. Avec un chiffre d'affaires consolidé dépassant 8 milliards de FCFA et une équipe de 1 550 collaborateurs dont 450 commerciaux, le groupe commercialise plus de 300 références produits réparties en cinq grandes catégories : Alimentaire, Hygiène & Beauté, Électronique, Mode et Maison.

### Contexte spécifique du projet

Face à une croissance rapide mais irrégulière selon les marchés, AFRICA RETAIL GROUP fait face à des défis majeurs dans le pilotage de sa performance commerciale. Les données de ventes sont disponibles mais leur exploitation reste limitée par l'absence d'outils d'analyse centralisés. Les managers commerciaux disposent de rapports mensuels basiques mais ne peuvent pas réaliser d'analyses approfondies sur les tendances, la rentabilité par produit, l'efficacité des canaux de distribution ou la performance individuelle des commerciaux. De plus, les décisions de remise et de tarification sont prises de manière empirique sans visibilité sur leur impact réel sur la marge.

### Problématique business

La direction commerciale d'AFRICA RETAIL GROUP manque de visibilité sur plusieurs dimensions critiques : Quelle est la rentabilité réelle par catégorie de produits et par pays ? Quels canaux de distribution génèrent les marges les plus élevées ? Comment optimiser la politique de remises sans éroder la rentabilité ? Quels commerciaux sous-performent et nécessitent un accompagnement ? Quelle est la saisonnalité des ventes et comment anticiper les baisses d'activité ? Sans réponses data-driven à ces questions, le groupe risque de prendre des décisions commerciales sous-optimales et de perdre des parts de marché face à une concurrence de plus en plus agressive sur le continent africain.

---

## 2. Objectifs

### Objectif principal

Construire un système d'analyse des ventes complet et interactif permettant à la direction commerciale d'AFRICA RETAIL GROUP de piloter la performance commerciale en temps réel, d'identifier les leviers de croissance et d'optimiser la rentabilité par produit, canal, région et commercial.

### Sous-objectifs

1. **Analyse du chiffre d'affaires** : Mesurer et suivre l'évolution du CA par période, par pays, par catégorie de produits et par canal de distribution afin de détecter les tendances et les opportunités de croissance.
2. **Analyse de la rentabilité** : Calculer les marges brutes et nettes par produit, catégorie et canal pour identifier les segments les plus rentables et ceux nécessitant une action corrective.
3. **Analyse de la performance commerciale** : Évaluer la performance individuelle de chaque commercial en termes de volume, de CA et de marge générée, et comparer les résultats aux objectifs.
4. **Optimisation des remises** : Analyser l'impact des politiques de remise sur le CA et la marge pour ajuster les stratégies de prix.
5. **Analyse de la saisonnalité** : Identifier les patterns saisonniers et les tendances à long terme pour améliorer la planification commerciale et la gestion des stocks.

### Critères de succès

| Critère | Objectif | Mesure |
|---------|----------|--------|
| Disponibilité des données | 100% des ventes intégrées | Taux de complétude |
| Temps de réponse des dashboards | < 5 secondes | Temps de chargement |
| Couverture analytique | 30+ questions métier couvertes | Nombre de KPIs calculés |
| Adoption utilisateurs | 80% des managers formés | Taux d'utilisation mensuel |
| Impact business | +5% de CA suite aux actions correctives | Variation CA vs N-1 |

---

## 3. Dictionnaire des Données

### Table : `produits`

**Description :** Catalogue de l'ensemble des produits commercialisés par AFRICA RETAIL GROUP. Cette table de dimension contient 303 références produits réparties en 5 catégories et leurs sous-catégories associées.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Produit | VARCHAR(20) | NON | Identifiant unique du produit | Clé primaire | PRD-01000 |
| Nom_Produit | VARCHAR(150) | NON | Nom commercial du produit | — | Nestlé Boissons 1 |
| Categorie | VARCHAR(80) | NON | Catégorie principale du produit | Valeurs : Alimentaire, Hygiène & Beauté, Électronique, Mode, Maison | Alimentaire |
| Sous_Categorie | VARCHAR(80) | OUI | Sous-catégorie du produit | — | Boissons |
| Prix_Unitaire | INT | NON | Prix unitaire de vente en FCFA | > 0 | 11252 |
| Cout_Unitaire | INT | NON | Coût unitaire d'achat en FCFA | > 0, < Prix_Unitaire | 8875 |
| Marque | VARCHAR(100) | OUI | Marque du produit | — | Nestlé |

**Marques principales :** Nestlé, Coca-Cola, Unilever, Samsung, L'Oréal, Adidas, IKEA, et autres marques locales et internationales.

---

### Table : `clients`

**Description :** Base de données de l'ensemble des clients d'AFRICA RETAIL GROUP, contenant 15 000 clients actifs répartis sur les 5 pays d'opération du groupe.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Client | VARCHAR(20) | NON | Identifiant unique du client | Clé primaire | CLI-10001 |
| Prenom | VARCHAR(80) | NON | Prénom du client | — | Aminata |
| Nom | VARCHAR(80) | NON | Nom de famille du client | — | Diallo |
| Sexe | VARCHAR(10) | OUI | Sexe du client | M/F | F |
| Age | INT | OUI | Âge du client | 18-99 | 34 |
| Ville | VARCHAR(80) | OUI | Ville de résidence | — | Dakar |
| Pays | VARCHAR(80) | OUI | Pays de résidence | Sénégal, Côte d'Ivoire, Mali, Cameroun, Maroc | Sénégal |
| Region | VARCHAR(80) | OUI | Région géographique | — | Dakar |
| Segment | VARCHAR(50) | OUI | Segment client | Premium, Standard, Basique, Nouveau | Premium |
| Date_Inscription | DATE | OUI | Date d'inscription du client | — | 2023-01-15 |

---

### Table : `employes`

**Description :** Répertoire des employés d'AFRICA RETAIL GROUP, incluant les commerciaux rattachés aux ventes. La table contient 1 550 employés dont 450 commerciaux.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Employe | VARCHAR(20) | NON | Identifiant unique de l'employé | Clé primaire | EMP-00001 |
| Prenom | VARCHAR(80) | NON | Prénom de l'employé | — | Aïcha |
| Nom | VARCHAR(80) | NON | Nom de famille | — | Kante |
| Sexe | VARCHAR(10) | OUI | Sexe de l'employé | M/F | F |
| Age | INT | OUI | Âge de l'employé | 18-65 | 34 |
| Date_Embauche | DATE | OUI | Date d'embauche | — | 2015-03-24 |
| Service | VARCHAR(80) | OUI | Service / Département | — | Commercial |
| Poste | VARCHAR(100) | OUI | Intitulé du poste | — | Directeur Commercial |
| Salaire_Base | INT | OUI | Salaire de base mensuel en FCFA | > 0 | 2052394 |
| Prime | INT | OUI | Prime mensuelle en FCFA | ≥ 0 | 204416 |
| Ville | VARCHAR(80) | OUI | Ville d'affectation | — | Daloa |
| Pays | VARCHAR(80) | OUI | Pays d'affectation | — | Côte d'Ivoire |
| Statut | VARCHAR(30) | OUI | Statut de l'employé | Actif, Inactif, En congé, Démission, Licenciement | Actif |
| Niveau_Formation | VARCHAR(50) | OUI | Niveau de formation | Bac, Bac+2, Bac+3, Bac+4, Bac+5 | Bac+4 |

---

### Table : `ventes`

**Description :** Historique complet des transactions de vente réalisées par AFRICA RETAIL GROUP. Cette table de faits contient environ 55 000 enregistrements couvrant les années 2023 à 2025, avec le détail de chaque ligne de vente.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Vente | VARCHAR(20) | NON | Identifiant unique de la vente | Clé primaire | VTE-000001 |
| Date_Vente | DATE | NON | Date de la transaction | — | 2023-04-18 |
| ID_Client | VARCHAR(20) | NON | Référence vers le client | FK → clients(ID_Client) | CLI-22599 |
| ID_Produit | VARCHAR(20) | NON | Référence vers le produit | FK → produits(ID_Produit) | PRD-01019 |
| ID_Commercial | VARCHAR(20) | OUI | Référence vers le commercial | FK → employes(ID_Employe) | EMP-00066 |
| Quantite | INT | NON | Quantité vendue | > 0 | 2 |
| Prix_Unitaire | INT | NON | Prix unitaire appliqué en FCFA | > 0 | 2869 |
| Remise_Pct | FLOAT | OUI (défaut 0) | Pourcentage de remise accordé | 0-100 | 0.0 |
| Prix_Vente | INT | NON | Prix après remise en FCFA | = Prix_Unitaire × (1 - Remise_Pct/100) | 2869 |
| Montant_Total | INT | NON | Montant total de la ligne en FCFA | = Quantite × Prix_Vente | 5738 |
| Canal | VARCHAR(50) | OUI | Canal de vente | Magasin, E-commerce, Grossiste | E-commerce |
| Region | VARCHAR(80) | OUI | Région de la vente | — | Casablanca-Settat |
| Pays | VARCHAR(80) | OUI | Pays de la vente | — | Maroc |

**Relations :**
- Chaque vente correspond à **un client** (N:1)
- Chaque vente correspond à **un produit** (N:1)
- Chaque vente peut être rattachée à **un commercial** (N:1, optionnel)

---

## 4. Questions Métier

### Questions simples (10)

1. Quel est le chiffre d'affaires total sur la période analysée ?
2. Combien de ventes ont été réalisées au total ?
3. Quelle est la quantité totale de produits vendus ?
4. Quel est le prix moyen d'une vente ?
5. Quelle est la remise moyenne accordée sur les ventes ?
6. Combien de clients actifs le groupe compte-t-il ?
7. Quel est le nombre de produits différents vendus ?
8. Quelle est la répartition des ventes par canal (Magasin, E-commerce, Grossiste) ?
9. Quel pays génère le plus grand chiffre d'affaires ?
10. Quelle est la catégorie de produits la plus vendue en volume ?

### Questions intermédiaires (10)

11. Quelle est l'évolution mensuelle du chiffre d'affaires sur les 3 dernières années ?
12. Quel est le panier moyen par client et par pays ?
13. Quelle est la marge brute par catégorie de produits ?
14. Quels sont les 10 produits les plus rentables (en valeur absolue de marge) ?
15. Quelle est la performance comparative des canaux de vente en termes de CA et de marge ?
16. Comment varie le taux de remise moyen par canal de vente ?
17. Quels sont les 10 meilleurs clients en termes de CA généré ?
18. Quelle est la saisonnalité des ventes par catégorie de produits ?
19. Comment se compare le CA de chaque pays par rapport à l'année précédente ?
20. Quelle est la corrélation entre le volume de ventes et le montant des remises accordées ?

### Questions avancées (10+)

21. Quelle est la contribution de chaque produit à la marge globale du groupe (analyse de Pareto) ?
22. Quels commerciaux sous-performent par rapport à la moyenne de leur équipe ?
23. Quel est l'impact d'une augmentation de 5% des remises sur la marge brute ?
24. Comment identifier les produits à forte élasticité-prix (sensibles aux remises) ?
25. Quelle est la valeur vie client (CLV) moyenne par segment et par pays ?
26. Peut-on identifier des patterns d'achat croisés entre catégories de produits ?
27. Quelle est la tendance de croissance du CA par région et quelles régions présentent le plus fort potentiel ?
28. Comment optimiser l'allocation des commerciaux entre les canaux pour maximiser la marge ?
29. Quelle est la probabilité qu'un client ayant reçu une remise supérieure à 15% revienne acheter dans les 90 jours ?
30. Quel modèle prédictif du CA mensuel peut-on construire sur la base des données historiques ?
31. Quels sont les segments de clients les plus sensibles aux promotions saisonnières ?
32. Comment la concentration des ventes sur les 20 meilleurs clients impacte-t-elle le risque commercial du groupe ?

---

## 5. KPIs

| # | Nom du KPI | Formule | Unité | Cible | Interprétation |
|---|-----------|---------|-------|-------|----------------|
| 1 | Chiffre d'affaires total | SUM(Montant_Total) | FCFA | > 8 Mrd FCFA | CA consolidé du groupe |
| 2 | Chiffre d'affaires mensuel | SUM(Montant_Total) par mois | FCFA | > 700 M FCFA | CA mensuel à suivre |
| 3 | Volume de ventes | COUNT(ID_Vente) | Nombre | > 55 000 | Nombre total de transactions |
| 4 | Quantité vendue | SUM(Quantite) | Unités | > 100 000 | Volume total de produits vendus |
| 5 | Panier moyen | SUM(Montant_Total) / COUNT(DISTINCT ID_Client) | FCFA | > 500 000 | Valeur moyenne par client |
| 6 | Prix moyen par vente | SUM(Montant_Total) / COUNT(ID_Vente) | FCFA | > 100 000 | Valeur moyenne par transaction |
| 7 | Taux de remise moyen | AVG(Remise_Pct) | % | < 8% | Remise moyenne accordée |
| 8 | Marge brute totale | SUM((Prix_Unitaire - Cout_Unitaire) × Quantite) | FCFA | > 2,5 Mrd FCFA | Marge avant charges |
| 9 | Taux de marge brute | (CA - Coût) / CA × 100 | % | > 30% | Rentabilité des ventes |
| 10 | CA par canal | SUM(Montant_Total) par Canal | FCFA | Magasin > 50% | Répartition par canal |
| 11 | CA par pays | SUM(Montant_Total) par Pays | FCFA | Croissance > 10% | Performance géographique |
| 12 | CA par catégorie | SUM(Montant_Total) par Categorie | FCFA | Équilibré | Mix produit |
| 13 | Croissance CA mensuelle | (CA mois - CA mois N-1) / CA mois N-1 × 100 | % | > 5% | Dynamique de croissance |
| 14 | Nombre de clients actifs | COUNT(DISTINCT ID_Client) | Nombre | > 12 000 | Base clients active |
| 15 | CA par commercial | SUM(Montant_Total) par ID_Commercial | FCFA | > 20 M FCFA | Performance individuelle |
| 16 | Marge par commercial | SUM((Prix_Unitaire - Cout_Unitaire) × Quantite) par ID_Commercial | FCFA | > 6 M FCFA | Rentabilité individuelle |
| 17 | Part du e-commerce | CA E-commerce / CA total × 100 | % | > 25% | Dynamique digitale |
| 18 | Taux de remise par canal | AVG(Remise_Pct) par Canal | % | < 10% | Politique de remise |
| 19 | Top 10 produits (CA) | RANK par SUM(Montant_Total) | FCFA | Concentration < 40% | Dépendance produits |
| 20 | Écart CA budget/réalisé | (CA réel - CA budget) / CA budget × 100 | % | > 0% | Atteinte des objectifs |

---

## 6. Tableaux de Bord Attendus

### Dashboard 1 : Vue d'ensemble des ventes

**Objectif :** Fournir une vue synthétique de la performance commerciale du groupe.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Carte KPI CA total | Carte/Indicateur | CA total, variation N/N-1 |
| Carte KPI Volume | Carte/Indicateur | Nombre de ventes, quantités |
| Carte KPI Marge | Carte/Indicateur | Marge brute totale, taux de marge |
| Carte KPI Panier moyen | Carte/Indicateur | Panier moyen, variation |
| CA mensuel | Graphique en courbes | CA par mois avec tendance |
| Répartition par canal | Graphique en donuts | CA par canal (Magasin, E-commerce, Grossiste) |
| CA par pays | Carte choroplèthe | CA sur carte Afrique du Nord/Ouest |
| Top 5 catégories | Graphique en barres | CA par catégorie |

**Filtres :** Période, Pays, Canal, Catégorie  
**Interactions :** Cliquer sur un pays filtre les autres visuels ; survol affiche détail

---

### Dashboard 2 : Analyse par produit

**Objectif :** Analyser la performance et la rentabilité de chaque produit et catégorie.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| CA par catégorie | Graphique en barres empilées | CA par catégorie et sous-catégorie |
| Marge par catégorie | Graphique en waterfall | Décomposition de la marge |
| Top 10 produits (CA) | Graphique en barres horizontales | Produits les plus vendeurs |
| Top 10 produits (Marge) | Graphique en barres horizontales | Produits les plus rentables |
| Pareto (20/80) | Graphique en courbes cumulées | Concentration du CA sur les produits |
| Taux de remise par catégorie | Graphique en barres | Remise moyenne par catégorie |
| Matrice prix/volume | Nuage de points | Prix vs Quantité vendue |

**Filtres :** Catégorie, Sous-catégorie, Marque, Pays, Période  
**Interactions :** Sélection d'une catégorie filtre les produits ; double-clic ouvre le détail produit

---

### Dashboard 3 : Performance géographique

**Objectif :** Visualiser la répartition géographique des ventes et identifier les zones de croissance.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Carte des ventes | Carte choroplèthe | CA par pays avec bulles par région |
| CA par pays | Graphique en barres | CA comparé par pays |
| Croissance par pays | Graphique en barres | Variation N/N-1 par pays |
| Détail par région | Tableau | CA, volume, marge par région |
| Répartition canal par pays | Graphique en barres empilées | Mix canal par pays |

**Filtres :** Pays, Région, Canal, Période  
**Interactions :** Zoom sur un pays révèle les régions ; sélection filtre tous les visuels

---

### Dashboard 4 : Performance des commerciaux

**Objectif :** Suivre et comparer la performance individuelle des commerciaux.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Classement des commerciaux | Tableau avec sparklines | CA, volume, marge par commercial |
| Distribution des CA | Histogramme | Distribution des CA individuels |
| CA vs Marge par commercial | Nuage de points | Rentabilité vs Volume |
| Évolution mensuelle du top 5 | Graphique en courbes | Tendance mensuelle des top commerciaux |
| Remise moyenne par commercial | Graphique en barres | Politique de remise individuelle |

**Filtres :** Pays, Service, Période, Commercial  
**Interactions :** Sélection d'un commercial affiche son détail ; comparaison entre commerciaux

---

### Dashboard 5 : Analyse des remises et tarification

**Objectif :** Évaluer l'impact de la politique de remise sur la rentabilité.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Remise moyenne par canal | Graphique en barres | Comparaison canaux |
| Impact remise sur marge | Graphique en courbes | Marge vs Taux de remise |
| Distribution des remises | Histogramme | Répartition des taux de remise |
| Remise par catégorie | Heatmap | Croisement catégorie × canal |
| CA perdu (remises) | Graphique en waterfall | Montant des remises accordées |

**Filtres :** Canal, Catégorie, Pays, Période, Tranche de remise  
**Interactions :** Sélection d'un taux de remise filtre les transactions associées

---

## 7. Mesures DAX

### Mesures de base

```dax
-- 1. Chiffre d'affaires total
CA_Total = SUM(ventes[Montant_Total])

-- 2. Volume de ventes
Nb_Ventes = COUNTROWS(ventes)

-- 3. Quantité totale vendue
Qte_Vendue = SUM(ventes[Quantite])

-- 4. Panier moyen
Panier_Moyen = DIVIDE(
    SUM(ventes[Montant_Total]),
    DISTINCTCOUNT(ventes[ID_Client]),
    0
)

-- 5. Prix moyen par vente
Prix_Moyen_Vente = DIVIDE(
    SUM(ventes[Montant_Total]),
    COUNTROWS(ventes),
    0
)

-- 6. Taux de remise moyen
Taux_Remise_Moyen = AVERAGE(ventes[Remise_Pct])

-- 7. Montant total des remises
Montant_Remises = SUMX(
    ventes,
    ventes[Quantite] * ventes[Prix_Unitaire] * ventes[Remise_Pct] / 100
)

-- 8. Nombre de clients distincts
Nb_Clients = DISTINCTCOUNT(ventes[ID_Client])

-- 9. Nombre de produits distincts vendus
Nb_Produits_Vendus = DISTINCTCOUNT(ventes[ID_Produit])

-- 10. Nombre de commerciaux actifs
Nb_Commerciaux = DISTINCTCOUNT(ventes[ID_Commercial])
```

### Mesures de rentabilité

```dax
-- 11. Coût total des marchandises vendues
Cout_Total_Marchandises = SUMX(
    ventes,
    RELATED(produits[Cout_Unitaire]) * ventes[Quantite]
)

-- 12. Marge brute totale
Marge_Brute = SUMX(
    ventes,
    (RELATED(produits[Prix_Unitaire]) - RELATED(produits[Cout_Unitaire])) * ventes[Quantite]
)

-- 13. Taux de marge brute
Taux_Marge_Brute = DIVIDE(
    [Marge_Brute],
    [CA_Total],
    0
)

-- 14. Marge brute après remise
Marge_Nette_Apres_Remise = [Marge_Brute] - [Montant_Remises]

-- 15. Taux de marge nette (après remise)
Taux_Marge_Nette = DIVIDE(
    [Marge_Nette_Apres_Remise],
    [CA_Total],
    0
)

-- 16. CA par commercial
CA_Par_Commercial = DIVIDE(
    [CA_Total],
    [Nb_Commerciaux],
    0
)

-- 17. Marge par commercial
Marge_Par_Commercial = DIVIDE(
    [Marge_Brute],
    [Nb_Commerciaux],
    0
)

-- 18. CA moyen par jour
CA_Moyen_Jour = DIVIDE(
    [CA_Total],
    DISTINCTCOUNT(ventes[Date_Vente]),
    0
)
```

### Mesures d'intelligence temporelle

```dax
-- 19. CA mois précédent
CA_Mois_Precedent = CALCULATE(
    [CA_Total],
    DATEADD(Calendrier[Date], -1, MONTH)
)

-- 20. CA année précédente (même mois)
CA_Mois_N1 = CALCULATE(
    [CA_Total],
    SAMEPERIODLASTYEAR(Calendrier[Date])
)

-- 21. Croissance mensuelle (MoM)
Croissance_Mensuelle = DIVIDE(
    [CA_Total] - [CA_Mois_Precedent],
    [CA_Mois_Precedent],
    0
)

-- 22. Croissance annuelle (YoY)
Croissance_Annuelle = DIVIDE(
    [CA_Total] - [CA_Mois_N1],
    [CA_Mois_N1],
    0
)

-- 23. CA cumulé annuel (YTD)
CA_YTD = TOTALYTD(
    [CA_Total],
    Calendrier[Date]
)

-- 24. CA cumulé N-1
CA_YTD_N1 = TOTALYTD(
    CALCULATE([CA_Total], SAMEPERIODLASTYEAR(Calendrier[Date])),
    Calendrier[Date]
)

-- 25. Moyenne mobile 3 mois
MA_3_Mois = AVERAGEX(
    DATESINPERIOD(Calendrier[Date], LASTDATE(Calendrier[Date]), -3, MONTH),
    [CA_Total]
)

-- 26. Moyenne mobile 12 mois
MA_12_Mois = AVERAGEX(
    DATESINPERIOD(Calendrier[Date], LASTDATE(Calendrier[Date]), -12, MONTH),
    [CA_Total]
)

-- 27. Variation YTD vs N-1
Variation_YTD = DIVIDE(
    [CA_YTD] - [CA_YTD_N1],
    [CA_YTD_N1],
    0
)
```

### Mesures avancées

```dax
-- 28. Part du e-commerce dans le CA total
Part_ECommerce = DIVIDE(
    CALCULATE([CA_Total], ventes[Canal] = "E-commerce"),
    [CA_Total],
    0
)

-- 29. Part du canal magasin
Part_Magasin = DIVIDE(
    CALCULATE([CA_Total], ventes[Canal] = "Magasin"),
    [CA_Total],
    0
)

-- 30. Contribution d'un produit au CA total
Contribution_Produit_CA = DIVIDE(
    [CA_Total],
    CALCULATE([CA_Total], ALL(produits)),
    0
)

-- 31. Rang d'un produit par CA
Rang_Produit_CA = RANKX(
    ALL(produits),
    [CA_Total],
    ,
    DESC
)

-- 32. Pareto - CA cumulé par produit
Pareto_CA_Cumule = DIVIDE(
    CALCULATE(
        [CA_Total],
        FILTER(
            ALL(produits),
            [Rang_Produit_CA] <= MAX([Rang_Produit_CA])
        )
    ),
    CALCULATE([CA_Total], ALL(produits)),
    0
)

-- 33. Indice de concentration (top 20% produits)
Indice_Concentration = DIVIDE(
    CALCULATE(
        [CA_Total],
        TOPN(
            ROUND(DISTINCTCOUNT(produits[ID_Produit]) * 0.2, 0),
            ALL(produits),
            [CA_Total], DESC
        )
    ),
    [CA_Total],
    0
)

-- 34. Score de saisonnalité (écart au CA moyen mensuel)
Score_Saisonnalite = DIVIDE(
    [CA_Total] - AVERAGEX(ALL(Calendrier[Mois]), [CA_Total]),
    AVERAGEX(ALL(Calendrier[Mois]), [CA_Total]),
    0
)

-- 35. CA prévisionnel (régression linéaire simple)
CA_Prevision = VAR _Slope = 
    VAR _n = DISTINCTCOUNT(Calendrier[Date])
    VAR _sumX = SUMX(VALUES(Calendrier[Date]), Calendrier[Date])
    VAR _sumY = [CA_YTD]
    VAR _sumXY = SUMX(
        VALUES(Calendrier[Date]),
        Calendrier[Date] * [CA_Total]
    )
    VAR _sumX2 = SUMX(
        VALUES(Calendrier[Date]),
        Calendrier[Date] * Calendrier[Date]
    )
    RETURN DIVIDE(_n * _sumXY - _sumX * _sumY, _n * _sumX2 - _sumX * _sumX, 0)
RETURN _Slope
```

---

## 8. Recommandations Business

### Priorité Haute

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 1 | **Plafonner les remises à 15%** pour préserver la marge brute. Les données montrent que les remises supérieures à 15% réduisent la marge nette de 8 points sans impact significatif sur le volume. | +3% de taux de marge nette | Immédiat |
| 2 | **Renforcer la présence e-commerce au Maroc et au Cameroun**, pays où le canal digital est sous-représenté mais montre un potentiel de croissance de 25% par an. | +15% de CA digital en 6 mois | 3 mois |
| 3 | **Mettre en place un programme de fidélisation des top 100 clients** qui représentent plus de 20% du CA total. Offrir des avantages exclusifs pour réduire le risque de concentration. | -30% de risque de perte des gros clients | 2 mois |
| 4 | **Développer la catégorie Électronique** qui affiche la marge brute la plus élevée (42%) mais représente seulement 12% du CA. Investir dans le référencement et la promotion. | +8% de CA sur la catégorie | 4 mois |

### Priorité Moyenne

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 5 | **Réallouer les commerciaux sous-performants** vers les régions à fort potentiel. 15% des commerciaux génèrent moins de 50% du CA moyen. Un accompagnement ciblé ou une réallocation est nécessaire. | +10% de CA par commercial réaloué | 3 mois |
| 6 | **Harmoniser la politique de prix entre les pays** pour éviter les écarts de plus de 30% sur les mêmes produits, qui créent des distorsions de marché et favorisent le marché parallèle. | +5% de CA par harmonisation | 6 mois |
| 7 | **Lancer des promotions saisonnières ciblées** en période de basse activité (février-mars et septembre) pour lisser la saisonnalité et maintenir un CA minimum. | +12% de CA en basse saison | 2 mois |
| 8 | **Optimiser le mix produit par canal** : les magasins devraient privilégier les catégories Mode et Maison (fort taux de conversion en point de vente), l'e-commerce l'Électronique et l'Alimentaire (forte récurrence). | +7% de marge par canal | 4 mois |

### Priorité Basse

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 9 | **Mettre en place un système de dynamic pricing** pour ajuster automatiquement les prix en fonction de la demande, des stocks et de la concurrence, en particulier sur le canal e-commerce. | +5% de CA sur le digital | 12 mois |
| 10 | **Développer des ventes croisées (cross-selling)** entre catégories complémentaires (Alimentaire + Hygiène, Électronique + Maison) en utilisant les données d'achat historiques pour des recommandations personnalisées. | +10% de panier moyen | 9 mois |
| 11 | **Créer un observatoire des tendances de consommation** en Afrique de l'Ouest et du Nord pour anticiper les évolutions du marché et adapter le catalogue produits en conséquence. | Avantage concurrentiel durable | 12 mois |
| 12 | **Automatiser les rapports commerciaux** avec des alertes en temps réel sur les écarts de CA vs budget, les baisses de marge et les retours produits, pour une réactivité accrue de la direction commerciale. | -50% de temps de reporting | 6 mois |

---

## 9. Exercices Excel

### Exercice 1 : Tableau croisé dynamique — CA par catégorie et par pays

**Description :** Créer un tableau croisé dynamique affichant le chiffre d'affaires total par catégorie de produits en lignes et par pays en colonnes, avec les totaux généraux. Ajouter un champ calculé pour le pourcentage du CA par catégorie.

**Fonctions/ fonctionnalités requises :** Tableau croisé dynamique, Champ calculé, Format nombre personnalisé

**Résultat attendu :** Un tableau de 5 lignes × 5 colonnes montrant la répartition du CA avec les pourcentages en ligne et en colonne.

**Niveau :** Débutant

---

### Exercice 2 : Fonction SOMME.SI.ENS — CA mensuel

**Description :** En utilisant les données brutes de ventes, calculer le CA mensuel pour chaque mois de l'année 2024 avec la fonction SOMME.SI.ENS. Créer un tableau récapitulatif avec les 12 mois en lignes.

**Fonctions/ fonctionnalités requises :** SOMME.SI.ENS, MOIS(), DATE()

**Résultat attendu :** Un tableau de 12 lignes avec le CA mensuel calculé dynamiquement à partir des données brutes.

**Niveau :** Débutant

---

### Exercice 3 : Graphique en courbes — Tendance du CA

**Description :** À partir du tableau créé dans l'exercice 2, créer un graphique en courbes montrant l'évolution mensuelle du CA sur l'année 2024. Ajouter une courbe de tendance linéaire et afficher l'équation et le R².

**Fonctions/ fonctionnalités requises :** Graphique en courbes, Courbe de tendance, Étiquettes de données

**Résultat attendu :** Un graphique professionnel avec deux courbes (CA réel et tendance), légende, titre et axes correctement formatés.

**Niveau :** Débutant

---

### Exercice 4 : RECHERCHEV — Enrichissement des ventes

**Description :** Ajouter deux colonnes à la table des ventes : « Catégorie » et « Marge unitaire » en utilisant la fonction RECHERCHEV pour récupérer les informations de la table produits. Calculer ensuite la marge totale par ligne.

**Fonctions/ fonctionnalités requises :** RECHERCHEV, Calcul de marge (Prix_Unitaire - Cout_Unitaire)

**Résultat attendu :** Deux nouvelles colonnes remplies pour chaque ligne de vente, avec la catégorie du produit et la marge unitaire correspondante.

**Niveau :** Intermédiaire

---

### Exercice 5 : Tableau croisé dynamique — Performance des commerciaux

**Description :** Créer un tableau croisé dynamique analysant la performance des commerciaux : CA total, volume de ventes, marge totale, taux de remise moyen. Ajouter un classement par CA décroissant et des mises en forme conditionnelles (barres de données, jeu d'icônes).

**Fonctions/ fonctionnalités requises :** Tableau croisé dynamique, Tri, Mise en forme conditionnelle, Barres de données

**Résultat attendu :** Un tableau classé avec indicateurs visuels permettant d'identifier rapidement les meilleurs et moins bons performeurs.

**Niveau :** Intermédiaire

---

### Exercice 6 : Analyse de Pareto (20/80)

**Description :** Réaliser une analyse de Pareto sur les produits : calculer le CA par produit, le classer par ordre décroissant, calculer le pourcentage cumulé du CA et identifier les produits constituant 80% du CA total. Créer un graphique combiné (barres + courbe cumulée).

**Fonctions/ fonctionnalités requises :** SOMME.SI, TRI, % cumulé, Graphique combiné, Axe secondaire

**Résultat attendu :** Un graphique de Pareto montrant que ~20% des produits génèrent ~80% du CA, avec la courbe cumulée sur axe secondaire.

**Niveau :** Intermédiaire

---

### Exercice 7 : Analyse de saisonnalité

**Description :** Calculer le coefficient saisonnier de chaque mois en divisant le CA mensuel par le CA moyen mensuel. Créer un graphique en radar ou en courbes montrant la saisonnalité. Identifier les mois de haute et basse saison.

**Fonctions/ fonctionnalités requises :** MOYENNE, Division, Graphique en radar, Mise en forme conditionnelle

**Résultat attendu :** Un tableau et un graphique montrant clairement les pics et les creux saisonniers avec les coefficients saisonniers.

**Niveau :** Intermédiaire

---

### Exercice 8 : Power Query — Consolidation multi-fichiers

**Description :** Utiliser Power Query pour importer et consolider les données de ventes, produits et clients depuis les fichiers CSV. Effectuer les jointures nécessaires, nettoyer les données (suppression des doublons, gestion des valeurs nulles) et charger le modèle de données.

**Fonctions/ fonctionnalités requises :** Power Query, Fusion de requêtes, Types de données, Suppression doublons, Modèle de données

**Résultat attendu :** Un modèle de données Excel avec 3 tables liées par des relations, prêt pour l'analyse avec des tableaux croisés dynamiques.

**Niveau :** Avancé

---

### Exercice 9 : Dashboard interactif avec segments

**Description :** Créer un dashboard Excel interactif avec des tableaux croisés dynamiques et des graphiques connectés. Ajouter des segments (slicers) pour filtrer par Pays, Canal et Catégorie. Utiliser la chronologie pour filtrer par période.

**Fonctions/ fonctionnalités requises :** Segments (Slicers), Chronologie, Connexions de segments, Mise en page dashboard

**Résultat attendu :** Un dashboard d'une seule page avec 4 à 6 graphiques connectés et des segments interactifs permettant le filtrage croisé.

**Niveau :** Avancé

---

### Exercice 10 : Modèle prédictif simple — Régression linéaire

**Description :** Construire un modèle de régression linéaire simple pour prévoir le CA des 3 prochains mois à partir des données historiques. Utiliser les fonctions DROITEREG et TENDANCE pour calculer les paramètres de la régression et les prévisions.

**Fonctions/ fonctionnalités requises :** DROITEREG, TENDANCE, Analyse de corrélation, Graphique avec prévision

**Résultat attendu :** Un tableau de prévisions pour les 3 mois suivants avec intervalle de confiance, et un graphique montrant les données historiques et les prévisions.

**Niveau :** Avancé

---

*Document généré par l'Équipe Data Africa Retail Group — Tous droits réservés*
