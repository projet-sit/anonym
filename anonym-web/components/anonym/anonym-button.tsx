import type { ButtonHTMLAttributes } from 'react';
import { cn } from '@/lib/design/cn';

type Variant = 'primary' | 'secondary' | 'outline' | 'ghost';

const variants: Record<Variant, string> = {
  primary: 'bg-[var(--anonym-primary)] text-white shadow-sm hover:bg-[var(--anonym-primary-dark)]',
  secondary: 'bg-[var(--anonym-secondary)] text-white shadow-sm hover:bg-[var(--anonym-primary)]',
  outline: 'border border-[var(--anonym-primary)] text-[var(--anonym-primary)] hover:bg-purple-50 dark:hover:bg-purple-950/30',
  ghost: 'text-[var(--anonym-primary)] hover:bg-purple-50 dark:hover:bg-purple-950/30',
};

export function AnonymButton({ className, variant = 'primary', ...props }: ButtonHTMLAttributes<HTMLButtonElement> & { variant?: Variant }) {
  return (
    <button
      className={cn('inline-flex min-h-12 items-center justify-center gap-2 rounded-[var(--anonym-radius-md)] px-5 py-3 text-sm font-semibold transition-colors disabled:cursor-not-allowed disabled:opacity-60', variants[variant], className)}
      {...props}
    />
  );
}
