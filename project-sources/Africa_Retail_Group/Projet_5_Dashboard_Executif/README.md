# 📊 Projet 5 - Dashboard Exécutif

Vue consolidée pour la Direction Générale : KPIs globaux, scorecard, tendances, alertes. Fusionne les données des 4 autres projets.

---

## Contenu du Projet

### Fichiers de Données (`data/`)

| Fichier | Description |
|---------|-------------|
| `absenteisme.csv` | Données du projet |
| `balance.csv` | Données du projet |
| `budget.csv` | Données du projet |
| `campagnes_marketing.csv` | Données du projet |
| `clients.csv` | Clients (Projet 1/3) |
| `comptes.csv` | Données du projet |
| `conges.csv` | Données du projet |
| `ecritures_comptables.csv` | Données du projet |
| `employes.csv` | Employés (Projet 4) |
| `evaluations.csv` | Données du projet |
| `formations.csv` | Données du projet |
| `kpi_rh.csv` | Données du projet |
| `produits.csv` | Produits (Projet 1) |
| `ratios_financiers.csv` | Données du projet |
| `recrutements.csv` | Données du projet |
| `resultats_mensuels.csv` | Données du projet |
| `resume_executif.csv` | Données du projet |
| `retours_produits.csv` | Données du projet |
| `satisfaction_client.csv` | Données du projet |
| `scoring_client.csv` | Données du projet |
| `segmentation_rfm.csv` | Données du projet |
| `transactions_clients.csv` | Données du projet |
| `tresorerie.csv` | Données du projet |
| `ventes.csv` | Ventes (Projet 1) |

### Scripts SQL (`sql/`)

| Fichier | Contenu |
|---------|---------|
| `requetes_executif.sql` | 20 requêtes exécutives multi-domaines |
| `schema.sql` | Création des tables (DDL + indexes + clés étrangères) |
| `vues.sql` | 10 vues SQL pour le reporting |

### Analyse Python (`python/`)

| Fichier | Description |
|---------|-------------|
| `analyse_executif.py` | Script d'analyse complet (nettoyage + EDA + visualisations) |

### Graphiques (`charts/`)

| Fichier | Description |
|---------|-------------|
| `ca_pays_carte.png` | CA par pays |
| `croissance_annuelle.png` | Croissance annuelle |
| `dashboard_kpi_consolide.png` | KPI consolidés |
| `scorecard_executif.png` | Scorecard exécutif |

### Excel (`excel/`)

| Fichier | Description |
|---------|-------------|
| `dashboard_executif.xlsx` | Données + graphiques + exercices Excel |

### Dashboard Power BI (`powerbi/`)

| Fichier | Description |
|---------|-------------|
| `dashboard_executif.html` | Maquette interactive (ouvrir dans le navigateur) |

### Documentation (`documentation/`)

| Fichier | Description |
|---------|-------------|
| `presentation.md` | Contexte, objectifs, KPIs, DAX, recommandations, exercices Excel |

---

## Exemple de Requête

```sql
-- Vue 360° : CA, EBITDA, Satisfaction, Effectif par pays et par année (cf. requetes_executif.sql)
```

---

## Pour Commencer

1. **Explorer les données** → Ouvrez les CSV dans `data/`
2. **SQL** → Exécutez `sql/schema.sql` puis les requêtes par niveau
3. **Python** → `cd python && pip install pandas matplotlib numpy && python analyse_*.py`
4. **Excel** → Ouvrez les `.xlsx` dans `excel/`
5. **Power BI** → Ouvrez les `.html` dans `powerbi/` dans votre navigateur
6. **Documentation** → Lisez `documentation/presentation.md`
