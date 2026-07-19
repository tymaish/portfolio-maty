import { Award, ExternalLink } from 'lucide-react';
import { Container } from '@/components/ui/Container';
import { SectionHeading } from '@/components/ui/SectionHeading';
import { Card } from '@/components/ui/Card';
import { RevealOnScroll } from '@/components/ui/RevealOnScroll';
import { certifications } from '@/content/certifications.content';

export function Certifications() {
  return (
    <section id="certifications" aria-labelledby="certifications-heading" className="py-20">
      <Container>
        <SectionHeading
          id="certifications-heading"
          eyebrow="Formation continue"
          title="Certifications"
          description="Mises à jour au fur et à mesure de mes formations."
        />

        {certifications.length === 0 ? (
          <RevealOnScroll>
            <Card className="mt-10 flex flex-col items-center gap-3 py-12 text-center">
              <Award className="h-8 w-8 text-accent dark:text-accent-dark" aria-hidden="true" />
              <p className="text-ink-muted dark:text-ink-muted-dark">
                Aucune certification publiée pour le moment — de nouvelles arrivent bientôt.
              </p>
            </Card>
          </RevealOnScroll>
        ) : (
          <div className="mt-10 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {certifications.map((cert, index) => (
              <RevealOnScroll key={cert.title} delay={index * 0.05}>
                <Card className="h-full">
                  <Award className="h-6 w-6 text-accent dark:text-accent-dark" aria-hidden="true" />
                  <h3 className="mt-3 font-semibold text-ink dark:text-ink-dark">{cert.title}</h3>
                  <p className="mt-1 text-sm text-ink-muted dark:text-ink-muted-dark">
                    {cert.issuer} · {cert.date}
                  </p>
                  {cert.credentialUrl && (
                    <a
                      href={cert.credentialUrl}
                      target="_blank"
                      rel="noreferrer"
                      className="focus-ring mt-3 inline-flex items-center gap-1 text-sm font-medium text-accent hover:underline dark:text-accent-dark"
                    >
                      Voir le certificat <ExternalLink className="h-3.5 w-3.5" aria-hidden="true" />
                    </a>
                  )}
                </Card>
              </RevealOnScroll>
            ))}
          </div>
        )}
      </Container>
    </section>
  );
}
