import { Download } from 'lucide-react';
import { Container } from '@/components/ui/Container';
import { SectionHeading } from '@/components/ui/SectionHeading';
import { Button } from '@/components/ui/Button';
import { RevealOnScroll } from '@/components/ui/RevealOnScroll';
import { siteConfig } from '@/content/site.config';

export function CVSection() {
  return (
    <section id="cv" aria-labelledby="cv-heading" className="bg-surface-alt py-20 dark:bg-surface-alt-dark">
      <Container className="max-w-3xl">
        <SectionHeading
          id="cv-heading"
          eyebrow="Curriculum Vitae"
          title="Mon CV"
          align="center"
          description="Consultez-le directement en ligne ou téléchargez-le au format PDF."
        />

        <RevealOnScroll delay={0.1} className="mt-8 flex justify-center">
          <Button href={siteConfig.cvFile} download={siteConfig.cvFileName}>
            <Download className="h-4 w-4" aria-hidden="true" /> Télécharger mon CV
          </Button>
        </RevealOnScroll>

        <RevealOnScroll delay={0.15} className="mt-8">
          <embed
            src={siteConfig.cvFile}
            type="application/pdf"
            className="h-[480px] w-full rounded-2xl border border-border dark:border-border-dark"
            aria-label="Aperçu du CV de Maty Thiaw"
          />
        </RevealOnScroll>
      </Container>
    </section>
  );
}
