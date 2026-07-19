import clsx from 'clsx';
import { Link } from 'react-router-dom';

const variants = {
  primary:
    'bg-accent text-white hover:bg-accent/90 dark:bg-accent-dark dark:text-surface-dark dark:hover:bg-accent-dark/90',
  secondary:
    'border border-border bg-surface text-ink hover:bg-surface-alt dark:border-border-dark dark:bg-surface-dark dark:text-ink-dark dark:hover:bg-surface-alt-dark',
  ghost: 'text-ink hover:bg-surface-alt dark:text-ink-dark dark:hover:bg-surface-alt-dark',
};

export function Button({ href, variant = 'primary', className, children, download, ...props }) {
  const classes = clsx(
    'focus-ring inline-flex items-center justify-center gap-2 rounded-lg px-5 py-2.5 text-sm font-semibold transition-colors',
    variants[variant],
    className,
  );

  if (!href) {
    return (
      <button className={classes} {...props}>
        {children}
      </button>
    );
  }

  const isExternal = /^https?:\/\//.test(href) || download;
  const isHashOnHome = href.startsWith('/#');

  if (isExternal) {
    return (
      <a
        href={href}
        className={classes}
        download={download}
        target={download ? undefined : '_blank'}
        rel={download ? undefined : 'noreferrer'}
        {...props}
      >
        {children}
      </a>
    );
  }

  if (isHashOnHome) {
    return (
      <a href={href.replace('/#', '#')} className={classes} {...props}>
        {children}
      </a>
    );
  }

  return (
    <Link to={href} className={classes} {...props}>
      {children}
    </Link>
  );
}
