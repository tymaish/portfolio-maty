import { lazy, Suspense } from 'react';
import { Container } from '@/components/ui/Container';
import { SectionHeading } from '@/components/ui/SectionHeading';
import { RevealOnScroll } from '@/components/ui/RevealOnScroll';
import { SkillCategoryCard } from '@/components/skills/SkillCategoryCard';
import { skillCategories } from '@/content/skills.content';

// Chart.js est le poste le plus lourd du bundle initial — chargé à la demande, hors du chemin critique.
const SkillsRadarChart = lazy(() =>
  import('@/components/skills/SkillsRadarChart').then((m) => ({ default: m.SkillsRadarChart })),
);

export function Skills() {
  return (
    <section id="competences" aria-labelledby="skills-heading" className="bg-surface-alt py-20 dark:bg-surface-alt-dark">
      <Container>
        <SectionHeading id="skills-heading" eyebrow="Savoir-faire" title="Mes compétences" />

        <div className="mt-10 grid gap-8 lg:grid-cols-2">
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-1">
            {skillCategories.map((category, index) => (
              <RevealOnScroll key={category.key} delay={index * 0.08}>
                <SkillCategoryCard title={category.title} skills={category.skills} />
              </RevealOnScroll>
            ))}
          </div>

          <RevealOnScroll delay={0.15}>
            <div className="rounded-2xl border border-border bg-surface p-6 dark:border-border-dark dark:bg-surface-dark">
              <h3 className="font-semibold text-ink dark:text-ink-dark">Vue d'ensemble</h3>
              <Suspense fallback={<div className="h-80 w-full animate-pulse rounded-xl bg-surface-alt dark:bg-surface-alt-dark" />}>
                <SkillsRadarChart />
              </Suspense>
            </div>
          </RevealOnScroll>
        </div>
      </Container>
    </section>
  );
}
