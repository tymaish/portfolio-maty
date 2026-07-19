import { Mail } from 'lucide-react';
import { Container } from '@/components/ui/Container';
import { GithubIcon, LinkedinIcon } from '@/components/ui/BrandIcons';
import { siteConfig } from '@/content/site.config';

export function Footer() {
  const year = new Date().getFullYear();

  return (
    <footer className="border-t border-border bg-surface-alt dark:border-border-dark dark:bg-surface-alt-dark">
      <Container className="flex flex-col items-center gap-4 py-10 text-center">
        <div className="flex items-center gap-4">
          <a
            href={`mailto:${siteConfig.email}`}
            className="focus-ring rounded-full p-2 text-ink-muted hover:text-accent dark:text-ink-muted-dark dark:hover:text-accent-dark"
            aria-label="Envoyer un email"
          >
            <Mail className="h-5 w-5" aria-hidden="true" />
          </a>
          <a
            href={siteConfig.linkedin}
            target="_blank"
            rel="noreferrer"
            className="focus-ring rounded-full p-2 text-ink-muted hover:text-accent dark:text-ink-muted-dark dark:hover:text-accent-dark"
            aria-label="Profil LinkedIn"
          >
            <LinkedinIcon className="h-5 w-5" />
          </a>
          <a
            href={siteConfig.github}
            target="_blank"
            rel="noreferrer"
            className="focus-ring rounded-full p-2 text-ink-muted hover:text-accent dark:text-ink-muted-dark dark:hover:text-accent-dark"
            aria-label="Profil GitHub"
          >
            <GithubIcon className="h-5 w-5" />
          </a>
        </div>
        <p className="text-sm text-ink-muted dark:text-ink-muted-dark">
          © {year} {siteConfig.name}. {siteConfig.footerNote}
        </p>
      </Container>
    </footer>
  );
}
