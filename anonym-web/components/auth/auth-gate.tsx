'use client';

import { useEffect, useState } from 'react';
import { usePathname, useRouter } from 'next/navigation';
import { refreshSession } from '@/lib/api/auth';
import { getAccessToken } from '@/lib/api/client';
import { ApiError } from '@/lib/api/errors';

export function AuthGate({ children }: Readonly<{ children: React.ReactNode }>) {
  const router = useRouter();
  const pathname = usePathname();
  const [ready, setReady] = useState(() => Boolean(getAccessToken()));
  const [initialPath] = useState(pathname);
  useEffect(() => {
    let active = true;
    if (getAccessToken()) {
      return () => { active = false; };
    }
    refreshSession().then(() => { if (active) setReady(true); }).catch((error: unknown) => {
      if (!active) return;
      if (error instanceof ApiError && error.status !== 401) console.warn('Session indisponible', error.code);
      router.replace(`/login?next=${encodeURIComponent(initialPath)}`);
    });
    return () => { active = false; };
  }, [initialPath, router]);
  if (!ready) return <div className="flex min-h-[60vh] items-center justify-center text-sm text-[var(--anonym-muted)]">Chargement de ton espace...</div>;
  return children;
}
