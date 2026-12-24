import Link from 'next/link';
import { ArrowRight, MessageCircle, ShieldCheck, Sparkles } from 'lucide-react';
import { AnonymButton } from '@/components/anonym/anonym-button';
import { AnonymCard } from '@/components/anonym/anonym-card';

export default function HomePage() {
  return (
    <main className="min-h-screen px-4 py-8 sm:px-6 lg:px-10">
      <div className="mx-auto flex max-w-6xl flex-col gap-20">
        <header className="flex items-center justify-between">
          <Link href="/" className="flex items-center gap-3 font-bold tracking-tight" aria-label="ANONYM, accueil">
            <span className="flex h-10 w-10 items-center justify-center rounded-[var(--anonym-radius-md)] bg-[var(--anonym-primary)] text-white">A</span>
            <span className="text-lg">ANONYM</span>
          </Link>
          <nav className="flex items-center gap-2" aria-label="Navigation principale">
            <Link href="/login" className="rounded-lg px-4 py-2 text-sm font-semibold text-[var(--anonym-primary)] hover:bg-purple-50 dark:hover:bg-purple-950/30">Connexion</Link>
            <Link href="/register"><AnonymButton>S’inscrire <ArrowRight size={16} aria-hidden="true" /></AnonymButton></Link>
          </nav>
        </header>

        <section className="grid items-center gap-12 lg:grid-cols-[1.1fr_.9fr]">
          <div>
            <div className="mb-5 inline-flex items-center gap-2 rounded-full bg-purple-100 px-3 py-1.5 text-xs font-semibold text-[var(--anonym-primary)] dark:bg-purple-950/40 dark:text-purple-200"><Sparkles size={14} aria-hidden="true" /> Ta boîte à messages anonymes</div>
            <h1 className="max-w-2xl text-4xl font-bold tracking-tight sm:text-5xl lg:text-6xl">Reçois les mots qu’on n’ose pas toujours te dire.</h1>
            <p className="mt-6 max-w-xl text-base leading-7 text-[var(--anonym-muted)] sm:text-lg">Crée ton lien ANONYM, partage-le où tu veux et découvre les messages de ton entourage, en toute simplicité.</p>
            <div className="mt-8 flex flex-col gap-3 sm:flex-row"><Link href="/register"><AnonymButton className="w-full sm:w-auto">Créer mon lien <ArrowRight size={17} aria-hidden="true" /></AnonymButton></Link><Link href="/login"><AnonymButton variant="outline" className="w-full sm:w-auto">J’ai déjà un compte</AnonymButton></Link></div>
          </div>
          <AnonymCard className="relative overflow-hidden border-purple-100 p-6 dark:border-purple-900/50 sm:p-8">
            <div className="absolute -right-16 -top-16 h-48 w-48 rounded-full bg-purple-200/70 blur-3xl dark:bg-purple-800/30" />
            <div className="relative space-y-4">
              <div className="flex items-center justify-between"><span className="text-sm font-semibold text-[var(--anonym-muted)]">Messages reçus</span><MessageCircle className="text-[var(--anonym-primary-light)]" size={20} aria-hidden="true" /></div>
              <div className="rounded-[var(--anonym-radius-lg)] bg-[var(--anonym-background)] p-5"><p className="text-base leading-7">Tu rends les journées plus légères sans même t’en rendre compte.</p><span className="mt-3 block text-xs text-[var(--anonym-muted)]">Message anonyme · maintenant</span></div>
              <div className="flex items-center gap-3 rounded-[var(--anonym-radius-lg)] bg-purple-50 p-4 text-sm text-[var(--anonym-primary)] dark:bg-purple-950/30 dark:text-purple-200"><ShieldCheck size={19} aria-hidden="true" /><span>Ton identité reste protégée.</span></div>
            </div>
          </AnonymCard>
        </section>

        <section className="grid gap-4 pb-8 sm:grid-cols-3" aria-label="Avantages ANONYM">
          {[['01', 'Un lien personnel', 'Partage une URL unique avec ton entourage.'], ['02', 'Des messages anonymes', 'Reçois des mots sincères sans créer de compte visiteur.'], ['03', 'Des souvenirs à partager', 'Transforme tes messages préférés en visuels brandés.']].map(([number, title, text]) => <AnonymCard key={number} className="p-5"><span className="text-xs font-bold text-[var(--anonym-primary-light)]">{number}</span><h2 className="mt-4 text-base font-bold">{title}</h2><p className="mt-2 text-sm leading-6 text-[var(--anonym-muted)]">{text}</p></AnonymCard>)}
        </section>
      </div>
    </main>
  );
}
