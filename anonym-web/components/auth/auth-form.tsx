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
import { z } from 'zod';

const loginSchema = z.object({ emailOrUsername: z.string().min(1, 'Renseigne ton email ou nom d’utilisateur.'), password: z.string().min(8, 'Le mot de passe doit contenir au moins 8 caractères.') });
const registerSchema = z.object({ email: z.string().email('Renseigne une adresse email valide.'), username: z.string().regex(/^[a-zA-Z0-9_]{3,50}$/, '3 à 50 caractères : lettres, chiffres ou underscore.'), password: z.string().min(8, 'Le mot de passe doit contenir au moins 8 caractères.') });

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
    try { if (isLogin) await login(values.emailOrUsername, values.password); else await register(values.email, values.username, values.password); router.push('/dashboard'); }
    catch (requestError) { setError(getFrenchError(requestError, 'Impossible de te connecter pour le moment.')); }
    finally { setLoading(false); }
  }

  return <main className="flex min-h-screen items-center justify-center px-4 py-8"><AnonymCard className="w-full max-w-md p-6 sm:p-8"><Link href="/" className="mx-auto flex w-fit items-center gap-2 font-bold tracking-tight"><span className="flex h-10 w-10 items-center justify-center rounded-[var(--anonym-radius-md)] bg-[var(--anonym-primary)] text-white">A</span> ANONYM</Link><div className="mt-8 text-center"><h1 className="text-2xl font-bold">{isLogin ? 'Connexion' : 'Créer ton compte'}</h1><p className="mt-2 text-sm text-[var(--anonym-muted)]">{isLogin ? 'Retrouve tes messages anonymes.' : 'Crée ton lien personnel en quelques secondes.'}</p></div><form className="mt-8 space-y-5" onSubmit={handleSubmit(submit)}>{isLogin ? <AnonymTextField label="Email ou nom d’utilisateur" {...field('emailOrUsername')} error={errors.emailOrUsername?.message} /> : <><AnonymTextField label="Email" type="email" autoComplete="email" {...field('email')} error={errors.email?.message} /><AnonymTextField label="Nom d’utilisateur" autoComplete="username" {...field('username')} error={errors.username?.message} /></>}<AnonymTextField label="Mot de passe" type="password" autoComplete={isLogin ? 'current-password' : 'new-password'} {...field('password')} error={errors.password?.message} />{isLogin ? <Link className="block text-right text-sm font-semibold text-[var(--anonym-primary)]" href="/forgot-password">Mot de passe oublié ?</Link> : null}{error ? <p role="alert" className="rounded-lg bg-red-50 p-3 text-sm text-red-700 dark:bg-red-950/30 dark:text-red-200">{error}</p> : null}<AnonymButton type="submit" className="w-full" disabled={loading}>{loading ? 'Chargement...' : isLogin ? 'Se connecter' : 'S’inscrire'}</AnonymButton></form><p className="mt-6 text-center text-sm text-[var(--anonym-muted)]">{isLogin ? <>Pas encore de compte ? <Link href="/register" className="font-semibold text-[var(--anonym-primary)]">S’inscrire</Link></> : <>Déjà un compte ? <Link href="/login" className="font-semibold text-[var(--anonym-primary)]">Se connecter</Link></>}</p></AnonymCard></main>;
}
