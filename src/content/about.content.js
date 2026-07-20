/* === CONTENU MODIFIABLE === */
import { withBase } from '@/lib/paths';

export const aboutContent = {
  // TODO(maty): remplacez par une vraie photo dans public/photo-profil.jpg
  photo: withBase('/photo-profil-placeholder.svg'),
  photoAlt: 'Photo de profil de Maty Thiaw',
  paragraphs: [
    "Je m'appelle Maty Thiaw. Mon parcours a commencé en comptabilité, ce qui m'a donné une compréhension fine des données financières, des KPI et des enjeux métier des entreprises.",
    "Je développe aujourd'hui mes compétences en Excel, SQL, Power BI, Python, Power Query et DAX, avec l'objectif de transformer des données brutes en informations utiles à la prise de décision.",
    "Rigoureuse, curieuse et organisée, j'utilise aussi des outils d'intelligence artificielle (Claude, ChatGPT) pour accélérer mon apprentissage et fiabiliser mon travail d'analyse.",
    "Mon objectif : décrocher un premier poste de Data Analyst Junior au Sénégal pour acquérir une solide expérience, avant d'évoluer vers des opportunités internationales.",
  ],
  highlights: [
    { label: 'Comptabilité', description: 'Lecture et compréhension des données financières' },
    { label: 'Analyse de données', description: 'Excel, SQL, Python, Power BI' },
    { label: 'Business Intelligence', description: 'Reporting, KPI, data storytelling' },
    { label: 'Intelligence artificielle', description: 'Claude & ChatGPT au quotidien' },
  ],
};
