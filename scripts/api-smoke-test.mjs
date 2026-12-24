#!/usr/bin/env node
/**
 * Test fonctionnel de bout en bout de l'API ANONYM.
 * Usage : node scripts/api-smoke-test.mjs [baseUrl]
 * Par défaut : http://localhost:8081/api/v1
 */
const BASE = (process.argv[2] || process.env.ANONYM_API_URL || 'http://localhost:8081/api/v1').replace(/\/+$/, '');

let passed = 0;
let failed = 0;
const failures = [];

function check(name, condition, detail = '') {
  if (condition) {
    passed++;
    console.log(`  OK   ${name}`);
  } else {
    failed++;
    failures.push(name + (detail ? ` -> ${detail}` : ''));
    console.log(`  FAIL ${name}${detail ? ' -> ' + detail : ''}`);
  }
}

async function api(method, path, { token, body, headers } = {}) {
  const res = await fetch(`${BASE}${path}`, {
    method,
    headers: {
      ...(body !== undefined ? { 'Content-Type': 'application/json' } : {}),
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...(headers || {}),
    },
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  let json = null;
  try { json = text ? JSON.parse(text) : null; } catch { /* non-JSON */ }
  return { status: res.status, json, text, headers: res.headers };
}

const runId = Date.now().toString(36);
const username = `test_${runId}`;
const email = `${username}@example.com`;
const password = 'MotDePasse!2026';

console.log(`Base URL : ${BASE}`);
console.log(`Utilisateur de test : ${username}\n`);

// 1. Santé
{
  const r = await api('GET', '/actuator/health');
  check('GET /actuator/health = 200', r.status === 200, `status=${r.status} ${r.text.slice(0, 120)}`);
  check('health status UP', r.json && (r.json.status === 'UP' || r.json.status === undefined), JSON.stringify(r.json));
}

// 2. Swagger / OpenAPI
{
  const r = await api('GET', '/v3/api-docs');
  check('GET /v3/api-docs = 200', r.status === 200, `status=${r.status}`);
  check('OpenAPI contient /auth/login', r.text.includes('/auth/login'));
}

// 3. Route protégée sans token -> 401
{
  const r = await api('GET', '/messages');
  check('GET /messages sans token = 401', r.status === 401, `status=${r.status}`);
}

// 4. Inscription
let access = null;
let refresh = null;
let linkToken = null;
{
  const r = await api('POST', '/auth/register', { body: { email, username, password } });
  check('POST /auth/register = 200', r.status === 200, `status=${r.status} ${r.text.slice(0, 200)}`);
  check('register retourne accessToken', !!r.json?.accessToken);
  check('register retourne role USER', r.json?.role === 'USER', `role=${r.json?.role}`);
  access = r.json?.accessToken;
  refresh = r.json?.refreshToken;
}

// 5. Inscription en double -> 409
{
  const r = await api('POST', '/auth/register', { body: { email, username, password } });
  check('POST /auth/register doublon = 409', r.status === 409, `status=${r.status}`);
}

// 6. Inscription invalide (mot de passe court, username invalide)
{
  const r = await api('POST', '/auth/register', { body: { email: `x${runId}@example.com`, username: 'bad name!', password: '123' } });
  check('POST /auth/register invalide = 400', r.status === 400, `status=${r.status}`);
}

// 7. Login
{
  const r = await api('POST', '/auth/login', { body: { emailOrUsername: username, password } });
  check('POST /auth/login = 200', r.status === 200, `status=${r.status} ${r.text.slice(0, 200)}`);
  access = r.json?.accessToken || access;
  refresh = r.json?.refreshToken || refresh;
}

// 8. Mauvais mot de passe -> 401
{
  const r = await api('POST', '/auth/login', { body: { emailOrUsername: username, password: 'MauvaisMotDePasse!' } });
  check('POST /auth/login mauvais mdp = 401', r.status === 401, `status=${r.status}`);
}

// 9. Profil
{
  const r = await api('GET', '/users/me', { token: access });
  check('GET /users/me = 200', r.status === 200, `status=${r.status} ${r.text.slice(0, 200)}`);
  check('profil username correct', r.json?.username === username, r.json?.username);
  check('profil publicLink présent', typeof r.json?.publicLink === 'string' && r.json.publicLink.length > 0, r.json?.publicLink);
}

// 10. Lien anonyme
{
  const r = await api('GET', '/anonymous-links/me', { token: access });
  check('GET /anonymous-links/me = 200', r.status === 200, `status=${r.status} ${r.text.slice(0, 200)}`);
  linkToken = r.json?.publicToken;
  check('publicToken présent', !!linkToken, r.json?.publicToken);
  check('linkUrl pointe vers /u/<token>', r.json?.linkUrl?.endsWith(`/u/${linkToken}`), r.json?.linkUrl);
}

// 11. Mise à jour du profil
{
  const r = await api('PUT', '/users/me', { token: access, body: { displayName: 'Testeur ANONYM', biography: 'Bio de test', avatarUrl: null } });
  check('PUT /users/me = 200', r.status === 200, `status=${r.status} ${r.text.slice(0, 200)}`);
  check('displayName mis à jour', r.json?.displayName === 'Testeur ANONYM', r.json?.displayName);
}

// 12. Page publique du lien (infos)
{
  const r = await api('GET', `/public/links/${linkToken}`);
  check('GET /public/links/{token} = 200', r.status === 200, `status=${r.status} ${r.text.slice(0, 200)}`);
  check('infos publiques : username seulement, pas d\'email', r.json?.username === username && !('email' in (r.json || {})), JSON.stringify(r.json));
}

// 12b. Profil public canonique par username
{
  const r = await api('GET', `/public/profiles/${username}`);
  check('GET /public/profiles/{username} = 200', r.status === 200, `status=${r.status} ${r.text.slice(0, 200)}`);
  check('profil public sans email', r.json?.username === username && !('email' in (r.json || {})), JSON.stringify(r.json));
}

// 13. Envoi de messages anonymes (public, sans compte)
let msgIds = [];
{
  for (let i = 1; i <= 3; i++) {
    const r = await api('POST', `/public/messages/${linkToken}`, {
      body: { content: `Message anonyme de test #${i}`, senderSignature: i === 1 ? null : 'Un ami' },
    });
    check(`POST /public/messages/{token} #${i} = 201`, r.status === 201, `status=${r.status} ${r.text.slice(0, 200)}`);
    if (r.json?.messageId) msgIds.push(r.json.messageId);
  }
}

// 14. Limite 500 caractères
{
  const r = await api('POST', `/public/messages/${linkToken}`, { body: { content: 'a'.repeat(501) } });
  check('message > 500 caractères = 400', r.status === 400, `status=${r.status}`);
}

// 15. Message vide
{
  const r = await api('POST', `/public/messages/${linkToken}`, { body: { content: '   ' } });
  check('message vide = 400', r.status === 400, `status=${r.status}`);
}

// 16. Pagination boîte de réception
{
  const p0 = await api('GET', '/messages?page=0&size=2', { token: access });
  check('GET /messages?page=0&size=2 = 200', p0.status === 200, `status=${p0.status} ${p0.text.slice(0, 200)}`);
  check('page 0 contient 2 messages', p0.json?.content?.length === 2, `len=${p0.json?.content?.length}`);
  check('totalElements = 3', p0.json?.totalElements === 3, `total=${p0.json?.totalElements}`);
  check('totalPages = 2', p0.json?.totalPages === 2, `pages=${p0.json?.totalPages}`);

  const p1 = await api('GET', '/messages?page=1&size=2', { token: access });
  check('GET /messages?page=1&size=2 = 200', p1.status === 200, `status=${p1.status} ${p1.text.slice(0, 200)}`);
  check('page 1 contient 1 message', p1.json?.content?.length === 1, `len=${p1.json?.content?.length}`);
  check('currentPage = 1', p1.json?.currentPage === 1, `currentPage=${p1.json?.currentPage}`);
  check('contenu de la page 1 différent de la page 0', p1.json?.content?.[0]?.id !== p0.json?.content?.[0]?.id);
  check('aucune donnée d\'identité expéditeur dans les messages', p0.json?.content?.every(m => !('senderEmail' in m) && !('senderIpHash' in m) && !('senderIp' in m)));
}

// 17. Marquer comme lu
{
  const id = msgIds[0];
  const r = await api('PATCH', `/messages/${id}/read`, { token: access });
  check('PATCH /messages/{id}/read = 200', r.status === 200, `status=${r.status}`);
  const list = await api('GET', '/messages?page=0&size=20', { token: access });
  const msg = list.json?.content?.find(m => m.id === id);
  check('message marqué isRead=true', msg?.isRead === true, JSON.stringify(msg));
  check('readAt renseigné', !!msg?.readAt, msg?.readAt);
  const unread = await api('GET', '/messages?unreadOnly=true&page=0&size=20', { token: access });
  check('unreadOnly=true retourne 2 messages', unread.json?.totalElements === 2, `total=${unread.json?.totalElements}`);
  const read = await api('GET', '/messages?readOnly=true&page=0&size=20', { token: access });
  check('readOnly=true retourne 1 message lu', read.json?.totalElements === 1 && read.json?.content?.[0]?.id === id, `total=${read.json?.totalElements}`);
}

// 18. Signalement + notifications
{
  const id = msgIds[1];
  const r = await api('POST', `/messages/${id}/report?reason=Contenu%20inapproprie`, { token: access });
  check('POST /messages/{id}/report = 200', r.status === 200, `status=${r.status} ${r.text.slice(0, 200)}`);

  const notifs = await api('GET', '/notifications', { token: access });
  check('GET /notifications = 200', notifs.status === 200, `status=${notifs.status} ${notifs.text.slice(0, 200)}`);
  check('3 notifications créées', Array.isArray(notifs.json) && notifs.json.length === 3, `len=${notifs.json?.length}`);
  const unreadCount = await api('GET', '/notifications/unread-count', { token: access });
  check('GET /notifications/unread-count = 3', unreadCount.json === 3, `count=${unreadCount.json}`);
}

// 18b. Accès à un message : propriétaire OK, autre utilisateur refusé
{
  const own = await api('GET', `/messages/${msgIds[0]}`, { token: access });
  check('GET /messages/{id} propriétaire = 200', own.status === 200 && own.json?.id === msgIds[0], `status=${own.status} ${own.text.slice(0, 150)}`);

  const otherName = `other_${runId}`;
  const reg = await api('POST', '/auth/register', { body: { email: `${otherName}@example.com`, username: otherName, password } });
  const otherToken = reg.json?.accessToken;
  check('second utilisateur inscrit', !!otherToken, `status=${reg.status}`);
  const forbidden = await api('GET', `/messages/${msgIds[0]}`, { token: otherToken });
  check('GET /messages/{id} autre utilisateur = 403', forbidden.status === 403, `status=${forbidden.status}`);
  const forbiddenPatch = await api('PATCH', `/messages/${msgIds[0]}/read`, { token: otherToken });
  check('PATCH /messages/{id}/read autre utilisateur = 403', forbiddenPatch.status === 403, `status=${forbiddenPatch.status}`);
}

// 19. Admin interdit aux utilisateurs normaux
{
  const r = await api('GET', '/admin/users', { token: access });
  check('GET /admin/users en USER = 403', r.status === 403, `status=${r.status}`);
  const m = await api('GET', '/moderation/reports', { token: access });
  check('GET /moderation/reports en USER = 403', m.status === 403, `status=${m.status}`);
}

// 20. Soft delete
{
  const id = msgIds[2];
  const r = await api('DELETE', `/messages/${id}`, { token: access });
  check('DELETE /messages/{id} = 204', r.status === 204, `status=${r.status}`);
  const list = await api('GET', '/messages?page=0&size=20', { token: access });
  check('message supprimé absent de la liste', !list.json?.content?.some(m => m.id === id), `total=${list.json?.totalElements}`);
  check('totalElements = 2 après suppression', list.json?.totalElements === 2, `total=${list.json?.totalElements}`);
}

// 21. Désactivation / réactivation du lien
{
  const off = await api('PATCH', '/anonymous-links/status', { token: access, body: { active: false } });
  check('PATCH status active=false = 200', off.status === 200 && off.json?.isActive === false, `status=${off.status} ${off.text.slice(0, 150)}`);
  const send = await api('POST', `/public/messages/${linkToken}`, { body: { content: 'Ne doit pas passer' } });
  check('envoi vers lien désactivé = 403', send.status === 403, `status=${send.status}`);
  const on = await api('PATCH', '/anonymous-links/status', { token: access, body: { active: true } });
  check('PATCH status active=true = 200', on.status === 200 && on.json?.isActive === true, `status=${on.status}`);
}

// 22. Abonnements & paiement désactivé
{
  const plans = await api('GET', '/subscriptions/plans', { token: access });
  check('GET /subscriptions/plans = 200', plans.status === 200 && plans.json.length >= 2, `status=${plans.status}`);
  const me = await api('GET', '/subscriptions/me', { token: access });
  check('GET /subscriptions/me = 200 (plan free)', me.status === 200 && me.json?.plan === 'free', `status=${me.status} ${me.text.slice(0, 150)}`);
  const pay = await api('POST', '/payments/initiate', { token: access, body: { amount: 9900, provider: 'MTN', phoneNumber: '+22990000000' } });
  check('POST /payments/initiate non configuré = 503', pay.status === 503, `status=${pay.status} ${pay.text.slice(0, 200)}`);
  check('code erreur PAYMENT_NOT_CONFIGURED', JSON.stringify(pay.json).includes('PAYMENT_NOT_CONFIGURED'), pay.text.slice(0, 200));
}

// 23. Refresh token : rotation + type
{
  const r = await api('POST', '/auth/refresh', { body: { refreshToken: refresh } });
  check('POST /auth/refresh = 200', r.status === 200, `status=${r.status} ${r.text.slice(0, 200)}`);
  const newAccess = r.json?.accessToken;
  const newRefresh = r.json?.refreshToken;
  check('nouveau refresh différent', !!newRefresh && newRefresh !== refresh);
  const reuse = await api('POST', '/auth/refresh', { body: { refreshToken: refresh } });
  check('réutilisation ancien refresh = 401', reuse.status === 401, `status=${reuse.status}`);
  const asAccess = await api('GET', '/users/me', { token: newRefresh });
  check('refresh token refusé comme access token = 401', asAccess.status === 401, `status=${asAccess.status}`);
  const ok = await api('GET', '/users/me', { token: newAccess });
  check('nouveau access token valide', ok.status === 200, `status=${ok.status}`);
  access = newAccess;
  refresh = newRefresh;
}

// 24. Logout et révocation
{
  const out = await api('POST', '/auth/logout', { token: access, body: { refreshToken: refresh } });
  check('POST /auth/logout = 200', out.status === 200, `status=${out.status}`);
  const reuse = await api('POST', '/auth/refresh', { body: { refreshToken: refresh } });
  check('refresh après logout = 401', reuse.status === 401, `status=${reuse.status}`);
}

// 25. Page web publique
{
  const r = await fetch(`${BASE}/u/${linkToken}`);
  const html = await r.text();
  check('GET /u/{token} = 200 HTML', r.status === 200 && html.includes('ANONYM'), `status=${r.status}`);
  check('page publique sans URL factice :8080', !html.includes("replace(/:"), 'ancien code API détecté');
  check('page publique contient le formulaire', html.includes('sendBtn') && html.includes('recipientName'));
}

console.log(`\nRésultat : ${passed} OK, ${failed} FAIL`);
if (failed > 0) {
  console.log('Échecs :');
  failures.forEach(f => console.log(' - ' + f));
  process.exit(1);
}
