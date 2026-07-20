# AFRICA RETAIL GROUP — Projet 3 : Analyse Clients

> **Version :** 2.0  
> **Date :** Mars 2025  
> **Auteur :** Équipe Data Africa Retail Group  
> **Domaine :** CRM et Analyse Client  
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

AFRICA RETAIL GROUP est un leader de la grande distribution en Afrique de l'Ouest et du Nord, opérant dans cinq pays avec plus de 120 points de vente et une plateforme e-commerce en expansion. Le groupe compte aujourd'hui une base de 15 000 clients actifs répartis sur des marchés très diversifiés — du consommateur urbain connecté au Maroc au client rural au Mali. Cette diversité géographique et sociodémographique constitue à la fois un atout considérable et un défi majeur pour la gestion de la relation client.

### Contexte spécifique du projet

L'expansion rapide d'AFRICA RETAIL GROUP a conduit à une croissance exponentielle de sa base clients, mais sans accompagnement analytique adapté. Le service marketing dispose de données clients riches — historiques d'achat, enquêtes de satisfaction, campagnes marketing, retours produits — mais ces données sont exploitées de manière fragmentée et essentiellement descriptive. La segmentation actuelle des clients repose sur des critères simples (Premium, Standard, Basique) qui ne reflètent pas la diversité des comportements d'achat. Le taux de churn est estimé à plus de 25% par an sans qu'il soit possible d'identifier les clients à risque avant leur départ. De plus, les campagnes marketing sont déployées de manière uniforme sans personnalisation, ce qui conduit à des taux de conversion médiocres (environ 6%) et un ROI insuffisant.

### Problématique business

La direction marketing et commerciale d'AFRICA RETAIL GROUP doit répondre à des questions stratégiques urgentes : Comment identifier et fidéliser les clients les plus rentables ? Comment prédire et prévenir le churn avant qu'il ne survienne ? Comment personnaliser les campagnes marketing pour maximiser le ROI ? Quelle est la valeur vie client (CLV) et comment l'augmenter ? Comment améliorer le Net Promoter Score (NPS) qui stagne autour de 35 ? Sans une analyse client approfondie et prédictive, le groupe continue de perdre des clients rentables au profit de concurrents plus agressifs, et gaspille des budgets marketing sur des campagnes inefficaces. L'enjeu est de passer d'une approche de masse à une approche data-driven de la gestion de la relation client.

---

## 2. Objectifs

### Objectif principal

Mettre en place un système d'analyse client complet et prédictif permettant à AFRICA RETAIL GROUP de segmenter finement sa clientèle, d'identifier les risques de churn, de personnaliser les campagnes marketing et de maximiser la valeur vie client à travers une approche RFM (Récence, Fréquence, Montant) et un scoring de fidélité.

### Sous-objectifs

1. **Segmentation RFM avancée** : Implémenter une segmentation RFM multi-niveaux permettant de classer chaque client dans un segment actionnable (Champions, Clients Fidèles, Clients Potentiels, Nouveaux Clients, Clients À Risque, Clients Perdus) avec des scores de 1 à 5 sur chaque dimension.
2. **Scoring et prédiction du churn** : Développer un scoring de fidélité et une probabilité de churn pour chaque client, permettant aux équipes marketing de cibler prioritairement les clients à risque avant qu'ils ne partent.
3. **Analyse de la satisfaction et du NPS** : Exploiter les enquêtes de satisfaction pour comprendre les facteurs clés de fidélité et améliorer l'expérience client, avec un objectif de NPS > 50.
4. **Optimisation des campagnes marketing** : Mesurer et comparer le ROI de chaque campagne par type, canal et segment cible pour allouer les budgets de manière optimale.
5. **Analyse des retours produits** : Identifier les motifs et les patterns de retours pour réduire le taux de retour et améliorer la qualité de service.

### Critères de succès

| Critère | Objectif | Mesure |
|---------|----------|--------|
| Taux de churn | < 15% par an | % de clients perdus sur 12 mois |
| NPS | > 50 | Score NPS calculé |
| ROI campagnes marketing | > 200% | ROI moyen des campagnes |
| Taux de conversion campagnes | > 10% | Taux de conversion moyen |
| Taux de retour produits | < 5% | % de commandes retournées |
| Satisfaction moyenne | > 8/10 | Score moyen des enquêtes |

---

## 3. Dictionnaire des Données

### Table : `transactions_clients`

**Description :** Historique complet des transactions clients, incluant les achats, retours et échanges. Cette table de faits est la source principale de l'analyse comportementale et de la segmentation RFM. Volume estimé : ~55 000 lignes.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Transaction | VARCHAR(20) | NON | Identifiant unique de la transaction | Clé primaire | TRX-000001 |
| Date_Transaction | DATE | NON | Date de la transaction | — | 2023-04-18 |
| ID_Client | VARCHAR(20) | NON | Référence vers le client | — | CLI-10001 |
| ID_Produit | VARCHAR(20) | NON | Référence vers le produit | — | PRD-01000 |
| Type_Transaction | VARCHAR(30) | OUI (défaut 'Achat') | Type de transaction | Achat, Retour, Échange | Achat |
| Quantite | INT | NON | Quantité concernée | > 0 | 2 |
| Prix_Unitaire | INT | NON | Prix unitaire en FCFA | > 0 | 11252 |
| Remise_Pct | FLOAT | OUI (défaut 0) | Pourcentage de remise | 0-100 | 5.0 |
| Montant_Brut | INT | NON | Montant brut en FCFA | = Quantite × Prix_Unitaire | 22504 |
| Montant_Net | INT | NON | Montant net en FCFA | = Montant_Brut × (1 - Remise_Pct/100) | 21379 |
| Mode_Paiement | VARCHAR(30) | OUI | Mode de paiement | Espèces, Carte, Mobile Money, Virement | Mobile Money |
| Statut_Commande | VARCHAR(30) | OUI (défaut 'Livrée') | Statut de la commande | Livrée, En cours, Annulée, En préparation | Livrée |

---

### Table : `segmentation_rfm`

**Description :** Résultats de la segmentation RFM des clients. Chaque client est évalué sur trois dimensions (Récence, Fréquence, Montant) avec un score de 1 à 5, puis classé dans un segment RFM actionnable. La table contient 14 916 clients segmentés.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Client | VARCHAR(20) | NON | Référence vers le client | Clé primaire | CLI-10001 |
| Dernier_Achat | DATE | OUI | Date du dernier achat | — | 2025-11-26 |
| Frequence | INT | OUI (défaut 0) | Nombre d'achats sur la période | ≥ 0 | 4 |
| Montant_Total | BIGINT | OUI (défaut 0) | Montant total des achats en FCFA | ≥ 0 | 501697 |
| Recence_Jours | INT | OUI | Jours depuis le dernier achat | ≥ 0 | 35 |
| Score_Recence | INT | OUI (défaut 0) | Score de récence (1-5, 5=plus récent) | 1-5 | 5 |
| Score_Frequence | INT | OUI (défaut 0) | Score de fréquence (1-5, 5=plus fréquent) | 1-5 | 2 |
| Score_Montant | INT | OUI (défaut 0) | Score de montant (1-5, 5=plus élevé) | 1-5 | 2 |
| Score_RFM | INT | OUI (défaut 0) | Score RFM global (concaténation ou somme) | 3-15 | 9 |
| Segment_RFM | VARCHAR(50) | OUI | Segment RFM assigné | Champions, Clients Fidèles, Clients Potentiels, Nouveaux Clients, Clients À Risque, Clients Perdus | Nouveaux Clients |
| Panier_Moyen | BIGINT | OUI (défaut 0) | Panier moyen en FCFA | ≥ 0 | 125424 |

**Distribution des segments RFM :**

| Segment | Score RFM typique | Part estimée | Action marketing |
|---------|-------------------|-------------|-----------------|
| Champions | 12-15 | 8% | Programme VIP, avant-premières |
| Clients Fidèles | 9-11 | 20% | Fidélisation, cross-selling |
| Clients Potentiels | 7-8 | 15% | Activation, up-selling |
| Nouveaux Clients | 5-6 | 22% | Onboarding, première réachat |
| Clients À Risque | 3-4 | 20% | Réactivation, offres spéciales |
| Clients Perdus | 1-2 | 15% | Réactivation agressive ou abandon |

---

### Table : `scoring_client`

**Description :** Scoring de fidélité et probabilité de churn pour chaque client. Ce scoring permet de prioriser les actions de rétention et d'anticiper les départs.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Client | VARCHAR(20) | NON | Référence vers le client | Clé primaire | CLI-10001 |
| Score_Recence | INT | OUI (défaut 0) | Score de récence (1-5) | 1-5 | 5 |
| Score_Frequence | INT | OUI (défaut 0) | Score de fréquence (1-5) | 1-5 | 2 |
| Score_Montant | INT | OUI (défaut 0) | Score de montant (1-5) | 1-5 | 2 |
| Score_Global | DECIMAL(5,2) | OUI (défaut 0) | Score global de fidélité (0-100) | 0-100 | 65.5 |
| Niveau_Fidelite | VARCHAR(30) | OUI | Niveau de fidélité | Très fidèle, Fidèle, Moyen, Risque, Perdu | Fidèle |
| Prob_Churn | DECIMAL(5,4) | OUI (défaut 0) | Probabilité de churn (0-1) | 0-1 | 0.25 |

**Niveaux de fidélité :**
- **Très fidèle** : Score_Global > 80, Prob_Churn < 0.1
- **Fidèle** : Score_Global 60-80, Prob_Churn 0.1-0.3
- **Moyen** : Score_Global 40-60, Prob_Churn 0.3-0.5
- **Risque** : Score_Global 20-40, Prob_Churn 0.5-0.8
- **Perdu** : Score_Global < 20, Prob_Churn > 0.8

---

### Table : `campagnes_marketing`

**Description :** Suivi des campagnes marketing avec leurs métriques de performance. Cette table permet d'évaluer l'efficacité de chaque campagne et d'optimiser les futurs investissements marketing.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Campagne | VARCHAR(20) | NON | Identifiant unique de la campagne | Clé primaire | CMP-0001 |
| Nom_Campagne | VARCHAR(200) | NON | Nom de la campagne | — | Soldes d'hiver 2024 |
| Date_Debut | DATE | NON | Date de début | — | 2024-01-15 |
| Date_Fin | DATE | OUI | Date de fin | ≥ Date_Debut | 2024-02-15 |
| Type_Campagne | VARCHAR(50) | OUI | Type de campagne | Email, SMS, Réseaux sociaux, En magasin, Affiliation | Email |
| Objectif | VARCHAR(200) | OUI | Objectif de la campagne | — | Fidélisation |
| Budget_FCFA | BIGINT | OUI (défaut 0) | Budget alloué en FCFA | ≥ 0 | 5000000 |
| Nb_Cibles | INT | OUI (défaut 0) | Nombre de clients ciblés | ≥ 0 | 2000 |
| Nb_Reponses | INT | OUI (défaut 0) | Nombre de réponses | ≥ 0, ≤ Nb_Cibles | 450 |
| Nb_Conversions | INT | OUI (défaut 0) | Nombre de conversions (ventes) | ≥ 0, ≤ Nb_Reponses | 120 |
| Revenu_Genere | BIGINT | OUI (défaut 0) | Revenu généré en FCFA | ≥ 0 | 25000000 |
| Taux_Reponse_Pct | DECIMAL(6,2) | OUI (défaut 0) | Taux de réponse en % | = Nb_Reponses/Nb_Cibles×100 | 22.5 |
| Taux_Conversion_Pct | DECIMAL(6,2) | OUI (défaut 0) | Taux de conversion en % | = Nb_Conversions/Nb_Cibles×100 | 6.0 |
| ROI_Pct | DECIMAL(8,2) | OUI (défaut 0) | Retour sur investissement % | = (Revenu-Budget)/Budget×100 | 400.0 |

---

### Table : `satisfaction_client`

**Description :** Résultats des enquêtes de satisfaction client. Les scores sont collectés via différents canaux (email, téléphone, en magasin) et couvrent 5 dimensions de l'expérience client.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Sondage | VARCHAR(20) | NON | Identifiant unique du sondage | Clé primaire | SND-000001 |
| Date_Sondage | DATE | NON | Date du sondage | — | 2024-03-15 |
| ID_Client | VARCHAR(20) | NON | Référence vers le client | — | CLI-10001 |
| Canal_Sondage | VARCHAR(30) | OUI | Canal du sondage | Email, Téléphone, En magasin | Email |
| Score_Global | INT | OUI | Score global de satisfaction (1-10) | 1-10 | 8 |
| Score_Qualite | INT | OUI | Score qualité des produits (1-10) | 1-10 | 7 |
| Score_Prix | INT | OUI | Score compétitivité des prix (1-10) | 1-10 | 6 |
| Score_Service | INT | OUI | Score service client (1-10) | 1-10 | 9 |
| Score_Livraison | INT | OUI | Score livraison (1-10) | 1-10 | 7 |
| NPS_Categorie | VARCHAR(20) | OUI | Catégorie NPS | Promoteur, Passif, Détracteur | Promoteur |
| Recommande | VARCHAR(3) | OUI | Recommande l'enseigne | Oui, Non | Oui |
| Commentaire | TEXT | OUI | Commentaire libre du client | — | Excellent service |

**Calcul du NPS :** NPS = % Promoteurs - % Détracteurs  
- **Promoteur** : Score_Global 9-10  
- **Passif** : Score_Global 7-8  
- **Détracteur** : Score_Global 1-6

---

### Table : `retours_produits`

**Description :** Suivi détaillé des retours de produits, permettant d'analyser les motifs, les délais de traitement et l'impact financier des retours.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Retour | VARCHAR(20) | NON | Identifiant unique du retour | Clé primaire | RET-000001 |
| Date_Retour | DATE | NON | Date du retour | — | 2024-02-10 |
| ID_Client | VARCHAR(20) | NON | Référence vers le client | — | CLI-10001 |
| ID_Produit | VARCHAR(20) | NON | Référence vers le produit | — | PRD-01000 |
| Motif | VARCHAR(100) | OUI | Motif du retour | Défectueux, Mauvaise taille, Non conforme, Changement d'avis, Autre | Défectueux |
| Quantite | INT | OUI (défaut 1) | Quantité retournée | ≥ 1 | 1 |
| Montant_Remboursement | BIGINT | OUI (défaut 0) | Montant du remboursement en FCFA | ≥ 0 | 11252 |
| Statut | VARCHAR(30) | OUI (défaut 'En cours') | Statut du retour | En cours, Remboursé, Refusé, Échangé | Remboursé |
| Delai_Traitement_Jours | INT | OUI | Délai de traitement en jours | ≥ 0 | 5 |

---

## 4. Questions Métier

### Questions simples (10)

1. Combien de clients actifs compte le groupe actuellement ?
2. Quel est le panier moyen global des clients ?
3. Quelle est la fréquence d'achat moyenne par client ?
4. Combien de clients sont dans le segment « Champions » ?
5. Quel est le taux de retour produits moyen ?
6. Quel est le score de satisfaction moyen des clients ?
7. Quel est le NPS (Net Promoter Score) du groupe ?
8. Combien de campagnes marketing ont été lancées sur la période ?
9. Quel est le taux de conversion moyen des campagnes ?
10. Quel est le motif de retour le plus fréquent ?

### Questions intermédiaires (10)

11. Comment les segments RFM se répartissent-ils par pays ?
12. Quelle est la corrélation entre le score de satisfaction et la fréquence d'achat ?
13. Quels sont les caractéristiques démographiques des clients « Champions » vs « Clients Perdus » ?
14. Comment le NPS évolue-t-il dans le temps ?
15. Quel est le ROI moyen par type de campagne (Email, SMS, Réseaux sociaux, etc.) ?
16. Quelle est la valeur vie client (CLV) moyenne par segment RFM ?
17. Quels produits ont le taux de retour le plus élevé ?
18. Comment le délai de traitement des retours impacte-t-il le score de satisfaction ?
19. Quelle est la probabilité de churn moyenne par segment RFM ?
20. Quels sont les modes de paiement les plus utilisés par segment ?

### Questions avancées (10+)

21. Quel modèle prédictif du churn peut-on construire à partir des données RFM, de satisfaction et transactionnelles ?
22. Quels sont les facteurs clés qui différencient les Promoteurs des Détracteurs dans les enquêtes de satisfaction ?
23. Comment optimiser l'allocation budgétaire entre les types de campagnes pour maximiser le ROI global ?
24. Quelle est la valeur résiduelle des clients à risque avant qu'ils ne partent, et combien peut-on investir dans leur rétention ?
25. Peut-on identifier des profils de clients à haut potentiel (actuellement « Nouveaux Clients ») qui pourraient devenir « Champions » avec la bonne stimulation ?
26. Quel est l'impact d'une amélioration de 1 point du score de service sur le NPS et le CA généré ?
27. Comment réduire de 50% le taux de retour produits en identifiant les causes racines ?
28. Quelle est la rentabilité réelle des campagnes en tenant compte du coût d'acquisition et de la CLV des clients convertis ?
29. Comment personnaliser les campagnes marketing en fonction du segment RFM et du profil de churn de chaque client ?
30. Quelle est l'efficacité comparative des canaux de sondage dans la collecte du feedback client ?
31. Peut-on prédire le meilleur moment pour envoyer une campagne de réactivation à un client à risque ?
32. Comment l'analyse des commentaires textuels des enquêtes peut-elle révéler des opportunités d'amélioration non identifiées par les scores ?

---

## 5. KPIs

| # | Nom du KPI | Formule | Unité | Cible | Interprétation |
|---|-----------|---------|-------|-------|----------------|
| 1 | Nombre de clients actifs | COUNT(DISTINCT ID_Client) | Nombre | > 12 000 | Taille de la base |
| 2 | Panier moyen | SUM(Montant_Net) / COUNT(DISTINCT ID_Client) | FCFA | > 400 000 | Valeur par client |
| 3 | Fréquence d'achat moyenne | COUNT(ID_Transaction) / COUNT(DISTINCT ID_Client) | Nombre | > 3 | Récurrence d'achat |
| 4 | Taux de churn | Clients perdus / Clients total × 100 | % | < 15% | Attrition client |
| 5 | Score RFM moyen | AVG(Score_RFM) | Score | > 9 | Santé de la base |
| 6 | Part des Champions | COUNT(Champions) / COUNT(Total) × 100 | % | > 12% | Clients premium |
| 7 | CLV moyenne | SUM(Montant_Total) / COUNT(DISTINCT ID_Client) × Durée_vie | FCFA | > 2 M FCFA | Valeur vie client |
| 8 | NPS | % Promoteurs - % Détracteurs | Score | > 50 | Recommandation |
| 9 | Satisfaction moyenne | AVG(Score_Global) | Score (1-10) | > 8 | Satisfaction client |
| 10 | Taux de retour | COUNT(Retours) / COUNT(Transactions) × 100 | % | < 5% | Qualité produit/service |
| 11 | Taux de conversion campagnes | AVG(Taux_Conversion_Pct) | % | > 10% | Efficacité marketing |
| 12 | ROI campagnes | AVG(ROI_Pct) | % | > 200% | Rentabilité marketing |
| 13 | Taux de réponse campagnes | AVG(Taux_Reponse_Pct) | % | > 20% | Engagement clients |
| 14 | Probabilité de churn moyenne | AVG(Prob_Churn) | Ratio (0-1) | < 0.25 | Risque d'attrition |
| 15 | Montant des remboursements | SUM(Montant_Remboursement) | FCFA | < 200 M FCFA | Coût des retours |
| 16 | Délai moyen traitement retour | AVG(Delai_Traitement_Jours) | Jours | < 5 | Réactivité service |
| 17 | Score de fidélité moyen | AVG(Score_Global) | Score (0-100) | > 60 | Engagement client |
| 18 | CA par segment RFM | SUM(Montant_Net) par Segment_RFM | FCFA | Champions > 30% | Concentration CA |
| 19 | Taux de réachat | Clients avec >1 achat / Clients total × 100 | % | > 60% | Fidélisation |
| 20 | Coût d'acquisition client | SUM(Budget_FCFA) / SUM(Nb_Conversions) | FCFA | < 50 000 | Efficacité acquisition |

---

## 6. Tableaux de Bord Attendus

### Dashboard 1 : Segmentation RFM

**Objectif :** Visualiser la segmentation RFM de la base clients et les caractéristiques de chaque segment.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Répartition des segments | Graphique en donuts | Nombre de clients par segment RFM |
| CA par segment | Graphique en barres | CA généré par segment |
| Score RFM moyen | Jauge | Score moyen de la base |
| Matrice 3D RFM | Nuage de points 3D | Score R × F × M par client |
| Détail des segments | Tableau | Caractéristiques détaillées par segment |
| Évolution segments | Graphique en aires empilées | Variation de la taille des segments dans le temps |

**Filtres :** Pays, Segment, Score RFM, Période  
**Interactions :** Clic sur un segment filtre les autres visuels ; survol affiche les détails du client

---

### Dashboard 2 : Scoring et Churn

**Objectif :** Identifier les clients à risque de départ et prioriser les actions de rétention.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Distribution du score de fidélité | Histogramme | Répartition des Score_Global |
| Carte de chaleur churn | Heatmap | Prob_Churn × Niveau_Fidelite |
| Clients à risque | Carte KPI | Nombre de clients avec Prob_Churn > 0.5 |
| Valeur à risque | Carte KPI | CA potentiellement perdu (clients à risque) |
| Top 20 clients à sauver | Tableau | Clients avec plus forte CLV × Prob_Churn |
| Tendance du churn | Graphique en courbes | Évolution du taux de churn mensuel |

**Filtres :** Pays, Niveau_Fidelite, Prob_Churn, Segment  
**Interactions :** Sélection d'un niveau de risque filtre la liste des clients ; alerte si valeur à risque > seuil

---

### Dashboard 3 : Satisfaction et NPS

**Objectif :** Suivre la satisfaction client et le NPS pour identifier les axes d'amélioration.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| NPS actuel | Jauge | Score NPS avec cible 50 |
| Distribution NPS | Graphique en barres | % Promoteurs / Passifs / Détracteurs |
| Tendance NPS | Graphique en courbes | Évolution mensuelle du NPS |
| Radar des scores | Graphique radar | 5 dimensions de satisfaction |
| Satisfaction par pays | Graphique en barres | Score moyen par pays |
| Matrice corrélation | Heatmap | Corrélation entre scores et comportement d'achat |

**Filtres :** Pays, Canal_Sondage, NPS_Categorie, Période  
**Interactions :** Clic sur un pays filtre les scores détaillés ; sélection d'un score filtre les commentaires

---

### Dashboard 4 : Performance des campagnes marketing

**Objectif :** Évaluer et comparer le ROI de chaque campagne pour optimiser les investissements.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| ROI total campagnes | Carte KPI | ROI consolidé |
| ROI par type | Graphique en barres | Comparaison Email/SMS/Réseaux/En magasin |
| Taux de conversion | Graphique en entonnoir | Cibles → Réponses → Conversions |
| Budget vs Revenu | Graphique en barres groupées | Comparaison par campagne |
| Top 5 campagnes (ROI) | Tableau | Meilleures campagnes avec KPIs |
| Tendance ROI | Graphique en courbes | Évolution du ROI dans le temps |

**Filtres :** Type_Campagne, Objectif, Période, Pays  
**Interactions :** Sélection d'un type filtre les campagnes ; clic sur une campagne affiche le détail

---

### Dashboard 5 : Analyse des retours produits

**Objectif :** Identifier les causes de retour et réduire le taux de retour.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Taux de retour | Carte KPI | % de commandes retournées |
| Motifs de retour | Graphique en barres | Répartition par motif |
| Montant remboursé | Carte KPI | Total des remboursements |
| Délai de traitement | Histogramme | Distribution des délais |
| Top produits retournés | Tableau | Produits avec le plus de retours |
| Statut des retours | Graphique en donuts | En cours / Remboursé / Refusé |

**Filtres :** Motif, Statut, Produit, Pays, Période  
**Interactions :** Clic sur un motif filtre les produits concernés ; sélection d'un produit affiche le détail des retours

---

## 7. Mesures DAX

### Mesures de base

```dax
-- 1. Nombre total de transactions
Nb_Transactions = COUNTROWS(transactions_clients)

-- 2. Montant net total des transactions
Montant_Net_Total = SUM(transactions_clients[Montant_Net])

-- 3. Nombre de clients distincts
Nb_Clients_Distincts = DISTINCTCOUNT(transactions_clients[ID_Client])

-- 4. Panier moyen
Panier_Moyen = DIVIDE(
    SUM(transactions_clients[Montant_Net]),
    DISTINCTCOUNT(transactions_clients[ID_Client]),
    0
)

-- 5. Fréquence d'achat moyenne
Frequence_Achat_Moyenne = DIVIDE(
    COUNTROWS(transactions_clients),
    DISTINCTCOUNT(transactions_clients[ID_Client]),
    0
)

-- 6. Taux de remise moyen
Taux_Remise_Moyen = AVERAGE(transactions_clients[Remise_Pct])

-- 7. Quantité totale vendue
Qte_Totale = SUM(transactions_clients[Quantite])

-- 8. Nombre de retours
Nb_Retours = CALCULATE(
    COUNTROWS(transactions_clients),
    transactions_clients[Type_Transaction] = "Retour"
)

-- 9. Nombre de campagnes
Nb_Campagnes = COUNTROWS(campagnes_marketing)

-- 10. Budget total marketing
Budget_Total_Marketing = SUM(campagnes_marketing[Budget_FCFA])
```

### Mesures RFM et Scoring

```dax
-- 11. Score RFM moyen
Score_RFM_Moyen = AVERAGE(segmentation_rfm[Score_RFM])

-- 12. Nombre de Champions
Nb_Champions = CALCULATE(
    DISTINCTCOUNT(segmentation_rfm[ID_Client]),
    segmentation_rfm[Segment_RFM] = "Champions"
)

-- 13. Part des Champions
Part_Champions = DIVIDE(
    [Nb_Champions],
    DISTINCTCOUNT(segmentation_rfm[ID_Client]),
    0
)

-- 14. Probabilité de churn moyenne
Prob_Churn_Moyenne = AVERAGE(scoring_client[Prob_Churn])

-- 15. Nombre de clients à risque
Nb_Clients_Risque = CALCULATE(
    DISTINCTCOUNT(scoring_client[ID_Client]),
    scoring_client[Prob_Churn] > 0.5
)

-- 16. Valeur à risque (CA des clients à risque)
Valeur_A_Risque = CALCULATE(
    SUM(segmentation_rfm[Montant_Total]),
    FILTER(
        scoring_client,
        scoring_client[Prob_Churn] > 0.5
    )
)

-- 17. Score de fidélité moyen
Score_Fidelite_Moyen = AVERAGE(scoring_client[Score_Global])

-- 18. Récence moyenne (jours)
Recence_Moyenne_Jours = AVERAGE(segmentation_rfm[Recence_Jours])

-- 19. Montant total par segment
Montant_Par_Segment = SUM(segmentation_rfm[Montant_Total])

-- 20. Panier moyen par segment
Panier_Moyen_Segment = AVERAGE(segmentation_rfm[Panier_Moyen])
```

### Mesures de satisfaction et NPS

```dax
-- 21. Score de satisfaction moyen
Satisfaction_Moyenne = AVERAGE(satisfaction_client[Score_Global])

-- 22. NPS
NPS = 
VAR _Promoteurs = CALCULATE(
    COUNTROWS(satisfaction_client),
    satisfaction_client[NPS_Categorie] = "Promoteur"
)
VAR _Detracteurs = CALCULATE(
    COUNTROWS(satisfaction_client),
    satisfaction_client[NPS_Categorie] = "Détracteur"
)
VAR _Total = COUNTROWS(satisfaction_client)
RETURN
    DIVIDE(_Promoteurs - _Detracteurs, _Total, 0) * 100

-- 23. Taux de promoteurs
Taux_Promoteurs = DIVIDE(
    CALCULATE(COUNTROWS(satisfaction_client), satisfaction_client[NPS_Categorie] = "Promoteur"),
    COUNTROWS(satisfaction_client),
    0
)

-- 24. Score qualité moyen
Score_Qualite_Moyen = AVERAGE(satisfaction_client[Score_Qualite])

-- 25. Score service moyen
Score_Service_Moyen = AVERAGE(satisfaction_client[Score_Service])
```

### Mesures de campagnes et ROI

```dax
-- 26. Taux de réponse moyen
Taux_Reponse_Moyen = AVERAGE(campagnes_marketing[Taux_Reponse_Pct])

-- 27. Taux de conversion moyen
Taux_Conversion_Moyen = AVERAGE(campagnes_marketing[Taux_Conversion_Pct])

-- 28. ROI moyen des campagnes
ROI_Moyen = AVERAGE(campagnes_marketing[ROI_Pct])

-- 29. Revenu total généré par les campagnes
Revenu_Campagnes = SUM(campagnes_marketing[Revenu_Genere])

-- 30. Coût d'acquisition client (CAC)
CAC = DIVIDE(
    SUM(campagnes_marketing[Budget_FCFA]),
    SUM(campagnes_marketing[Nb_Conversions]),
    0
)

-- 31. ROI par type de campagne
ROI_Par_Type = CALCULATE(
    AVERAGE(campagnes_marketing[ROI_Pct]),
    ALLEXCEPT(campagnes_marketing, campagnes_marketing[Type_Campagne])
)

-- 32. Taux de conversion par type
Taux_Conversion_Par_Type = CALCULATE(
    AVERAGE(campagnes_marketing[Taux_Conversion_Pct]),
    ALLEXCEPT(campagnes_marketing, campagnes_marketing[Type_Campagne])
)
```

### Mesures avancées

```dax
-- 33. CLV (Customer Lifetime Value) estimée
CLV_Estimee = DIVIDE(
    SUM(segmentation_rfm[Montant_Total]),
    DISTINCTCOUNT(segmentation_rfm[ID_Client]),
    0
) * 3  -- Hypothèse de durée de vie de 3 ans

-- 34. Taux de churn mensuel
Taux_Churn_Mensuel = DIVIDE(
    CALCULATE(
        DISTINCTCOUNT(scoring_client[ID_Client]),
        scoring_client[Niveau_Fidelite] = "Perdu"
    ),
    DISTINCTCOUNT(scoring_client[ID_Client]),
    0
)

-- 35. Taux de réachat
Taux_Reachat = DIVIDE(
    CALCULATE(
        DISTINCTCOUNT(transactions_clients[ID_Client]),
        FILTER(
            ADDCOLUMNS(
                VALUES(transactions_clients[ID_Client]),
                "Nb_Achats", CALCULATE(COUNTROWS(transactions_clients))
            ),
            [Nb_Achats] > 1
        )
    ),
    DISTINCTCOUNT(transactions_clients[ID_Client]),
    0
)

-- 36. Taux de retour produits
Taux_Retour = DIVIDE(
    COUNTROWS(retours_produits),
    COUNTROWS(transactions_clients),
    0
)

-- 37. Délai moyen de traitement des retours
Delai_Moyen_Retour = AVERAGE(retours_produits[Delai_Traitement_Jours])

-- 38. Montant total des remboursements
Montant_Total_Remboursements = SUM(retours_produits[Montant_Remboursement])

-- 39. Satisfaction par segment RFM
Satisfaction_Par_Segment = CALCULATE(
    AVERAGE(satisfaction_client[Score_Global]),
    FILTER(
        segmentation_rfm,
        segmentation_rfm[Segment_RFM] = SELECTEDVALUE(segmentation_rfm[Segment_RFM])
    )
)

-- 40. Indice de santé client (composite)
Indice_Sante_Client = 
VAR _ScoreRFM = [Score_RFM_Moyen] / 15  -- Normalisation 0-1
VAR _Satisfaction = [Satisfaction_Moyenne] / 10  -- Normalisation 0-1
VAR _Churn = 1 - [Prob_Churn_Moyenne]  -- Inversion
RETURN
    (_ScoreRFM * 0.4 + _Satisfaction * 0.3 + _Churn * 0.3) * 100
```

---

## 8. Recommandations Business

### Priorité Haute

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 1 | **Lancer un programme de rétention ciblé pour les « Clients À Risque »** représentant 20% de la base. Offrir des remises exclusives de 15%, un service prioritaire et un suivi personnalisé. Le coût estimé est de 50 000 FCFA/client mais le CA sauvegardé est de 500 000 FCFA/client en moyenne. | -40% de churn sur ce segment | 2 mois |
| 2 | **Déployer des campagnes marketing personnalisées par segment RFM** au lieu des campagnes génériques actuelles. Les Champions reçoivent des offres VIP, les Nouveaux Clients un programme d'onboarding, les Clients Potentiels des incitations à l'achat récurrent. | +50% de taux de conversion | 3 mois |
| 3 | **Améliorer le service client pour atteindre un score > 8/10** (actuellement le point faible identifié par les enquêtes). Recruter 10 conseillers supplémentaires et former les équipes existantes. Chaque point de satisfaction supplémentaire génère 15% de CA en plus. | +15% de CA lié à la satisfaction | 3 mois |
| 4 | **Mettre en place un système d'alerte churn prédictive** qui notifie les équipes marketing dès qu'un client atteint un seuil de probabilité de churn > 40%, déclenchant automatiquement une action de rétention. | -30% de churn global | 4 mois |

### Priorité Moyenne

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 5 | **Réallouer 30% du budget marketing des campagnes SMS vers les campagnes Email et Réseaux sociaux** qui affichent un ROI 3 fois supérieur. L'analyse montre que les campagnes SMS ont le ROI le plus faible mais consomment 25% du budget. | +40% de ROI marketing global | 1 mois |
| 6 | **Réduire le délai de traitement des retours de 7 à 3 jours** pour améliorer la satisfaction. Les données montrent une corrélation directe entre délai de retour et score de satisfaction : chaque jour de réduction augmente le score de 0.3 point. | +1.2 pt de satisfaction | 3 mois |
| 7 | **Créer un programme de parrainage pour les Champions** avec une récompense de 25 000 FCFA par filleul converti. Les Champions ont un NPS de 75 et recommandent naturellement la marque ; il suffit de les inciter. | +5% d'acquisition par parrainage | 2 mois |
| 8 | **Développer le Mobile Money comme mode de paiement préféré** dans les pays où il est sous-utilisé (Maroc, Cameroun). Les clients utilisant Mobile Money ont une fréquence d'achat 20% supérieure. | +20% de fréquence d'achat | 4 mois |

### Priorité Basse

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 9 | **Implémenter une analyse textuelle des commentaires** des enquêtes de satisfaction pour identifier les tendances et les problèmes non capturés par les scores numériques. Utiliser le NLP pour catégoriser automatiquement les retours. | Identification de 30% de problèmes supplémentaires | 9 mois |
| 10 | **Construire un modèle de recommandation produit** basé sur l'historique d'achat et les achats croisés observés. Proposer des produits complémentaires lors de chaque achat pour augmenter le panier moyen de 15%. | +15% de panier moyen | 9 mois |
| 11 | **Mettre en place un programme de gamification** avec des points de fidélité, des niveaux et des récompenses pour stimuler l'engagement des clients moyens et potentiels. | +25% de fréquence d'achat | 6 mois |
| 12 | **Développer une stratégie omnicanale intégrée** reliant les points de contact physiques et digitaux pour offrir une expérience fluide et cohérente, essentielle pour la fidélisation de la génération connectée africaine. | +20% de rétention | 12 mois |

---

## 9. Exercices Excel

### Exercice 1 : Tableau croisé dynamique — Segmentation RFM

**Description :** Créer un tableau croisé dynamique croisant les segments RFM en lignes avec les statistiques clés (nombre de clients, CA total, panier moyen, score RFM moyen). Ajouter des pourcentages en colonne et des mises en forme conditionnelles.

**Fonctions/ fonctionnalités requises :** Tableau croisé dynamique, Champ calculé, Mise en forme conditionnelle

**Résultat attendu :** Un tableau de synthèse de 6 lignes (segments) × 5 colonnes avec couleurs dégradées et pourcentages.

**Niveau :** Débutant

---

### Exercice 2 : Calcul du NPS avec NB.SI

**Description :** Calculer le NPS à partir des données de satisfaction_client en utilisant NB.SI pour compter les Promoteurs, Passifs et Détracteurs. Calculer le NPS global et le NPS par pays.

**Fonctions/ fonctionnalités requises :** NB.SI, NB.SI.ENS, Calcul de pourcentage, Division

**Résultat attendu :** Un tableau avec le NPS global et le NPS par pays, avec code couleur (vert > 50, jaune 30-50, rouge < 30).

**Niveau :** Débutant

---

### Exercice 3 : Graphique en radar — Dimensions de satisfaction

**Description :** Créer un graphique en radar montrant les 5 dimensions de satisfaction (Qualité, Prix, Service, Livraison, Global) pour l'ensemble de la base et par pays. Comparer visuellement les profils de satisfaction.

**Fonctions/ fonctionnalités requises :** Graphique en radar, MOYENNE, Séries multiples

**Résultat attendu :** Un graphique en radar avec 5 axes et 2 séries (global et par pays sélectionné).

**Niveau :** Débutant

---

### Exercice 4 : Analyse de corrélation satisfaction vs comportement

**Description :** Utiliser la fonction COEFFICIENT.CORRELATION pour analyser la corrélation entre le score de satisfaction et la fréquence d'achat, le panier moyen et le montant total. Créer des nuages de points avec courbes de tendance.

**Fonctions/ fonctionnalités requises :** COEFFICIENT.CORRELATION, Nuage de points, Courbe de tendance, DROITEREG

**Résultat attendu :** Trois nuages de points avec coefficients de corrélation et interprétation de la force de la relation.

**Niveau :** Intermédiaire

---

### Exercice 5 : RECHERCHEV — Enrichissement client RFM

**Description :** Ajouter les données de segmentation RFM et de scoring à la table des transactions clients en utilisant RECHERCHEV. Créer une table enrichie avec le segment, le score de fidélité et la probabilité de churn pour chaque transaction.

**Fonctions/ fonctionnalités requises :** RECHERCHEV, Gestion des erreurs (SIERREUR), Concaténation

**Résultat attendu :** Une table de transactions enrichie avec 3 nouvelles colonnes remplies automatiquement.

**Niveau :** Intermédiaire

---

### Exercice 6 : Analyse de la CLV (Customer Lifetime Value)

**Description :** Calculer la CLV par segment RFM en multipliant le panier moyen par la fréquence d'achat annuelle par la durée de vie estimée. Créer un tableau comparatif et un graphique en barres.

**Fonctions/ fonctionnalités requises :** SOMME.SI.ENS, MOYENNE.SI.ENS, Calculs composites

**Résultat attendu :** Un tableau et un graphique montrant la CLV par segment avec classement et interprétation.

**Niveau :** Intermédiaire

---

### Exercice 7 : ROI des campagnes marketing

**Description :** Calculer le ROI détaillé de chaque campagne en tenant compte du budget, du revenu généré, du taux de conversion et du coût par acquisition. Créer un tableau de bord comparatif avec classement.

**Fonctions/ fonctionnalités requises :** Calculs de ROI, Mise en forme conditionnelle, Graphique en barres horizontales

**Résultat attendu :** Un classement des campagnes par ROI avec indicateurs visuels et graphique comparatif.

**Niveau :** Intermédiaire

---

### Exercice 8 : Power Query — Consolidation des données clients

**Description :** Utiliser Power Query pour importer et consolider les 6 tables du domaine clients (transactions, segmentation RFM, scoring, campagnes, satisfaction, retours). Créer les jointures nécessaires et un modèle de données cohérent.

**Fonctions/ fonctionnalités requises :** Power Query, Fusion de requêtes, Ajout de colonnes conditionnelles, Relations

**Résultat attendu :** Un modèle de données avec 6 tables liées, prêt pour l'analyse croisée dans les tableaux croisés dynamiques.

**Niveau :** Avancé

---

### Exercice 9 : Dashboard interactif client 360°

**Description :** Créer un dashboard Excel complet offrant une vue à 360° du client : segment RFM, score de fidélité, historique d'achat, satisfaction, probabilité de churn. Utiliser des segments et la chronologie pour le filtrage.

**Fonctions/ fonctionnalités requises :** Segments, Chronologie, Connexions de segments, Mise en page dashboard

**Résultat attendu :** Un dashboard interactif d'une page avec 6-8 visuels connectés et des segments multi-tables.

**Niveau :** Avancé

---

### Exercice 10 : Modèle de prédiction du churn

**Description :** Construire un modèle de prédiction du churn basé sur les variables RFM et de satisfaction. Utiliser la régression logistique via le complément Solver d'Excel ou une approche par scoring pondéré. Évaluer les performances du modèle avec une matrice de confusion.

**Fonctions/ fonctionnalités requises :** Régression logistique, Solver, Matrice de confusion, Courbe ROC, Indicateurs de performance

**Résultat attendu :** Un modèle prédictif avec un taux de détection > 70% et une matrice de confusion montrant la performance.

**Niveau :** Avancé

---

*Document généré par l'Équipe Data Africa Retail Group — Tous droits réservés*
