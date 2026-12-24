import Link from 'next/link';
import { Bell, Home, MessageCircle, Share2, UserRound } from 'lucide-react';
import { AuthGate } from '@/components/auth/auth-gate';
import { RealtimeBridge } from '@/components/realtime/realtime-bridge';
import { ThemeSync } from '@/components/settings/theme-sync';

const links = [['/dashboard', 'Accueil', Home], ['/messages', 'Messages', MessageCircle], ['/share', 'Partager', Share2], ['/profile', 'Profil', UserRound]] as const;

export default function DashboardLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <AuthGate>
      <div className="min-h-screen bg-[var(--anonym-background)]">
        <ThemeSync />
        <div className="fixed right-4 top-4 z-30 rounded-full border border-[var(--anonym-border)] bg-[var(--anonym-surface)] px-3 py-1.5 shadow-sm"><RealtimeBridge /></div>
        <aside className="fixed inset-y-0 left-0 z-20 hidden w-64 border-r border-[var(--anonym-border)] bg-[var(--anonym-surface)] p-5 lg:block">
          <Link href="/dashboard" className="flex items-center gap-3 px-3 font-bold"><span className="flex h-10 w-10 items-center justify-center rounded-[var(--anonym-radius-md)] bg-[var(--anonym-primary)] text-white">A</span> ANONYM</Link>
          <nav className="mt-12 space-y-2" aria-label="Navigation du compte">
            {links.map(([href, label, Icon]) => <Link key={href} href={href} className="flex items-center gap-3 rounded-[var(--anonym-radius-md)] px-3 py-3 text-sm font-semibold text-[var(--anonym-muted)] hover:bg-purple-50 hover:text-[var(--anonym-primary)] dark:hover:bg-purple-950/30"><Icon size={19} aria-hidden="true" />{label}</Link>)}
          </nav>
          <Link href="/settings" className="mt-8 block px-3 text-sm font-semibold text-[var(--anonym-muted)] hover:text-[var(--anonym-primary)]">Paramètres</Link>
        </aside>
        <div className="lg:pl-64">
          <header className="sticky top-0 z-10 border-b border-[var(--anonym-border)] bg-[var(--anonym-background)]/90 px-4 py-4 backdrop-blur sm:px-6 lg:hidden">
            <div className="flex items-center justify-between"><Link href="/dashboard" className="flex items-center gap-2 font-bold"><span className="flex h-9 w-9 items-center justify-center rounded-lg bg-[var(--anonym-primary)] text-white">A</span> ANONYM</Link><Bell size={20} className="text-[var(--anonym-muted)]" aria-label="Notifications" /></div>
          </header>
          <main className="mx-auto max-w-6xl px-4 py-6 pb-28 sm:px-6 lg:px-10 lg:pb-10">{children}</main>
          <nav className="fixed inset-x-0 bottom-0 z-20 grid grid-cols-4 border-t border-[var(--anonym-border)] bg-[var(--anonym-surface)]/95 py-2 backdrop-blur lg:hidden" aria-label="Navigation principale">
            {links.map(([href, label, Icon]) => <Link key={href} href={href} className="flex flex-col items-center gap-1 py-1 text-[10px] font-semibold text-[var(--anonym-muted)]"><Icon size={19} aria-hidden="true" />{label}</Link>)}
          </nav>
        </div>
      </div>
    </AuthGate>
  );
}
