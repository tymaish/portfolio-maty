import { ChevronDown } from 'lucide-react';
import { Container } from '@/components/ui/Container';
import { SectionHeading } from '@/components/ui/SectionHeading';
import { RevealOnScroll } from '@/components/ui/RevealOnScroll';
import { faqContent } from '@/content/faq.content';

export function FAQ() {
  return (
    <section id="faq" aria-labelledby="faq-heading" className="py-20">
      <Container className="max-w-2xl">
        <SectionHeading id="faq-heading" eyebrow="Questions fréquentes" title="FAQ" align="center" />

        <div className="mt-8 space-y-3">
          {faqContent.map((item, index) => (
            <RevealOnScroll key={item.question} delay={index * 0.04}>
              <details className="group rounded-xl border border-border bg-surface p-4 dark:border-border-dark dark:bg-surface-dark">
                <summary className="focus-ring flex cursor-pointer list-none items-center justify-between gap-4 font-medium text-ink marker:content-none dark:text-ink-dark">
                  {item.question}
                  <ChevronDown
                    className="h-4 w-4 shrink-0 text-ink-muted transition-transform group-open:rotate-180 dark:text-ink-muted-dark"
                    aria-hidden="true"
                  />
                </summary>
                <p className="mt-3 text-sm leading-relaxed text-ink-muted dark:text-ink-muted-dark">
                  {item.answer}
                </p>
              </details>
            </RevealOnScroll>
          ))}
        </div>
      </Container>
    </section>
  );
}
