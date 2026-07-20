/* === CONTENU MODIFIABLE — remplacez les valeurs marquées TODO(maty) ci-dessous === */
import { withBase } from '@/lib/paths';

export const siteConfig = {
  name: 'Maty Thiaw',
  role: 'Data Analyst Junior — Finance & Business Intelligence',
  location: 'Dakar, Sénégal',
  email: 'matyemploi@gmail.com',
  // TODO(maty): remplacez par votre profil LinkedIn réel
  linkedin: 'https://www.linkedin.com/in/maty-thiaw-placeholder',
  github: 'https://github.com/tymaish',
  // TODO(maty): déposez votre vrai CV dans public/cv/ et mettez à jour ce chemin
  cvFile: withBase('/cv/CV-Maty-Thiaw-placeholder.pdf'),
  cvFileName: 'CV-Maty-Thiaw.pdf',

  nav: [
    { label: 'Accueil', href: '/#accueil' },
    { label: 'À propos', href: '/#a-propos' },
    { label: 'Projet pro', href: '/#projet-professionnel' },
    { label: 'Compétences', href: '/#competences' },
    { label: 'Projets', href: '/projets' },
    { label: 'Certifications', href: '/#certifications' },
    { label: 'CV', href: '/#cv' },
    { label: 'Contact', href: '/#contact' },
  ],

  footerNote: "Portfolio conçu et développé avec React, Tailwind CSS et Framer Motion.",
};
