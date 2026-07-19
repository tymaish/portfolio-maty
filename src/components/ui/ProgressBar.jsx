import { motion, useReducedMotion } from 'framer-motion';

export function ProgressBar({ label, level }) {
  const shouldReduceMotion = useReducedMotion();

  return (
    <div>
      <div className="mb-1.5 flex items-center justify-between text-sm">
        <span className="font-medium text-ink dark:text-ink-dark">{label}</span>
        <span className="text-ink-muted dark:text-ink-muted-dark">{level}%</span>
      </div>
      <div className="h-2 w-full overflow-hidden rounded-full bg-surface-alt dark:bg-surface-alt-dark">
        <motion.div
          className="h-full rounded-full bg-accent dark:bg-accent-dark"
          initial={{ width: 0 }}
          whileInView={{ width: `${level}%` }}
          viewport={{ once: true, amount: 0.5 }}
          transition={shouldReduceMotion ? { duration: 0 } : { duration: 0.8, ease: 'easeOut' }}
        />
      </div>
    </div>
  );
}
