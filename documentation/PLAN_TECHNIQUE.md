# ANONYM — Plan Technique Détaillé (Phase 1 — Conception)

## 1. Architecture Générale

Architecture client-serveur trois couches :

- **Frontend mobile** : Flutter (Dart), Material 3, Riverpod, GoRouter, Dio, WebSocket, FCM.
- **Backend** : Java 21, Spring Boot 3.x, Spring Security, Spring Data JPA, Hibernate, JWT, WebSocket/STOMP, Flyway, PostgreSQL.
- **Base de données** : PostgreSQL 16 (via Docker en local).
- **Infrastructure** : Docker, Docker Compose, variables d'environnement, logs structurés, Swagger/OpenAPI.

Séparation nette entre routes publiques (accès visiteur/lien anonyme) et routes privées (authentifiées JWT).

## 2. Organisation des Deux Projets

```
ANONYM/
├── anonym-mobile/                 # Application Flutter
│   ├── android/, ios/, web/, linux/, macos/, windows/
│   ├── lib/
│   │   ├── core/                  # Constantes, exceptions, utilitaires, network client
│   │   ├── config/                # Thème, configuration d'environnement, routes
│   │   ├── routing/               # GoRouter configuration
│   │   ├── shared/                # Composants UI réutilisables, widgets, extensions
│   │   ├── features/
│   │   │   ├── auth/
│   │   │   │   ├── data/          # Repositories, API services, local storage
│   │   │   │   ├── domain/        # Entités, use cases, repositories abstraits
│   │   │   │   └── presentation/  # Providers, pages, widgets
│   │   │   ├── home/
│   │   │   ├── messages/
│   │   │   ├── anonymous_link/
│   │   │   ├── sharing/
│   │   │   ├── profile/
│   │   │   ├── notifications/
│   │   │   ├── settings/
│   │   │   └── premium/
│   ├── test/
│   ├── pubspec.yaml
│   └── README.md
├── anonym-backend/                # Application Spring Boot
│   ├── src/main/java/com/anonym/backend/
│   │   ├── common/                # Exceptions, base classes, auditing, security utils
│   │   ├── config/                # Security, WebSocket, OpenAPI, Flyway, Data config
│   │   ├── auth/                  # Auth controller, service, JWT, DTO
│   │   ├── user/                  # User entity, repository, service, controller
│   │   ├── profile/               # Profile management
│   │   ├── anonymouslink/         # Anonymous link entity, service, controller
│   │   ├── message/               # Message entity, repository, service, controller
│   │   ├── moderation/            # Reports, moderation actions
│   │   ├── notification/          # Notification entity, FCM service
│   │   ├── payment/               # Payment transactions
│   │   ├── subscription/          # Subscription plans, user subscriptions
│   │   ├── analytics/             # Basic analytics
│   │   ├── administration/        # Admin roles, permissions, admin controller
│   │   └── public/                # Public endpoints (message sending via link)
│   ├── src/main/resources/
│   │   ├── application.yml
│   │   ├── application-dev.yml
│   │   ├── application-test.yml
│   │   ├── application-prod.yml
│   │   ├── db/migration/          # Flyway SQL migrations (V1__..., V2__...)
│   │   └── static/                # Public page assets (HTML/JS/CSS)
│   ├── Dockerfile
│   ├── pom.xml
│   └── README.md
├── infrastructure/
│   ├── docker-compose.yml         # PostgreSQL + backend + (optionnel adminer/pgadmin)
│   ├── postgres/
│   │   ├── init/
│   │   └── config/
│   └── nginx/                     # (optionnel) reverse proxy pour production
├── documentation/
│   ├── API.md                     # Documentation des endpoints
│   ├── ARCHITECTURE.md            # Décisions d'architecture
│   ├── DESIGN.md                  # Design system & identité visuelle
│   ├── DEPLOYMENT.md              # Guide de déploiement
│   ├── DATABASE.md                # Schéma et migrations
│   └── SECURITY.md                # Politique de sécurité & anonymat
└── README.md
```

## 3. Modèle de Données PostgreSQL

### Tables principales

**users** (id PK, email UK, password_hash, username UK, account_status, email_verified, phone_verified, created_at, updated_at, deleted_at)

**user_profiles** (id PK, user_id FK->users, display_name, avatar_url, biography, created_at, updated_at)

**anonymous_links** (id PK, user_id FK->users, public_token UK, is_active, max_messages_per_day, created_at, updated_at, deactivated_at)

**messages** (id PK, anonymous_link_id FK->anonymous_links, content, sender_signature (nullable, optional voluntary), sender_ip_hash (nullable, security only), is_read, is_reported, created_at, read_at, deleted_at)

**message_reports** (id PK, message_id FK->messages, reporter_id (nullable FK->users), reason, status, created_at, reviewed_at, reviewed_by)

**notifications** (id PK, user_id FK->users, title, body, is_read, type, data (JSON), created_at, read_at)

**user_settings** (id PK, user_id FK->users UK, theme (light/dark/system), notification_preferences (JSON), privacy_preferences (JSON), created_at, updated_at)

**shared_posts** (id PK, user_id FK->users, message_id FK->messages, template_id, response_text, image_url, format (story/square), created_at)

**payment_transactions** (id PK, user_id FK->users, amount, currency, provider, transaction_reference UK, status, created_at, verified_at)

**subscriptions** (id PK, user_id FK->users, plan (free/premium), status (active/expired/cancelled), started_at, expires_at, auto_renew)

**user_sessions** (id PK, user_id FK->users, refresh_token_hash UK, device_info, expires_at, created_at, revoked_at)

**rate_limits** (id PK, identifier (IP/token), endpoint, request_count, window_start, blocked_until)

### Relations et contraintes

- users 1:1 user_profiles
- users 1:N anonymous_links
- anonymous_links 1:N messages
- messages 1:N message_reports
- messages 1:N shared_posts
- users 1:N notifications
- users 1:N payment_transactions
- users 1:N subscriptions
- users 1:N user_sessions

### Index

- users(email), users(username), anonymous_links(public_token), anonymous_links(user_id), messages(anonymous_link_id), messages(created_at), message_reports(message_id), notifications(user_id), user_sessions(refresh_token_hash), rate_limits(identifier)

## 4. Principaux Endpoints API

### Routes publiques (sans authentification)
- `GET /api/v1/public/links/{publicToken}` — Récupérer les infos publiques d'un lien (nom, avatar)
- `POST /api/v1/public/messages/{publicToken}` — Envoyer un message anonyme (visiteur)
- `GET /api/v1/public/messages/{publicToken}/page` — Données pour la page web publique

### Routes authentifiées (JWT requis)
- `POST /api/v1/auth/register`
- `POST /api/v1/auth/login`
- `POST /api/v1/auth/refresh`
- `POST /api/v1/auth/logout`
- `POST /api/v1/auth/forgot-password`
- `POST /api/v1/auth/reset-password`
- `GET /api/v1/users/me`
- `PUT /api/v1/users/me`
- `DELETE /api/v1/users/me`
- `GET /api/v1/anonymous-links/me`
- `POST /api/v1/anonymous-links`
- `PATCH /api/v1/anonymous-links/status`
- `GET /api/v1/messages` (pagination, filtre lu/non lu)
- `GET /api/v1/messages/{id}`
- `PATCH /api/v1/messages/{id}/read`
- `DELETE /api/v1/messages/{id}`
- `POST /api/v1/messages/{id}/report`
- `POST /api/v1/shared-posts`
- `GET /api/v1/shared-posts`
- `DELETE /api/v1/shared-posts/{id}`
- `GET /api/v1/notifications`
- `PATCH /api/v1/notifications/{id}/read`
- `GET /api/v1/subscriptions/plans`
- `POST /api/v1/payments/initiate`
- `GET /api/v1/payments/{reference}/status`

### Routes admin
- `GET /api/v1/admin/users`
- `GET /api/v1/admin/reports`
- `POST /api/v1/admin/moderation/{messageId}/action`
- `GET /api/v1/admin/stats`

## 5. Système d'Authentification

- Inscription : email + username + mot de passe → hachage **BCrypt** (ou Argon2id)
- Connexion : retourne **access token** (JWT, courte durée, 15 min) + **refresh token** (rotation, stockage sécurisé)
- Refresh : rotation du refresh token, détection de vol (réutilisation d'un refresh token révoqué = révocation de toutes les sessions de l'utilisateur)
- Logout : révocation du refresh token courant
- Stockage mobile : Flutter Secure Storage (iOS Keychain / Android EncryptedSharedPreferences)
- Vérification email : token à usage unique envoyé par email (console/log en dev)
- Protection : rate limiting sur /login et /register, expiration des sessions

## 6. Fonctionnement des Messages Anonymes

1. Utilisateur s'inscrit → création automatique d'un `anonymous_link` avec `public_token` unique (ex: `anonym.app/u/exauce`)
2. Utilisateur partage son lien sur les réseaux sociaux
3. Visiteur ouvre le lien (navigateur ou app) → page publique légère (`GET /api/v1/public/links/{token}`)
4. Visiteur écrit un message (max 500 chars), option "signer volontairement" → `POST /api/v1/public/messages/{token}`
5. Backend crée le `message` lié à l'anonymous_link, sans stocker l'identité de l'expéditeur (sauf signature volontaire)
6. WebSocket/STOMP pousse le nouveau message vers l'app du destinataire si connecté
7. FCM envoie une notification push (contenu non affiché sans autorisation)
8. Destinataire voit le message dans sa boîte de réception (actualisation temps réel)

## 7. Design System

### Identité visuelle ANONYM
- **Primaire** : Violet profond (#6B21A8)
- **Secondaire** : Violet lumineux (#A855F7)
- **Arrière-plan clair** : Blanc cassé (#F8FAFC)
- **Arrière-plan sombre** : Noir bleuté (#0F172A)
- **Texte secondaire** : Gris neutre (#64748B)

### Composants réutilisables
- `AnonymButton` (primary, secondary, outline, ghost)
- `AnonymCard` (message card, profile card)
- `AnonymTextField` (avec icône, erreur, helper)
- `AnonymAppBar`, `AnonymBottomNavigation`
- `AnonymMessageBubble`
- `AnonymShareEditor` (éditeur de publication graphique)
- `AnonymTheme` (light/dark, Material 3, typographie Inter/Poppins)

### Écrans
1. Splash / Onboarding
2. Connexion / Inscription
3. Mot de passe oublié / Réinitialisation
4. Accueil (dashboard : bienvenue, compteurs, lien, activité)
5. Messages (liste, filtres, détail)
6. Partager (éditeur, modèles, historique)
7. Profil (photo, nom, username, lien, paramètres, premium)
8. Page publique web (envoi de message anonyme)

---

## Plan de travail par phase

| Phase | Domaine | Livrables clés |
|-------|---------|----------------|
| 1 | Conception | Plan technique, structure de projets, modèle de données, design system, documentation |
| 2 | Backend | Spring Boot, PostgreSQL (Docker), Flyway, Auth, Profils, Liens, API REST |
| 3 | Frontend | Flutter, Design system, Navigation, Auth, Tableau de bord, Profil |
| 4 | Centrale | Page publique, Envoi anonyme, Réception, WebSocket, Notifications FCM |
| 5 | Partage social | Éditeur graphique, Modèles, Réponses, Export, Partage natif |
| 6 | Sécurité/Modération | Anti-spam, Signalements, Confidentialité, Protection comptes |
| 7 | Premium | Abonnements, Paiements (Mobile Money), Vérification transactions |
| 8 | Tests/Déploiement | Tests complets, Corrections, Optimisation, Documentation, Déploiement |

---

*Plan établi le 23 décembre 2026. Développement à suivre immédiatement.*
