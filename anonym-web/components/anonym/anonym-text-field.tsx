import type { InputHTMLAttributes, TextareaHTMLAttributes } from 'react';
import { cn } from '@/lib/design/cn';

type Props = (InputHTMLAttributes<HTMLInputElement> | TextareaHTMLAttributes<HTMLTextAreaElement>) & { label: string; error?: string; multiline?: boolean };

export function AnonymTextField({ label, error, multiline, className, id, ...props }: Props) {
  const fieldId = id ?? label.toLowerCase().replace(/[^a-z0-9]+/g, '-');
  const shared = cn('mt-2 w-full rounded-[var(--anonym-radius-md)] border border-[var(--anonym-border)] bg-[var(--anonym-surface)] px-4 py-3 text-[var(--anonym-text)] placeholder:text-[var(--anonym-muted)] focus:border-[var(--anonym-primary)] focus:ring-2 focus:ring-purple-200 dark:focus:ring-purple-900/50', error && 'border-[var(--anonym-error)]', className);
  return (
    <label htmlFor={fieldId} className="block text-sm font-medium text-[var(--anonym-text)]">
      {label}
      {multiline ? <textarea id={fieldId} className={cn(shared, 'min-h-32 resize-y')} aria-invalid={Boolean(error)} {...props as TextareaHTMLAttributes<HTMLTextAreaElement>} /> : <input id={fieldId} className={shared} aria-invalid={Boolean(error)} {...props as InputHTMLAttributes<HTMLInputElement>} />}
      {error ? <span className="mt-1 block text-xs text-[var(--anonym-error)]">{error}</span> : null}
    </label>
  );
}
