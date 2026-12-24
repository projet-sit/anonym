import type { MetadataRoute } from 'next';

export default function robots(): MetadataRoute.Robots {
  const base = process.env.NEXT_PUBLIC_APP_URL
    ?? (process.env.VERCEL_URL ? `https://${process.env.VERCEL_URL}` : 'http://localhost:3000');
  return { rules: [{ userAgent: '*', allow: '/', disallow: ['/dashboard', '/messages', '/share', '/profile', '/settings', '/login', '/register', '/forgot-password', '/api/'] }], sitemap: `${base}/sitemap.xml` };
}
