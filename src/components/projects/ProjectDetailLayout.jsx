import { Download, Maximize2 } from 'lucide-react';
import { Container } from '@/components/ui/Container';
import { Badge } from '@/components/ui/Badge';
import { Card } from '@/components/ui/Card';
import { Button } from '@/components/ui/Button';
import { RevealOnScroll } from '@/components/ui/RevealOnScroll';
import { GithubIcon } from '@/components/ui/BrandIcons';

function Block({ title, children }) {
  if (!children) return null;
  return (
    <RevealOnScroll>
      <Card>
        <h2 className="font-semibold text-ink dark:text-ink-dark">{title}</h2>
        <div className="mt-2 text-sm leading-relaxed text-ink-muted dark:text-ink-muted-dark">{children}</div>
      </Card>
    </RevealOnScroll>
  );
}

function ListBlock({ title, items }) {
  if (!items || items.length === 0) return null;
  return (
    <RevealOnScroll>
      <Card>
        <h2 className="font-semibold text-ink dark:text-ink-dark">{title}</h2>
        <ul className="mt-2 list-disc space-y-1 pl-5 text-sm text-ink-muted dark:text-ink-muted-dark">
          {items.map((item) => (
            <li key={item}>{item}</li>
          ))}
        </ul>
      </Card>
    </RevealOnScroll>
  );
}

export function ProjectDetailLayout({ project }) {
  const isPlaceholder = project.status === 'placeholder';

  return (
    <article className="py-16">
      <Container className="max-w-3xl">
        <Badge tone="accent">{project.category}</Badge>
        <h1 className="mt-3 text-3xl font-bold text-ink dark:text-ink-dark sm:text-4xl">{project.title}</h1>

        {isPlaceholder ? (
          <div className="mt-8">
            <Badge tone="upcoming">À venir</Badge>
            <p className="mt-4 text-ink-muted dark:text-ink-muted-dark">
              Ce projet est en cours de préparation. Revenez bientôt pour découvrir le contexte, l'analyse et le
              dashboard complet.
            </p>
          </div>
        ) : (
          <div className="mt-8 space-y-6">
            <img
              src={project.coverImage}
              alt={project.coverImageAlt}
              className="aspect-video w-full rounded-2xl border border-border object-cover dark:border-border-dark"
            />

            <div className="flex flex-wrap gap-3">
              {project.githubUrl && (
                <Button href={project.githubUrl} variant="secondary">
                  <GithubIcon className="h-4 w-4" /> Voir sur GitHub
                </Button>
              )}
              {project.downloadUrl && (
                <Button href={project.downloadUrl} variant="secondary" download>
                  <Download className="h-4 w-4" aria-hidden="true" /> Télécharger les fichiers
                </Button>
              )}
            </div>

            <Block title="Contexte">{project.contexte}</Block>
            <Block title="Problématique">{project.problematique}</Block>
            <Block title="Objectif">{project.objectif}</Block>
            <Block title="Dataset">{project.dataset}</Block>
            <Block title="Nettoyage des données">{project.nettoyageDonnees}</Block>
            <Block title="Analyse">{project.analyse}</Block>

            {(project.dashboardEmbedUrl || project.dashboardImage) && (
              <RevealOnScroll>
                <Card>
                  <div className="flex items-center justify-between gap-3">
                    <h2 className="font-semibold text-ink dark:text-ink-dark">Dashboard</h2>
                    {project.dashboardEmbedUrl && (
                      <a
                        href={project.dashboardEmbedUrl}
                        target="_blank"
                        rel="noreferrer"
                        className="focus-ring inline-flex items-center gap-1 text-sm font-medium text-accent hover:underline dark:text-accent-dark"
                      >
                        <Maximize2 className="h-3.5 w-3.5" aria-hidden="true" /> Plein écran
                      </a>
                    )}
                  </div>
                  {project.dashboardEmbedUrl ? (
                    <iframe
                      src={project.dashboardEmbedUrl}
                      title={`Dashboard interactif — ${project.title}`}
                      loading="lazy"
                      className="mt-3 h-[600px] w-full rounded-lg border border-border dark:border-border-dark"
                    />
                  ) : (
                    <img
                      src={project.dashboardImage}
                      alt={project.dashboardImageAlt ?? ''}
                      className="mt-3 w-full rounded-lg border border-border dark:border-border-dark"
                    />
                  )}
                </Card>
              </RevealOnScroll>
            )}

            <ListBlock title="KPI suivis" items={project.kpis} />
            <ListBlock title="Recommandations" items={project.recommandations} />
            <Block title="Impact business">{project.impactBusiness}</Block>
            <ListBlock title="Outils utilisés" items={project.outilsUtilises} />
            <ListBlock title="Compétences mobilisées" items={project.competencesMobilisees} />

            {project.galerie && project.galerie.length > 0 && (
              <div className="grid gap-3 sm:grid-cols-2">
                {project.galerie.map((image) => (
                  <img
                    key={image.src}
                    src={image.src}
                    alt={image.alt}
                    className="rounded-lg border border-border dark:border-border-dark"
                  />
                ))}
              </div>
            )}
          </div>
        )}
      </Container>
    </article>
  );
}
