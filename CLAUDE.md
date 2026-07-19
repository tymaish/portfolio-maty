# Portfolio Maty Thiaw — Conventions

Portfolio React + Vite + Tailwind CSS v4 + Framer Motion pour Maty Thiaw (Data Analyst Junior, Finance & BI). Déployé sur GitHub Pages (`tymaish/portfolio-maty`) via GitHub Actions (`.github/workflows/deploy.yml`).

## Règle n°1 : le contenu vit dans `src/content/`

Aucune chaîne de caractères de contenu réel (texte, liens, chemins d'image/CV) ne doit être codée en dur dans `components/`, `sections/`, ou `pages/`. Tout ce que Maty doit pouvoir modifier plus tard se trouve dans `src/content/*.content.js`.

## Ajouter un vrai projet

1. Ouvrez `src/content/projects.content.js`.
2. Repérez l'entrée correspondant au slot (ex: `analyse-des-ventes`).
3. Remplissez les champs du schéma décrit dans `src/lib/projectSchema.js` (Contexte, Problématique, Objectif, Dataset, etc.).
4. Passez `status` de `"placeholder"` à `"published"`.
5. Déposez les images dans `public/projects/`.

Aucune modification de code n'est nécessaire — `ProjectCard`, `ProjectGrid`, `ProjectDetailLayout` s'adaptent automatiquement au statut et aux champs remplis.

Ne pas ajouter/retirer de slots dans ce tableau sans vérifier `ProjectsPage.jsx`/`ProjectDetailPage.jsx` (routage par `slug`).

## Conventions de composants

- `components/ui/` : primitives réutilisables, sans import de contenu.
- `components/{projects,skills,timeline}/` : composants spécialisés mais génériques (pilotés par props).
- `sections/` : une section de la page d'accueil = un fichier, importe son propre contenu depuis `content/`.
- `pages/` : composition au niveau route uniquement.
- Nommage : PascalCase, un composant par fichier, export nommé (pas de `export default` sauf `App.jsx`).

## Style

- Tailwind CSS v4 (config dans `src/index.css` via `@theme`, pas de `tailwind.config.js`).
- Dark mode piloté par la classe `.dark` sur `<html>` (`@custom-variant dark` dans `index.css`, hook `useDarkMode.js`) — ne pas se fier à `prefers-color-scheme` seul.
- Toujours utiliser les tokens sémantiques (`bg-surface`, `text-ink`, `border-border`, `text-accent`, + variantes `-dark`) plutôt que des couleurs Tailwind brutes (`gray-900`, etc.).
- Classe utilitaire `focus-ring` à appliquer sur tout élément interactif custom.

## Animations

- Réutiliser les variants partagés de `src/lib/motionVariants.js` (`fadeUp`, `staggerContainer`, `cardHover`) plutôt que de redéfinir des variants ad hoc.
- Respecter `prefers-reduced-motion` (déjà géré globalement dans `index.css` + `useReducedMotion()` dans les composants qui animent des valeurs numériques).
- Pas de parallax, particules, ou effets spectaculaires — rester sobre (public Finance/BI).

## Formulaire de contact

- Ne jamais committer de vrai endpoint Formspree dans le code. Il vient uniquement de `VITE_FORMSPREE_ENDPOINT` (fichier `.env`, non commité — voir `.env.example`).
- Tant que la variable n'est pas définie, `Contact.jsx` affiche un état "configuration requise" avec un lien `mailto:` — ne pas contourner ce garde-fou.

## Déploiement (GitHub Pages)

- `vite.config.js` : `base` vaut `/portfolio-maty/` en build, `/` en dev (voir la fonction `defineConfig(({ command }) => ...)`).
- Le script `postbuild` (dans `package.json`) copie `dist/index.html` vers `dist/404.html` — nécessaire pour que le routage React Router fonctionne sur les URLs profondes (`/projets/analyse-des-ventes`) servies par GitHub Pages, qui n'a pas de rewrites serveur.
- Le workflow `.github/workflows/deploy.yml` build et déploie automatiquement à chaque push sur `main`. Vérifier que Settings → Pages → Source est bien réglé sur "GitHub Actions" côté GitHub (à faire une fois, manuellement).

## Commandes

```
npm run dev       # serveur de développement
npm run build     # build de production + copie 404.html
npm run preview   # prévisualiser le build localement
npm run lint      # oxlint
```
