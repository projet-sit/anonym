import type { HTMLAttributes } from 'react';
import { cn } from '@/lib/design/cn';

export function AnonymCard({ className, ...props }: HTMLAttributes<HTMLDivElement>) {
  return <div className={cn('rounded-[var(--anonym-radius-lg)] border border-[var(--anonym-border)] bg-[var(--anonym-surface)] p-5 shadow-sm', className)} {...props} />;
}
