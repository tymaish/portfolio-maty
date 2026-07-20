/* === CONTENU MODIFIABLE ===
   Ajoutez une certification dès qu'elle est obtenue : { title, issuer, date, credentialUrl }.
   credentialUrl pointe ici vers le PDF du certificat (hébergé dans public/certifications/) —
   remplacez par un lien de vérification public si l'organisme en propose un. */
import { withBase } from '@/lib/paths';

export const certifications = [
  {
    title: 'Excel pour l\'Analyse des Données',
    issuer: 'Eurêka Services',
    date: 'Mars 2026',
    credentialUrl: withBase('/certifications/excel-analyse-donnees.pdf'),
  },
  {
    title: 'Python appliqué à l\'Analyse des Données',
    issuer: 'Eurêka Services',
    date: 'Février 2026',
    credentialUrl: withBase('/certifications/python-analyse-donnees.pdf'),
  },
  {
    title: "SQL pour l'Analyse de Données",
    issuer: 'Eurêka Services',
    date: 'Février 2026',
    credentialUrl: withBase('/certifications/sql-analyse-donnees.pdf'),
  },
  {
    title: 'Pratiques comptables professionnelles en entreprise',
    issuer: 'Ma Comptabilité',
    date: 'Décembre 2025',
    credentialUrl: withBase('/certifications/comptabilite-pratiques-professionnelles.pdf'),
  },
  {
    title: 'Transformez vos données en insights : démarrez avec Power BI',
    issuer: 'Gojambar',
    date: 'Novembre 2025',
    credentialUrl: withBase('/certifications/power-bi.pdf'),
  },
];
