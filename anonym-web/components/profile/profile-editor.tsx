'use client';

import { useEffect, useState, type ChangeEvent } from 'react';
import Image from 'next/image';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Copy, Link2, Save, UserRound } from 'lucide-react';
import { useRouter } from 'next/navigation';
import { AnonymButton } from '@/components/anonym/anonym-button';
import { AnonymCard } from '@/components/anonym/anonym-card';
import { AnonymTextField } from '@/components/anonym/anonym-text-field';
import { getMyProfile, logout } from '@/lib/api/auth';
import { getMyLink, toggleLink, updateProfile } from '@/lib/api/private';
import { getFrenchError } from '@/lib/api/errors';
import { buildPublicLinkUrl } from '@/lib/sharing/public-link';
import { PublicLinkQr } from '@/components/sharing/public-link-qr';

export function ProfileEditor() {
  const router = useRouter(); const client = useQueryClient();
  const profile = useQuery({ queryKey: ['profile'], queryFn: getMyProfile }); const link = useQuery({ queryKey: ['anonymous-link'], queryFn: getMyLink });
  const [username, setUsername] = useState(''); const [displayName, setDisplayName] = useState(''); const [biography, setBiography] = useState(''); const [notice, setNotice] = useState(''); const [error, setError] = useState('');
  // The query is asynchronous; synchronize the editable draft when the profile arrives.
  // eslint-disable-next-line react-hooks/set-state-in-effect
  useEffect(() => { if (profile.data) { setUsername(profile.data.username); setDisplayName(profile.data.displayName || ''); setBiography(profile.data.biography || ''); } }, [profile.data]);
  const save = useMutation({ mutationFn: () => updateProfile({ username, displayName, biography }), onSuccess: async () => { setError(''); if (profile.data && username !== profile.data.username) { await logout(); router.replace('/login?usernameChanged=1'); return; } setNotice('Profil mis à jour.'); client.invalidateQueries({ queryKey: ['profile'] }); }, onError: (requestError) => setError(getFrenchError(requestError)) });
  const status = useMutation({ mutationFn: toggleLink, onSuccess: () => client.invalidateQueries({ queryKey: ['anonymous-link'] }), onError: (requestError) => setError(getFrenchError(requestError)) });
  const publicLink = link.data ? buildPublicLinkUrl(link.data.publicToken) : '';
  const copy = async () => { if (publicLink) { await navigator.clipboard.writeText(publicLink); setNotice('Lien copié dans le presse-papiers.'); } };
  const signOut = async () => { await logout(); router.replace('/login'); };
  if (profile.isLoading || link.isLoading) return <AnonymCard>Chargement de ton profil...</AnonymCard>;
  if (profile.isError || link.isError || !profile.data || !link.data) return <AnonymCard><p role="alert">{getFrenchError(profile.error || link.error)}</p></AnonymCard>;
  return (
    <div className="space-y-6">
      <div><p className="text-sm text-[var(--anonym-muted)]">Ton espace</p><h1 className="text-3xl font-bold tracking-tight">Profil</h1></div>
      <AnonymCard><div className="flex flex-col items-center text-center"><span className="flex h-24 w-24 items-center justify-center overflow-hidden rounded-full bg-purple-100 text-[var(--anonym-primary)] dark:bg-purple-950/40">{profile.data.avatarUrl ? <Image src={profile.data.avatarUrl} alt="" width={96} height={96} unoptimized className="h-full w-full object-cover" /> : <UserRound size={38} aria-hidden="true" />}</span><h2 className="mt-4 text-xl font-bold">@{profile.data.username}</h2><p className="mt-1 text-sm text-[var(--anonym-muted)]">Compte ANONYM</p></div><div className="mt-8 space-y-5"><AnonymTextField label="Nom d’utilisateur" value={username} onChange={(event: ChangeEvent<HTMLInputElement>) => setUsername(event.target.value)} maxLength={50} /><p className="-mt-3 text-xs text-[var(--anonym-muted)]">Modifier ce nom change ton URL publique et demande une nouvelle connexion.</p><AnonymTextField label="Nom affiché" value={displayName} onChange={(event: ChangeEvent<HTMLInputElement>) => setDisplayName(event.target.value)} maxLength={100} /><AnonymTextField label="Biographie" multiline value={biography} onChange={(event: ChangeEvent<HTMLTextAreaElement>) => setBiography(event.target.value)} maxLength={500} />{notice ? <p className="text-sm text-emerald-700 dark:text-emerald-300">{notice}</p> : null}{error ? <p role="alert" className="text-sm text-[var(--anonym-error)]">{error}</p> : null}<AnonymButton onClick={() => save.mutate()} disabled={save.isPending}><Save size={17} aria-hidden="true" />{save.isPending ? 'Enregistrement...' : 'Enregistrer'}</AnonymButton></div></AnonymCard>
      <AnonymCard><div className="flex flex-col gap-5 sm:flex-row sm:items-center sm:justify-between"><div className="min-w-0 flex-1"><div className="flex items-center gap-2 font-bold"><Link2 size={18} className="text-[var(--anonym-primary)]" aria-hidden="true" />Lien personnel</div><p className="mt-2 break-all text-sm text-[var(--anonym-muted)]">{publicLink}</p><div className="mt-5 flex flex-wrap gap-3"><AnonymButton variant="outline" onClick={copy}><Copy size={16} aria-hidden="true" />Copier</AnonymButton><AnonymButton variant="secondary" onClick={() => status.mutate(!link.data.isActive)} disabled={status.isPending}>{link.data.isActive ? 'Désactiver le lien' : 'Activer le lien'}</AnonymButton></div></div><div className="flex flex-col items-center gap-2"><PublicLinkQr value={publicLink} /><span className="text-xs text-[var(--anonym-muted)]">Scanne pour envoyer un message</span></div><span className={`self-start rounded-full px-3 py-1 text-xs font-bold sm:self-center ${link.data.isActive ? 'bg-emerald-100 text-emerald-700' : 'bg-red-100 text-red-700'}`}>{link.data.isActive ? 'Actif' : 'Inactif'}</span></div></AnonymCard>
      <AnonymButton variant="ghost" onClick={signOut} className="text-[var(--anonym-error)]">Se déconnecter</AnonymButton>
    </div>
  );
}
