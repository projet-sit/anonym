'use client';

import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { AnonymButton } from '@/components/anonym/anonym-button';
import { AnonymCard } from '@/components/anonym/anonym-card';
import { AnonymTextField } from '@/components/anonym/anonym-text-field';
import { getFrenchError } from '@/lib/api/errors';
import { login, register } from '@/lib/api/auth';
import { loginSchema, registerSchema } from '@/lib/api/auth-validation';

export function AuthForm({ mode }: { mode: 'login' | 'register' }) {
  const router = useRouter();
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  const { register: field, handleSubmit, formState: { errors } } = useForm<Record<string, string>>();
  const isLogin = mode === 'login';

  async function submit(values: Record<string, string>) {
    const parsed = (isLogin ? loginSchema : registerSchema).safeParse(values);
    if (!parsed.success) { setError(parsed.error.issues[0]?.message ?? 'Vérifie les informations saisies.'); return; }
    setError(''); setLoading(true);
    try { if (isLogin) await login(parsed.data.username, parsed.data.password); else await register(parsed.data.username, parsed.data.password); router.replace('/dashboard'); }
    catch (requestError) { setError(getFrenchError(requestError, 'Impossible de te connecter pour le moment.')); }
    finally { setLoading(false); }
  }

  return <main className="flex min-h-screen items-center justify-center px-4 py-8"><AnonymCard className="w-full max-w-md p-6 sm:p-8"><Link href="/" className="mx-auto block w-fit font-bold tracking-tight">ANONYM</Link><div className="mt-8 text-center"><h1 className="text-2xl font-bold">{isLogin ? 'Connexion' : 'Créer ton compte'}</h1><p className="mt-2 text-sm text-[var(--anonym-muted)]">{isLogin ? 'Utilise ton nom d’utilisateur et ton mot de passe.' : 'Crée ton espace avec un nom d’utilisateur et un mot de passe.'}</p></div><form className="mt-8 space-y-5" onSubmit={handleSubmit(submit)}><AnonymTextField label="Nom d’utilisateur" autoComplete="username" {...field('username')} error={errors.username?.message} /><AnonymTextField label="Mot de passe" type="password" autoComplete={isLogin ? 'current-password' : 'new-password'} {...field('password')} error={errors.password?.message} />{isLogin ? <Link className="block text-right text-sm font-semibold text-[var(--anonym-primary)]" href="/forgot-password">Mot de passe oublié ?</Link> : null}{error ? <p role="alert" className="rounded-lg bg-red-50 p-3 text-sm text-red-700 dark:bg-red-950/30 dark:text-red-200">{error}</p> : null}<AnonymButton type="submit" className="w-full" disabled={loading}>{loading ? 'Chargement...' : isLogin ? 'Se connecter' : 'Créer mon compte'}</AnonymButton></form><p className="mt-6 text-center text-sm text-[var(--anonym-muted)]">{isLogin ? <>Pas encore de compte ? <Link href="/register" className="font-semibold text-[var(--anonym-primary)]">Créer un compte</Link></> : <>Déjà un compte ? <Link href="/login" className="font-semibold text-[var(--anonym-primary)]">Se connecter</Link></>}</p></AnonymCard></main>;
}
