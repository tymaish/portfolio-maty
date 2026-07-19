import { Search } from 'lucide-react';
import clsx from 'clsx';

export function ProjectFilterBar({ categories, activeCategory, onCategoryChange, search, onSearchChange }) {
  return (
    <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
      <div className="flex flex-wrap gap-2">
        {categories.map((category) => (
          <button
            key={category}
            type="button"
            aria-pressed={activeCategory === category}
            onClick={() => onCategoryChange(category)}
            className={clsx(
              'focus-ring rounded-full px-4 py-1.5 text-sm font-medium transition-colors',
              activeCategory === category
                ? 'bg-accent text-white dark:bg-accent-dark dark:text-surface-dark'
                : 'bg-surface-alt text-ink-muted hover:text-ink dark:bg-surface-alt-dark dark:text-ink-muted-dark dark:hover:text-ink-dark',
            )}
          >
            {category}
          </button>
        ))}
      </div>

      <label className="relative w-full sm:w-64">
        <span className="sr-only">Rechercher un projet</span>
        <Search
          className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-ink-muted dark:text-ink-muted-dark"
          aria-hidden="true"
        />
        <input
          type="search"
          value={search}
          onChange={(event) => onSearchChange(event.target.value)}
          placeholder="Rechercher..."
          className="focus-ring w-full rounded-lg border border-border bg-surface py-2 pl-9 pr-3 text-sm text-ink placeholder:text-ink-muted dark:border-border-dark dark:bg-surface-dark dark:text-ink-dark dark:placeholder:text-ink-muted-dark"
        />
      </label>
    </div>
  );
}
