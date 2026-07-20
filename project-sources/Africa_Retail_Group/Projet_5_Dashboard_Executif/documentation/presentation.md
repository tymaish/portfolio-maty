# AFRICA RETAIL GROUP — Projet 5 : Dashboard Exécutif

> **Version :** 2.0  
> **Date :** Mars 2025  
> **Auteur :** Équipe Data Africa Retail Group  
> **Domaine :** Direction Générale — Pilotage Consolidé  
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

AFRICA RETAIL GROUP est un groupe de distribution panafricain de référence, opérant dans cinq pays — Sénégal, Côte d'Ivoire, Mali, Cameroun et Maroc — avec un chiffre d'affaires consolidé dépassant 8 milliards de FCFA. Le groupe emploie 1 550 collaborateurs, dessert plus de 15 000 clients à travers 120 points de vente et une plateforme e-commerce, et commercialise plus de 300 références produits. En tant qu'acteur incontournable de la grande distribution en Afrique, AFRICA RETAIL GROUP est confronté à des enjeux stratégiques de taille : la conquête de nouveaux marchés, l'optimisation de la rentabilité, la fidélisation client, le développement des talents et la gestion rigoureuse de la trésorerie dans un environnement macroéconomique africain volatile.

### Contexte spécifique du projet

Le COMEX (Comité Exécutif) d'AFRICA RETAIL GROUP dispose aujourd'hui de rapports analytiques par domaine — ventes, finance, clients, RH — mais aucune vue consolidée et synthétique ne permet au PDG et à la direction générale d'avoir une photographie instantanée de la santé globale du groupe. Les réunions du COMEX hebdomadaires nécessitent la compilation manuelle de données issues de sources disparates, avec des délais de production de 3 à 5 jours. Cette fragmentation de l'information entraîne des décisions prises sur la base de données partielles ou retardées, un manque de visibilité sur les interdépendances entre domaines (par exemple, l'impact du turnover commercial sur le CA), et une incapacité à détecter rapidement les signaux faibles qui pourraient se transformer en crises majeures.

### Problématique business

La direction générale d'AFRICA RETAIL GROUP a besoin d'un tableau de bord exécutif unique et en temps réel qui consolide les indicateurs clés de l'ensemble des domaines métier. Ce dashboard doit permettre au PDG et au COMEX de répondre en un coup d'œil aux questions stratégiques : Le groupe est-il en trajectoire positive vers ses objectifs annuels ? Quels sont les signaux d'alerte nécessitant une action immédiate ? Comment les performances commerciales, financières, clients et RH s'articulent-elles ? Quelles sont les opportunités de croissance prioritaires et les risques à surveiller ? Sans cet outil de pilotage consolidé, la direction générale navigue à vue dans un environnement de plus en plus complexe et concurrentiel, avec le risque de manquer des fenêtres d'opportunité ou de réagir trop tard à des signaux de détérioration.

---

## 2. Objectifs

### Objectif principal

Construire un dashboard exécutif unifié et interactif offrant au COMEX d'AFRICA RETAIL GROUP une vue à 360° de la performance du groupe, consolidant les indicateurs de vente, finance, clients et RH en un point d'entrée unique, avec des capacités de drill-down vers le détail par domaine et des alertes automatiques sur les écarts critiques.

### Sous-objectifs

1. **Scorecard exécutif** : Créer une scorecard synthétique avec les 15-20 KPIs les plus critiques du groupe, comparés aux objectifs et à N-1, avec un code couleur (vert/jaune/rouge) permettant une identification immédiate des points d'attention.
2. **Consolidation multi-domaines** : Intégrer les données des 4 domaines (Ventes, Finance, Clients, RH) dans un modèle de données unifié permettant les analyses croisées et la détection de corrélations inter-domaines.
3. **Drill-down hiérarchique** : Permettre au COMEX de partir de la vue consolidée et d'explorer le détail par domaine, puis par pays, service ou produit, en quelques clics.
4. **Alertes et signaux faibles** : Mettre en place des alertes automatiques sur les KPIs qui dépassent les seuils de tolérance (CA en baisse, trésorerie insuffisante, turnover élevé, NPS en chute).
5. **Analyse géographique consolidée** : Visualiser la performance par pays sur une carte interactive avec les KPIs clés par zone géographique.

### Critères de succès

| Critère | Objectif | Mesure |
|---------|----------|--------|
| Temps de consultation du dashboard | < 2 minutes | Temps pour avoir une vision complète |
| Couverture des domaines | 100% des 4 domaines | Nombre de KPIs par domaine |
| Réactivité de mise à jour | Quotidienne | Fréquence de rafraîchissement |
| Taux d'adoption COMEX | 100% | Utilisation hebdomadaire |
| Réduction du temps de reporting | -80% | Jours de reporting avant/après |

---

## 3. Dictionnaire des Données

Le Dashboard Exécutif consolide les tables de l'ensemble des domaines métier. Cette section présente les tables spécifiques au domaine exécutif ainsi que les références aux tables partagées.

### Table : `resume_executif`

**Description :** Table de synthèse mensuelle consolidée utilisée comme source principale du dashboard exécutif. Elle agrège les indicateurs clés de tous les domaines en un seul point d'accès.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| Periode | VARCHAR(10) | NON | Période (format AAAA-MM) | Clé primaire | 2024-01 |
| Annee | INT | NON | Année | — | 2024 |
| Mois | INT | NON | Mois (1-12) | 1-12 | 1 |
| CA_Consolide | BIGINT | OUI | CA consolidé du groupe en FCFA | ≥ 0 | 741220172 |
| Marge_Brute_Consolidee | BIGINT | OUI | Marge brute consolidée en FCFA | — | 223553828 |
| EBITDA_Consolide | BIGINT | OUI | EBITDA consolidé en FCFA | — | -17218689 |
| Resultat_Net_Consolide | BIGINT | OUI | Résultat net consolidé en FCFA | — | -37082903 |
| Tresorerie_Nette | BIGINT | OUI | Trésorerie nette en FCFA | — | 2560000000 |
| Effectif_Total | INT | OUI | Effectif total actif | ≥ 0 | 1550 |
| Taux_Turnover | DECIMAL(6,2) | OUI | Taux de turnover en % | ≥ 0 | 8.5 |
| NPS | DECIMAL(6,2) | OUI | Net Promoter Score | -100 à 100 | 35 |
| Taux_Churn | DECIMAL(6,2) | OUI | Taux de churn client en % | ≥ 0 | 25 |
| CA_Digital_Pct | DECIMAL(6,2) | OUI | Part du CA digital en % | 0-100 | 22.5 |
| Pct_Femmes | DECIMAL(6,2) | OUI | Pourcentage de femmes dans l'effectif | 0-100 | 42.0 |
| Performance_Moyenne | DECIMAL(5,2) | OUI | Performance moyenne RH (0-100) | 0-100 | 72.5 |
| Satisfaction_Moyenne | DECIMAL(5,2) | OUI | Satisfaction client moyenne (1-10) | 1-10 | 7.2 |
| ROI_Marketing | DECIMAL(8,2) | OUI | ROI moyen campagnes marketing en % | — | 250.0 |
| Delai_Client_Jours | DECIMAL(8,2) | OUI | Délai moyen de paiement clients | ≥ 0 | 32.0 |
| Masse_Salariale | BIGINT | OUI | Masse salariale mensuelle en FCFA | ≥ 0 | 1250000000 |

---

### Tables partagées des domaines Ventes, Finance, Clients et RH

Le Dashboard Exécutif utilise l'ensemble des tables des 4 domaines métier. Pour le détail complet de chaque table, se référer aux dictionnaires des données des projets correspondants :

- **Projet 1 — Ventes** : `produits`, `clients`, `employes`, `ventes`
- **Projet 2 — Finance** : `comptes`, `ecritures_comptables`, `balance`, `budget`, `tresorerie`, `resultats_mensuels`, `ratios_financiers`
- **Projet 3 — Clients** : `transactions_clients`, `segmentation_rfm`, `scoring_client`, `campagnes_marketing`, `satisfaction_client`, `retours_produits`
- **Projet 4 — RH** : `conges`, `absenteisme`, `formations`, `evaluations`, `recrutements`, `kpi_rh`

---

## 4. Questions Métier

### Questions simples (10)

1. Quel est le chiffre d'affaires consolidé du groupe ce mois ?
2. Quel est le résultat net consolidé ?
3. Quelle est la position de trésorerie nette ?
4. Quel est l'effectif total du groupe ?
5. Quel est le NPS actuel du groupe ?
6. Quel pays génère le plus de CA ?
7. Quel est le taux de turnover global ?
8. Quel est le taux de churn client ?
9. Quelle est la part du digital dans le CA ?
10. Le groupe est-il en croissance par rapport à N-1 ?

### Questions intermédiaires (10)

11. Comment les 4 domaines (Ventes, Finance, Clients, RH) contribuent-ils globalement à la performance du groupe ?
12. Quelle est la corrélation entre le taux de turnover commercial et l'évolution du CA ?
13. Comment l'investissement en formation impacte-t-il la performance commerciale ?
14. Quelle est la relation entre le NPS et le taux de churn ?
15. Comment les écarts budgétaires financiers se répercutent-ils sur les objectifs commerciaux ?
16. Quel est le coût complet d'un client (acquisition + service + churn) ?
17. Comment la satisfaction client varie-t-elle entre les pays et quel est l'impact sur le CA ?
18. Quelle est la tendance de la rentabilité par pays et par domaine ?
19. Comment la masse salariale évolue-t-elle par rapport au CA (ratio d'efficacité) ?
20. Quels sont les 5 signaux d'alerte les plus critiques ce mois ?

### Questions avancées (10+)

21. Quel est le score de santé global du groupe (composite multi-domaines) et comment a-t-il évolué sur 12 mois ?
22. Quelles sont les corrélations cachées entre les KPIs des différents domaines (par exemple, performance RH → satisfaction client → CA) ?
23. Comment simuler l'impact d'une hausse de 10% du budget formation sur la performance globale du groupe à 6 mois ?
24. Quel est le scénario le plus probable pour le CA annuel si les tendances actuelles se maintiennent ?
25. Comment optimiser l'allocation des ressources entre les pays pour maximiser le résultat net consolidé ?
26. Quel est le risque systémique le plus élevé (liquidité, churn, turnover, concentration client) et comment le mitiguer ?
27. Peut-on construire un modèle de simulation intégré qui projette la performance du groupe sous différents scénarios macroéconomiques ?
28. Quels investissements prioritaires (digital, formation, marketing, recrutement) maximiseraient le ROE du groupe ?
29. Comment les performances des filiales se comparent-elles après ajustement des différences structurelles (taille, marché, maturité) ?
30. Quelle est la trajectoire du groupe vers ses objectifs stratégiques 2025-2027 et quels ajustements sont nécessaires ?
31. Quel est l'impact d'une dévaluation du FCFA sur la rentabilité consolidée du groupe ?
32. Comment la concentration géographique du CA (top 2 pays > 60%) influence-t-elle le profil de risque du groupe ?

---

## 5. KPIs

### Scorecard exécutive — KPIs consolidés

| # | Domaine | Nom du KPI | Formule | Unité | Cible | Code couleur |
|---|---------|-----------|---------|-------|-------|-------------|
| 1 | Ventes | CA consolidé | SUM(ventes[Montant_Total]) | FCFA | > 8 Mrd/an | 🟢 >8Mrd / 🟡 7-8Mrd / 🔴 <7Mrd |
| 2 | Ventes | Croissance CA | (CA N - CA N-1) / CA N-1 × 100 | % | > 10% | 🟢 >10% / 🟡 5-10% / 🔴 <5% |
| 3 | Ventes | Marge brute % | Marge_Brute / CA × 100 | % | > 30% | 🟢 >30% / 🟡 25-30% / 🔴 <25% |
| 4 | Ventes | Part digital | CA digital / CA total × 100 | % | > 25% | 🟢 >25% / 🟡 15-25% / 🔴 <15% |
| 5 | Finance | EBITDA consolidé | SUM(resultats_mensuels[EBITDA]) | FCFA | > 1 Mrd/an | 🟢 >1Mrd / 🟡 0-1Mrd / 🔴 <0 |
| 6 | Finance | Trésorerie nette | SUM(tresorerie[Solde_Fin]) | FCFA | > 2 Mrd | 🟢 >2Mrd / 🟡 1-2Mrd / 🔴 <1Mrd |
| 7 | Finance | Ratio d'endettement | AVG(ratios_financiers[Ratio_Endettement]) | Ratio | < 0.8 | 🟢 <0.6 / 🟡 0.6-0.8 / 🔴 >0.8 |
| 8 | Finance | Taux de réalisation budget | AVG(Realise/Budget) × 100 | % | > 95% | 🟢 >95% / 🟡 85-95% / 🔴 <85% |
| 9 | Clients | NPS | % Promoteurs - % Détracteurs | Score | > 50 | 🟢 >50 / 🟡 30-50 / 🔴 <30 |
| 10 | Clients | Taux de churn | Clients perdus / Total × 100 | % | < 15% | 🟢 <10% / 🟡 10-15% / 🔴 >15% |
| 11 | Clients | Satisfaction moyenne | AVG(satisfaction_client[Score_Global]) | 1-10 | > 8 | 🟢 >8 / 🟡 6-8 / 🔴 <6 |
| 12 | Clients | ROI marketing | AVG(campagnes_marketing[ROI_Pct]) | % | > 200% | 🟢 >200% / 🟡 100-200% / 🔴 <100% |
| 13 | RH | Effectif actif | COUNT(Statut='Actif') | Nombre | > 1 500 | 🟢 Stable / 🟡 ±5% / 🔴 >5% var. |
| 14 | RH | Taux de turnover | Départs / Effectif × 100 | % | < 8% | 🟢 <8% / 🟡 8-12% / 🔴 >12% |
| 15 | RH | Performance moyenne | AVG(evaluations[Score_Global]) | 0-100 | > 70 | 🟢 >75 / 🟡 65-75 / 🔴 <65 |
| 16 | RH | % femmes | COUNT(F) / COUNT(Total) × 100 | % | > 45% | 🟢 >45% / 🟡 35-45% / 🔴 <35% |

---

## 6. Tableaux de Bord Attendus

### Dashboard 1 : Scorecard Exécutive

**Objectif :** Fournir au PDG et au COMEX une vue instantanée de la santé du groupe avec code couleur.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| KPIs Ventes | 4 cartes avec icônes | CA, Croissance, Marge, Part digital |
| KPIs Finance | 4 cartes avec icônes | EBITDA, Trésorerie, Endettement, Budget |
| KPIs Clients | 4 cartes avec icônes | NPS, Churn, Satisfaction, ROI marketing |
| KPIs RH | 4 cartes avec icônes | Effectif, Turnover, Performance, Parité |
| Tendance CA | Sparklines dans les cartes | Mini-graphique sur 12 mois |
| Feu tricolore | Indicateurs visuels | 🟢🟡🔴 par KPI vs cible |

**Filtres :** Période, Pays  
**Interactions :** Clic sur un KPI ouvre le dashboard détaillé du domaine concerné ; code couleur mis à jour automatiquement

---

### Dashboard 2 : Vue géographique consolidée

**Objectif :** Visualiser la performance par pays avec les KPIs clés sur une carte interactive.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Carte Afrique | Carte choroplèthe | CA par pays avec bulles par région |
| KPIs par pays | Tableau | CA, EBITDA, Effectif, NPS, Turnover par pays |
| Croissance par pays | Graphique en barres | Variation N/N-1 par pays |
| Mix domaines par pays | Graphique en barres empilées | Répartition CA/Finance/Clients/RH |
| Radar comparatif | Graphique radar | 6 KPIs par pays vs moyenne groupe |

**Filtres :** Pays, Domaine, Période  
**Interactions :** Clic sur un pays filtre tous les visuels ; zoom sur un pays révèle les régions

---

### Dashboard 3 : Tendances et prévisions

**Objectif :** Visualiser les tendances de long terme et les projections pour les mois à venir.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| CA trend + prévision | Graphique en courbes | CA historique + prévisions 6 mois |
| EBITDA trend | Graphique en courbes | EBITDA mensuel + moyenne mobile |
| NPS trend | Graphique en courbes | Évolution du NPS |
| Turnover trend | Graphique en courbes | Évolution du turnover |
| Corrélations inter-KPIs | Heatmap | Matrice de corrélation entre KPIs clés |
| Scénarios | Tableau | CA prévu sous 3 scénarios (pessimiste, base, optimiste) |

**Filtres :** Période, Domaine, Pays  
**Interactions :** Curseur de scénario ; zoom sur période ; clic pour détail

---

### Dashboard 4 : Signaux d'alerte et risques

**Objectif :** Identifier et prioriser les signaux d'alerte nécessitant une action immédiate.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Tableau d'alertes | Tableau avec icônes | KPIs en zone rouge avec seuils dépassés |
| Matrice des risques | Heatmap | Probabilité × Impact par type de risque |
| Top 5 risques | Graphique en barres | Risques classés par criticité |
| Historique des alertes | Graphique en courbes | Nombre d'alertes par mois |
| Actions correctives | Tableau | Mesures en cours et statut |

**Filtres :** Domaine, Sévérité, Pays  
**Interactions :** Clic sur une alerte ouvre le détail et les actions recommandées

---

### Dashboard 5 : Analyse croisée multi-domaines

**Objectif :** Explorer les interdépendances entre les 4 domaines métier.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Impact turnover → CA | Graphique en courbes dual | Turnover commercial vs CA trend |
| Impact formation → performance → satisfaction | Diagramme de Sankey | Flux formation → performance → résultats |
| Satisfaction → churn → CA | Nuage de points | NPS vs Taux de churn vs CA |
| Masse salariale vs marge | Graphique en barres groupées | Comparaison mensuelle |
| ROI par investissement | Graphique en waterfall | Retour de chaque type d'investissement |

**Filtres :** Domaine, Pays, Période  
**Interactions :** Sélection d'un domaine filtre les corrélations ; double-clic pour exploration

---

## 7. Mesures DAX

### Mesures de scorecard — Domaine Ventes

```dax
-- 1. CA consolidé
CA_Consolide = SUM(ventes[Montant_Total])

-- 2. CA N-1
CA_N1 = CALCULATE(
    [CA_Consolide],
    SAMEPERIODLASTYEAR(Calendrier[Date])
)

-- 3. Croissance CA
Croissance_CA = DIVIDE(
    [CA_Consolide] - [CA_N1],
    [CA_N1],
    0
)

-- 4. Marge brute consolidée
Marge_Brute_Consolidee = SUMX(
    ventes,
    (RELATED(produits[Prix_Unitaire]) - RELATED(produits[Cout_Unitaire])) * ventes[Quantite]
)

-- 5. Taux de marge brute consolidé
Taux_Marge_Brute_Consolide = DIVIDE(
    [Marge_Brute_Consolidee],
    [CA_Consolide],
    0
)

-- 6. Part du digital
Part_Digital = DIVIDE(
    CALCULATE([CA_Consolide], ventes[Canal] = "E-commerce"),
    [CA_Consolide],
    0
)
```

### Mesures de scorecard — Domaine Finance

```dax
-- 7. EBITDA consolidé
EBITDA_Consolide = SUM(resultats_mensuels[EBITDA])

-- 8. Résultat net consolidé
Resultat_Net_Consolide = SUM(resultats_mensuels[Resultat_Net])

-- 9. Trésorerie nette
Tresorerie_Nette = SUM(tresorerie[Solde_Fin])

-- 10. Ratio d'endettement
Ratio_Endettement = AVERAGE(ratios_financiers[Ratio_Endettement])

-- 11. Taux de réalisation budget ventes
Taux_Realisation_Budget_Ventes = DIVIDE(
    SUM(budget[Realise_Ventes]),
    SUM(budget[Budget_Ventes]),
    0
)

-- 12. Taux de réalisation budget EBITDA
Taux_Realisation_Budget_EBITDA = DIVIDE(
    SUM(budget[Realise_EBITDA]),
    SUM(budget[Budget_EBITDA]),
    0
)

-- 13. Flux net de trésorerie
Flux_Net = SUM(tresorerie[Flux_Net])
```

### Mesures de scorecard — Domaine Clients

```dax
-- 14. NPS consolidé
NPS_Consolide = 
VAR _Promoteurs = CALCULATE(
    COUNTROWS(satisfaction_client),
    satisfaction_client[NPS_Categorie] = "Promoteur"
)
VAR _Detracteurs = CALCULATE(
    COUNTROWS(satisfaction_client),
    satisfaction_client[NPS_Categorie] = "Détracteur"
)
VAR _Total = COUNTROWS(satisfaction_client)
RETURN DIVIDE(_Promoteurs - _Detracteurs, _Total, 0) * 100

-- 15. Taux de churn
Taux_Churn = DIVIDE(
    CALCULATE(
        DISTINCTCOUNT(scoring_client[ID_Client]),
        scoring_client[Niveau_Fidelite] = "Perdu"
    ),
    DISTINCTCOUNT(scoring_client[ID_Client]),
    0
)

-- 16. Satisfaction moyenne
Satisfaction_Moyenne = AVERAGE(satisfaction_client[Score_Global])

-- 17. ROI marketing moyen
ROI_Marketing_Moyen = AVERAGE(campagnes_marketing[ROI_Pct])
```

### Mesures de scorecard — Domaine RH

```dax
-- 18. Effectif actif
Effectif_Actif_Global = CALCULATE(
    COUNTROWS(employes),
    employes[Statut] = "Actif"
)

-- 19. Taux de turnover
Taux_Turnover_Global = DIVIDE(
    CALCULATE(COUNTROWS(employes), employes[Statut] IN {"Démission", "Licenciement"}),
    [Effectif_Actif_Global],
    0
)

-- 20. Performance moyenne RH
Performance_Moyenne_RH = AVERAGE(evaluations[Score_Global])

-- 21. Pourcentage de femmes
Pct_Femmes_Global = DIVIDE(
    CALCULATE(COUNTROWS(employes), employes[Sexe] = "F"),
    COUNTROWS(employes),
    0
)

-- 22. Masse salariale
Masse_Salariale_Consolidee = SUMX(
    FILTER(employes, employes[Statut] = "Actif"),
    employes[Salaire_Base] + employes[Prime]
)
```

### Mesures d'intelligence temporelle consolidées

```dax
-- 23. CA YTD
CA_YTD_Consolide = TOTALYTD(
    [CA_Consolide],
    Calendrier[Date]
)

-- 24. CA YTD N-1
CA_YTD_N1 = TOTALYTD(
    [CA_N1],
    Calendrier[Date]
)

-- 25. Variation YTD
Variation_YTD = DIVIDE(
    [CA_YTD_Consolide] - [CA_YTD_N1],
    [CA_YTD_N1],
    0
)

-- 26. EBITDA YTD
EBITDA_YTD = TOTALYTD(
    [EBITDA_Consolide],
    Calendrier[Date]
)

-- 27. Résultat net YTD
Resultat_Net_YTD = TOTALYTD(
    [Resultat_Net_Consolide],
    Calendrier[Date]
)

-- 28. Moyenne mobile CA 12 mois
MA_CA_12M = AVERAGEX(
    DATESINPERIOD(Calendrier[Date], LASTDATE(Calendrier[Date]), -12, MONTH),
    [CA_Consolide]
)

-- 29. Prévision CA (régression simple)
CA_Previsonnel = [MA_CA_12M] * (1 + [Croissance_CA])
```

### Mesures composites et scores

```dax
-- 30. Score de santé global du groupe
Score_Sante_Global = 
VAR _ScoreVentes = IF([Taux_Marge_Brute_Consolide] > 0.3, 25, IF([Taux_Marge_Brute_Consolide] > 0.25, 15, 5))
VAR _ScoreFinance = IF([Ratio_Endettement] < 0.6, 25, IF([Ratio_Endettement] < 0.8, 15, 5))
VAR _ScoreClients = IF([NPS_Consolide] > 50, 25, IF([NPS_Consolide] > 30, 15, 5))
VAR _ScoreRH = IF([Taux_Turnover_Global] < 0.08, 25, IF([Taux_Turnover_Global] < 0.12, 15, 5))
RETURN _ScoreVentes + _ScoreFinance + _ScoreClients + _ScoreRH

-- 31. Statut global (code couleur)
Statut_Global = SWITCH(
    TRUE(),
    [Score_Sante_Global] >= 80, "🟢 Bonne santé",
    [Score_Sante_Global] >= 50, "🟡 Attention",
    "🔴 Alerte"
)

-- 32. Nombre d'alertes actives
Nb_Alertes_Actives = 
VAR _AlerteCA = IF([Croissance_CA] < 0.05, 1, 0)
VAR _AlerteEBITDA = IF([EBITDA_Consolide] < 0, 1, 0)
VAR _AlerteTreso = IF([Tresorerie_Nette] < 1000000000, 1, 0)
VAR _AlerteNPS = IF([NPS_Consolide] < 30, 1, 0)
VAR _AlerteTurnover = IF([Taux_Turnover_Global] > 0.12, 1, 0)
RETURN _AlerteCA + _AlerteEBITDA + _AlerteTreso + _AlerteNPS + _AlerteTurnover

-- 33. Ratio d'efficacité RH (CA par employé)
CA_Par_Employe = DIVIDE(
    [CA_Consolide],
    [Effectif_Actif_Global],
    0
)

-- 34. Ratio masse salariale / CA
Ratio_Masse_Salariale_CA = DIVIDE(
    [Masse_Salariale_Consolidee],
    [CA_Consolide],
    0
)

-- 35. Score de risque composite
Score_Risque = 
VAR _RisqueTreso = IF([Tresorerie_Nette] < 1500000000, 30, IF([Tresorerie_Nette] < 2000000000, 15, 0))
VAR _RisqueChurn = IF([Taux_Churn] > 0.20, 25, IF([Taux_Churn] > 0.15, 15, 0))
VAR _RisqueTurnover = IF([Taux_Turnover_Global] > 0.12, 25, IF([Taux_Turnover_Global] > 0.08, 10, 0))
VAR _RisqueEndettement = IF([Ratio_Endettement] > 0.8, 20, IF([Ratio_Endettement] > 0.6, 10, 0))
RETURN _RisqueTreso + _RisqueChurn + _RisqueTurnover + _RisqueEndettement
```

---

## 8. Recommandations Business

### Priorité Haute

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 1 | **Mettre en place une revue hebdomadaire du COMEX basée sur le dashboard exécutif** pour remplacer les rapports manuels. Cette revue de 30 minutes doit couvrir les KPIs à code rouge et les actions correctives en cours. | -80% de temps de reporting, décisions plus rapides | 1 mois |
| 2 | **Définir des seuils d'alerte formels pour les 16 KPIs de la scorecard** avec des protocoles d'action automatiques : qui est notifié, quel délai de réponse, quelle action type. Par exemple, si la trésorerie passe sous 1,5 Mrd FCFA, le DAF est notifié immédiatement. | Réactivité accrue, réduction des risques | 2 mois |
| 3 | **Lancer un plan d'action intégré pour les 3 pays sous-performants** (Mali, Cameroun) en alignant les actions commerciales, financières et RH. L'approche silotée actuelle est inefficace ; un chef de projet dédié doit coordonner les leviers multi-domaines. | +15% de CA dans les pays cibles | 6 mois |
| 4 | **Prioriser l'investissement digital** pour atteindre 30% de part digitale dans le CA. Les données montrent que les canaux digitaux ont une marge 5 points supérieure aux magasins et un taux de churn client 30% inférieur. Allouer 500 M FCFA sur 18 mois. | +8% de marge, -30% de churn digital | 18 mois |

### Priorité Moyenne

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 5 | **Créer un comité de pilotage inter-domaines mensuel** réunissant les directeurs Commercial, Finance, Marketing et RH pour analyser les corrélations entre KPIs et ajuster les stratégies de manière coordonnée. | Décisions intégrées, vision 360° | 1 mois |
| 6 | **Implémenter un système de forecast rolling** actualisé chaque semaine pour projeter le CA, l'EBITDA et la trésorerie sur les 13 prochaines semaines, permettant au COMEX d'anticiper les dérives. | Anticipation des risques, planification proactive | 3 mois |
| 7 | **Lancer un programme de diversification géographique** pour réduire la dépendance aux 2 premiers pays qui représentent > 60% du CA. Le risque de concentration est trop élevé ; le Maroc et le Mali offrent des opportunités de croissance significatives. | -20% de risque de concentration | 12 mois |
| 8 | **Investir dans la formation croisée des managers** pour qu'ils comprennent les interdépendances entre domaines. Un manager commercial qui comprend l'impact de ses remises sur la trésorerie prend de meilleures décisions. | Meilleures décisions décentralisées | 6 mois |

### Priorité Basse

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 9 | **Développer un modèle de simulation stratégique** permettant au COMEX de tester l'impact de différentes décisions (investissement, recrutement, prix) sur la performance globale du groupe à 12-24 mois. | Prise de décision éclairée par la simulation | 12 mois |
| 10 | **Mettre en place un benchmarking sectoriel** en intégrant les données des concurrents et les moyennes du secteur de la distribution en Afrique pour situer la performance du groupe dans son contexte concurrentiel. | Vision concurrentielle, identification des gaps | 9 mois |
| 11 | **Construire un système de reporting ESG** (Environnement, Social, Gouvernance) intégré au dashboard exécutif pour répondre aux exigences croissantes des investisseurs et des régulateurs africains en matière de responsabilité sociétale. | Conformité réglementaire, attractivité investisseurs | 18 mois |
| 12 | **Explorer les opportunités de fusions-acquisitions** dans les pays où le groupe est sous-représenté (Guinée, Burkina Faso, Tunisie) en utilisant les données de performance comparative pour identifier les cibles les plus stratégiques. | Expansion géographique, croissance externe | 24 mois |

---

## 9. Exercices Excel

### Exercice 1 : Scorecard exécutive avec indicateurs visuels

**Description :** Créer une scorecard exécutive sur une seule feuille Excel avec les 16 KPIs clés du groupe, chacun avec sa valeur actuelle, sa cible, son écart et un code couleur (vert/jaune/rouge) basé sur des seuils prédéfinis.

**Fonctions/ fonctionnalités requises :** Mise en forme conditionnelle avancée, Icônes, Calcul d'écart, Format nombre

**Résultat attendu :** Une scorecard professionnelle de 16 lignes avec indicateurs visuels, facilement lisible en un coup d'œil par le COMEX.

**Niveau :** Débutant

---

### Exercice 2 : Graphique en courbes multi-KPIs

**Description :** Créer un graphique en courbes affichant l'évolution de 4 KPIs clés (CA, EBITDA, NPS, Turnover) sur 12 mois, avec deux axes Y (un pour les montants, un pour les pourcentages/scores). Ajouter des lignes de cible.

**Fonctions/ fonctionnalités requises :** Graphique combiné, Axe secondaire, Lignes de référence, Légende

**Résultat attendu :** Un graphique professionnel montrant la corrélation visuelle entre les tendances des 4 domaines.

**Niveau :** Débutant

---

### Exercice 3 : Tableau de comparaison par pays

**Description :** Construire un tableau comparatif des 5 pays avec les principaux KPIs (CA, EBITDA, Effectif, NPS, Turnover, Taux de marge). Calculer la part de chaque pays dans le total et ajouter des mises en forme conditionnelles.

**Fonctions/ fonctionnalités requises :** SOMME.SI.ENS, Calcul de pourcentage, Mise en forme conditionnelle (barres de données + couleurs)

**Résultat attendu :** Un tableau de benchmarking inter-pays avec indicateurs visuels et classement.

**Niveau :** Débutant

---

### Exercice 4 : Analyse de corrélation inter-domaines

**Description :** Calculer les coefficients de corrélation entre les KPIs des 4 domaines (CA vs NPS, Turnover vs EBITDA, Formation vs Satisfaction, etc.) en utilisant COEFFICIENT.CORRELATION. Créer une matrice de corrélation avec code couleur.

**Fonctions/ fonctionnalités requises :** COEFFICIENT.CORRELATION, Matrice, Mise en forme conditionnelle (heatmap)

**Résultat attendu :** Une matrice 8×8 de corrélations avec code couleur dégradé (rouge négatif, blanc nul, vert positif).

**Niveau :** Intermédiaire

---

### Exercice 5 : Diagramme de waterfall — Décomposition du résultat

**Description :** Créer un graphique en cascade (waterfall) montrant la décomposition du résultat net depuis le CA : CA → Marge brute → EBITDA → Résultat exploitation → Résultat net, avec les charges en négatif.

**Fonctions/ fonctionnalités requises :** Graphique en barres empilées (technique waterfall), Barres invisibles, Étiquettes personnalisées

**Résultat attendu :** Un waterfall professionnel permettant de visualiser clairement l'impact de chaque poste sur le résultat.

**Niveau :** Intermédiaire

---

### Exercice 6 : Calcul du score de santé global

**Description :** Calculer un score de santé global du groupe (0-100) en combinant les scores des 4 domaines avec des pondérations (Ventes 30%, Finance 30%, Clients 20%, RH 20%). Chaque domaine est noté selon l'atteinte de ses cibles.

**Fonctions/ fonctionnalités requises :** SI imbriqués, Calculs pondérés, Format conditionnel avancé

**Résultat attendu :** Un score unique entre 0 et 100 avec décomposition par domaine et interprétation (0-40 Alerte, 40-70 Attention, 70-100 Bonne santé).

**Niveau :** Intermédiaire

---

### Exercice 7 : Système d'alertes automatiques

**Description :** Créer un système d'alertes qui vérifie automatiquement si les KPIs dépassent les seuils de tolérance et affiche le nombre et le détail des alertes actives. Utiliser des formules conditionnelles et des mises en forme dynamiques.

**Fonctions/ fonctionnalités requises :** SI, NB.SI, Concaténation, Mise en forme conditionnelle avancée

**Résultat attendu :** Un tableau d'alertes avec le KPI concerné, le seuil, la valeur actuelle et le niveau de sévérité.

**Niveau :** Intermédiaire

---

### Exercice 8 : Power Query — Modèle de données consolidé

**Description :** Utiliser Power Query pour importer et consolider les tables des 4 domaines métier (ventes, resultats_mensuels, satisfaction_client, kpi_rh, etc.) dans un modèle de données unique. Créer les jointures nécessaires sur les clés communes (Periode, ID_Client, ID_Employe).

**Fonctions/ fonctionnalités requises :** Power Query, Fusion de requêtes, Modèle de données, Relations multi-tables

**Résultat attendu :** Un modèle de données unifié avec toutes les tables des 4 domaines, reliées par des relations appropriées.

**Niveau :** Avancé

---

### Exercice 9 : Dashboard exécutif interactif complet

**Description :** Créer un dashboard exécutif Excel complet d'une seule page avec la scorecard, les tendances, la carte géographique simplifiée et les alertes. Utiliser des segments multi-tables, des tableaux croisés dynamiques connectés et une mise en page professionnelle.

**Fonctions/ fonctionnalités requises :** Segments multi-tables, Chronologie, TCD multiples, Mise en page, Images/Shapes

**Résultat attendu :** Un dashboard exécutif professionnel permettant au COMEX d'avoir une vue complète en moins de 2 minutes.

**Niveau :** Avancé

---

### Exercice 10 : Simulation de scénarios stratégiques

**Description :** Construire un modèle de simulation permettant de tester 3 scénarios (pessimiste, base, optimiste) pour l'année en cours. Modifier les hypothèses clés (croissance CA, taux de marge, investissement formation, budget marketing) et observer l'impact sur le résultat net, l'EBITDA et la trésorerie prévisionnels.

**Fonctions/ fonctionnalités requises :** Tables de données (Data Table), Gestionnaire de scénarios, Formules dynamiques, Graphiques sensibles

**Résultat attendu :** Un outil de simulation avec 3 scénarios, des curseurs de variation et un graphique montrant les trajectoires prévisionnelles sous chaque scénario.

**Niveau :** Avancé

---

*Document généré par l'Équipe Data Africa Retail Group — Tous droits réservés*
