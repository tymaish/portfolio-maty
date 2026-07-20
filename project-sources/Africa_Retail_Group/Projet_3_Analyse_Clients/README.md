# 👥 Projet 3 - Analyse Clients

Segmentation RFM, scoring client, analyse de la satisfaction, fidélité et recommandations marketing.

---

## Contenu du Projet

### Fichiers de Données (`data/`)

| Fichier | Description |
|---------|-------------|
| `campagnes_marketing.csv` | 106 campagnes (type, budget, réponses, conversions, ROI) |
| `clients.csv` | 15 000 clients (référentiel) |
| `produits.csv` | 303 produits (référentiel) |
| `resume_analyse_clients.csv` | Données du projet |
| `retours_produits.csv` | 3 000 retours (motif, montant, délai de traitement) |
| `satisfaction_client.csv` | 4 118 enquêtes (scores par dimension, NPS, recommandation) |
| `scoring_client.csv` | Score global, niveau fidélité, probabilité de churn |
| `segmentation_rfm.csv` | 15 000 clients segmentés (Récence, Fréquence, Montant, Score RFM) |
| `transactions_clients.csv` | 100 000 transactions (achat, retour, échange avec détails) |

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
| `analyse_clients.py` | Script d'analyse complet (nettoyage + EDA + visualisations) |

### Graphiques (`charts/`)

| Fichier | Description |
|---------|-------------|
| `churn_distribution.png` | Distribution de la probabilité de churn |
| `clv_segment.png` | Vie client (CLV) par segment |
| `correlation_satisfaction.png` | Corrélation entre dimensions satisfaction |
| `frequence_achat.png` | Fréquence d'achat |
| `nps_tendance.png` | Évolution du NPS |
| `roi_campagnes.png` | ROI des campagnes marketing |
| `segments_rfm.png` | Distribution des segments RFM |
| `taux_retour.png` | Taux de retour par catégorie |

### Excel (`excel/`)

| Fichier | Description |
|---------|-------------|
| `analyse_clients.xlsx` | Données + graphiques + exercices Excel |

### Dashboard Power BI (`powerbi/`)

| Fichier | Description |
|---------|-------------|
| `dashboard_clients.html` | Maquette interactive (ouvrir dans le navigateur) |

### Documentation (`documentation/`)

| Fichier | Description |
|---------|-------------|
| `presentation.md` | Contexte, objectifs, KPIs, DAX, recommandations, exercices Excel |

---

## Exemple de Requête

```sql
SELECT Segment_RFM, COUNT(*) AS Nb, AVG(Panier_Moyen) AS Panier_Moy FROM segmentation_rfm GROUP BY Segment_RFM;
```

---

## Pour Commencer

1. **Explorer les données** → Ouvrez les CSV dans `data/`
2. **SQL** → Exécutez `sql/schema.sql` puis les requêtes par niveau
3. **Python** → `cd python && pip install pandas matplotlib numpy && python analyse_*.py`
4. **Excel** → Ouvrez les `.xlsx` dans `excel/`
5. **Power BI** → Ouvrez les `.html` dans `powerbi/` dans votre navigateur
6. **Documentation** → Lisez `documentation/presentation.md`
