'use client';

import { useEffect } from 'react';
import { useQuery } from '@tanstack/react-query';
import { getSettings } from '@/lib/api/private';

export function ThemeSync() {
  const settings = useQuery({ queryKey: ['settings'], queryFn: getSettings });
  useEffect(() => {
    if (!settings.data) return;
    document.documentElement.dataset.theme = settings.data.theme === 'system' ? '' : settings.data.theme;
  }, [settings.data]);
  return null;
}
