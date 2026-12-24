import type { Metadata } from 'next';
import { notFound, redirect } from 'next/navigation';
import { PublicMessageForm } from './public-message-form';
import { getPublicProfile } from '@/lib/api/public';

type Props = { params: Promise<{ username: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { username } = await params;
  try {
    const profile = await getPublicProfile(username);
    const name = profile.displayName || `@${profile.username}`;
    return {
      title: `${name} sur ANONYM`,
      description: `Envoie un message anonyme à ${name} sur ANONYM.`,
      alternates: { canonical: `/u/${profile.username}` },
      openGraph: { title: `${name} sur ANONYM`, description: `Envoie un message anonyme à ${name} sur ANONYM.`, type: 'website' },
      twitter: { card: 'summary_large_image', title: `${name} sur ANONYM`, description: `Envoie un message anonyme à ${name} sur ANONYM.` },
    };
  } catch { return { title: 'Profil introuvable · ANONYM', robots: { index: false, follow: false } }; }
}

export default async function PublicProfilePage({ params }: Props) {
  const { username } = await params;
  let profile;
  try { profile = await getPublicProfile(username); } catch {
    try {
      const legacy = await (await import('@/lib/api/public')).getPublicLink(username);
      redirect(`/u/${legacy.username}`);
    } catch { notFound(); }
  }
  return <PublicMessageForm profile={profile} />;
}
