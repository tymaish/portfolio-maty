/**
 * @typedef {Object} Project
 * @property {string} slug - identifiant unique pour l'URL, ex: "analyse-des-ventes"
 * @property {string} title
 * @property {"placeholder"|"published"} status - "placeholder" tant que le vrai projet n'est pas prêt
 * @property {string} category
 * @property {string} summary - courte accroche affichée sur la carte
 * @property {string[]} tools
 * @property {string} coverImage
 * @property {string} coverImageAlt
 * @property {string} [contexte]
 * @property {string} [problematique]
 * @property {string} [objectif]
 * @property {string} [dataset]
 * @property {string} [nettoyageDonnees]
 * @property {string} [analyse]
 * @property {string} [dashboardImage]
 * @property {string} [dashboardImageAlt]
 * @property {string} [dashboardEmbedUrl]
 * @property {string[]} [kpis]
 * @property {string[]} [recommandations]
 * @property {string} [impactBusiness]
 * @property {string[]} [outilsUtilises]
 * @property {string[]} [competencesMobilisees]
 * @property {{src: string, alt: string}[]} [galerie]
 * @property {string} [githubUrl]
 * @property {string} [downloadUrl]
 */

/** @param {Project} project */
export function isPublished(project) {
  return project.status === 'published';
}
