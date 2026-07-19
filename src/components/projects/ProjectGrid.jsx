import { RevealOnScroll } from '@/components/ui/RevealOnScroll';
import { ProjectCard } from '@/components/projects/ProjectCard';

export function ProjectGrid({ projects }) {
  if (projects.length === 0) {
    return (
      <p className="py-16 text-center text-ink-muted dark:text-ink-muted-dark">
        Aucun projet ne correspond à votre recherche.
      </p>
    );
  }

  return (
    <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
      {projects.map((project, index) => (
        <RevealOnScroll key={project.slug} delay={(index % 3) * 0.05}>
          <ProjectCard project={project} />
        </RevealOnScroll>
      ))}
    </div>
  );
}
