# 💰 Projet 2 - Dashboard Finance

Dashboard financier complet : comptes de résultat, budget vs réalisé, trésorerie, ratios financiers selon le plan comptable OHADA.

---

## Contenu du Projet

### Fichiers de Données (`data/`)

| Fichier | Description |
|---------|-------------|
| `balance.csv` | Balance comptable mensuelle par compte |
| `budget.csv` | Budget vs Réalisé (ventes, achats, personnel, charges, EBITDA) |
| `comptes.csv` | 72 comptes comptables OHADA (ID, libellé, type, classe) |
| `ecritures_comptables.csv` | 20 030 écritures de journal (VTE, ACH, BQ, OD, PAIE) |
| `ratios_financiers.csv` | Ratios mensuels (liquidité, endettement, ROE, marges) |
| `resultats_mensuels.csv` | Compte de résultat mensuel (CA, marge, EBITDA, résultat net) |
| `resume_analyse_finance.csv` | Données du projet |
| `tresorerie.csv` | Flux de trésorerie mensuels (encaissements, décaissements, solde) |
| `ventes.csv` | Données ventes (lien avec Projet 1) |

### Scripts SQL (`sql/`)

| Fichier | Contenu |
|---------|---------|
| `procedures.sql` | 5 procédures stockées |
| `requetes_avance.sql` | 15 requêtes avancées (CTE, Window Functions, LAG/LEAD) |
| `requetes_debutant.sql` | 15 requêtes débutant (SELECT, WHERE, GROUP BY, HAVING) |
| `requetes_intermediaire.sql` | 15 requêtes intermédiaire (JOIN, sous-requêtes, CASE) |
| `schema.sql` | Création des tables (DDL + indexes + clés étrangères) |
| `vues.sql` | 10 vues SQL pour le reporting |

### Analyse Python (`python/`)

| Fichier | Description |
|---------|-------------|
| `analyse_finance.py` | Script d'analyse complet (nettoyage + EDA + visualisations) |

### Graphiques (`charts/`)

| Fichier | Description |
|---------|-------------|
| `budget_vs_realise.png` | Budget vs Réalisé |
| `marge_ebitda.png` | Marge EBITDA |
| `ratios_radar.png` | Ratios financiers (radar) |
| `structure_couts.png` | Structure des coûts |
| `tendance_pl.png` | Tendance P&L (CA, marge, EBITDA, résultat) |
| `tresorerie_tendance.png` | Évolution de la trésorerie |
| `waterfall_pl_2023.png` | Waterfall P&L 2023 |
| `waterfall_pl_2024.png` | Waterfall P&L 2024 |
| `waterfall_pl_2025.png` | Waterfall P&L 2025 |

### Excel (`excel/`)

| Fichier | Description |
|---------|-------------|
| `dashboard_finance.xlsx` | Données + graphiques + exercices Excel |

### Dashboard Power BI (`powerbi/`)

| Fichier | Description |
|---------|-------------|
| `dashboard_finance.html` | Maquette interactive (ouvrir dans le navigateur) |

### Documentation (`documentation/`)

| Fichier | Description |
|---------|-------------|
| `presentation.md` | Contexte, objectifs, KPIs, DAX, recommandations, exercices Excel |

---

## Exemple de Requête

```sql
SELECT Journal, SUM(Debit) AS Total_Debit, SUM(Credit) AS Total_Credit FROM ecritures_comptables GROUP BY Journal;
```

---

## Pour Commencer

1. **Explorer les données** → Ouvrez les CSV dans `data/`
2. **SQL** → Exécutez `sql/schema.sql` puis les requêtes par niveau
3. **Python** → `cd python && pip install pandas matplotlib numpy && python analyse_*.py`
4. **Excel** → Ouvrez les `.xlsx` dans `excel/`
5. **Power BI** → Ouvrez les `.html` dans `powerbi/` dans votre navigateur
6. **Documentation** → Lisez `documentation/presentation.md`
