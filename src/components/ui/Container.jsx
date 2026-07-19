import clsx from 'clsx';

export function Container({ as: Tag = 'div', className, children }) {
  return <Tag className={clsx('mx-auto w-full max-w-6xl px-6', className)}>{children}</Tag>;
}
