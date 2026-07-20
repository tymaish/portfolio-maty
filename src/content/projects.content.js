/* === CONTENU MODIFIABLE ===
   5 projets construits autour d'une même entreprise fictive cohérente, AFRICA RETAIL GROUP
   (groupe de distribution panafricain), pour donner au portfolio une dimension proche
   d'une véritable mission en entreprise. Sources complètes (SQL, Python, Excel, données,
   documentation) dans project-sources/Africa_Retail_Group/ à la racine du repo. */
import { withBase } from '@/lib/paths';

const REPO_TREE = 'https://github.com/tymaish/portfolio-maty/tree/main/project-sources/Africa_Retail_Group';

/** @type {import('../lib/projectSchema').Project[]} */
export const projects = [
  {
    slug: 'analyse-des-ventes',
    title: 'Analyse des ventes',
    status: 'published',
    category: 'Ventes',
    summary: "Performance commerciale d'un groupe de distribution panafricain sur 3 ans et 5 pays : CA, marges, remises et performance des commerciaux.",
    tools: ['SQL', 'Python', 'Excel', 'Power BI'],
    coverImage: withBase('/projects/charts/analyse-des-ventes/ca_mensuel.png'),
    coverImageAlt: "Évolution du chiffre d'affaires mensuel 2023-2025",

    contexte:
      "AFRICA RETAIL GROUP est un groupe de grande distribution opérant dans 5 pays d'Afrique de l'Ouest et du Nord (Sénégal, Côte d'Ivoire, Mali, Cameroun, Maroc), à travers plus de 120 points de vente et une plateforme e-commerce, pour un CA consolidé dépassant 8 milliards de FCFA. Face à une croissance rapide mais irrégulière selon les marchés, la direction commerciale dispose de rapports mensuels basiques mais ne peut pas analyser en profondeur la rentabilité par produit, l'efficacité des canaux de distribution ou la performance individuelle des commerciaux.",
    problematique:
      "Quelle est la rentabilité réelle par catégorie de produits et par pays ? Quels canaux génèrent les marges les plus élevées ? Comment optimiser la politique de remises sans éroder la rentabilité ? Quels commerciaux sous-performent ? Sans réponses data-driven, le groupe risque des décisions commerciales sous-optimales face à une concurrence de plus en plus agressive.",
    objectif:
      "Construire un système d'analyse des ventes complet permettant de piloter la performance commerciale en temps réel : suivi du CA par pays/catégorie/canal, analyse de la rentabilité, évaluation de la performance des commerciaux, optimisation des remises et détection de la saisonnalité.",
    dataset:
      "55 000 lignes de ventes (2023-2025), 303 produits (5 catégories), 15 000 clients et 450 commerciaux, répartis sur 5 pays et 3 canaux de vente (Magasin, E-commerce, Grossiste).",
    nettoyageDonnees:
      "Chargement des CSV en UTF-8, conversion des dates et types numériques, vérification de l'intégrité référentielle entre ventes/clients/produits/commerciaux, contrôle des valeurs de remise (0-100%) et recalcul du montant total (quantité × prix après remise) pour fiabiliser l'analyse.",
    analyse:
      "Étude du CA par mois, pays, catégorie et canal ; identification du top 10 produits et clients par CA ; analyse de la moyenne mobile pour dégager la tendance de fond ; impact des remises sur la marge ; répartition des ventes par segment client ; matrice de corrélation entre les variables numériques.",

    dashboardEmbedUrl: withBase('/projects/dashboards/analyse-des-ventes.html'),

    kpis: [
      "Chiffre d'affaires total et mensuel (objectif > 8 Mrd FCFA/an)",
      'Marge brute totale et taux de marge (> 30%)',
      'Panier moyen et prix moyen par vente',
      'Taux de remise moyen par canal (< 10%)',
      'CA par commercial et par pays',
      "Part de l'e-commerce dans le CA total (> 25%)",
    ],
    recommandations: [
      'Plafonner les remises à 15% pour préserver la marge nette (+3 pts de marge estimés)',
      "Renforcer la présence e-commerce au Maroc et au Cameroun, sous-représentée malgré un fort potentiel",
      'Mettre en place un programme de fidélisation pour le top 100 clients (>20% du CA)',
      "Développer la catégorie Électronique, la plus rentable (42% de marge) mais sous-exploitée (12% du CA)",
      "Réallouer les commerciaux sous-performants vers les régions à fort potentiel",
    ],
    impactBusiness:
      "En ciblant une politique de remise plus disciplinée et un rééquilibrage du mix produit/canal, les recommandations visent un gain de marge nette de l'ordre de 3 points et une croissance du CA digital de 15% en 6 mois, sans investissement lourd.",
    outilsUtilises: ['SQL (schéma, vues, procédures, requêtes 3 niveaux)', 'Python (pandas, matplotlib)', 'Excel (TCD, Power Query)', 'Power BI / DAX'],
    competencesMobilisees: [
      'SQL débutant à avancé (CTE, Window Functions, LAG/LEAD)',
      'Analyse exploratoire de données (EDA) avec Python',
      'Mesures DAX (moyennes mobiles, YoY, Pareto)',
      'Data storytelling et recommandations business',
    ],
    galerie: [
      { src: withBase('/projects/charts/analyse-des-ventes/ca_categorie.png'), alt: 'Chiffre d\'affaires par catégorie de produits' },
      { src: withBase('/projects/charts/analyse-des-ventes/ca_pays.png'), alt: "Chiffre d'affaires par pays" },
      { src: withBase('/projects/charts/analyse-des-ventes/top10_produits.png'), alt: "Top 10 des produits par chiffre d'affaires" },
      { src: withBase('/projects/charts/analyse-des-ventes/ventes_segment.png'), alt: 'Ventes par segment client' },
    ],
    githubUrl: `${REPO_TREE}/Projet_1_Analyse_Ventes`,
    downloadUrl: withBase('/projects/downloads/analyse-des-ventes.zip'),
  },

  {
    slug: 'dashboard-financier',
    title: 'Dashboard financier',
    status: 'published',
    category: 'Finance',
    summary: "Pilotage financier consolidé (P&L, trésorerie, budget, ratios) selon le référentiel comptable OHADA pour 5 filiales.",
    tools: ['SQL', 'Python', 'Excel', 'Power BI'],
    coverImage: withBase('/projects/charts/dashboard-financier/tendance_pl.png'),
    coverImageAlt: 'Tendance du compte de résultat mensuel',

    contexte:
      "La direction financière d'AFRICA RETAIL GROUP, basée à Dakar, supervise les opérations comptables de 5 filiales, chacune avec ses spécificités réglementaires. La clôture mensuelle prend en moyenne 15 jours ouvrés et la consolidation repose sur des manipulations manuelles dans des fichiers Excel disparates, sans vision en temps réel de la santé financière du groupe.",
    problematique:
      "Comment consolider rapidement les états financiers des 5 filiales ? Comment surveiller la trésorerie en temps réel pour éviter les tensions de liquidité ? Comment analyser les écarts budgétaires de façon proactive plutôt que réactive ? Sans dashboard intégré, la direction décide avec une visibilité partielle et retardée.",
    objectif:
      "Déployer un dashboard financier interactif et unifié pour piloter en temps réel la performance financière du groupe : compte de résultat drill-down, suivi de trésorerie, analyse budget vs réalisé, et suivi des ratios financiers clés.",
    dataset:
      "20 030 écritures comptables sur le plan comptable OHADA (72 comptes), plus balance, budgets annuels, trésorerie mensuelle, résultats mensuels et ratios financiers calculés — devise FCFA.",
    nettoyageDonnees:
      "Contrôle de la balance (débit = crédit par écriture), rapprochement entre journal, balance et résultats mensuels, vérification de la cohérence budget/réalisé par poste, et recalcul des ratios (marge, EBITDA, liquidité, endettement) à partir des données brutes plutôt que des valeurs pré-calculées.",
    analyse:
      "Décomposition du compte de résultat (waterfall) sur 3 exercices, suivi de la marge EBITDA mois par mois, analyse budget vs réalisé, tendance de trésorerie et structure des coûts, complétées par un radar des ratios financiers clés comparés aux cibles.",

    dashboardEmbedUrl: withBase('/projects/dashboards/dashboard-financier.html'),

    kpis: [
      "Chiffre d'affaires et EBITDA (cible EBITDA > 10% du CA)",
      'Résultat net et taux de marge nette (> 5%)',
      'Solde et flux net de trésorerie',
      'Ratio de liquidité (> 1,2) et ratio d\'endettement (< 0,8)',
      'ROE (> 15%) et rotation des stocks (< 60 jours)',
      'Écarts budget vs réalisé (ventes, EBITDA)',
    ],
    recommandations: [
      "Réduire les charges opérationnelles de 10% via renégociation fournisseurs (+1,8 pt d'EBITDA)",
      'Plafonner les délais clients à 30 jours avec relances automatisées (+200 M FCFA de BFR)',
      "Mettre en place un plan de trésorerie glissante à 13 semaines pour anticiper les tensions de liquidité",
      "Renégocier la dette bancaire pour réduire les charges financières de 15%",
      'Automatiser la clôture mensuelle pour passer de 15 à 5 jours ouvrés',
    ],
    impactBusiness:
      "Les actions prioritaires ciblent un gain de 1,8 point de taux d'EBITDA et l'élimination des risques de tension de trésorerie grâce à un plan glissant à 13 semaines, sans attendre les clôtures mensuelles pour détecter les dérives.",
    outilsUtilises: ['SQL (comptabilité OHADA)', 'Python (pandas, matplotlib)', 'Excel (modèle financier)', 'Power BI / DAX'],
    competencesMobilisees: [
      'Comptabilité générale et normes OHADA',
      'Analyse de ratios financiers et P&L',
      'Modélisation DAX (intelligence temporelle, YTD, YoY)',
      'Construction de waterfall charts et scorecards financiers',
    ],
    galerie: [
      { src: withBase('/projects/charts/dashboard-financier/marge_ebitda.png'), alt: 'Tendance de la marge EBITDA mensuelle' },
      { src: withBase('/projects/charts/dashboard-financier/ratios_radar.png'), alt: 'Radar des ratios financiers' },
      { src: withBase('/projects/charts/dashboard-financier/waterfall_pl_2025.png'), alt: 'Waterfall du compte de résultat 2025' },
      { src: withBase('/projects/charts/dashboard-financier/tresorerie_tendance.png'), alt: 'Tendance de la trésorerie' },
    ],
    githubUrl: `${REPO_TREE}/Projet_2_Dashboard_Finance`,
    downloadUrl: withBase('/projects/downloads/dashboard-financier.zip'),
  },

  {
    slug: 'analyse-clients',
    title: 'Analyse clients',
    status: 'published',
    category: 'Client',
    summary: 'Segmentation RFM, scoring de fidélité et analyse du churn sur 15 000 clients pour prioriser rétention et campagnes marketing.',
    tools: ['SQL', 'Python', 'Excel', 'Power BI'],
    coverImage: withBase('/projects/charts/analyse-clients/segments_rfm.png'),
    coverImageAlt: 'Répartition des clients par segment RFM',

    contexte:
      "Le service marketing d'AFRICA RETAIL GROUP dispose de données clients riches (achats, satisfaction, campagnes, retours) mais exploitées de façon fragmentée. La segmentation actuelle (Premium/Standard/Basique) ne reflète pas la diversité réelle des comportements d'achat, et le taux de churn est estimé à plus de 25% par an sans moyen d'identifier les clients à risque en amont.",
    problematique:
      "Comment identifier et fidéliser les clients les plus rentables ? Comment prédire le churn avant qu'il ne survienne ? Comment personnaliser les campagnes marketing pour maximiser le ROI, alors que les campagnes actuelles, non ciblées, plafonnent à 6% de conversion et un NPS stagnant autour de 35 ?",
    objectif:
      "Mettre en place une segmentation RFM (Récence, Fréquence, Montant) multi-niveaux, un scoring de fidélité et de risque de churn par client, et une mesure du ROI par campagne pour piloter la relation client de façon prédictive plutôt que descriptive.",
    dataset:
      "100 000 transactions clients, segmentation RFM et scoring pré-calculés, enquêtes de satisfaction (NPS), campagnes marketing et retours produits, sur une base de 15 000 clients actifs.",
    nettoyageDonnees:
      "Contrôle de cohérence entre transactions et clients, gestion des scores manquants (nouveaux clients sans historique suffisant), normalisation des échelles de satisfaction, et vérification des taux de conversion/ROI calculés par campagne avant agrégation.",
    analyse:
      "Cartographie des 8 segments RFM (Champions, Fidèles, À risque, Perdus...), valeur vie client (CLV) par segment, distribution de la fréquence d'achat, tendance du NPS, ROI comparé des campagnes par canal, et corrélations entre les dimensions de satisfaction.",

    dashboardEmbedUrl: withBase('/projects/dashboards/analyse-clients.html'),

    kpis: [
      'Taux de churn (cible < 15% par an)',
      'NPS (cible > 50)',
      'ROI moyen des campagnes marketing (cible > 200%)',
      'Taux de conversion des campagnes (cible > 10%)',
      'Taux de retour produits (cible < 5%)',
      'Valeur vie client (CLV) moyenne par segment',
    ],
    recommandations: [
      'Programme de rétention ciblé pour les "Clients À Risque" (20% de la base) : -40% de churn attendu sur ce segment',
      'Campagnes marketing personnalisées par segment RFM plutôt que génériques (+50% de conversion attendue)',
      "Améliorer le service client (score actuel sous la cible de 8/10), chaque point gagné générant +15% de CA associé",
      'Système d\'alerte churn prédictive dès qu\'un client dépasse 40% de probabilité de départ',
      'Réallouer 30% du budget SMS vers Email/Réseaux sociaux, au ROI 3x supérieur',
    ],
    impactBusiness:
      "En priorisant la rétention des clients à risque et la personnalisation des campagnes par segment, l'objectif est de réduire le churn global d'environ 30% et d'améliorer sensiblement le ROI marketing sans augmenter le budget global.",
    outilsUtilises: ['SQL (Window Functions, segmentation)', 'Python (pandas, matplotlib)', 'Excel', 'Power BI / DAX'],
    competencesMobilisees: [
      'Segmentation RFM et scoring client',
      'Analyse de la valeur vie client (CLV) et du churn',
      'Mesure de ROI marketing par canal et campagne',
      'Data storytelling orienté relation client (CRM)',
    ],
    galerie: [
      { src: withBase('/projects/charts/analyse-clients/clv_segment.png'), alt: 'Valeur vie client par segment' },
      { src: withBase('/projects/charts/analyse-clients/nps_tendance.png'), alt: 'Tendance du Net Promoter Score' },
      { src: withBase('/projects/charts/analyse-clients/churn_distribution.png'), alt: 'Distribution du taux de churn' },
      { src: withBase('/projects/charts/analyse-clients/roi_campagnes.png'), alt: 'ROI comparé des campagnes marketing' },
    ],
    githubUrl: `${REPO_TREE}/Projet_3_Analyse_Clients`,
    downloadUrl: withBase('/projects/downloads/analyse-clients.zip'),
  },

  {
    slug: 'tableau-de-bord-rh',
    title: 'Tableau de bord RH',
    status: 'published',
    category: 'RH',
    summary: "Pilotage social d'un groupe de 2 050 employés : turnover, absentéisme, formation, diversité et performance.",
    tools: ['SQL', 'Python', 'Excel', 'Power BI'],
    coverImage: withBase('/projects/charts/tableau-de-bord-rh/effectifs_departement.png'),
    coverImageAlt: 'Répartition des effectifs par département',

    contexte:
      "AFRICA RETAIL GROUP emploie 1 550+ collaborateurs dans 5 pays. Le turnover s'élève à environ 12% par an (18% dans le commercial), l'absentéisme moyen à 4,2% avec de fortes disparités, et la masse salariale représente plus de 15% du CA. Les processus RH (recrutement, évaluation, formation, congés) restent largement manuels et décentralisés, sans visibilité consolidée pour la DRH.",
    problematique:
      "Pourquoi le turnover est-il si élevé dans certains services et comment le réduire ? Quel est le coût réel de l'absentéisme ? Les investissements en formation sont-ils efficaces ? Comment améliorer la diversité et l'inclusion, notamment la parité femmes-hommes dans les postes de direction (28% actuellement) ?",
    objectif:
      "Construire un système d'analyse RH complet pour piloter la performance sociale du groupe : cartographie démographique, suivi du turnover et de l'absentéisme, mesure du ROI formation, et standardisation des évaluations de performance entre filiales.",
    dataset:
      "2 050 employés, 8 216 congés, 9 919 absences, ainsi que formations, évaluations de performance et recrutements sur plusieurs années, répartis par pays, service et poste.",
    nettoyageDonnees:
      "Recoupement employés actifs/inactifs, calcul de l'ancienneté et de l'âge à partir des dates d'embauche/naissance, contrôle des doublons de congés, et normalisation des scores d'évaluation (échelle commune) avant comparaison inter-filiales.",
    analyse:
      "Pyramide des âges et diversité de genre, tendance du turnover et de l'absentéisme par service/pays, coût et délai de recrutement, effet de la formation sur la performance, et répartition des salaires par département.",

    dashboardEmbedUrl: withBase('/projects/dashboards/tableau-de-bord-rh.html'),

    kpis: [
      'Taux de turnover (cible < 8% par an)',
      "Taux d'absentéisme (cible < 3%)",
      'Délai moyen de recrutement (cible < 45 jours)',
      'Performance moyenne (cible > 70/100)',
      'Écart de rémunération femmes/hommes (cible < 5%)',
      'Taux de retour formation (cible > 80%)',
    ],
    recommandations: [
      'Programme de rétention pour le service Commercial (turnover à 18%) : -40% de turnover attendu',
      "Plan d'action contre l'absentéisme injustifié (30% des absences) : -2 pts d'absentéisme attendus",
      "Développer la formation continue (budget +20 M FCFA/an) : les employés formés affichent +8 pts de performance",
      'Réduire le délai de recrutement à 30 jours (chaque jour de poste vacant coûte ~150 000 FCFA)',
      'Atteindre la parité F/H dans les postes de direction (28% actuellement) d\'ici 2 ans',
    ],
    impactBusiness:
      "En ciblant le turnover commercial et l'absentéisme injustifié, les deux leviers les plus coûteux identifiés, le groupe vise une réduction significative des coûts de remplacement et de perte de productivité, tout en renforçant la performance via la formation.",
    outilsUtilises: ['SQL', 'Python (pandas, matplotlib)', 'Excel', 'Power BI / DAX'],
    competencesMobilisees: [
      'Indicateurs RH (turnover, absentéisme, masse salariale)',
      'Analyse démographique et diversité',
      'Mesure de ROI formation',
      'Reporting RH multi-filiales',
    ],
    galerie: [
      { src: withBase('/projects/charts/tableau-de-bord-rh/turnover_tendance.png'), alt: 'Tendance du taux de turnover' },
      { src: withBase('/projects/charts/tableau-de-bord-rh/pyramide_ages.png'), alt: 'Pyramide des âges des employés' },
      { src: withBase('/projects/charts/tableau-de-bord-rh/absenteisme_tendance.png'), alt: "Tendance du taux d'absentéisme" },
      { src: withBase('/projects/charts/tableau-de-bord-rh/diversite_genre.png'), alt: 'Diversité de genre par service' },
    ],
    githubUrl: `${REPO_TREE}/Projet_4_Ressources_Humaines`,
    downloadUrl: withBase('/projects/downloads/tableau-de-bord-rh.zip'),
  },

  {
    slug: 'dashboard-executif',
    title: 'Dashboard exécutif',
    status: 'published',
    category: 'Exécutif',
    summary: "Vue consolidée à 360° pour le COMEX : synthèse des 4 domaines (ventes, finance, clients, RH) en un seul tableau de bord.",
    tools: ['SQL', 'Python', 'Excel', 'Power BI'],
    coverImage: withBase('/projects/charts/dashboard-executif/scorecard_executif.png'),
    coverImageAlt: 'Scorecard exécutif consolidé',

    contexte:
      "Le COMEX d'AFRICA RETAIL GROUP dispose de rapports par domaine (ventes, finance, clients, RH) mais d'aucune vue consolidée. Les réunions hebdomadaires nécessitent une compilation manuelle de données disparates, avec 3 à 5 jours de délai de production, ce qui retarde la détection des signaux faibles et fragilise la prise de décision stratégique.",
    problematique:
      "Le groupe est-il en trajectoire positive vers ses objectifs annuels ? Quels signaux nécessitent une action immédiate ? Comment les performances commerciales, financières, clients et RH s'articulent-elles entre elles ? Sans outil de pilotage consolidé, la direction générale navigue à vue.",
    objectif:
      "Construire un dashboard exécutif unifié offrant une vue à 360° de la performance du groupe : scorecard des 15-20 KPIs les plus critiques avec code couleur, consolidation multi-domaines, et analyse de la croissance par pays.",
    dataset:
      "Consolidation des indicateurs clés des 4 autres projets (ventes, finance, clients, RH) en un jeu de données unique orienté pilotage.",
    nettoyageDonnees:
      "Harmonisation des unités et échelles entre domaines (FCFA, %, jours), agrégation des indicateurs de chaque domaine au même niveau temporel (mensuel/annuel), et calcul de la croissance année sur année à partir des séries consolidées.",
    analyse:
      "Scorecard consolidé des indicateurs ventes/finance/clients/RH, répartition du CA par pays, et analyse de la croissance annuelle 2023-2025 pour situer la trajectoire du groupe par rapport à ses objectifs.",

    dashboardEmbedUrl: withBase('/projects/dashboards/dashboard-executif.html'),

    kpis: [
      'Scorecard des 15-20 KPIs critiques du groupe (code vert/jaune/rouge)',
      "Croissance du CA d'une année sur l'autre (+14,5% en 2025 dans l'analyse)",
      "Répartition du CA par pays et concentration géographique",
      "Marge brute, EBITDA et trésorerie consolidés",
      'Churn, satisfaction et effectifs consolidés',
    ],
    recommandations: [
      'Instaurer une revue hebdomadaire du COMEX basée sur le dashboard (-80% de temps de reporting)',
      'Définir des seuils d\'alerte formels avec protocole d\'action pour chaque KPI critique',
      "Plan d'action intégré pour les pays sous-performants, en coordonnant les leviers commerciaux, financiers et RH",
      "Prioriser l'investissement digital (marge +5 pts, churn -30% sur ce canal)",
      "Réduire la dépendance aux 2 principaux pays qui représentent plus de 60% du CA",
    ],
    impactBusiness:
      "En remplaçant la compilation manuelle par une revue hebdomadaire basée sur le dashboard, l'objectif est de réduire de 80% le temps de reporting du COMEX et de raccourcir drastiquement le délai de détection des signaux d'alerte, avant qu'ils ne deviennent des crises.",
    outilsUtilises: ['SQL (consolidation multi-domaines)', 'Python (pandas, matplotlib)', 'Excel', 'Power BI / DAX'],
    competencesMobilisees: [
      'Consolidation de données multi-sources',
      'Construction de scorecards exécutifs',
      'Vision transverse Finance / Ventes / RH / Client',
      'Synthèse et communication à destination d\'une direction générale',
    ],
    galerie: [
      { src: withBase('/projects/charts/dashboard-executif/dashboard_kpi_consolide.png'), alt: 'Dashboard des KPI consolidés' },
      { src: withBase('/projects/charts/dashboard-executif/croissance_annuelle.png'), alt: 'Croissance annuelle du chiffre d\'affaires' },
      { src: withBase('/projects/charts/dashboard-executif/ca_pays_carte.png'), alt: 'Répartition du chiffre d\'affaires par pays' },
    ],
    githubUrl: `${REPO_TREE}/Projet_5_Dashboard_Executif`,
    downloadUrl: withBase('/projects/downloads/dashboard-executif.zip'),
  },
];

export const projectCategories = ['Toutes', ...new Set(projects.map((p) => p.category))];
