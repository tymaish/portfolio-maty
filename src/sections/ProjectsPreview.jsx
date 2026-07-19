import { Container } from '@/components/ui/Container';
import { SectionHeading } from '@/components/ui/SectionHeading';
import { Button } from '@/components/ui/Button';
import { ProjectGrid } from '@/components/projects/ProjectGrid';
import { projects } from '@/content/projects.content';

export function ProjectsPreview() {
  return (
    <section id="mes-projets" aria-labelledby="projects-preview-heading" className="py-20">
      <Container>
        <div className="flex flex-wrap items-end justify-between gap-4">
          <SectionHeading
            id="projects-preview-heading"
            eyebrow="Réalisations"
            title="Mes projets"
            description="Des projets d'analyse de données ajoutés progressivement, avec contexte, méthodologie et résultats."
          />
          <Button href="/projets" variant="secondary">
            Voir tous les projets
          </Button>
        </div>

        <div className="mt-10">
          <ProjectGrid projects={projects} />
        </div>
      </Container>
    </section>
  );
}
