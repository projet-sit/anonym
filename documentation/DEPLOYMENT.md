# ANONYM — Guide de Déploiement

Ce guide couvre : le lancement local (Docker Compose + Flutter web), le déploiement du backend sur **Render** (Blueprint `render.yaml`) et le build du frontend Flutter.

## 1. Prérequis

- Docker Desktop + Docker Compose
- Java 21 (JDK) et Maven 3.9+ (ou le Maven local fourni `apache-maven-3.9.9/`)
- Flutter 3.44+ / Dart 3.12+ (canal stable)
- Node.js 20+ (scripts de test de fumée uniquement)
- `psql` non requis : tout passe par `docker exec anonym-postgres psql ...`

## 2. Variables d'environnement du backend

| Variable | Rôle | Défaut local |
|---|---|---|
| `SPRING_PROFILES_ACTIVE` | `dev` (local) ou `prod` (Render) | `dev` via compose |
| `DB_HOST` / `DB_PORT` / `DB_NAME` / `DB_USER` / `DB_PASSWORD` | Connexion PostgreSQL (profil `prod`) | fournis par Render |
| `PORT` | Port HTTP (Render l'injecte) | `8080` |
| `JWT_SECRET` | Clé de signature JWT (≥ 32 caractères) | dev uniquement, **à générer en prod** |
| `APP_PUBLIC_BASE_URL` | Origine publique pour les liens `/u/{token}` et QR codes | `http://localhost:8081/api/v1` |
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

### 3.2 Frontend Flutter (web)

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

### 3.3 Tests de fumée (backend local)

```powershell
node E:\Anonym\scripts\api-smoke-test.mjs                       # auth, liens, messages, filtres, rapports, paiement 503...
node E:\Anonym\scripts\ws-smoke-test.mjs                        # WebSocket STOMP (token refusé / notification poussée)
node E:\Anonym\scripts\admin-smoke-test.mjs <admin> <pass>      # espace admin (nécessite un compte promu ADMIN)
```

## 4. Déploiement Render (Blueprint)

Le dépôt contient `render.yaml` à la racine :

- **Base** : `anonym-db` (PostgreSQL managé, plan free, base `anonym_db`, utilisateur `anonym_user`).
- **Service web** : `anonym-backend` (Docker, `anonym-backend/Dockerfile.render` : build Maven multi-étapes, image JRE 21 non-root, `SPRING_PROFILES_ACTIVE=prod`).
- **Health check** : `/api/v1/actuator/health`.
- **Secret** : `JWT_SECRET` généré automatiquement par Render (`generateValue: true`).
- **Variables `sync: false`** (à saisir dans le dashboard au moment du Blueprint ou après) : `ADMIN_USERNAME`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`, `FCM_*`, `MTN_*`, `MOOV_*`.

### Étapes (dashboard Render)

1. Pousser le dépôt sur GitHub (`projet-sit/anonym`).
2. Render Dashboard → **New +** → **Blueprint** → sélectionner le dépôt → Render lit `render.yaml`.
3. Renseigner les variables demandées (au minimum `ADMIN_USERNAME` + `ADMIN_PASSWORD` pour disposer d'un admin ; laisser FCM/paiement vides si non configurés).
4. **Apply** : Render crée la base puis le service. Le premier build Maven prend ~3 à 5 minutes.
5. Vérifier `https://anonym-backend.onrender.com/api/v1/actuator/health` → `{"status":"UP"}`.
6. Si Render attribue un autre sous-domaine, mettre à jour `APP_PUBLIC_BASE_URL` dans **Environment** (sinon les liens publics générés pointeront vers l'ancien nom).

### Prérequis pour déployer depuis cet environnement

Le déploiement réel via API nécessite un **compte Render authentifié** :

- soit une clé API `RENDER_API_KEY` (Render Dashboard → Account Settings → API Keys) ;
- soit une session navigateur connectée à Render.

Sans ces identifiants, le déploiement ne peut pas être déclenché depuis le poste ; le Blueprint est prêt à être appliqué.

### Limites connues du plan free

- Le service web s'endort après ~15 min d'inactivité (premier réveil ~30-60 s).
- La base free expire après 30 jours (sauvegarder / passer en plan payant pour un usage réel).

### Déploiement manuel (sans Blueprint)

```bash
# Image de production
docker build -f anonym-backend/Dockerfile.render -t anonym-backend:prod anonym-backend

# Variables minimales à fournir : DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASSWORD,
# JWT_SECRET, SPRING_PROFILES_ACTIVE=prod, APP_PUBLIC_BASE_URL, APP_CORS_ALLOWED_ORIGINS
```

## 5. Frontend Flutter (mobile)

Le dossier `anonym-mobile` contient la plateforme `web` (utilisée pour le test). Pour Android/iOS :

```powershell
cd E:\Anonym\anonym-mobile
flutter create --platforms=android,ios .
flutter build apk --release --dart-define=API_BASE_URL=https://<backend>/api/v1
```

- `google-services.json` (Android) / `GoogleService-Info.plist` (iOS) ne sont pas versionnés.
- Pour Android en HTTP local, ajouter `android:usesCleartextTraffic="true"` dans le manifest de debug.

## 6. Notifications push (FCM)

Non configuré par défaut : le backend journalise `FCM désactivé` et les notifications sont **persistées en base + poussées par WebSocket** (canal temps réel fonctionnel). Pour activer le push : renseigner `FCM_SERVER_KEY`/`FCM_PROJECT_ID` côté serveur et ajouter les fichiers Firebase côté mobile.

## 7. Paiements Mobile Money

`PaymentService` renvoie `503 PAYMENT_NOT_CONFIGURED` tant que les clés MTN/Moov sont absentes, et `501 PAYMENT_NOT_IMPLEMENTED` sinon (aucune URL factice, aucun paiement simulé). L'intégration réelle (webhooks/callbacks opérateurs + validation de signature) reste à implémenter avec les clés marchandes.

## 8. Commandes utiles

```powershell
cd E:\Anonym\infrastructure
docker compose logs -f backend
docker compose down
docker compose up -d --build
docker exec -it anonym-postgres psql -U anonym_user -d anonym_db

# Promouvoir un compte admin
docker exec anonym-postgres psql -U anonym_user -d anonym_db -c "UPDATE users SET role='ADMIN' WHERE username='<utilisateur>';"
```

## 9. Sécurité (rappel)

- Mots de passe BCrypt, access token 15 min, refresh token 7 jours avec rotation + révocation (hash en base).
- Endpoints publics séparés (`/auth/**`, `/public/**`, `/u/**`, `/ws/**`, docs) ; `/admin/**` et `/moderation/**` exigent `ROLE_ADMIN`.
- Aucune identité d'expéditeur exposée ; signature volontaire uniquement.
- IP des expéditeurs hachée pour l'anti-spam, jamais renvoyée par l'API.
- `forgot-password` ne révèle pas l'existence du compte et n'écrit aucun token dans les logs (envoi d'email à brancher).
