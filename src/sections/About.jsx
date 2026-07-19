import { Container } from '@/components/ui/Container';
import { SectionHeading } from '@/components/ui/SectionHeading';
import { Card } from '@/components/ui/Card';
import { RevealOnScroll } from '@/components/ui/RevealOnScroll';
import { aboutContent } from '@/content/about.content';

export function About() {
  return (
    <section id="a-propos" aria-labelledby="about-heading" className="bg-surface-alt py-20 dark:bg-surface-alt-dark">
      <Container>
        <SectionHeading id="about-heading" eyebrow="Qui je suis" title="À propos de moi" />

        <div className="mt-10 grid gap-10 lg:grid-cols-[280px_1fr] lg:items-start">
          <RevealOnScroll className="mx-auto w-48 lg:w-full">
            <img
              src={aboutContent.photo}
              alt={aboutContent.photoAlt}
              className="aspect-square w-full rounded-2xl border border-border object-cover dark:border-border-dark"
            />
          </RevealOnScroll>

          <div className="space-y-8">
            <RevealOnScroll className="space-y-4">
              {aboutContent.paragraphs.map((paragraph) => (
                <p key={paragraph} className="text-base leading-relaxed text-ink-muted dark:text-ink-muted-dark">
                  {paragraph}
                </p>
              ))}
            </RevealOnScroll>

            <div className="grid gap-4 sm:grid-cols-2">
              {aboutContent.highlights.map((highlight, index) => (
                <RevealOnScroll key={highlight.label} delay={index * 0.05}>
                  <Card className="h-full">
                    <p className="font-semibold text-ink dark:text-ink-dark">{highlight.label}</p>
                    <p className="mt-1 text-sm text-ink-muted dark:text-ink-muted-dark">
                      {highlight.description}
                    </p>
                  </Card>
                </RevealOnScroll>
              ))}
            </div>
          </div>
        </div>
      </Container>
    </section>
  );
}
