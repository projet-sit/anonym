'use client';

import Link from 'next/link';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { AnonymButton } from '@/components/anonym/anonym-button';
import { AnonymCard } from '@/components/anonym/anonym-card';
import { AnonymTextField } from '@/components/anonym/anonym-text-field';
import { requestPasswordReset } from '@/lib/api/auth';
import { getFrenchError } from '@/lib/api/errors';
import { z } from 'zod';

const schema = z.object({ email: z.string().email('Renseigne une adresse email valide.') });
export default function ForgotPasswordPage() {
  const { register, handleSubmit, formState: { errors } } = useForm<{ email: string }>();
  const [message, setMessage] = useState(''); const [error, setError] = useState(''); const [loading, setLoading] = useState(false);
  async function submit(values: { email: string }) { const parsed = schema.safeParse(values); if (!parsed.success) { setError(parsed.error.issues[0]?.message ?? 'Email invalide.'); return; } setLoading(true); setError(''); try { const response = await requestPasswordReset(values.email); setMessage(response.message || 'Si ce compte existe, tu recevras les instructions.'); } catch (requestError) { setError(getFrenchError(requestError)); } finally { setLoading(false); } }
  return <main className="flex min-h-screen items-center justify-center px-4 py-8"><AnonymCard className="w-full max-w-md p-6 sm:p-8"><Link href="/login" className="text-sm font-semibold text-[var(--anonym-primary)]">← Retour à la connexion</Link><h1 className="mt-8 text-2xl font-bold">Mot de passe oublié</h1><p className="mt-2 text-sm leading-6 text-[var(--anonym-muted)]">Renseigne ton email pour recevoir les instructions de récupération.</p><form className="mt-8 space-y-5" onSubmit={handleSubmit(submit)}><AnonymTextField label="Email" type="email" autoComplete="email" {...register('email')} error={errors.email?.message} />{message ? <p className="rounded-lg bg-emerald-50 p-3 text-sm text-emerald-800 dark:bg-emerald-950/30 dark:text-emerald-200">{message}</p> : null}{error ? <p role="alert" className="rounded-lg bg-red-50 p-3 text-sm text-red-700 dark:bg-red-950/30 dark:text-red-200">{error}</p> : null}<AnonymButton className="w-full" disabled={loading}>{loading ? 'Envoi...' : 'Recevoir les instructions'}</AnonymButton></form></AnonymCard></main>;
}
