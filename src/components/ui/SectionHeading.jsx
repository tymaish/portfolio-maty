import clsx from 'clsx';

export function SectionHeading({ id, eyebrow, title, description, align = 'left', level = 'h2' }) {
  const Heading = level;
  return (
    <div className={clsx('max-w-2xl', align === 'center' && 'mx-auto text-center')}>
      {eyebrow && (
        <p className="text-sm font-semibold uppercase tracking-wide text-accent dark:text-accent-dark">
          {eyebrow}
        </p>
      )}
      <Heading id={id} className="mt-2 text-3xl font-bold tracking-tight text-ink dark:text-ink-dark sm:text-4xl">
        {title}
      </Heading>
      {description && (
        <p className="mt-3 text-base text-ink-muted dark:text-ink-muted-dark">{description}</p>
      )}
    </div>
  );
}
