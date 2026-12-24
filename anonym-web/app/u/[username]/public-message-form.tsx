'use client';

import { useState, type ChangeEvent } from 'react';
import Image from 'next/image';
import { Check, LockKeyhole, Send } from 'lucide-react';
import { AnonymButton } from '@/components/anonym/anonym-button';
import { AnonymCard } from '@/components/anonym/anonym-card';
import { AnonymTextField } from '@/components/anonym/anonym-text-field';
import { getFrenchError } from '@/lib/api/errors';
import { sendAnonymousMessage } from '@/lib/api/public';
import type { PublicProfile } from '@/lib/api/types';

export function PublicMessageForm({ profile }: { profile: PublicProfile }) {
  const [content, setContent] = useState('');
  const [signature, setSignature] = useState('');
  const [status, setStatus] = useState<'idle' | 'sending' | 'success' | 'error'>(profile.isActive ? 'idle' : 'error');
  const [error, setError] = useState(profile.isActive ? '' : 'Ce lien ne reçoit pas de nouveaux messages pour le moment.');

  async function submit(event: React.FormEvent) {
    event.preventDefault();
    if (content.trim().length === 0 || content.length > 500 || !profile.isActive) return;
    setStatus('sending'); setError('');
    try { await sendAnonymousMessage(profile.username, content.trim(), signature.trim()); setContent(''); setSignature(''); setStatus('success'); }
    catch (requestError) { setStatus('error'); setError(getFrenchError(requestError)); }
  }

  const displayName = profile.displayName || `@${profile.username}`;
  return (
    <main className="min-h-screen px-4 py-8 sm:px-6">
      <div className="mx-auto flex min-h-[calc(100vh-4rem)] max-w-lg items-center justify-center">
        <AnonymCard className="w-full p-6 sm:p-8">
          <div className="text-center">
            <div className="mx-auto flex h-20 w-20 items-center justify-center overflow-hidden rounded-full bg-purple-100 text-2xl font-bold text-[var(--anonym-primary)] dark:bg-purple-950/40">{profile.avatarUrl ? <Image src={profile.avatarUrl} alt="" width={80} height={80} unoptimized className="h-full w-full object-cover" /> : displayName.charAt(0).toUpperCase()}</div>
            <p className="mt-5 text-sm font-medium text-[var(--anonym-muted)]">Écris à</p>
            <h1 className="mt-1 text-2xl font-bold">{displayName}</h1>
            <p className="mt-2 text-sm text-[var(--anonym-muted)]">{profile.biography || 'Un message anonyme, sincère et bienveillant.'}</p>
          </div>
          {status === 'success' ? <div className="mt-8 rounded-[var(--anonym-radius-md)] bg-emerald-50 p-6 text-center text-emerald-800 dark:bg-emerald-950/30 dark:text-emerald-200"><Check className="mx-auto" size={28} aria-hidden="true" /><h2 className="mt-3 font-bold">Message envoyé !</h2><p className="mt-1 text-sm">Merci pour ton message. Il restera anonyme.</p><AnonymButton className="mt-5" onClick={() => setStatus('idle')}>Envoyer un autre message</AnonymButton></div> : <form className="mt-8 space-y-5" onSubmit={submit}><AnonymTextField label="Ton message" multiline maxLength={500} value={content} onChange={(event: ChangeEvent<HTMLTextAreaElement>) => setContent(event.target.value)} placeholder="Écris quelque chose..." disabled={!profile.isActive || status === 'sending'} /><p className="-mt-3 text-right text-xs text-[var(--anonym-muted)]">{content.length}/500</p><AnonymTextField label="Signature facultative" value={signature} onChange={(event: ChangeEvent<HTMLInputElement>) => setSignature(event.target.value)} placeholder="Un ami, ta collègue..." maxLength={100} disabled={!profile.isActive || status === 'sending'} />{error ? <p className="rounded-lg bg-red-50 p-3 text-sm text-red-700 dark:bg-red-950/30 dark:text-red-200" role="alert">{error}</p> : null}<AnonymButton type="submit" className="w-full" disabled={!profile.isActive || status === 'sending' || content.trim().length === 0}>{status === 'sending' ? 'Envoi...' : <><Send size={17} aria-hidden="true" /> Envoyer anonymement</>}</AnonymButton></form>}
          <div className="mt-6 flex items-center justify-center gap-2 text-xs text-[var(--anonym-muted)]"><LockKeyhole size={14} aria-hidden="true" /> Ton identité reste privée</div>
          <p className="mt-5 text-center text-xs font-semibold tracking-[0.2em] text-[var(--anonym-primary-light)]">ANONYM</p>
        </AnonymCard>
      </div>
    </main>
  );
}
