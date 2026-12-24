import type { ReactNode } from 'react';
import { Inbox } from 'lucide-react';

export function EmptyState({ title, description, action }: { title: string; description: string; action?: ReactNode }) {
  return (
    <div className="flex min-h-56 flex-col items-center justify-center rounded-[var(--anonym-radius-lg)] border border-dashed border-[var(--anonym-border)] bg-[var(--anonym-surface)] p-6 text-center">
      <span className="mb-4 rounded-full bg-purple-100 p-4 text-[var(--anonym-primary)] dark:bg-purple-950/40"><Inbox aria-hidden="true" /></span>
      <h2 className="text-lg font-bold">{title}</h2>
      <p className="mt-2 max-w-md text-sm text-[var(--anonym-muted)]">{description}</p>
      {action ? <div className="mt-5">{action}</div> : null}
    </div>
  );
}
