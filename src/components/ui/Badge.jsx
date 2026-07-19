import clsx from 'clsx';

const tones = {
  accent: 'bg-accent/10 text-accent dark:bg-accent-dark/10 dark:text-accent-dark',
  neutral: 'bg-surface-alt text-ink-muted dark:bg-surface-alt-dark dark:text-ink-muted-dark',
  upcoming: 'bg-amber-100 text-amber-800 dark:bg-amber-500/10 dark:text-amber-400',
};

export function Badge({ tone = 'neutral', className, children }) {
  return (
    <span
      className={clsx(
        'inline-flex items-center rounded-full px-3 py-1 text-xs font-medium',
        tones[tone],
        className,
      )}
    >
      {children}
    </span>
  );
}
