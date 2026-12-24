# ANONYM — Guide de Déploiement

Ce guide couvre : le lancement local, le déploiement du frontend Next.js sur **Vercel**, le backend Spring Boot sur **Render** et la base PostgreSQL hébergée sur **Neon**.

## 1. Prérequis

- Docker Desktop + Docker Compose
- Java 21 (JDK) et Maven 3.9+ (ou le Maven local fourni `apache-maven-3.9.9/`)
- Node.js 20.9+ (frontend Next.js)
- Flutter 3.44+ / Dart 3.12+ (maintenance/compatibilité de l'ancien client uniquement)
- `psql` non requis : tout passe par `docker exec anonym-postgres psql ...`

## 2. Variables d'environnement du backend

| Variable | Rôle | Défaut local |
|---|---|---|
| `SPRING_PROFILES_ACTIVE` | `dev` (local) ou `prod` (Render) | `dev` via compose |
| `DATABASE_URL` | URL PostgreSQL **pooled** Neon avec SSL pour l'application | à saisir dans Render |
| `DATABASE_USERNAME` / `DATABASE_PASSWORD` | Identifiants de la branche Neon | à saisir dans Render |
| `DB_HOST` / `DB_PORT` / `DB_NAME` / `DB_USER` / `DB_PASSWORD` | Fallback de compatibilité legacy, non requis avec Neon | vide en production |
| `PORT` | Port HTTP (Render l'injecte) | `8080` |
| `JWT_SECRET` | Clé de signature JWT (≥ 32 caractères) | dev uniquement, **à générer en prod** |
| `APP_PUBLIC_BASE_URL` | Origine publique pour les liens `/u/{token}` et QR codes | `http://localhost:8081/api/v1` |
| `APP_FRONTEND_BASE_URL` | Origine frontend utilisée pour les liens publics Web | `http://localhost:3000` |
| `AUTH_COOKIE_SECURE` / `AUTH_COOKIE_SAME_SITE` | Sécurité du cookie refresh Web | `false` / `Lax` en local, `true` / `None` en production HTTPS |
| `APP_CORS_ALLOWED_ORIGINS` | Origines autorisées (séparées par des virgules, `*` accepté) | `*` |
| `ADMIN_USERNAME` / `ADMIN_EMAIL` / `ADMIN_PASSWORD` | Création/promotion automatique d'un admin au démarrage (vide = aucun admin créé) | vide |
| `FCM_SERVER_KEY` / `FCM_PROJECT_ID` | Notifications push (désactivées si vides) | vide |
| `MTN_MOMO_API_KEY` / `MTN_MOMO_BASE_URL` / `MOOV_MONEY_API_KEY` / `MOOV_MONEY_BASE_URL` | Paiement Mobile Money (désactivé → HTTP 503 `PAYMENT_NOT_CONFIGURED` si vides) | vide |

> ⚠️ Ne jamais commiter de fichier `.env` ni de secret. Le `.gitignore` racine les exclut.

## 3. Lancement local

### 3.1 Stack Docker (PostgreSQL + backend)

```powershell
# 1) Compiler le JAR (Maven local, JAVA_HOME = JDK 21)
powershell -ExecutionPolicy Bypass -File E:\Anonym\package-backend.ps1

# 2) Démarrer PostgreSQL 16 + backend (les ports 5433 et 8081 évitent les conflits locaux)
cd E:\Anonym\infrastructure
docker compose up -d --build

# 3) Vérifier
curl.exe http://localhost:8081/api/v1/actuator/health
```

- API : `http://localhost:8081/api/v1`
- Swagger UI (profil dev) : `http://localhost:8081/api/v1/swagger-ui.html`
- Health : `http://localhost:8081/api/v1/actuator/health`
- PostgreSQL : `localhost:5433` (base `anonym_db`, utilisateur `anonym_user`)

Migrations Flyway : appliquées automatiquement au démarrage (`anonym-backend/src/main/resources/db/migration/V1__initial_schema.sql`). Pour une nouvelle migration, ajouter `V2__description.sql` puis redémarrer le backend.

### 3.2 Frontend Next.js (web)

```powershell
cd E:\Anonym\anonym-web
npm ci
Copy-Item .env.example .env.local
# Ajuster NEXT_PUBLIC_API_URL et NEXT_PUBLIC_APP_URL si nécessaire.
npm run lint
npm run typecheck
npm test
npm run build
```

Lancer le serveur de développement :

```powershell
npm run dev
```

L'application web est disponible sur `http://localhost:3000`. La page publique est accessible via `/u/{username}`.

### 3.3 Ancien client Flutter (compatibilité)

Le dossier `anonym-mobile` reste conservé pour ne pas perdre l'implémentation existante. Il n'est pas requis pour l'expérience web :

```powershell
cd E:\Anonym\anonym-mobile
flutter pub get

# Build de test pointant vers le backend local
flutter build web --release --dart-define=API_BASE_URL=http://localhost:8081/api/v1

# Servir le build (serveur statique sans dépendance, port 8090)
node E:\Anonym\scripts\serve-web.mjs 8090
# Ouvrir http://localhost:8090
```

Pour un backend Render, remplacer `API_BASE_URL` par `https://<service>.onrender.com/api/v1` (HTTPS obligatoire pour que `flutter_secure_storage` WebCrypto fonctionne hors localhost).

### 3.4 Tests de fumée (backend local)

```powershell
node E:\Anonym\scripts\api-smoke-test.mjs                       # auth, liens, messages, filtres, rapports, paiement 503...
node E:\Anonym\scripts\ws-smoke-test.mjs                        # WebSocket STOMP (token refusé / notification poussée)
node E:\Anonym\scripts\admin-smoke-test.mjs <admin> <pass>      # espace admin (nécessite un compte promu ADMIN)
```

## 4. Déploiement PostgreSQL Neon

Neon remplace la base PostgreSQL managée Render. Le dépôt ne contient aucune URL ni aucun secret Neon.

1. Créer ou sélectionner le projet Neon et la branche de production.
2. Conserver le schéma et les données existants ; ne pas créer de branche de production vide si la base actuelle doit être migrée.
3. Utiliser l'URL **pooled** Neon pour `DATABASE_URL` côté Render, avec SSL (`sslmode=require` si l'URL n'en contient pas déjà).
4. Conserver l'URL directe/non pooled uniquement pour les opérations d'administration ou de migration contrôlées.
5. Fournir à Render `DATABASE_URL`, `DATABASE_USERNAME` et `DATABASE_PASSWORD` dans les variables secrètes.
6. Vérifier les migrations Flyway avant chaque changement de schéma. Le démarrage utilise `ddl-auto=validate` et ne réinitialise pas les données.

Le backend accepte directement la chaîne Neon `postgresql://...` : sa configuration production la convertit en URL JDBC sans exposer les identifiants dans l'URL JDBC finale.

La migration existante `V1__initial_schema.sql` est conservée. Aucun nouveau script destructif n'a été ajouté pour cette migration Web.

## 5. Déploiement Render (Blueprint)

Le dépôt contient `render.yaml` à la racine :

- **Base** : Neon PostgreSQL, fournie par `DATABASE_URL`, `DATABASE_USERNAME` et `DATABASE_PASSWORD`.
- **Service web** : `anonym-backend` (Docker, `anonym-backend/Dockerfile.render` : build Maven multi-étapes, image JRE 21 non-root, `SPRING_PROFILES_ACTIVE=prod`).
- **Health check** : `/api/v1/actuator/health`.
- **Secret** : `JWT_SECRET` généré automatiquement par Render (`generateValue: true`).
- **Variables `sync: false`** (à saisir dans le dashboard au moment du Blueprint ou après) : base Neon, `APP_FRONTEND_BASE_URL`, `APP_CORS_ALLOWED_ORIGINS`, `ADMIN_*`, `FCM_*`, `MTN_*`, `MOOV_*`.

### Étapes (dashboard Render)

1. Pousser le dépôt sur GitHub (`projet-sit/anonym`).
2. Render Dashboard → **New +** → **Blueprint** → sélectionner le dépôt → Render lit `render.yaml`.
3. Renseigner les variables Neon, puis `APP_FRONTEND_BASE_URL` et `APP_CORS_ALLOWED_ORIGINS` avec les origines frontend exactes (pas `*` en production).
4. Renseigner `ADMIN_USERNAME` + `ADMIN_PASSWORD` uniquement si un administrateur doit être créé au démarrage ; laisser FCM/paiement vides si non configurés.
5. **Apply** : Render construit l'image Docker et démarre le service. Le premier build Maven prend environ 3 à 5 minutes.
6. Vérifier `https://<service>.onrender.com/api/v1/actuator/health` → `{"status":"UP"}`.
7. Mettre à jour `APP_PUBLIC_BASE_URL` avec l'URL backend réelle si le sous-domaine Render diffère.

### Prérequis pour déployer depuis cet environnement

Le déploiement réel via API nécessite un **compte Render authentifié** :

- soit une clé API `RENDER_API_KEY` (Render Dashboard → Account Settings → API Keys) ;
- soit une session navigateur connectée à Render.

Sans ces identifiants, le déploiement ne peut pas être déclenché depuis le poste ; le Blueprint est prêt à être appliqué.

### Limites connues du plan free

- Le service web s'endort après ~15 min d'inactivité (premier réveil ~30-60 s).
- Les limites et la facturation de Neon dépendent du plan choisi ; configurer des alertes et sauvegardes adaptées avant la production.

### Déploiement manuel (sans Blueprint)

```bash
# Image de production
docker build -f anonym-backend/Dockerfile.render -t anonym-backend:prod anonym-backend

# Variables minimales à fournir : DATABASE_URL, DATABASE_USERNAME, DATABASE_PASSWORD,
# JWT_SECRET, SPRING_PROFILES_ACTIVE=prod, APP_FRONTEND_BASE_URL,
# APP_PUBLIC_BASE_URL, APP_CORS_ALLOWED_ORIGINS
```

## 6. Déploiement frontend Vercel

1. Importer le dépôt GitHub dans Vercel.
2. Définir le **Root Directory** sur `anonym-web`.
3. Utiliser `npm run build` comme commande de build et laisser Vercel gérer Next.js.
4. Configurer au minimum :
   - `NEXT_PUBLIC_API_URL=https://<service>.onrender.com/api/v1`
   - `NEXT_PUBLIC_APP_URL=https://<projet>.vercel.app` (puis le domaine personnalisé si applicable)
5. Activer les déploiements Preview et réserver la branche de production au déploiement Production.
6. Après le premier déploiement, recopier l'URL Vercel dans Render : `APP_FRONTEND_BASE_URL` et `APP_CORS_ALLOWED_ORIGINS`.
7. Vérifier `/`, `/login`, `/register` et `/u/<username>` après un rechargement direct.

Les routes privées et les comptes ne sont pas indexés ; les pages publiques disposent de métadonnées Open Graph et Twitter/X.

## 7. Domaine et HTTPS

Architecture recommandée :

| Usage | URL |
|---|---|
| Frontend | `https://anonym.app` |
| Backend | `https://api.anonym.app` ou URL Render |
| Page publique | `https://anonym.app/u/<username>` |

Configurer dans le DNS : un enregistrement CNAME du domaine frontend vers la cible indiquée par Vercel et un CNAME `api` vers la cible Render si un sous-domaine API est utilisé. Les certificats HTTPS sont provisionnés par Vercel et Render. Ne pas renseigner ces valeurs avant de connaître les domaines réellement attribués.

## 8. Ancien frontend Flutter

Le dossier `anonym-mobile` est conservé comme référence historique et pour préserver les travaux existants. La cible produit est exclusivement le navigateur : aucun APK, aucune application Android/iOS et aucune installation utilisateur ne sont requis.

```powershell
cd E:\Anonym\anonym-mobile
flutter analyze --no-pub
flutter build web --release --dart-define=API_BASE_URL=https://<backend>/api/v1
```

Ce build Flutter Web n'est pas le frontend de production ; le frontend de production est `anonym-web` et est déployé sur Vercel.

## 9. Notifications push (FCM)

Non configuré par défaut : le backend journalise `FCM désactivé` et les notifications sont **persistées en base + poussées par WebSocket** (canal temps réel fonctionnel). Pour activer le push : renseigner `FCM_SERVER_KEY`/`FCM_PROJECT_ID` côté serveur et ajouter les fichiers Firebase côté mobile.

## 10. Paiements Mobile Money

`PaymentService` renvoie `503 PAYMENT_NOT_CONFIGURED` tant que les clés MTN/Moov sont absentes, et `501 PAYMENT_NOT_IMPLEMENTED` sinon (aucune URL factice, aucun paiement simulé). L'intégration réelle (webhooks/callbacks opérateurs + validation de signature) reste à implémenter avec les clés marchandes.

## 11. Commandes utiles

```powershell
cd E:\Anonym\infrastructure
docker compose logs -f backend
docker compose down
docker compose up -d --build
docker exec -it anonym-postgres psql -U anonym_user -d anonym_db

# Promouvoir un compte admin
docker exec anonym-postgres psql -U anonym_user -d anonym_db -c "UPDATE users SET role='ADMIN' WHERE username='<utilisateur>';"
```

## 12. Sécurité (rappel)

- Mots de passe BCrypt, access token 15 min, refresh token 7 jours avec rotation + révocation (hash en base).
- Endpoints publics séparés (`/auth/**`, `/public/**`, `/u/**`, `/ws/**`, docs) ; `/admin/**` et `/moderation/**` exigent `ROLE_ADMIN`.
- Aucune identité d'expéditeur exposée ; signature volontaire uniquement.
- IP des expéditeurs hachée pour l'anti-spam, jamais renvoyée par l'API.
- `forgot-password` ne révèle pas l'existence du compte et n'écrit aucun token dans les logs (envoi d'email à brancher).

## 13. État du déploiement au 24 décembre 2026

- GitHub : branche `migration/web-anonym` publiée sur `projet-sit/anonym`.
- Vercel : projet `projet-sit/anonym-web` créé et déploiement production `Ready`.
- URL frontend : `https://anonym-web.vercel.app`.
- Backend attendu : `https://anonym-backend.onrender.com/api/v1`.
- Render : Blueprint prêt, mais l'application doit encore être créée/appliquée depuis le dashboard avec les variables Neon.
- Neon : projet/branche et identifiants doivent encore être sélectionnés dans la console ; aucun secret n'est stocké dans Git.
- GitHub integration Vercel : à installer pour déclencher automatiquement les déploiements à chaque push.
