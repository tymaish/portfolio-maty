import { useEffect } from 'react';
import { useLocation } from 'react-router-dom';

/** Scrolls to the element matching the URL hash after each navigation (route changes don't do this by default). */
export function ScrollToHash() {
  const { hash, pathname } = useLocation();

  useEffect(() => {
    if (!hash) {
      window.scrollTo({ top: 0 });
      return;
    }
    const id = hash.replace('#', '');
    const timeout = setTimeout(() => {
      document.getElementById(id)?.scrollIntoView({ behavior: 'smooth' });
    }, 80);
    return () => clearTimeout(timeout);
  }, [hash, pathname]);

  return null;
}
