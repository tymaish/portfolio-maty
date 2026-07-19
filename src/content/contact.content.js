/* === CONTENU MODIFIABLE ===
   Le formulaire utilise Formspree (https://formspree.io, offre gratuite).
   1. Créez un compte sur formspree.io et un nouveau formulaire.
   2. Copiez l'URL d'endpoint fournie (ex: https://formspree.io/f/xxxxxxx).
   3. Renseignez-la dans un fichier .env à la racine (jamais commité) :
        VITE_FORMSPREE_ENDPOINT=https://formspree.io/f/xxxxxxx
   Tant que la variable n'est pas définie, le formulaire affiche un état "en cours de configuration"
   et propose le lien mailto en repli — il n'y a aucun faux endpoint fonctionnel codé en dur. */

export const contactContent = {
  intro:
    "Une question, une opportunité, ou envie d'échanger sur un projet data ? N'hésitez pas à me contacter.",
  formspreeEndpoint: import.meta.env.VITE_FORMSPREE_ENDPOINT ?? null,
};
