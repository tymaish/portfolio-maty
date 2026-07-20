# 👔 Projet 4 - Ressources Humaines

Analytics RH complet : effectifs, salaires, congés, absentéisme, formations, évaluations, recrutements.

---

## Contenu du Projet

### Fichiers de Données (`data/`)

| Fichier | Description |
|---------|-------------|
| `absenteisme.csv` | 9 919 absences (motif, durée, justifiée ou non) |
| `conges.csv` | 8 216 congés (type, durée, statut d'approbation) |
| `employes.csv` | 2 050 employés (ID, nom, service, poste, salaire, prime, pays, statut) |
| `evaluations.csv` | 2 938 évaluations annuelles (scores par critère, objectifs) |
| `formations.csv` | 529 formations suivies (thème, durée, coût, évaluation) |
| `kpi_rh.csv` | 36 mois de KPI RH consolidés |
| `recrutements.csv` | 291 recrutements (source, délai, coût) |
| `resume_analyse_rh.csv` | Données du projet |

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
| `analyse_rh.py` | Script d'analyse complet (nettoyage + EDA + visualisations) |

### Graphiques (`charts/`)

| Fichier | Description |
|---------|-------------|
| `absenteisme_tendance.png` | Tendance absentéisme |
| `analyse_conges.png` | Analyse des congés |
| `couts_recrutement.png` | Coûts de recrutement |
| `diversite_genre.png` | Diversité genre |
| `effectifs_departement.png` | Effectifs par département |
| `evaluations_performance.png` | Distribution des évaluations |
| `pyramide_ages.png` | Pyramide des âges |
| `salaires_departement.png` | Salaires par département |
| `turnover_tendance.png` | Tendance du turnover |

### Excel (`excel/`)

| Fichier | Description |
|---------|-------------|
| `rh_analyse.xlsx` | Données + graphiques + exercices Excel |

### Dashboard Power BI (`powerbi/`)

| Fichier | Description |
|---------|-------------|
| `dashboard_rh.html` | Maquette interactive (ouvrir dans le navigateur) |

### Documentation (`documentation/`)

| Fichier | Description |
|---------|-------------|
| `presentation.md` | Contexte, objectifs, KPIs, DAX, recommandations, exercices Excel |

---

## Exemple de Requête

```sql
SELECT Service, COUNT(*) AS Effectif, AVG(Salaire_Base) AS Salaire_Moyen FROM employes WHERE Statut='Actif' GROUP BY Service;
```

---

## Pour Commencer

1. **Explorer les données** → Ouvrez les CSV dans `data/`
2. **SQL** → Exécutez `sql/schema.sql` puis les requêtes par niveau
3. **Python** → `cd python && pip install pandas matplotlib numpy && python analyse_*.py`
4. **Excel** → Ouvrez les `.xlsx` dans `excel/`
5. **Power BI** → Ouvrez les `.html` dans `powerbi/` dans votre navigateur
6. **Documentation** → Lisez `documentation/presentation.md`
