import type { Metadata } from 'next';
import './globals.css';
import { Providers } from '@/components/providers';

const appUrl = process.env.NEXT_PUBLIC_APP_URL
  ?? (process.env.VERCEL_URL ? `https://${process.env.VERCEL_URL}` : 'http://localhost:3000');

export const metadata: Metadata = {
  metadataBase: new URL(appUrl),
  title: { default: 'ANONYM', template: '%s · ANONYM' },
  description: 'Reçois des messages anonymes et partage ton lien ANONYM.',
  applicationName: 'ANONYM',
  robots: { index: false, follow: false },
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="fr">
      <body><Providers>{children}</Providers></body>
    </html>
  );
}
