# ANONYM — Messagerie Anonyme

Application de messagerie anonyme : chaque utilisateur dispose d'un lien personnel unique à partager. N'importe qui peut envoyer un message anonyme (sans compte) via la page publique ; le destinataire les reçoit dans son application (temps réel + notifications) et peut les partager sous forme de visuels brandés ANONYM.

## 📋 Fonctionnement

1. Créer son compte (`email`, `nom d'utilisateur`, `mot de passe`)
2. Partager son lien personnel : `https://<backend>/api/v1/u/{token}` (copie, QR code, partage)
3. Recevoir des messages anonymes (500 caractères max, anti-spam par IP hachée + quota journalier)
4. Lire, filtrer (tous / non lus / lus), supprimer, signaler, et créer une publication (carré 1080×1080 ou story 1080×1920) avec branding ANONYM

## 🏗️ Architecture

```
Anonym/
├── anonym-mobile/          # Application Flutter (Riverpod, GoRouter, Dio, WebSocket, qr_flutter)
├── anonym-web/             # Frontend Web Next.js / React / TypeScript (cible Vercel)
├── anonym-backend/         # API Java 21 / Spring Boot 3.3.4 (JWT, STOMP, JPA, Flyway, springdoc)
├── infrastructure/         # docker-compose.yml (PostgreSQL 16 + backend)
├── documentation/          # Documentation technique
├── scripts/                # Tests de fumée API / WebSocket / Admin + serveur statique web
├── render.yaml             # Blueprint Render (service Docker + PostgreSQL managé)
└── README.md
```

## 🛠️ Stack Technique

### Frontend (`anonym-mobile`)
- **Flutter** 3.44 / **Dart** 3.12 — Material 3, thème clair/sombre (violet profond)
- **Riverpod** (état), **GoRouter** (navigation), **Dio** (HTTP + refresh token single-flight), **web_socket_channel** (notifications temps réel), **qr_flutter** (QR code), **google_fonts**, **flutter_secure_storage**
- Export PNG 1080 px via `RepaintBoundary.toImage` + téléchargement Blob (web)
- FCM : non configuré (les notifications passent par WebSocket + persistance en base)

### Frontend Web (`anonym-web`)
- Next.js App Router, React, TypeScript, Tailwind CSS, React Hook Form, Zod, TanStack Query, Lucide React
- Page publique `/u/[username]`, authentification Web, dashboard responsive, inbox, WebSocket et export PNG
- Déploiement cible : Vercel ; `NEXT_PUBLIC_API_URL` et `NEXT_PUBLIC_APP_URL` sont configurables par environnement

### Backend (`anonym-backend`)
- **Java 21**, **Spring Boot 3.3.4**, **Spring Security** (JWT access 15 min + refresh 7 j avec rotation/révocation), **BCrypt**
- **Spring Data JPA / Hibernate** (`ddl-auto: validate`), **PostgreSQL 16**, **Flyway** (`V1__initial_schema.sql`)
- **WebSocket STOMP** (`/ws/notifications`, token JWT au handshake), **springdoc-openapi** (Swagger UI en dev)
- Paiement Mobile Money : **désactivé honnêtement** (`503 PAYMENT_NOT_CONFIGURED` sans clés, `501 PAYMENT_NOT_IMPLEMENTED` sinon)

### Infrastructure
- Docker + Docker Compose (PostgreSQL exposé sur `5433`, backend sur `8081` pour éviter les conflits locaux)
- Profils Spring `dev` / `prod` / `test`, variables d'environnement, logs structurés

## 🚀 Démarrage rapide

### Prérequis
- Docker Desktop, Java 21 (JDK), Maven 3.9+ (ou `apache-maven-3.9.9/`), Flutter 3.44+, Node.js 20+

### 1. Backend + PostgreSQL (Docker)

```powershell
powershell -ExecutionPolicy Bypass -File E:\Anonym\package-backend.ps1
cd E:\Anonym\infrastructure
docker compose up -d --build
```

- API : `http://localhost:8081/api/v1`
- Swagger UI : `http://localhost:8081/api/v1/swagger-ui.html`
- Health : `http://localhost:8081/api/v1/actuator/health`

### 2. Frontend Flutter (web)

```powershell
cd E:\Anonym\anonym-mobile
flutter pub get
flutter build web --release --dart-define=API_BASE_URL=http://localhost:8081/api/v1
node E:\Anonym\scripts\serve-web.mjs 8090
# Ouvrir http://localhost:8090
```

Pour Android/iOS : `flutter run` (l'URL de l'API est configurable via `--dart-define=API_BASE_URL=...`, défaut `http://localhost:8081/api/v1`).

### 3. Tests de fumée

```powershell
node E:\Anonym\scripts\api-smoke-test.mjs      # 71 vérifications API (auth, liens, messages, filtres, rapports, 503 paiement...)
node E:\Anonym\scripts\ws-smoke-test.mjs       # WebSocket : token refusé, notification poussée + persistée
node E:\Anonym\scripts\admin-smoke-test.mjs <admin_username> <admin_password>
```

## 🔐 Sécurité & Anonymat

- Mots de passe **BCrypt** ; access token 15 min, refresh token 7 jours avec **rotation + révocation** (hash en base, `jti` unique)
- `/admin/**` et `/moderation/**` réservés à `ROLE_ADMIN` ; compte admin créé uniquement via `ADMIN_USERNAME` / `ADMIN_PASSWORD`
- **Anonymat** : aucune identité d'expéditeur stockée/exposée (signature volontaire uniquement) ; IP hachée (SHA-256 + sel) pour l'anti-spam, jamais renvoyée par l'API
- Page publique servie par le backend, même origine, échappement HTML, limite 500 caractères
- `forgot-password` sans énumération de comptes ni token dans les logs (envoi d'email à brancher)
- Secrets uniquement via variables d'environnement ; `.env` exclu du dépôt

## 📱 Fonctionnalités

- **Auth** : inscription, connexion, rafraîchissement de session, déconnexion (révocation), mot de passe oublié
- **Accueil** : statistiques réelles (messages reçus / non lus), lien personnel (copie, partage), activité récente, notifications (badge + panneau, lecture)
- **Messages** : pagination, filtres Tous / Non lus / Lus, marquage lu au clic, détail, suppression (soft delete), signalement
- **Partager** : choix du message, réponse optionnelle (220 car.), 5 modèles, carré 1080×1080 / story 1080×1920, aperçu brandé ANONYM, export PNG, copie de légende
- **Profil** : édition (nom, bio, avatar URL), lien actif/inactif, QR code, Premium (forfaits réels, paiement Mobile Money désactivé tant que non configuré), déconnexion
- **Temps réel** : WebSocket authentifié par JWT, notification poussée + persistée, rafraîchissement de l'UI

## 📄 Documentation

- `documentation/AUDIT_WEB_MIGRATION.md` — Audit initial de la migration Web
- `docs/superpowers/specs/2026-12-24-anonym-web-migration-design.md` — Conception validée
- `docs/superpowers/plans/2026-12-24-anonym-web-migration-plan.md` — Plan d'implémentation
- `documentation/WEB_MIGRATION_CHECKLIST.md` — Checklist de suivi

- `documentation/PLAN_TECHNIQUE.md` — Plan technique
- `documentation/ARCHITECTURE.md` — Décisions d'architecture
- `documentation/DESIGN.md` — Design system
- `documentation/API.md` — Endpoints
- `documentation/DATABASE.md` — Schéma et migrations
- `documentation/DEPLOYMENT.md` — Déploiement local, Render, Flutter
- `documentation/SECURITY.md` — Sécurité
- `RAPPORT_FINAL.md` — Rapport de livraison (résultats réellement vérifiés)

## 📜 Licence

Projet développé par l'équipe ANONYM.
