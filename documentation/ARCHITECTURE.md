# ANONYM — Architecture Technique

## 1. Vue d'ensemble

Architecture client-serveur trois couches avec séparation nette entre routes publiques et routes privées.

```
┌─────────────────┐      HTTPS/WSS      ┌──────────────────┐
│   Flutter App   │◄────────────────────►│  Spring Boot     │
│  (anonym-mobile)│                      │   (Backend)      │
└─────────────────┘                      └────────┬─────────┘
                                                 │
                                                 ▼
                                          ┌──────────────┐
                                          │ PostgreSQL   │
                                          │  (anonym_db) │
                                          └──────────────┘
```

## 2. Organisation du Backend (Spring Boot)

Packages :
- `common/` : BaseEntity, BusinessException, GlobalExceptionHandler
- `config/` : Security, JwtTokenProvider, OpenAPI, WebSocket
- `auth/` : Authentification, JWT, sessions
- `user/` : Utilisateurs, profils, paramètres, sessions
- `profile/` : Gestion du profil et lien personnel
- `anonymouslink/` : Liens anonymes publics
- `message/` : Messages anonymes et signalements
- `moderation/` : Modération et signalements
- `notification/` : Notifications et WebSocket
- `payment/` : Paiements Mobile Money
- `subscription/` : Abonnements Premium
- `administration/` : Espace administrateur
- `publicapi/` : Endpoints publics et page web

## 3. Organisation du Frontend (Flutter)

```
lib/
├── core/          # Constantes, exceptions, réseau, stockage, thème
├── config/        # Configuration
├── routing/       # GoRouter
├── shared/        # Composants UI réutilisables
└── features/      # Fonctionnalités avec data/domain/presentation
    ├── auth/
    ├── home/
    ├── messages/
    ├── anonymous_link/
    ├── sharing/
    ├── profile/
    ├── notifications/
    ├── settings/
    └── premium/
```

## 4. Modèle de Données

Tables principales :
- `users` — Utilisateurs (email, username, password_hash, status)
- `user_profiles` — Profils (display_name, avatar_url, biography)
- `anonymous_links` — Liens personnels (public_token, is_active)
- `messages` — Messages anonymes (content, sender_signature optional, is_read)
- `message_reports` — Signalements de modération
- `notifications` — Notifications push
- `user_settings` — Préférences utilisateur (theme, notifications, privacy)
- `shared_posts` — Publications partagées
- `payment_transactions` — Transactions de paiement
- `subscriptions` — Abonnements Premium
- `user_sessions` — Sessions JWT (refresh tokens)
- `rate_limits` — Limitation de requêtes

## 5. Sécurité

- Routes publiques (`/api/v1/public/`, `/api/v1/auth/`) sans authentification
- Routes privées (`/api/v1/messages`, `/api/v1/users/me`, etc.) avec JWT
- Routes admin (`/api/v1/admin/`) avec rôle ADMIN
- BCrypt pour le hachage des mots de passe
- JWT avec access token court + refresh token avec rotation

## 6. Flux de Données

1. **Inscription** : Utilisateur s'inscrit → création du lien anonyme automatique
2. **Partage** : Utilisateur partage son lien `anonym.app/u/username`
3. **Envoi** : Visiteur ouvre le lien → page web publique → envoie message via API publique
4. **Réception** : Message stocké → WebSocket pousse vers l'app → FCM notifie
5. **Consultation** : Utilisateur lit messages dans sa boîte de réception
6. **Partage social** : Utilisateur transforme message en publication graphique
