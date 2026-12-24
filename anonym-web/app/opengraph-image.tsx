import { ImageResponse } from 'next/og';

export const runtime = 'nodejs';
export const alt = 'ANONYM — Messagerie anonyme';
export const size = { width: 1200, height: 630 };
export const contentType = 'image/png';

export default function OpenGraphImage() {
  return new ImageResponse(<div style={{ background: '#6b21a8', color: 'white', width: '100%', height: '100%', display: 'flex', flexDirection: 'column', justifyContent: 'center', padding: '72px', fontFamily: 'Arial' }}><div style={{ fontSize: 42, fontWeight: 700 }}>ANONYM</div><div style={{ marginTop: 28, fontSize: 64, fontWeight: 700, lineHeight: 1.1 }}>Les mots qu’on n’ose pas toujours dire.</div><div style={{ marginTop: 28, fontSize: 28, color: '#e9d5ff' }}>Reçois des messages anonymes, simplement.</div></div>, { ...size });
}
