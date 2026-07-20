# 🛒 Projet 1 - Analyse des Ventes

Analyse complète des performances commerciales d'AFRICA RETAIL GROUP sur 3 ans (2023-2025), couvrant 5 pays africains.

---

## Contenu du Projet

### Fichiers de Données (`data/`)

| Fichier | Description |
|---------|-------------|
| `clients.csv` | 15 000 clients (ID, nom, sexe, âge, ville, pays, segment) |
| `produits.csv` | 303 produits (ID, nom, catégorie, sous-catégorie, prix, coût, marque) |
| `resume_analyse_ventes.csv` | Résumé statistique généré par Python |
| `ventes.csv` | 55 000 lignes de ventes (ID, date, client, produit, commercial, quantité, prix, remise, canal, pays) |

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
| `analyse_ventes.py` | Script d'analyse complet (nettoyage + EDA + visualisations) |

### Graphiques (`charts/`)

| Fichier | Description |
|---------|-------------|
| `analyse_remises.png` | Analyse des remises |
| `ca_canal.png` | Répartition par canal de vente |
| `ca_categorie.png` | CA par catégorie de produit |
| `ca_mensuel.png` | Chiffre d'affaires mensuel |
| `ca_pays.png` | CA par pays |
| `correlation_ventes.png` | Matrice de corrélation |
| `tendance_mensuelle_ma.png` | Tendance mensuelle avec moyenne mobile |
| `top10_clients.png` | Top 10 des clients par CA |
| `top10_produits.png` | Top 10 des produits par CA |
| `ventes_segment.png` | Ventes par segment client |

### Excel (`excel/`)

| Fichier | Description |
|---------|-------------|
| `analyse_ventes.xlsx` | Données + graphiques + exercices Excel |

### Dashboard Power BI (`powerbi/`)

| Fichier | Description |
|---------|-------------|
| `dashboard_ventes.html` | Maquette interactive (ouvrir dans le navigateur) |

### Documentation (`documentation/`)

| Fichier | Description |
|---------|-------------|
| `presentation.md` | Contexte, objectifs, KPIs, DAX, recommandations, exercices Excel |

---

## Exemple de Requête

```sql
SELECT Pays, SUM(Montant_Total) AS CA FROM ventes GROUP BY Pays ORDER BY CA DESC;
```

---

## Pour Commencer

1. **Explorer les données** → Ouvrez les CSV dans `data/`
2. **SQL** → Exécutez `sql/schema.sql` puis les requêtes par niveau
3. **Python** → `cd python && pip install pandas matplotlib numpy && python analyse_*.py`
4. **Excel** → Ouvrez les `.xlsx` dans `excel/`
5. **Power BI** → Ouvrez les `.html` dans `powerbi/` dans votre navigateur
6. **Documentation** → Lisez `documentation/presentation.md`
