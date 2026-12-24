# ANONYM — Documentation API

Base URL : `http://localhost:8080/api/v1`

## Authentification

### POST /auth/register
Inscription d'un nouvel utilisateur. Génère automatiquement un lien anonyme personnel.

**Body :**
```json
{
  "email": "utilisateur@example.com",
  "username": "exauce",
  "password": "motdepasse123"
}
```

**Réponse :**
```json
{
  "accessToken": "jwt_access_token",
  "refreshToken": "jwt_refresh_token",
  "tokenType": "Bearer",
  "username": "exauce",
  "email": "utilisateur@example.com"
}
```

### POST /auth/login
Connexion d'un utilisateur existant.

**Body :**
```json
{
  "emailOrUsername": "exauce",
  "password": "motdepasse123"
}
```

### POST /auth/refresh
Renouvellement de l'access token avec rotation du refresh token.

**Body :**
```json
{
  "refreshToken": "jwt_refresh_token"
}
```

### POST /auth/logout
Déconnexion et révocation du refresh token.

**Body :**
```json
{
  "refreshToken": "jwt_refresh_token"
}
```

### POST /auth/forgot-password
Demande de réinitialisation de mot de passe (envoie un token par email — en développement, le token est loggé).

**Body :**
```json
{
  "email": "utilisateur@example.com"
}
```

### POST /auth/reset-password
Réinitialisation du mot de passe avec token.

**Body :**
```json
{
  "token": "reset_token",
  "password": "nouveaumotdepasse123"
}
```

### POST /auth/change-password
Changement de mot de passe (utilisateur authentifié).

**Body :**
```json
{
  "currentPassword": "ancienmotdepasse",
  "newPassword": "nouveaumotdepasse123"
}
```

### DELETE /auth/me
Suppression du compte utilisateur (authentifié).

---

## Profil et Liens

### GET /public/profiles/{username}
Retourne le profil public non sensible utilisé par le frontend Web : `username`, `displayName`, `avatarUrl`, `biography` et `isActive`. Aucun email, IP ou identifiant d'expéditeur n'est renvoyé.

Les routes publiques `/public/links/{identifier}` et `/public/messages/{identifier}` acceptent le username canonique et les anciens `publicToken` afin de préserver les liens existants.

### GET /users/me
Récupérer le profil de l'utilisateur connecté (authentifié).

### PUT /users/me
Mettre à jour le profil (authentifié).

**Body :**
```json
{
  "displayName": "Exaucé",
  "biography": "Utilisateur ANONYM",
  "avatarUrl": "https://..."
}
```

### DELETE /users/me
Supprimer le compte (authentifié).

### GET /anonymous-links/me
Récupérer le lien personnel de l'utilisateur connecté (authentifié).

### PATCH /anonymous-links/status
Activer ou désactiver temporairement la réception de messages (authentifié).

**Body :**
```json
{
  "active": false
}
```

### GET /users/me/settings
Retourne les préférences synchronisées du compte (`theme`, `notificationPreferences`, `privacyPreferences`).

### PATCH /users/me/settings
Met à jour les préférences existantes. Le thème accepté est `light`, `dark` ou `system`.

---

## Messages Anonymes (Routes Publiques)

### GET /public/links/{publicToken}
Récupérer les infos publiques d'un lien (pour la page d'envoi). Aucun authentification requise.

**Réponse :**
```json
{
  "username": "exauce",
  "email": "utilisateur@example.com",
  "isActive": true
}
```

### POST /public/messages/{publicToken}
Envoyer un message anonyme (visiteur sans compte).

**Body :**
```json
{
  "content": "Tu es une personne incroyable.",
  "senderSignature": null
}
```

### GET /public/messages/{publicToken}/page
Données pour la page web publique d'envoi.

---

## Messages (Routes Privées)

### GET /messages
Liste des messages reçus avec pagination (authentifié).

**Query params :**
- `page` (défaut 0)
- `size` (défaut 20)
- `unreadOnly` (optionnel, true/false)

### GET /messages/{id}
Détail d'un message (authentifié).

### PATCH /messages/{id}/read
Marquer un message comme lu (authentifié).

### DELETE /messages/{id}
Supprimer (soft delete) un message (authentifié).

### POST /messages/{id}/report
Signaler un message (authentifié).

**Body :**
```json
{
  "reason": "harcèlement"
}
```

---

## Notifications

### GET /notifications
Liste des notifications de l'utilisateur (authentifié).

### PATCH /notifications/{id}/read
Marquer une notification comme lue (authentifié).

### GET /notifications/unread-count
Nombre de notifications non lues (authentifié).

---

## Modération

### POST /moderation/messages/{messageId}/report
Signaler un message (authentifié).

### GET /moderation/reports
Liste des signalements (admin).

### PATCH /moderation/reports/{reportId}/action
Appliquer une action de modération (admin).

**Body :**
```json
{
  "status": "RESOLVED"
}
```

---

## Administration

### GET /admin/users
Liste des utilisateurs (admin).

### PATCH /admin/users/{userId}/suspend
Suspendre un utilisateur (admin).

### PATCH /admin/users/{userId}/activate
Réactiver un utilisateur (admin).

### GET /admin/stats
Statistiques globales (admin).

### GET /admin/reports
Liste des signalements (admin).

### PATCH /admin/reports/{reportId}/action
Action de modération sur un signalement (admin).

---

## Premium et Paiements

### GET /subscriptions/plans
Liste des forfaits d'abonnement disponibles.

### GET /subscriptions/me
Abonnement actuel de l'utilisateur (authentifié).

### POST /payments/initiate
Initier un paiement Mobile Money (authentifié).

**Body :**
```json
{
  "amount": 5000,
  "provider": "MTN",
  "phoneNumber": "+229XXXXXXXX"
}
```

### GET /payments/{reference}/status
Vérifier le statut d'un paiement (authentifié).

### GET /payments
Liste des transactions de l'utilisateur (authentifié).

---

## Codes d'Erreur

| Code | Signification |
|------|---------------|
| 200 | Succès |
| 201 | Créé |
| 400 | Requête invalide |
| 401 | Non authentifié |
| 403 | Interdit |
| 404 | Non trouvé |
| 409 | Conflit (email/username déjà utilisé) |
| 500 | Erreur serveur |

## Documentation Swagger

Une fois le backend lancé, accéder à :
```
http://localhost:8080/api/v1/swagger-ui.html
```

## Headers

Toutes les routes privées nécessitent :
```
Authorization: Bearer <access_token>
```
