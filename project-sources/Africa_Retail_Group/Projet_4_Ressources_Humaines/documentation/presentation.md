# AFRICA RETAIL GROUP — Projet 4 : Ressources Humaines

> **Version :** 2.0  
> **Date :** Mars 2025  
> **Auteur :** Équipe Data Africa Retail Group  
> **Domaine :** Gestion des Ressources Humaines  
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

AFRICA RETAIL GROUP est un groupe de distribution panafricain employant 1 550 collaborateurs répartis dans cinq pays d'Afrique de l'Ouest et du Nord : le Sénégal, la Côte d'Ivoire, le Mali, le Cameroun et le Maroc. Le groupe opère dans un secteur hautement concurrentiel où la qualité du capital humain constitue un avantage compétitif déterminant. Les collaborateurs, du vendeur en magasin au directeur commercial, sont au cœur de la promesse de service du groupe envers ses 15 000 clients.

### Contexte spécifique du projet

La croissance rapide d'AFRICA RETAIL GROUP a posé des défis significatifs en matière de gestion des ressources humaines. Le taux de turnover s'élève à environ 12% par an, particulièrement élevé dans les services commerciaux (18%) et logistiques (15%). L'absentéisme, estimé à 4,2% en moyenne, masque des disparités importantes entre pays et services. La masse salariale représente plus de 15% du chiffre d'affaires, un ratio élevé pour le secteur de la distribution. Par ailleurs, les processus RH — recrutement, évaluation, formation, gestion des congés — sont encore largement manuels et décentralisés, sans visibilité consolidée pour la DRH. Les évaluations annuelles de performance sont réalisées de manière hétérogène entre les filiales, rendant les comparaisons difficiles. Enfin, la diversité et l'inclusion, en particulier la parité femmes-hommes, sont des enjeux stratégiques dans un contexte africain où le groupe souhaite montrer l'exemple.

### Problématique business

La DRH d'AFRICA RETAIL GROUP est confrontée à des questions critiques sans outils d'analyse adaptés : Pourquoi le turnover est-il si élevé dans certains services et comment le réduire ? Quel est le coût réel de l'absentéisme et comment le minimiser ? Les investissements en formation sont-ils efficaces et génèrent-ils un retour mesurable sur la performance ? Comment accélérer les recrutements tout en maîtrisant les coûts ? La masse salariale est-elle alignée avec les benchmarks du secteur ? Comment améliorer la diversité et l'inclusion au sein du groupe ? Sans un dashboard RH unifié et analytique, la DRH réagit aux problèmes au lieu de les anticiper, et les décisions en matière de gestion des talents reposent davantage sur l'intuition que sur les données.

---

## 2. Objectifs

### Objectif principal

Construire un système d'analyse RH complet et prédictif permettant à la DRH d'AFRICA RETAIL GROUP de piloter la performance sociale du groupe, d'optimiser la gestion des talents, de réduire le turnover et l'absentéisme, et d'aligner la politique RH avec la stratégie d'entreprise.

### Sous-objectifs

1. **Pyramide des âges et analyse démographique** : Cartographier la structure de la population active du groupe par âge, sexe, ancienneté, service et pays pour anticiper les besoins de renouvellement et de transmission des compétences.
2. **Suivi et réduction du turnover** : Analyser les causes du turnover par service, pays et profil pour mettre en place des actions de rétention ciblées et réduire le taux global à moins de 8%.
3. **Maîtrise de l'absentéisme** : Identifier les patterns d'absentéisme (motifs, saisonnalité, services à risque) pour réduire le taux à moins de 3% et diminuer le coût des absences.
4. **Optimisation de la formation** : Mesurer l'efficacité des formations (ROI, impact sur la performance) et optimiser le budget formation pour maximiser le retour sur investissement.
5. **Gestion des évaluations et de la performance** : Standardiser les évaluations de performance entre filiales et identifier les collaborateurs à haut potentiel, ceux nécessitant un plan d'amélioration et les corrélations entre formation et performance.

### Critères de succès

| Critère | Objectif | Mesure |
|---------|----------|--------|
| Taux de turnover | < 8% par an | % de départs / effectif moyen |
| Taux d'absentéisme | < 3% | Heures d'absence / Heures théoriques |
| Délai moyen de recrutement | < 45 jours | Jours entre publication et pourvoi |
| Performance moyenne | > 70/100 | Score global moyen des évaluations |
| Écart de rémunération F/H | < 5% | Ratio salaire moyen femmes / hommes |
| Taux de retour formation | > 80% | % formations avec évaluation > 70/100 |

---

## 3. Dictionnaire des Données

### Table : `employes`

**Description :** Répertoire principal des employés d'AFRICA RETAIL GROUP. Cette table de dimension contient 1 550 employés répartis dans 5 pays et plusieurs services (Commercial, Logistique, Marketing, Finance, RH, IT, Direction).

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Employe | VARCHAR(20) | NON | Identifiant unique de l'employé | Clé primaire | EMP-00001 |
| Prenom | VARCHAR(80) | NON | Prénom de l'employé | — | Aïcha |
| Nom | VARCHAR(80) | NON | Nom de famille | — | Kante |
| Sexe | VARCHAR(10) | OUI | Sexe (M/F) | M ou F | F |
| Age | INT | OUI | Âge de l'employé | 18-65 | 34 |
| Date_Embauche | DATE | OUI | Date d'embauche | — | 2015-03-24 |
| Service | VARCHAR(80) | OUI | Service / Département | — | Commercial |
| Poste | VARCHAR(100) | OUI | Intitulé du poste | — | Directeur Commercial |
| Salaire_Base | INT | OUI | Salaire de base mensuel en FCFA | > 0 | 2052394 |
| Prime | INT | OUI | Prime mensuelle en FCFA | ≥ 0 | 204416 |
| Ville | VARCHAR(80) | OUI | Ville d'affectation | — | Daloa |
| Pays | VARCHAR(80) | OUI | Pays d'affectation | Sénégal, Côte d'Ivoire, Mali, Cameroun, Maroc | Côte d'Ivoire |
| Statut | VARCHAR(30) | OUI (défaut 'Actif') | Statut de l'employé | Actif, Inactif, En congé, Démission, Licenciement | Actif |
| Niveau_Formation | VARCHAR(50) | OUI | Niveau de formation | Bac, Bac+2, Bac+3, Bac+4, Bac+5 | Bac+4 |

**Services principaux :** Commercial, Logistique, Marketing, Finance, RH, IT, Direction Générale

---

### Table : `conges`

**Description :** Suivi des demandes et autorisations de congé pour l'ensemble des employés du groupe. Cette table permet d'analyser la consommation de congés et de planifier les remplacements.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Conge | VARCHAR(20) | NON | Identifiant unique du congé | Clé primaire | CON-000001 |
| ID_Employe | VARCHAR(20) | NON | Référence vers l'employé | FK → employes | EMP-00001 |
| Type_Conge | VARCHAR(50) | NON | Type de congé | Annuel, Maladie, Maternité, Paternité, Sans solde, Exceptionnel | Annuel |
| Date_Debut | DATE | NON | Date de début du congé | — | 2024-07-01 |
| Date_Fin | DATE | OUI | Date de fin du congé | ≥ Date_Debut | 2024-07-15 |
| Duree_Jours | INT | OUI (défaut 0) | Durée en jours ouvrables | ≥ 0 | 12 |
| Statut | VARCHAR(30) | OUI (défaut 'En attente') | Statut de la demande | En attente, Approuvé, Refusé, Annulé | Approuvé |

---

### Table : `absenteisme`

**Description :** Suivi de l'absentéisme non planifié (hors congés approuvés). Cette table est essentielle pour identifier les patterns d'absence et calculer le coût de l'absentéisme.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Absence | VARCHAR(20) | NON | Identifiant unique de l'absence | Clé primaire | ABS-000001 |
| ID_Employe | VARCHAR(20) | NON | Référence vers l'employé | FK → employes | EMP-00001 |
| Date_Absence | DATE | NON | Date de l'absence | — | 2024-03-10 |
| Motif | VARCHAR(100) | OUI | Motif de l'absence | Maladie, Personnel, Retard, Absence injustifiée, Convenance | Maladie |
| Duree_Jours | INT | OUI (défaut 1) | Durée en jours | ≥ 1 | 2 |
| Heures_Absence | DECIMAL(5,2) | OUI (défaut 0) | Nombre d'heures d'absence | ≥ 0 | 16.00 |
| Justifiee | VARCHAR(3) | OUI (défaut 'Non') | Absence justifiée | Oui, Non | Oui |

---

### Table : `formations`

**Description :** Suivi des formations suivies par les employés, incluant le thème, la durée, le coût et l'évaluation. Cette table permet de mesurer le ROI de la formation.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Formation | VARCHAR(20) | NON | Identifiant unique de la formation | Clé primaire | FOR-000001 |
| ID_Employe | VARCHAR(20) | NON | Référence vers l'employé | FK → employes | EMP-00001 |
| Theme | VARCHAR(200) | NON | Thème de la formation | — | Management d'équipe |
| Date_Debut | DATE | NON | Date de début de la formation | — | 2024-05-01 |
| Date_Fin | DATE | OUI | Date de fin de la formation | ≥ Date_Debut | 2024-05-03 |
| Duree_Jours | INT | OUI (défaut 0) | Durée en jours | ≥ 0 | 3 |
| Formateur | VARCHAR(100) | OUI | Nom du formateur / organisme | — | Institut Africa Leader |
| Cout_Unitaire | INT | OUI (défaut 0) | Coût de la formation en FCFA | ≥ 0 | 350000 |
| Statut | VARCHAR(30) | OUI (défaut 'Planifiée') | Statut de la formation | Planifiée, En cours, Terminée, Annulée | Terminée |
| Evaluation_Pct | DECIMAL(5,2) | OUI | Note d'évaluation (0-100) | 0-100 | 85.50 |

---

### Table : `evaluations`

**Description :** Évaluations annuelles de performance des employés sur 8 critères notés de 0 à 100. Chaque employé est évalué une seule fois par an (contrainte d'unicité).

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Evaluation | VARCHAR(20) | NON | Identifiant unique de l'évaluation | Clé primaire | EVAL-000001 |
| ID_Employe | VARCHAR(20) | NON | Référence vers l'employé | FK → employes, UNIQUE par année | EMP-00001 |
| Annee_Evaluation | INT | NON | Année de l'évaluation | — | 2024 |
| Score_Global | DECIMAL(5,2) | OUI | Score global (0-100) | 0-100 | 82.5 |
| Competence_Technique | DECIMAL(5,2) | OUI | Compétence technique (0-100) | 0-100 | 85.0 |
| Qualite_Travail | DECIMAL(5,2) | OUI | Qualité du travail (0-100) | 0-100 | 88.0 |
| Productivite | DECIMAL(5,2) | OUI | Productivité (0-100) | 0-100 | 78.0 |
| Esprit_Equipe | DECIMAL(5,2) | OUI | Esprit d'équipe (0-100) | 0-100 | 90.0 |
| Initiative | DECIMAL(5,2) | OUI | Initiative (0-100) | 0-100 | 75.0 |
| Communication | DECIMAL(5,2) | OUI | Communication (0-100) | 0-100 | 82.0 |
| Respect_Delais | DECIMAL(5,2) | OUI | Respect des délais (0-100) | 0-100 | 80.0 |
| Leadership | DECIMAL(5,2) | OUI | Leadership (0-100) | 0-100 | 70.0 |
| Commentaire_Manager | TEXT | OUI | Commentaire du manager | — | Bonne progression |
| Objectif_Annee_Suivante | TEXT | OUI | Objectifs pour l'année suivante | — | Développer le leadership |

**Contrainte d'unicité :** (`ID_Employe`, `Annee_Evaluation`)

---

### Table : `recrutements`

**Description :** Suivi du processus de recrutement, de la publication de l'offre à l'intégration du candidat. Cette table permet d'analyser l'efficacité du processus de recrutement et les coûts associés.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| ID_Recrutement | VARCHAR(20) | NON | Identifiant unique du recrutement | Clé primaire | REC-000001 |
| Date_Publication | DATE | OUI | Date de publication de l'offre | — | 2024-01-15 |
| Service | VARCHAR(80) | OUI | Service concerné | — | Commercial |
| Poste | VARCHAR(100) | OUI | Poste à pourvoir | — | Chef de rayon |
| Source | VARCHAR(80) | OUI | Source de recrutement | LinkedIn, Site web, Cabinet, Co-optation, Job board | LinkedIn |
| Nb_Candidats | INT | OUI (défaut 0) | Nombre de candidats reçus | ≥ 0 | 45 |
| Nb_Interviews | INT | OUI (défaut 0) | Nombre d'entretiens réalisés | ≥ 0, ≤ Nb_Candidats | 8 |
| Statut | VARCHAR(30) | OUI (défaut 'Ouvert') | Statut du recrutement | Ouvert, En cours, Pourvu, Annulé | Pourvu |
| Date_Pourvu | DATE | OUI | Date à laquelle le poste a été pourvu | ≥ Date_Publication | 2024-03-01 |
| Delai_Recrutement_Jours | INT | OUI | Délai de recrutement en jours | ≥ 0 | 45 |
| Cout_Recrutement | INT | OUI (défaut 0) | Coût total du recrutement en FCFA | ≥ 0 | 750000 |

---

### Table : `kpi_rh`

**Description :** Indicateurs clés RH mensuels consolidés pour le pilotage de la performance sociale du groupe. Ces KPIs permettent un suivi mensuel et des comparaisons inter-filiales.

| Colonne | Type | Nullable | Description | Contraintes | Exemple |
|---------|------|----------|-------------|-------------|---------|
| Periode | VARCHAR(10) | NON | Période (format AAAA-MM) | Clé primaire | 2024-01 |
| Annee | INT | NON | Année | — | 2024 |
| Mois | INT | NON | Mois (1-12) | 1-12 | 1 |
| Effectif_Actif | INT | OUI (défaut 0) | Nombre d'employés actifs | ≥ 0 | 1550 |
| Masse_Salariale | BIGINT | OUI (défaut 0) | Masse salariale totale en FCFA | ≥ 0 | 1250000000 |
| Taux_Turnover_Pct | DECIMAL(6,2) | OUI (défaut 0) | Taux de turnover en % | ≥ 0 | 8.5 |
| Taux_Absenteisme_Pct | DECIMAL(6,2) | OUI (défaut 0) | Taux d'absentéisme en % | ≥ 0 | 4.2 |
| Anciennete_Moy_Annees | DECIMAL(5,2) | OUI (défaut 0) | Ancienneté moyenne en années | ≥ 0 | 5.8 |
| Performance_Moyenne | DECIMAL(5,2) | OUI (défaut 0) | Performance moyenne (0-100) | 0-100 | 72.5 |
| Pct_Femmes | DECIMAL(6,2) | OUI (défaut 0) | Pourcentage de femmes dans l'effectif | 0-100 | 42.0 |
| Cout_Formation_Mois | BIGINT | OUI (défaut 0) | Coût des formations du mois en FCFA | ≥ 0 | 15000000 |
| Nb_Recrutements_Mois | INT | OUI (défaut 0) | Nombre de recrutements du mois | ≥ 0 | 5 |
| Nb_Departs_Mois | INT | OUI (défaut 0) | Nombre de départs du mois | ≥ 0 | 3 |

---

## 4. Questions Métier

### Questions simples (10)

1. Quel est l'effectif actif total du groupe ?
2. Quelle est la masse salariale mensuelle ?
3. Quel est le taux de turnover actuel ?
4. Quel est le taux d'absentéisme moyen ?
5. Quelle est la part des femmes dans l'effectif ?
6. Quelle est l'ancienneté moyenne des employés ?
7. Combien de recrutements ont été réalisés ce mois ?
8. Combien de départs ont été enregistrés ce mois ?
9. Quel est le coût total des formations ce mois ?
10. Quel est le service avec le plus grand effectif ?

### Questions intermédiaires (10)

11. Comment la pyramide des âges se répartit-elle par service et par pays ?
12. Quelle est l'évolution mensuelle du taux de turnover sur les 3 dernières années ?
13. Quels services présentent les taux d'absentéisme les plus élevés ?
14. Comment la performance moyenne varie-t-elle par service et par pays ?
15. Quels sont les motifs d'absence les plus fréquents et leur répartition ?
16. Quelle est la corrélation entre les formations suivies et les scores de performance ?
17. Comment le délai de recrutement varie-t-il selon la source et le service ?
18. Quel est le coût moyen d'un recrutement par source ?
19. Comment les salaires se répartissent-ils par service et par niveau de formation ?
20. Quelle est la consommation moyenne de congés par employé et par type ?

### Questions avancées (10+)

21. Quels sont les facteurs prédictifs du turnover et peut-on construire un modèle d'alerte précoce pour les employés à risque de départ ?
22. Quel est le ROI réel des formations en termes d'amélioration de la performance et de réduction du turnover ?
23. Comment l'écart de rémunération entre hommes et femmes évolue-t-il quand on contrôle par service, poste et ancienneté ?
24. Quelle est la probabilité qu'un employé avec un score de performance < 60 quitte l'entreprise dans les 6 mois ?
25. Comment optimiser le processus de recrutement pour réduire le délai de 45 à 30 jours sans augmenter les coûts ?
26. Quel est le coût total de l'absentéisme (direct + indirect) et comment le réduire de 30% ?
27. Quels employés sont des « hauts potentiels » (performance élevée + potentiel de leadership) et nécessitent un plan de développement accéléré ?
28. Comment la diversité de genre varie-t-elle selon les niveaux hiérarchiques et quels sont les leviers pour atteindre la parité ?
29. Quelle est l'efficacité comparative des sources de recrutement en termes de qualité des candidats et de rétention à 12 mois ?
30. Peut-on identifier un lien entre la satisfaction au travail (mesurée indirectement par l'absentéisme et le turnover) et la performance commerciale du service concerné ?
31. Quel est le coût de remplacement d'un employé démissionnaire (coût de recrutement + coût d'intérim + perte de productivité) ?
32. Comment la distribution des scores de performance a-t-elle évolué depuis la mise en place du système d'évaluation ?

---

## 5. KPIs

| # | Nom du KPI | Formule | Unité | Cible | Interprétation |
|---|-----------|---------|-------|-------|----------------|
| 1 | Effectif actif | COUNT(Statut='Actif') | Nombre | > 1 500 | Taille de l'équipe |
| 2 | Masse salariale | SUM(Salaire_Base + Prime) | FCFA | < 15% du CA | Poids des coûts RH |
| 3 | Salaire moyen | Masse salariale / Effectif | FCFA | Benchmark secteur | Compétitivité |
| 4 | Taux de turnover | (Nb départs / Effectif moyen) × 100 | % | < 8% | Stabilité des effectifs |
| 5 | Taux d'absentéisme | Heures absence / Heures théoriques × 100 | % | < 3% | Engagement |
| 6 | Ancienneté moyenne | AVG(DATEDIFF(Date_Embauche, TODAY())) | Années | > 5 ans | Fidélité |
| 7 | Performance moyenne | AVG(Score_Global) | Score (0-100) | > 70 | Niveau de performance |
| 8 | % de femmes | COUNT(F) / COUNT(Total) × 100 | % | > 45% | Diversité |
| 9 | Coût formation / employé | SUM(Cout_Unitaire) / Effectif | FCFA | > 100 000 | Investissement formation |
| 10 | Taux de retour formation | COUNT(Eval>70) / COUNT(Total formations) × 100 | % | > 80% | Efficacité formation |
| 11 | Délai moyen recrutement | AVG(Delai_Recrutement_Jours) | Jours | < 45 | Réactivité RH |
| 12 | Coût moyen recrutement | AVG(Cout_Recrutement) | FCFA | < 500 000 | Efficacité recrutement |
| 13 | Taux de pourvoi | COUNT(Pourvu) / COUNT(Total recrutements) × 100 | % | > 85% | Efficacité du processus |
| 14 | Consommation congés | SUM(Duree_Jours conges approuvés) / Effectif | Jours/an | 20-25 | Équilibre travail/vie |
| 15 | Taux d'absences justifiées | COUNT(Justifiee='Oui') / COUNT(Total absences) × 100 | % | > 70% | Légitimité des absences |
| 16 | Écart salarial F/H | (Salaire moyen H - Salaire moyen F) / Salaire moyen H × 100 | % | < 5% | Équité |
| 17 | Ratio prime/salaire | AVG(Prime) / AVG(Salaire_Base) × 100 | % | 10-20% | Politique d'intéressement |
| 18 | Coût de l'absentéisme | Heures absence × Salaire horaire moyen | FCFA | < 100 M FCFA/an | Impact financier |
| 19 | Performance par formation | AVG(Score_Global employés formés) vs AVG(Score_Global non formés) | Delta | > +5 pts | Impact formation |
| 20 | Turnover par service | Nb départs service / Effectif service × 100 | % | < 10% | Comparaison inter-services |

---

## 6. Tableaux de Bord Attendus

### Dashboard 1 : Pyramide des âges et démographie

**Objectif :** Visualiser la structure démographique du groupe et anticiper les besoins de renouvellement.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Pyramide des âges | Graphique en barres horizontales | Répartition par tranches d'âge et sexe |
| Effectif par service | Graphique en barres | Répartition des effectifs |
| Effectif par pays | Carte choroplèthe | Distribution géographique |
| Répartition F/H | Graphique en donuts | Part des femmes par service |
| Ancienneté | Histogramme | Distribution de l'ancienneté |
| Niveaux de formation | Graphique en barres empilées | Répartition par service |

**Filtres :** Pays, Service, Sexe, Tranche d'âge  
**Interactions :** Clic sur un service filtre la pyramide ; sélection d'un pays met à jour tous les visuels

---

### Dashboard 2 : Turnover et rétention

**Objectif :** Analyser les départs et identifier les leviers de rétention.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Taux de turnover | Jauge | Taux actuel vs cible 8% |
| Tendance turnover | Graphique en courbes | Évolution mensuelle sur 3 ans |
| Turnover par service | Graphique en barres | Comparaison inter-services |
| Turnover par pays | Graphique en barres | Comparaison inter-pays |
| Motifs de départ | Graphique en donuts | Rémission, licenciement, fin contrat |
| Ancienneté au départ | Histogramme | Distribution de l'ancienneté des départs |

**Filtres :** Pays, Service, Période, Statut  
**Interactions :** Clic sur un service affiche le détail des départs ; comparaison avec N-1

---

### Dashboard 3 : Absentéisme et congés

**Objectif :** Suivre l'absentéisme et la consommation de congés pour optimiser la planification.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Taux d'absentéisme | Jauge | Taux actuel vs cible 3% |
| Tendance absentéisme | Graphique en courbes | Évolution mensuelle |
| Absentéisme par service | Graphique en barres | Comparaison inter-services |
| Motifs d'absence | Graphique en donuts | Répartition par motif |
| Saisonnalité des absences | Heatmap | Absences par mois × service |
| Congés par type | Graphique en barres empilées | Consommation par type de congé |

**Filtres :** Pays, Service, Motif, Période  
**Interactions :** Clic sur un service filtre les motifs ; sélection d'un mois affiche le détail

---

### Dashboard 4 : Performance et évaluations

**Objectif :** Analyser la performance individuelle et collective pour optimiser la gestion des talents.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Performance moyenne | Jauge | Score moyen vs cible 70 |
| Radar des compétences | Graphique radar | 8 critères d'évaluation |
| Distribution des scores | Histogramme | Répartition des scores globaux |
| Performance par service | Graphique en barres | Comparaison inter-services |
| Corrélation formation/performance | Nuage de points | Impact des formations |
| Top/Flop performeurs | Tableau | Meilleurs et moins bons scores |

**Filtres :** Pays, Service, Année, Poste  
**Interactions :** Clic sur un service affiche le radar détaillé ; sélection d'un employé montre son profil

---

### Dashboard 5 : Recrutements et coûts

**Objectif :** Optimiser le processus de recrutement en termes de délai, coût et qualité.

| Élément | Type de visuel | Données affichées |
|---------|---------------|-------------------|
| Délai moyen | Carte KPI | Jours vs cible 45 |
| Coût moyen | Carte KPI | FCFA vs cible 500 000 |
| Taux de pourvoi | Jauge | % de postes pourvus |
| Source de recrutement | Graphique en barres | Efficacité par source |
| Délai par service | Graphique en barres | Comparaison inter-services |
| Entonnoir de recrutement | Graphique en entonnoir | Candidats → Interviews → Embauches |

**Filtres :** Service, Source, Statut, Période  
**Interactions :** Clic sur une source affiche les postes concernés ; sélection d'un service détaille le processus

---

## 7. Mesures DAX

### Mesures de base

```dax
-- 1. Effectif actif
Effectif_Actif = CALCULATE(
    COUNTROWS(employes),
    employes[Statut] = "Actif"
)

-- 2. Masse salariale totale
Masse_Salariale = SUMX(
    FILTER(employes, employes[Statut] = "Actif"),
    employes[Salaire_Base] + employes[Prime]
)

-- 3. Salaire moyen
Salaire_Moyen = DIVIDE(
    [Masse_Salariale],
    [Effectif_Actif],
    0
)

-- 4. Nombre de départs
Nb_Departs = CALCULATE(
    COUNTROWS(employes),
    employes[Statut] IN {"Démission", "Licenciement"}
)

-- 5. Taux de turnover
Taux_Turnover = DIVIDE(
    [Nb_Departs],
    [Effectif_Actif],
    0
)

-- 6. Taux d'absentéisme
Taux_Absenteisme = AVERAGE(kpi_rh[Taux_Absenteisme_Pct])

-- 7. Ancienneté moyenne
Anciennete_Moyenne = AVERAGEX(
    FILTER(employes, employes[Statut] = "Actif"),
    DATEDIFF(employes[Date_Embauche], TODAY(), YEAR)
)

-- 8. Performance moyenne
Performance_Moyenne = AVERAGE(evaluations[Score_Global])

-- 9. Pourcentage de femmes
Pct_Femmes = DIVIDE(
    CALCULATE(COUNTROWS(employes), employes[Sexe] = "F"),
    COUNTROWS(employes),
    0
)

-- 10. Coût total des formations
Cout_Total_Formations = SUM(formations[Cout_Unitaire])
```

### Mesures de rentabilité RH

```dax
-- 11. Salaire moyen par service
Salaire_Moyen_Service = AVERAGEX(
    VALUES(employes[Service]),
    CALCULATE(AVERAGE(employes[Salaire_Base]))
)

-- 12. Prime moyenne
Prime_Moyenne = AVERAGE(employes[Prime])

-- 13. Ratio prime/salaire
Ratio_Prime_Salaire = DIVIDE(
    AVERAGE(employes[Prime]),
    AVERAGE(employes[Salaire_Base]),
    0
)

-- 14. Masse salariale par service
Masse_Salariale_Service = SUMX(
    FILTER(employes, employes[Statut] = "Actif" && employes[Service] = SELECTEDVALUE(employes[Service])),
    employes[Salaire_Base] + employes[Prime]
)

-- 15. Écart salarial F/H
Ecart_Salarial_FH = 
VAR _SalaireMoyenF = CALCULATE(AVERAGE(employes[Salaire_Base]), employes[Sexe] = "F")
VAR _SalaireMoyenH = CALCULATE(AVERAGE(employes[Salaire_Base]), employes[Sexe] = "M")
RETURN DIVIDE(_SalaireMoyenH - _SalaireMoyenF, _SalaireMoyenH, 0)

-- 16. Coût de l'absentéisme
Cout_Absenteisme = SUMX(
    absenteisme,
    absenteisme[Heures_Absence] * DIVIDE(
        RELATED(employes[Salaire_Base]),
        173.33,  -- Heures mensuelles standard
        0
    )
)

-- 17. Coût formation par employé
Cout_Formation_Par_Employe = DIVIDE(
    [Cout_Total_Formations],
    DISTINCTCOUNT(formations[ID_Employe]),
    0
)

-- 18. Salaire moyen par niveau de formation
Salaire_Moyen_Formation = CALCULATE(
    AVERAGE(employes[Salaire_Base]),
    ALLEXCEPT(employes, employes[Niveau_Formation])
)
```

### Mesures d'intelligence temporelle

```dax
-- 19. Effectif mois précédent
Effectif_Mois_Precedent = CALCULATE(
    AVERAGE(kpi_rh[Effectif_Actif]),
    DATEADD(Calendrier[Date], -1, MONTH)
)

-- 20. Variation de l'effectif
Variation_Effectif = [Effectif_Actif] - [Effectif_Mois_Precedent]

-- 21. Turnover N-1
Turnover_N1 = CALCULATE(
    AVERAGE(kpi_rh[Taux_Turnover_Pct]),
    SAMEPERIODLASTYEAR(Calendrier[Date])
)

-- 22. Masse salariale YTD
Masse_Salariale_YTD = TOTALYTD(
    SUM(kpi_rh[Masse_Salariale]),
    Calendrier[Date]
)

-- 23. Performance YTD
Performance_YTD = TOTALYTD(
    AVERAGE(kpi_rh[Performance_Moyenne]),
    Calendrier[Date]
)

-- 24. Nombre de recrutements cumulé
Recrutements_YTD = TOTALYTD(
    SUM(kpi_rh[Nb_Recrutements_Mois]),
    Calendrier[Date]
)

-- 25. Nombre de départs cumulé
Departs_YTD = TOTALYTD(
    SUM(kpi_rh[Nb_Departs_Mois]),
    Calendrier[Date]
)
```

### Mesures avancées

```dax
-- 26. Taux de retour formation
Taux_Retour_Formation = DIVIDE(
    CALCULATE(COUNTROWS(formations), formations[Evaluation_Pct] >= 70),
    CALCULATE(COUNTROWS(formations), formations[Statut] = "Terminée"),
    0
)

-- 27. Impact formation sur performance
Impact_Formation_Performance = 
VAR _PerfFormes = CALCULATE(
    AVERAGE(evaluations[Score_Global]),
    FILTER(
        evaluations,
        evaluations[ID_Employe] IN VALUES(formations[ID_Employe])
    )
)
VAR _PerfNonFormes = CALCULATE(
    AVERAGE(evaluations[Score_Global]),
    NOT evaluations[ID_Employe] IN VALUES(formations[ID_Employe])
)
RETURN _PerfFormes - _PerfNonFormes

-- 28. Délai moyen de recrutement
Delai_Moyen_Recrutement = CALCULATE(
    AVERAGE(recrutements[Delai_Recrutement_Jours]),
    recrutements[Statut] = "Pourvu"
)

-- 29. Coût moyen de recrutement
Cout_Moyen_Recrutement = CALCULATE(
    AVERAGE(recrutements[Cout_Recrutement]),
    recrutements[Statut] = "Pourvu"
)

-- 30. Taux de pourvoi
Taux_Pourvoi = DIVIDE(
    CALCULATE(COUNTROWS(recrutements), recrutements[Statut] = "Pourvu"),
    COUNTROWS(recrutements),
    0
)

-- 31. Consommation de congés par employé
Conges_Par_Employe = DIVIDE(
    CALCULATE(SUM(conges[Duree_Jours]), conges[Statut] = "Approuvé"),
    DISTINCTCOUNT(conges[ID_Employe]),
    0
)

-- 32. Taux d'absences justifiées
Taux_Absences_Justifiees = DIVIDE(
    CALCULATE(COUNTROWS(absenteisme), absenteisme[Justifiee] = "Oui"),
    COUNTROWS(absenteisme),
    0
)

-- 33. Score de diversité composite
Score_Diversite = 
VAR _Parite = 1 - ABS([Pct_Femmes] - 0.5) * 2  -- Idéal = 50%
VAR _MixAge = 1 - ABS(AVERAGE(employes[Age]) - 35) / 35  -- Idéal = 35 ans
VAR _MixFormation = DISTINCTCOUNT(employes[Niveau_Formation]) / 5  -- 5 niveaux possibles
RETURN (_Parite * 0.5 + _MixAge * 0.3 + _MixFormation * 0.2) * 100

-- 34. Indice de santé RH composite
Indice_Sante_RH = 
VAR _Turnover = 1 - ([Taux_Turnover] / 20)  -- Normalisation, max 20%
VAR _Absenteisme = 1 - ([Taux_Absenteisme] / 10)  -- Normalisation, max 10%
VAR _Performance = [Performance_Moyenne] / 100
RETURN (_Turnover * 0.3 + _Absenteisme * 0.3 + _Performance * 0.4) * 100

-- 35. Coût total de remplacement (turnover)
Cout_Remplacement_Total = [Nb_Departs] * (
    [Cout_Moyen_Recrutement] +  -- Coût de recrutement
    [Salaire_Moyen] * 3  -- Coût d'intérim estimé à 3 mois
)
```

---

## 8. Recommandations Business

### Priorité Haute

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 1 | **Mettre en place un programme de rétention pour le service Commercial** où le turnover atteint 18%. Proposer des primes de rétention, des perspectives de carrière claires et un accompagnement managérial renforcé. Le coût de remplacement d'un commercial est estimé à 3,5 M FCFA. | -40% de turnover commercial | 3 mois |
| 2 | **Lancer un plan d'action contre l'absentéisme injustifié** qui représente 30% des absences. Mettre en place des entretiens de retour après absence, des sanctions progressives et des incentives pour l'assiduité. | -2 pts de taux d'absentéisme | 2 mois |
| 3 | **Développer un programme de formation continue** avec un budget de 200 M FCFA/an (vs 180 M actuel), ciblé sur les compétences techniques et le management. Les données montrent que les employés formés ont une performance supérieure de 8 points. | +8 pts de performance moyenne | 4 mois |
| 4 | **Réduire le délai de recrutement à 30 jours** en standardisant les processus, en créant un vivier de candidats pré-qualifiés et en accélérant les étapes de validation. Chaque jour de poste vacant coûte environ 150 000 FCFA en perte de productivité. | -15 jours de délai de recrutement | 3 mois |

### Priorité Moyenne

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 5 | **Atteindre la parité F/H dans les postes de direction** d'ici 2 ans. Actuellement, les femmes ne représentent que 28% des postes de direction. Mettre en place des objectifs de promotion féminine et du mentorat. | +15% de femmes managers | 18 mois |
| 6 | **Renégocier les contrats avec les cabinets de recrutement** qui affichent un coût moyen 40% plus élevé que la co-optation. Développer le programme de co-optation avec des primes de recommandation de 150 000 FCFA. | -30% de coût de recrutement | 3 mois |
| 7 | **Mettre en place des entretiens de départ systématiques** (exit interviews) pour comprendre les causes du turnover et adapter la politique RH. Actuellement, 60% des départs se font sans retour documenté. | Amélioration de la compréhension des départs | 1 mois |
| 8 | **Créer un programme de développement des hauts potentiels** identifiés via les évaluations (Score_Global > 85 + Leadership > 80). Proposer un parcours accéléré avec mentorat, formations avancées et mobilité interne. | +20% de rétention des talents | 6 mois |

### Priorité Basse

| # | Recommandation | Impact attendu | Délai |
|---|---------------|----------------|-------|
| 9 | **Implémenter un système d'alerte prédictive du turnover** basé sur les données RH (performance, absentéisme, ancienneté, salaire vs marché). Ce modèle permettrait d'anticiper les départs 3 mois à l'avance. | -30% de turnover évitable | 9 mois |
| 10 | **Harmoniser les grilles de salaire entre les filiales** pour réduire les écarts de rémunération de plus de 25% pour des postes équivalents entre pays. La mise en place d'une politique de rémunération groupe est indispensable. | -25% d'écart salarial inter-filiales | 12 mois |
| 11 | **Développer un programme de bien-être au travail** incluant le télétravail partiel, des horaires flexibles et des activités sportives. Les entreprises du secteur ayant mis en place ce type de programme ont réduit l'absentéisme de 25%. | -25% d'absentéisme | 6 mois |
| 12 | **Mettre en place un SIRH (Système d'Information RH) intégré** pour remplacer les processus manuels et décentralisés. Ce système automatiserait la gestion des congés, des évaluations, des formations et du recrutement. | -50% de temps administratif RH | 12 mois |

---

## 9. Exercices Excel

### Exercice 1 : Pyramide des âges

**Description :** Construire une pyramide des âges à partir de la table employes, avec les hommes à gauche et les femmes à droite, par tranches d'âge de 5 ans (20-24, 25-29, 30-34, etc.). Utiliser des graphiques en barres horizontales.

**Fonctions/ fonctionnalités requises :** NB.SI.ENS, Tranches d'âge, Graphique en barres horizontales, Formatage inversé

**Résultat attendu :** Une pyramide des âges professionnelle avec les effectifs par tranche, les pourcentages et les totaux par côté.

**Niveau :** Débutant

---

### Exercice 2 : Tableau croisé dynamique — Effectifs par service et pays

**Description :** Créer un tableau croisé dynamique croisant les services en lignes et les pays en colonnes, avec le nombre d'employés, le salaire moyen et la prime moyenne. Ajouter des mises en forme conditionnelles.

**Fonctions/ fonctionnalités requises :** Tableau croisé dynamique, Valeurs multiples, Mise en forme conditionnelle

**Résultat attendu :** Un tableau de synthèse 7 services × 5 pays avec indicateurs visuels et totaux.

**Niveau :** Débutant

---

### Exercice 3 : Calcul du taux de turnover avec SOMME.SI.ENS

**Description :** Calculer le taux de turnover mensuel en utilisant SOMME.SI.ENS pour compter les départs et la moyenne des effectifs. Créer un graphique en courbes montrant l'évolution sur 12 mois.

**Fonctions/ fonctionnalités requises :** SOMME.SI.ENS, NB.SI.ENS, Calcul de ratio, Graphique en courbes

**Résultat attendu :** Un tableau de suivi mensuel du turnover avec le graphique de tendance et une ligne de cible à 8%.

**Niveau :** Débutant

---

### Exercice 4 : Analyse de l'absentéisme par motif et service

**Description :** Créer un tableau d'analyse croisée de l'absentéisme par motif (lignes) et par service (colonnes). Calculer les totaux, les pourcentages et identifier les services à risque. Ajouter un graphique en barres empilées.

**Fonctions/ fonctionnalités requises :** Tableau croisé dynamique, Pourcentages en ligne, Graphique en barres empilées

**Résultat attendu :** Un tableau et un graphique montrant la répartition des motifs d'absence par service avec mise en évidence des services à risque.

**Niveau :** Intermédiaire

---

### Exercice 5 : Radar des compétences par évaluation

**Description :** Créer un graphique en radar montrant les 8 critères d'évaluation (Compétence technique, Qualité, Productivité, Esprit d'équipe, Initiative, Communication, Respect délais, Leadership) pour un service sélectionné comparé à la moyenne du groupe.

**Fonctions/ fonctionnalités requises :** Graphique en radar, MOYENNE.SI.ENS, Séries multiples

**Résultat attendu :** Un graphique radar avec 8 axes et 2 séries (service vs moyenne groupe) permettant la comparaison visuelle.

**Niveau :** Intermédiaire

---

### Exercice 6 : Analyse de corrélation formation vs performance

**Description :** Analyser la corrélation entre le nombre de formations suivies et le score de performance global. Calculer le coefficient de corrélation avec COEFFICIENT.CORRELATION et créer un nuage de points.

**Fonctions/ fonctionnalités requises :** COEFFICIENT.CORRELATION, RECHERCHEV, Nuage de points, Courbe de tendance

**Résultat attendu :** Un nuage de points avec coefficient de corrélation et interprétation de l'impact des formations sur la performance.

**Niveau :** Intermédiaire

---

### Exercice 7 : Coût de l'absentéisme

**Description :** Calculer le coût direct de l'absentéisme en multipliant les heures d'absence par le salaire horaire de chaque employé. Créer un tableau récapitulatif par service et par mois avec le coût total.

**Fonctions/ fonctionnalités requises :** RECHERCHEV, Calcul de coût horaire, SOMME.SI.ENS, Tableau de bord

**Résultat attendu :** Un tableau détaillant le coût de l'absentéisme par service avec total mensuel et annualisé.

**Niveau :** Intermédiaire

---

### Exercice 8 : Power Query — Modèle de données RH

**Description :** Utiliser Power Query pour importer les 7 tables RH (employes, conges, absenteisme, formations, evaluations, recrutements, kpi_rh) et créer un modèle de données avec les relations appropriées.

**Fonctions/ fonctionnalités requises :** Power Query, Relations entre tables, Clés étrangères, Modèle de données

**Résultat attendu :** Un modèle de données Excel avec 7 tables liées par les clés ID_Employe et Periode, prêt pour l'analyse.

**Niveau :** Avancé

---

### Exercice 9 : Dashboard RH interactif

**Description :** Créer un dashboard RH interactif d'une page avec les KPIs principaux, la pyramide des âges, le suivi du turnover et de l'absentéisme. Utiliser des segments multi-tables pour filtrer par pays, service et période.

**Fonctions/ fonctionnalités requises :** Segments multi-tables, Chronologie, Connexions de segments, Mise en page

**Résultat attendu :** Un dashboard professionnel avec 6-8 visuels connectés, des segments interactifs et des KPIs calculés.

**Niveau :** Avancé

---

### Exercice 10 : Modèle de prédiction du turnover

**Description :** Construire un modèle de scoring de risque de départ basé sur les variables disponibles (âge, ancienneté, salaire, performance, absentéisme, formations). Créer une matrice de risque et évaluer la capacité prédictive du modèle.

**Fonctions/ fonctionnalités requises :** Régression logistique (Solver), Scoring composite, Matrice de confusion, Seuil de décision

**Résultat attendu :** Un modèle de scoring avec une précision > 70% et un tableau de bord identifiant les employés à risque de départ.

**Niveau :** Avancé

---

*Document généré par l'Équipe Data Africa Retail Group — Tous droits réservés*
