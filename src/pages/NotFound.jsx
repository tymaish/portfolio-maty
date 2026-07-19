import { Helmet } from 'react-helmet-async';
import { Container } from '@/components/ui/Container';
import { Button } from '@/components/ui/Button';
import { buildPageTitle } from '@/lib/seo';

export function NotFound() {
  return (
    <>
      <Helmet>
        <title>{buildPageTitle('Page introuvable')}</title>
      </Helmet>
      <Container className="flex flex-col items-center gap-4 py-32 text-center">
        <p className="text-6xl font-bold text-accent dark:text-accent-dark">404</p>
        <h1 className="text-2xl font-semibold text-ink dark:text-ink-dark">Page introuvable</h1>
        <p className="max-w-md text-ink-muted dark:text-ink-muted-dark">
          La page que vous cherchez n'existe pas ou a été déplacée.
        </p>
        <Button href="/">Retour à l'accueil</Button>
      </Container>
    </>
  );
}
