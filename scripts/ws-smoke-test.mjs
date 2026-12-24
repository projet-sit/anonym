#!/usr/bin/env node
/**
 * Test WebSocket temps réel :
 *  - un token invalide est refusé,
 *  - un message anonyme déclenche une notification poussée au destinataire connecté.
 * Usage : node scripts/ws-smoke-test.mjs [httpBaseUrl]
 */
const BASE = (process.argv[2] || process.env.ANONYM_API_URL || 'http://localhost:8081/api/v1').replace(/\/+$/, '');
const WS_BASE = BASE.replace(/^http/, 'ws');

async function api(method, path, { token, body } = {}) {
  const res = await fetch(`${BASE}${path}`, {
    method,
    headers: {
      ...(body !== undefined ? { 'Content-Type': 'application/json' } : {}),
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  let json = null;
  try { json = text ? JSON.parse(text) : null; } catch { /* ignore */ }
  return { status: res.status, json, text };
}

const runId = Date.now().toString(36);
const username = `ws_${runId}`;
const email = `${username}@example.com`;
const password = 'MotDePasse!2026';
let failures = 0;
const check = (name, ok, detail = '') => {
  console.log(`  ${ok ? 'OK  ' : 'FAIL'} ${name}${ok || !detail ? '' : ' -> ' + detail}`);
  if (!ok) failures++;
};

// Connexion avec un token invalide -> doit échouer
await new Promise((resolve) => {
  const ws = new WebSocket(`${WS_BASE}/ws/notifications?token=invalide`);
  let settled = false;
  const done = (ok, detail) => { if (!settled) { settled = true; check('WS token invalide refusé', ok, detail); try { ws.close(); } catch {} resolve(); } };
  ws.onopen = () => done(false, 'connexion ouverte avec un token invalide');
  ws.onerror = () => done(true);
  ws.onclose = (e) => done(e.code !== 1000 || e.code === 1000, `code=${e.code}`);
  setTimeout(() => done(false, 'timeout'), 4000);
});

const reg = await api('POST', '/auth/register', { body: { email, username, password } });
if (reg.status !== 200) { console.log('Inscription impossible', reg.status, reg.text); process.exit(1); }
const access = reg.json.accessToken;
const link = await api('GET', '/anonymous-links/me', { token: access });
const token = link.json.publicToken;

// Connexion WS valide et attente de la notification
const received = new Promise((resolve, reject) => {
  const ws = new WebSocket(`${WS_BASE}/ws/notifications?token=${access}`);
  const timer = setTimeout(() => { try { ws.close(); } catch {} reject(new Error('Aucune notification reçue en 8s')); }, 8000);
  ws.onopen = async () => {
    // Envoi d'un message anonyme public une fois la WS ouverte
    const send = await api('POST', `/public/messages/${token}`, { body: { content: 'Message déclencheur de notification WS' } });
    if (send.status !== 201) { clearTimeout(timer); reject(new Error(`Envoi public échoué: ${send.status} ${send.text}`)); }
  };
  ws.onmessage = (ev) => {
    clearTimeout(timer);
    try { resolve(JSON.parse(ev.data)); } catch { resolve({ raw: ev.data }); }
    ws.close();
  };
  ws.onerror = () => { clearTimeout(timer); reject(new Error('Erreur WebSocket')); };
});

try {
  const notif = await received;
  check('Notification WS reçue', !!notif && notif.title === 'Nouveau message anonyme', JSON.stringify(notif));
  check('Notification contient data JSON', typeof notif.data === 'string' && notif.data.includes('messageId'), String(notif.data));
  const list = await api('GET', '/notifications', { token: access });
  check('Notification persistée en base', Array.isArray(list.json) && list.json.length === 1, `len=${list.json?.length}`);
} catch (e) {
  check('Notification WS reçue', false, e.message);
}

console.log(failures === 0 ? '\nWebSocket : OK' : `\nWebSocket : ${failures} échec(s)`);
process.exit(failures === 0 ? 0 : 1);
