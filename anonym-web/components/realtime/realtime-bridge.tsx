'use client';

import { useEffect, useState } from 'react';
import { useQueryClient } from '@tanstack/react-query';
import { Wifi, WifiOff } from 'lucide-react';
import { getAccessToken, getApiBaseUrl } from '@/lib/api/client';

type Status = 'connecting' | 'connected' | 'offline';

export function RealtimeBridge() {
  const client = useQueryClient(); const [status, setStatus] = useState<Status>(() => getAccessToken() ? 'connecting' : 'offline');
  useEffect(() => {
    const token = getAccessToken();
    if (!token) return;
    let socket: WebSocket | null = null; let timer: ReturnType<typeof setTimeout> | undefined; let heartbeat: ReturnType<typeof setInterval> | undefined; let stopped = false; let attempt = 0;
    const connect = () => { if (stopped) return; setStatus('connecting'); const wsUrl = getApiBaseUrl().replace(/^http/, 'ws') + `/ws/notifications?token=${encodeURIComponent(token)}`; socket = new WebSocket(wsUrl); socket.onopen = () => { attempt = 0; setStatus('connected'); heartbeat = setInterval(() => { if (socket?.readyState === WebSocket.OPEN) socket.send('ping'); }, 25_000); }; socket.onmessage = () => { client.invalidateQueries({ queryKey: ['messages'] }); client.invalidateQueries({ queryKey: ['notifications'] }); client.invalidateQueries({ queryKey: ['profile'] }); }; socket.onerror = () => socket?.close(); socket.onclose = () => { if (heartbeat) clearInterval(heartbeat); heartbeat = undefined; if (!stopped) { setStatus('offline'); const delay = Math.min(20_000, 1_000 * 2 ** attempt); attempt += 1; timer = setTimeout(connect, delay); } }; };
    connect(); return () => { stopped = true; if (timer) clearTimeout(timer); if (heartbeat) clearInterval(heartbeat); socket?.close(); };
  }, [client]);
  return <span className={`inline-flex items-center gap-1.5 text-xs font-semibold ${status === 'connected' ? 'text-emerald-600' : status === 'offline' ? 'text-[var(--anonym-muted)]' : 'text-amber-600'}`} title={status === 'connected' ? 'Notifications en temps réel actives' : 'Connexion aux notifications en cours'}>{status === 'connected' ? <Wifi size={14} aria-hidden="true" /> : <WifiOff size={14} aria-hidden="true" />}{status === 'connected' ? 'En ligne' : status === 'offline' ? 'Hors ligne' : 'Connexion...'}</span>;
}
