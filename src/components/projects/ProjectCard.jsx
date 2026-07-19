import { motion } from 'framer-motion';
import { Link } from 'react-router-dom';
import { Badge } from '@/components/ui/Badge';
import { cardHover } from '@/lib/motionVariants';

export function ProjectCard({ project }) {
  const isPlaceholder = project.status === 'placeholder';

  return (
    <motion.div initial="rest" whileHover="hover" animate="rest" variants={cardHover} className="h-full">
      <Link
        to={`/projets/${project.slug}`}
        className="focus-ring flex h-full flex-col overflow-hidden rounded-2xl border border-border bg-surface shadow-sm dark:border-border-dark dark:bg-surface-dark"
      >
        <div className="relative aspect-video overflow-hidden bg-surface-alt dark:bg-surface-alt-dark">
          <img src={project.coverImage} alt={project.coverImageAlt} className="h-full w-full object-cover" />
          {isPlaceholder && (
            <Badge tone="upcoming" className="absolute right-3 top-3">
              À venir
            </Badge>
          )}
        </div>
        <div className="flex flex-1 flex-col gap-3 p-5">
          <Badge tone="accent">{project.category}</Badge>
          <h3 className="font-semibold text-ink dark:text-ink-dark">{project.title}</h3>
          <p className="text-sm text-ink-muted dark:text-ink-muted-dark">{project.summary}</p>
          {project.tools.length > 0 && (
            <div className="mt-auto flex flex-wrap gap-1.5 pt-2">
              {project.tools.map((tool) => (
                <Badge key={tool} tone="neutral">
                  {tool}
                </Badge>
              ))}
            </div>
          )}
        </div>
      </Link>
    </motion.div>
  );
}
