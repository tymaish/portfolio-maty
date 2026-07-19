import { motion } from 'framer-motion';

export function TimelineStep({ index, title, description, isLast }) {
  return (
    <li className="relative pb-10 pl-10 last:pb-0">
      {!isLast && (
        <motion.span
          initial={{ scaleY: 0 }}
          whileInView={{ scaleY: 1 }}
          viewport={{ once: true, amount: 0.8 }}
          transition={{ duration: 0.6, delay: index * 0.1 }}
          style={{ originY: 0 }}
          className="absolute left-[15px] top-8 h-full w-px bg-border dark:bg-border-dark"
        />
      )}
      <motion.span
        initial={{ opacity: 0, scale: 0.6 }}
        whileInView={{ opacity: 1, scale: 1 }}
        viewport={{ once: true, amount: 0.8 }}
        transition={{ duration: 0.3, delay: index * 0.1 }}
        className="absolute left-0 top-1 flex h-8 w-8 items-center justify-center rounded-full bg-accent text-sm font-semibold text-white dark:bg-accent-dark dark:text-surface-dark"
      >
        {index + 1}
      </motion.span>
      <motion.div
        initial={{ opacity: 0, y: 12 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true, amount: 0.6 }}
        transition={{ duration: 0.4, delay: index * 0.1 + 0.1 }}
      >
        <h3 className="font-semibold text-ink dark:text-ink-dark">{title}</h3>
        <p className="mt-1 text-sm text-ink-muted dark:text-ink-muted-dark">{description}</p>
      </motion.div>
    </li>
  );
}
