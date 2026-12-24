import { ImageResponse } from 'next/og';
import { getPublicProfile } from '@/lib/api/public';

export const runtime = 'nodejs';
export const size = { width: 1200, height: 630 };
export const contentType = 'image/png';

export default async function OpenGraphProfileImage({ params }: { params: Promise<{ username: string }> }) {
  const { username } = await params; let name = `@${username}`;
  try { const profile = await getPublicProfile(username); name = profile.displayName || `@${profile.username}`; } catch { /* use slug fallback */ }
  return new ImageResponse(<div style={{ background: '#f8fafc', color: '#0f172a', width: '100%', height: '100%', display: 'flex', flexDirection: 'column', justifyContent: 'center', alignItems: 'center', padding: '72px', fontFamily: 'Arial' }}><div style={{ width: 110, height: 110, borderRadius: 55, background: '#6b21a8', color: 'white', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 56, fontWeight: 700 }}>{name.charAt(0).toUpperCase()}</div><div style={{ marginTop: 28, fontSize: 54, fontWeight: 700 }}>{name}</div><div style={{ marginTop: 18, fontSize: 28, color: '#64748b' }}>Envoie un message anonyme sur ANONYM</div></div>, { ...size });
}
