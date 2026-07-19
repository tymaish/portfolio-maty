import { motion } from 'framer-motion';
import { Container } from '@/components/ui/Container';
import { Button } from '@/components/ui/Button';
import { AnimatedCounter } from '@/components/ui/AnimatedCounter';
import { heroContent } from '@/content/hero.content';
import { skillCategories } from '@/content/skills.content';
import { certifications } from '@/content/certifications.content';
import { staggerContainer, fadeUp } from '@/lib/motionVariants';

const toolsCount = new Set(skillCategories.flatMap((c) => c.skills.map((s) => s.name))).size;
const domainsCount = skillCategories.length;
const certificationsCount = certifications.length;

const statValues = { toolsCount, certificationsCount, domainsCount };

export function Hero() {
  return (
    <section id="accueil" aria-labelledby="hero-heading" className="relative overflow-hidden">
      <Container className="flex flex-col items-center gap-10 py-20 text-center sm:py-28">
        <motion.div
          initial="hidden"
          animate="visible"
          variants={staggerContainer(0.1)}
          className="flex flex-col items-center gap-6"
        >
          <motion.p
            variants={fadeUp}
            className="rounded-full border border-border px-4 py-1.5 text-sm font-medium text-ink-muted dark:border-border-dark dark:text-ink-muted-dark"
          >
            {heroContent.eyebrow}
          </motion.p>
          <motion.h1
            id="hero-heading"
            variants={fadeUp}
            className="max-w-3xl text-4xl font-bold tracking-tight text-ink dark:text-ink-dark sm:text-6xl"
          >
            {heroContent.headline}
          </motion.h1>
          <motion.p
            variants={fadeUp}
            className="max-w-2xl text-lg text-ink-muted dark:text-ink-muted-dark"
          >
            {heroContent.subtitle}
          </motion.p>
          <motion.div variants={fadeUp} className="flex flex-wrap items-center justify-center gap-3">
            <Button href={heroContent.ctaPrimary.href}>{heroContent.ctaPrimary.label}</Button>
            <Button href={heroContent.ctaSecondary.href} variant="secondary">
              {heroContent.ctaSecondary.label}
            </Button>
            <Button href={heroContent.ctaTertiary.href} variant="ghost">
              {heroContent.ctaTertiary.label}
            </Button>
          </motion.div>
        </motion.div>

        <motion.dl
          initial="hidden"
          animate="visible"
          variants={staggerContainer(0.1, 0.3)}
          className="grid w-full max-w-2xl grid-cols-3 gap-4 border-t border-border pt-8 dark:border-border-dark"
        >
          {heroContent.stats.map((stat) => (
            <motion.div key={stat.label} variants={fadeUp}>
              <dt>
                <AnimatedCounter value={statValues[stat.valueKey]} />
              </dt>
              <dd className="mt-1 text-sm text-ink-muted dark:text-ink-muted-dark">{stat.label}</dd>
            </motion.div>
          ))}
        </motion.dl>
      </Container>
    </section>
  );
}
