'use client';

import { useEffect, useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { AnonymButton } from '@/components/anonym/anonym-button';
import { AnonymCard } from '@/components/anonym/anonym-card';
import { getFrenchError } from '@/lib/api/errors';
import { getSettings, updateSettings } from '@/lib/api/private';
import type { UserSettings } from '@/lib/api/types';

export default function SettingsPage() {
  const client = useQueryClient(); const settings = useQuery({ queryKey: ['settings'], queryFn: getSettings }); const [draft, setDraft] = useState<UserSettings | null>(null); const [notice, setNotice] = useState('');
  // The form draft is initialized from the asynchronous settings query.
  // eslint-disable-next-line react-hooks/set-state-in-effect
  useEffect(() => { if (settings.data) setDraft(settings.data); }, [settings.data]);
  const save = useMutation({ mutationFn: () => draft ? updateSettings(draft) : Promise.reject(new Error('Paramètres indisponibles')), onSuccess: (data) => { setDraft(data); setNotice('Paramètres enregistrés.'); client.setQueryData(['settings'], data); }, onError: () => setNotice('Impossible d’enregistrer les paramètres.') });
  if (settings.isLoading || !draft) return <AnonymCard>Chargement de tes paramètres...</AnonymCard>;
  if (settings.isError) return <AnonymCard><p role="alert" className="text-sm text-[var(--anonym-error)]">{getFrenchError(settings.error)}</p></AnonymCard>;
  const setTheme = (theme: UserSettings['theme']) => setDraft({ ...draft, theme }); const setNotification = (key: string, value: boolean) => setDraft({ ...draft, notificationPreferences: { ...draft.notificationPreferences, [key]: value } });
  return <div className="space-y-6"><div><p className="text-sm text-[var(--anonym-muted)]">Personnalisation</p><h1 className="text-3xl font-bold tracking-tight">Paramètres</h1></div><AnonymCard><h2 className="font-bold">Thème de l’application</h2><div className="mt-4 flex flex-wrap gap-2">{(['system', 'light', 'dark'] as const).map((theme) => <button key={theme} type="button" onClick={() => setTheme(theme)} className={`rounded-full px-4 py-2 text-sm font-semibold ${draft.theme === theme ? 'bg-[var(--anonym-primary)] text-white' : 'border border-[var(--anonym-border)] text-[var(--anonym-muted)]'}`}>{theme === 'system' ? 'Système' : theme === 'light' ? 'Clair' : 'Sombre'}</button>)}</div></AnonymCard><AnonymCard><h2 className="font-bold">Notifications</h2><label className="mt-4 flex items-center justify-between gap-4 text-sm"><span>Recevoir les notifications de nouveaux messages</span><input type="checkbox" checked={draft.notificationPreferences.newMessages !== false} onChange={(event) => setNotification('newMessages', event.target.checked)} className="h-5 w-5 accent-[var(--anonym-primary)]" /></label></AnonymCard>{notice ? <p role="status" className="text-sm text-emerald-700 dark:text-emerald-300">{notice}</p> : null}<AnonymButton onClick={() => save.mutate()} disabled={save.isPending}>{save.isPending ? 'Enregistrement...' : 'Enregistrer les paramètres'}</AnonymButton></div>;
}
