#!/usr/bin/env node
/**
 * Vérifie l'espace administrateur avec un compte promu ADMIN.
 * Usage : node scripts/admin-smoke-test.mjs <username> <password> [baseUrl]
 */
const [username, password, baseArg] = process.argv.slice(2);
const BASE = (baseArg || process.env.ANONYM_API_URL || 'http://localhost:8081/api/v1').replace(/\/+$/, '');

if (!username || !password) {
  console.error('Usage : node scripts/admin-smoke-test.mjs <username> <password> [baseUrl]');
  process.exit(2);
}

let failures = 0;
const check = (name, ok, detail = '') => {
  console.log(`  ${ok ? 'OK  ' : 'FAIL'} ${name}${ok || !detail ? '' : ' -> ' + detail}`);
  if (!ok) failures++;
};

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

const login = await api('POST', '/auth/login', { body: { emailOrUsername: username, password } });
check('login admin = 200', login.status === 200, `status=${login.status}`);
check('rôle ADMIN dans la réponse', login.json?.role === 'ADMIN', `role=${login.json?.role}`);
const token = login.json?.accessToken;
if (!token) process.exit(1);

const users = await api('GET', '/admin/users?page=0&size=10', { token });
check('GET /admin/users = 200', users.status === 200 && Array.isArray(users.json?.content), `status=${users.status} ${users.text.slice(0, 150)}`);

const stats = await api('GET', '/admin/stats', { token });
check('GET /admin/stats = 200', stats.status === 200 && typeof stats.json?.totalUsers === 'number', `status=${stats.status} ${stats.text.slice(0, 200)}`);

const reports = await api('GET', '/admin/reports?page=0&size=10', { token });
check('GET /admin/reports = 200', reports.status === 200 && Array.isArray(reports.json?.content), `status=${reports.status} ${reports.text.slice(0, 150)}`);

const modReports = await api('GET', '/moderation/reports?page=0&size=10', { token });
check('GET /moderation/reports = 200', modReports.status === 200 && Array.isArray(modReports.json?.content), `status=${modReports.status} ${modReports.text.slice(0, 150)}`);

const report = reports.json?.content?.[0];
if (report) {
  const action = await api('PATCH', `/moderation/reports/${report.id}/action`, { token, body: { status: 'RESOLVED' } });
  check('PATCH /moderation/reports/{id}/action = 200', action.status === 200, `status=${action.status} ${action.text.slice(0, 150)}`);
  const after = await api('GET', '/moderation/reports?status=RESOLVED&page=0&size=10', { token });
  check('signalement passé à RESOLVED', after.json?.content?.some(r => r.id === report.id), `total=${after.json?.totalElements}`);
} else {
  check('au moins un signalement à modérer', false, 'aucun signalement trouvé');
}

console.log(failures === 0 ? '\nAdmin : OK' : `\nAdmin : ${failures} échec(s)`);
process.exit(failures === 0 ? 0 : 1);
