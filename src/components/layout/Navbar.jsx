import { useState } from 'react';
import { Link } from 'react-router-dom';
import { Menu, X } from 'lucide-react';
import { Container } from '@/components/ui/Container';
import { DarkModeToggle } from '@/components/layout/DarkModeToggle';
import { siteConfig } from '@/content/site.config';

export function Navbar() {
  const [open, setOpen] = useState(false);

  return (
    <header className="sticky top-0 z-50 border-b border-border bg-surface/80 backdrop-blur dark:border-border-dark dark:bg-surface-dark/80">
      <a href="#main-content" className="skip-link">
        Aller au contenu principal
      </a>
      <Container className="flex h-16 items-center justify-between">
        <Link to="/" className="focus-ring rounded-md text-lg font-bold text-ink dark:text-ink-dark">
          {siteConfig.name}
        </Link>

        <nav className="hidden items-center gap-6 md:flex" aria-label="Navigation principale">
          {siteConfig.nav.map((item) => (
            <Link
              key={item.href}
              to={item.href}
              className="focus-ring rounded-md text-sm font-medium text-ink-muted transition-colors hover:text-ink dark:text-ink-muted-dark dark:hover:text-ink-dark"
            >
              {item.label}
            </Link>
          ))}
        </nav>

        <div className="flex items-center gap-2">
          <DarkModeToggle />
          <button
            type="button"
            className="focus-ring flex h-9 w-9 items-center justify-center rounded-full text-ink hover:bg-surface-alt dark:text-ink-dark dark:hover:bg-surface-alt-dark md:hidden"
            aria-label={open ? 'Fermer le menu' : 'Ouvrir le menu'}
            aria-expanded={open}
            onClick={() => setOpen((prev) => !prev)}
          >
            {open ? <X className="h-5 w-5" aria-hidden="true" /> : <Menu className="h-5 w-5" aria-hidden="true" />}
          </button>
        </div>
      </Container>

      {open && (
        <nav
          className="border-t border-border bg-surface px-6 py-4 dark:border-border-dark dark:bg-surface-dark md:hidden"
          aria-label="Navigation mobile"
        >
          <ul className="flex flex-col gap-1">
            {siteConfig.nav.map((item) => (
              <li key={item.href}>
                <Link
                  to={item.href}
                  onClick={() => setOpen(false)}
                  className="focus-ring block rounded-md px-2 py-2 text-sm font-medium text-ink-muted hover:bg-surface-alt hover:text-ink dark:text-ink-muted-dark dark:hover:bg-surface-alt-dark dark:hover:text-ink-dark"
                >
                  {item.label}
                </Link>
              </li>
            ))}
          </ul>
        </nav>
      )}
    </header>
  );
}
