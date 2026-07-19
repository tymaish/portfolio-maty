import { Briefcase, Building2, MapPin, Wallet } from 'lucide-react';
import { Container } from '@/components/ui/Container';
import { SectionHeading } from '@/components/ui/SectionHeading';
import { Card } from '@/components/ui/Card';
import { Badge } from '@/components/ui/Badge';
import { RevealOnScroll } from '@/components/ui/RevealOnScroll';
import { TimelineStep } from '@/components/timeline/TimelineStep';
import { proProjectContent } from '@/content/proProject.content';

const infoCards = [
  { icon: Briefcase, label: 'Poste recherché', value: proProjectContent.posteRecherche },
  { icon: MapPin, label: 'Localisation', value: proProjectContent.localisation },
  { icon: Building2, label: 'Employeurs visés', value: proProjectContent.typesEmployeurs.join(', ') },
  { icon: Wallet, label: 'Contrat souhaité', value: `${proProjectContent.contrat} · ${proProjectContent.remuneration}` },
];

export function ProfessionalProject() {
  return (
    <section id="projet-professionnel" aria-labelledby="pro-project-heading" className="py-20">
      <Container>
        <SectionHeading
          id="pro-project-heading"
          eyebrow="Objectif"
          title="Mon projet professionnel"
          description="Ce que je recherche, et pourquoi."
        />

        <div className="mt-8 flex flex-wrap gap-2">
          {proProjectContent.secteurs.map((secteur) => (
            <Badge key={secteur} tone="accent">
              {secteur}
            </Badge>
          ))}
        </div>

        <div className="mt-8 grid gap-4 sm:grid-cols-2">
          {infoCards.map((card, index) => (
            <RevealOnScroll key={card.label} delay={index * 0.05}>
              <Card className="flex h-full items-start gap-4">
                <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-accent/10 text-accent dark:bg-accent-dark/10 dark:text-accent-dark">
                  <card.icon className="h-5 w-5" aria-hidden="true" />
                </span>
                <span>
                  <span className="block text-sm font-medium text-ink-muted dark:text-ink-muted-dark">
                    {card.label}
                  </span>
                  <span className="mt-0.5 block font-semibold text-ink dark:text-ink-dark">{card.value}</span>
                </span>
              </Card>
            </RevealOnScroll>
          ))}
        </div>

        <div className="mt-16">
          <h3 className="text-xl font-semibold text-ink dark:text-ink-dark">Mon parcours</h3>
          <ol className="mt-8 max-w-2xl">
            {proProjectContent.timeline.map((step, index) => (
              <TimelineStep
                key={step.title}
                index={index}
                title={step.title}
                description={step.description}
                isLast={index === proProjectContent.timeline.length - 1}
              />
            ))}
          </ol>
        </div>
      </Container>
    </section>
  );
}
