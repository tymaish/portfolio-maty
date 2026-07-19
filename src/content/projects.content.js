/* === CONTENU MODIFIABLE ===
   5 emplacements de projet prévus. Chaque objet suit le schéma décrit dans src/lib/projectSchema.js.
   Pour publier un vrai projet : remplissez les champs de contenu ci-dessous et passez `status` à "published".
   N'ajoutez/retirez pas d'entrées sans mettre à jour le routage attendu. */

/** @type {import('../lib/projectSchema').Project[]} */
export const projects = [
  {
    slug: 'analyse-des-ventes',
    title: 'Analyse des ventes',
    status: 'placeholder',
    category: 'Ventes',
    summary: 'Projet à venir.',
    tools: [],
    coverImage: '/projects/placeholder-ventes.svg',
    coverImageAlt: 'Illustration à venir pour le projet Analyse des ventes',
  },
  {
    slug: 'dashboard-financier',
    title: 'Dashboard financier',
    status: 'placeholder',
    category: 'Finance',
    summary: 'Projet à venir.',
    tools: [],
    coverImage: '/projects/placeholder-finance.svg',
    coverImageAlt: 'Illustration à venir pour le Dashboard financier',
  },
  {
    slug: 'analyse-clients',
    title: 'Analyse clients',
    status: 'placeholder',
    category: 'Client',
    summary: 'Projet à venir.',
    tools: [],
    coverImage: '/projects/placeholder-clients.svg',
    coverImageAlt: 'Illustration à venir pour le projet Analyse clients',
  },
  {
    slug: 'tableau-de-bord-rh',
    title: 'Tableau de bord RH',
    status: 'placeholder',
    category: 'RH',
    summary: 'Projet à venir.',
    tools: [],
    coverImage: '/projects/placeholder-rh.svg',
    coverImageAlt: 'Illustration à venir pour le Tableau de bord RH',
  },
  {
    slug: 'dashboard-executif',
    title: 'Dashboard exécutif',
    status: 'placeholder',
    category: 'Exécutif',
    summary: 'Projet à venir.',
    tools: [],
    coverImage: '/projects/placeholder-executif.svg',
    coverImageAlt: 'Illustration à venir pour le Dashboard exécutif',
  },
];

export const projectCategories = ['Toutes', ...new Set(projects.map((p) => p.category))];
