/** Prefixes a public/ asset path with the app's base path (empty in dev, "/portfolio-maty/" in production).
    Required for any raw <img src>/<embed src>/download href, since those aren't rewritten by React Router
    (unlike Link/basename) or by Vite's index.html asset transform. */
export function withBase(path) {
  const base = import.meta.env.BASE_URL;
  return base + path.replace(/^\//, '');
}
