# AFRICA RETAIL GROUP — Portfolio Data Analyst

> 5 projets professionnels interconnectés pour un portfolio Data Analyst Junior spécialisé Finance & BI

---

## Arborescence simplifiée

```
Africa_Retail_Group/
│
├── README.md                          ← Vous êtes ici
│
├── Commun/                            ← DONNÉES PARTAGÉES (24 CSV)
│   ├── ventes.csv                         → 55 000 ventes
│   ├── clients.csv                        → 15 000 clients
│   ├── produits.csv                       → 303 produits
│   ├── employes.csv                       → 2 050 employés
│   ├── ecritures_comptables.csv           → 20 030 écritures OHADA
│   ├── transactions_clients.csv           → 100 000 transactions
│   ├── segmentation_rfm.csv               → Segmentation RFM
│   ├── scoring_client.csv                 → Scores clients
│   ├── satisfaction_client.csv            → Enquêtes NPS
│   ├── campagnes_marketing.csv            → Campagnes marketing
│   ├── retours_produits.csv               → Retours produits
│   ├── conges.csv                         → 8 216 congés
│   ├── absenteisme.csv                    → 9 919 absences
│   ├── formations.csv                     → Formations suivies
│   ├── evaluations.csv                    → Évaluations performance
│   ├── recrutements.csv                   → Recrutements
│   ├── kpi_rh.csv                         → KPI RH mensuels
│   ├── balance.csv                        → Balance comptable
│   ├── budget.csv                         → Budgets annuels
│   ├── comptes.csv                        → Plan comptable OHADA
│   ├── ratios_financiers.csv              → Ratios calculés
│   ├── resultats_mensuels.csv             → P&L mensuel
│   ├── tresorerie.csv                     → Flux de trésorerie
│   └── resume_executif.csv                → Résumé consolidé
│
├── Projet_1_Analyse_Ventes/          ← Projet 1 : Analyse commerciale
│   ├── README.md
│   ├── documentation/presentation.md
│   ├── sql/  (6 fichiers : schema, 3 niveaux de requêtes, vues, procédures)
│   ├── python/analyse_ventes.py
│   ├── excel/analyse_ventes.xlsx
│   └── powerbi/dashboard_ventes.html
│
├── Projet_2_Dashboard_Finance/       ← Projet 2 : Dashboard financier
│   ├── README.md
│   ├── documentation/presentation.md
│   ├── sql/  (6 fichiers)
│   ├── python/analyse_finance.py
│   ├── excel/dashboard_finance.xlsx
│   └── powerbi/dashboard_finance.html
│
├── Projet_3_Analyse_Clients/         ← Projet 3 : Segmentation & fidélité
│   ├── README.md
│   ├── documentation/presentation.md
│   ├── sql/  (6 fichiers)
│   ├── python/analyse_clients.py
│   ├── excel/analyse_clients.xlsx
│   └── powerbi/dashboard_clients.html
│
├── Projet_4_Ressources_Humaines/     ← Projet 4 : KPI & analytics RH
│   ├── README.md
│   ├── documentation/presentation.md
│   ├── sql/  (6 fichiers)
│   ├── python/analyse_rh.py
│   ├── excel/rh_analyse.xlsx
│   └── powerbi/dashboard_rh.html
│
└── Projet_5_Dashboard_Executif/      ← Projet 5 : Vue consolidée DG
    ├── README.md
    ├── documentation/presentation.md
    ├── sql/  (3 fichiers : schema, vues, requêtes exécutif)
    ├── python/analyse_executif.py
    ├── excel/dashboard_executif.xlsx
    └── powerbi/dashboard_executif.html
```

---

## Par où commencer ?

### 🚀 Parcours rapide (30 min)
1. **Lisez ce README** pour comprendre l'ensemble
2. **Ouvrez `Commun/ventes.csv`** dans Excel → voyez les données
3. **Ouvrez `Projet_1/powerbi/dashboard_ventes.html`** dans votre navigateur → voyez le résultat
4. **Lisez `Projet_1/documentation/presentation.md`** → comprenez la démarche

### 📊 Parcours projet par projet
| Ordre | Projet | Compétences démontrées | Temps estimé |
|-------|--------|----------------------|-------------|
| 1 | Analyse Ventes | SQL débutant→avancé, EDA Python, TCD Excel | 3-4h |
| 2 | Dashboard Finance | Comptabilité OHADA, ratios, DAX | 3-4h |
| 3 | Analyse Clients | RFM, scoring, NPS, SQL Window Functions | 3-4h |
| 4 | Ressources Humaines | KPI RH, turnover, absenteisme | 2-3h |
| 5 | Dashboard Exécutif | Consolidation, scorecard, alertes | 2-3h |

---

## Les 5 Projets en détail

### Projet 1 — Analyse des Ventes
| Item | Détail |
|------|--------|
| **Données** | 55 000 ventes, 303 produits, 15 000 clients |
| **Période** | Jan 2023 – Déc 2025 |
| **CA Total** | 6,78 Mrd FCFA |
| **Pays** | Sénégal, Côte d'Ivoire, Mali, Cameroun, Maroc |
| **Canaux** | Magasin, E-commerce, Téléphone, Grossiste |
| **Outils** | SQL, Python, Excel, Power BI |

### Projet 2 — Dashboard Finance
| Item | Détail |
|------|--------|
| **Données** | 20 030 écritures comptables |
| **Contenu** | Journal, Balance, Budget, Trésorerie, Résultats, Ratios |
| **Référentiel** | Plan comptable OHADA (72 comptes) |
| **KPIs** | Marge brute, EBITDA, Résultat net, Trésorerie |
| **Outils** | SQL, Python, Excel, Power BI |

### Projet 3 — Analyse Clients
| Item | Détail |
|------|--------|
| **Données** | 100 000 transactions clients |
| **Contenu** | RFM, Scoring, Campagnes, Satisfaction, Retours |
| **KPIs** | NPS, Taux de churn, Panier moyen, CLV |
| **Segments** | Champions, Fidèles, À risque, Perdus, Nouveaux |
| **Outils** | SQL, Python, Excel, Power BI |

### Projet 4 — Ressources Humaines
| Item | Détail |
|------|--------|
| **Données** | 2 050 employés, 8 216 congés, 9 919 absences |
| **Contenu** | Employés, Congés, Absentéisme, Formations, Évaluations, Recrutements |
| **KPIs** | Turnover, Absentéisme, Masse salariale, Diversité |
| **Outils** | SQL, Python, Excel, Power BI |

### Projet 5 — Dashboard Exécutif
| Item | Détail |
|------|--------|
| **Données** | Consolidation des 4 projets |
| **Contenu** | KPIs globaux, Scorecard, Tendances, Alertes |
| **Public** | Directeur Général / COMEX |
| **Outils** | SQL, Python, Excel, Power BI |

---

## Contenu par type de fichier

| Type | Nb fichiers | Emplacement |
|------|------------|-------------|
| CSV (données) | 24 | `Commun/` |
| SQL (requêtes) | 27 | `Projet_*/sql/` |
| Python (analyses) | 5 | `Projet_*/python/` |
| Excel (classeurs) | 5 | `Projet_*/excel/` |
| HTML (dashboards) | 5 | `Projet_*/powerbi/` |
| Documentation | 11 | `Projet_*/documentation/` + README |
| **Total** | **77** | |

---

## Cohérence entre projets

Tous les projets utilisent les données de la **même entreprise** (AFRICA RETAIL GROUP) :
- Les ventes du Projet 1 alimentent le P&L du Projet 2
- Les clients du Projet 3 sont les mêmes que ceux du Projet 1
- Les employés du Projet 4 sont les commerciaux du Projet 1
- Le Projet 5 consolide les indicateurs des 4 autres projets

Cette cohérence donne au portfolio une dimension proche d'une véritable mission en entreprise.

---

## Dossier Commun — Comment l'utiliser

Le dossier `Commun/` contient **toutes les données CSV** partagées entre les projets.

- Quand un script SQL ou Python fait référence à un fichier CSV, il se trouve dans `Commun/`
- Pour Power BI : importez les CSV depuis `Commun/` pour construire votre modèle
- Pour Excel : les classeurs `.xlsx` contiennent déjà les données intégrées

---

## Chiffres clés

| Métrique | Valeur |
|----------|--------|
| Fichiers total | 77 |
| Lignes de données | 280 000+ |
| Requêtes SQL | 135+ |
| Mesures DAX | 175+ |
| Questions métier | 150+ |
| Langue | Français |
| Devise | FCFA |
