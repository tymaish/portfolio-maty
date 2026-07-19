import { useState } from 'react';
import { Mail } from 'lucide-react';
import { Container } from '@/components/ui/Container';
import { SectionHeading } from '@/components/ui/SectionHeading';
import { Button } from '@/components/ui/Button';
import { RevealOnScroll } from '@/components/ui/RevealOnScroll';
import { contactContent } from '@/content/contact.content';
import { siteConfig } from '@/content/site.config';

const inputClasses =
  'focus-ring w-full rounded-lg border border-border bg-surface px-3 py-2 text-sm text-ink placeholder:text-ink-muted dark:border-border-dark dark:bg-surface-dark dark:text-ink-dark dark:placeholder:text-ink-muted-dark';

export function Contact() {
  const [status, setStatus] = useState('idle'); // idle | sending | sent | error
  const isConfigured = Boolean(contactContent.formspreeEndpoint);

  async function handleSubmit(event) {
    event.preventDefault();
    if (!isConfigured) return;

    setStatus('sending');
    const form = event.target;

    try {
      const response = await fetch(contactContent.formspreeEndpoint, {
        method: 'POST',
        body: new FormData(form),
        headers: { Accept: 'application/json' },
      });
      if (response.ok) {
        setStatus('sent');
        form.reset();
      } else {
        setStatus('error');
      }
    } catch {
      setStatus('error');
    }
  }

  return (
    <section id="contact" aria-labelledby="contact-heading" className="bg-surface-alt py-20 dark:bg-surface-alt-dark">
      <Container className="max-w-xl">
        <SectionHeading id="contact-heading" eyebrow="Discutons" title="Contact" align="center" description={contactContent.intro} />

        {!isConfigured && (
          <RevealOnScroll className="mt-8">
            <div className="rounded-xl border border-border bg-surface p-5 text-center dark:border-border-dark dark:bg-surface-dark">
              <p className="text-sm text-ink-muted dark:text-ink-muted-dark">
                Le formulaire de contact est en cours de configuration. En attendant, écrivez-moi directement :
              </p>
              <Button href={`mailto:${siteConfig.email}`} variant="secondary" className="mt-4">
                <Mail className="h-4 w-4" aria-hidden="true" /> {siteConfig.email}
              </Button>
            </div>
          </RevealOnScroll>
        )}

        {isConfigured && (
          <RevealOnScroll className="mt-8">
            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label htmlFor="name" className="mb-1 block text-sm font-medium text-ink dark:text-ink-dark">
                  Nom
                </label>
                <input id="name" name="name" type="text" required className={inputClasses} />
              </div>
              <div>
                <label htmlFor="email" className="mb-1 block text-sm font-medium text-ink dark:text-ink-dark">
                  Email
                </label>
                <input id="email" name="email" type="email" required className={inputClasses} />
              </div>
              <div>
                <label htmlFor="message" className="mb-1 block text-sm font-medium text-ink dark:text-ink-dark">
                  Message
                </label>
                <textarea id="message" name="message" rows={5} required className={inputClasses} />
              </div>
              <Button type="submit" disabled={status === 'sending'} className="w-full">
                {status === 'sending' ? 'Envoi en cours...' : 'Envoyer'}
              </Button>
              {status === 'sent' && (
                <p role="status" className="text-sm text-emerald-600 dark:text-emerald-400">
                  Message envoyé — merci, je vous répondrai rapidement !
                </p>
              )}
              {status === 'error' && (
                <p role="alert" className="text-sm text-red-600 dark:text-red-400">
                  Une erreur est survenue. Essayez de m'écrire directement à {siteConfig.email}.
                </p>
              )}
            </form>
          </RevealOnScroll>
        )}
      </Container>
    </section>
  );
}
