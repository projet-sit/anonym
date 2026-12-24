# ANONYM — Audit technique de migration Web

> Date : 2026-12-24 · dépôt `E:\Anonym` · branche initiale `main`

## Synthèse

Le dépôt contient un backend Java/Spring Boot déjà structuré et un client Flutter qui constitue la référence visuelle existante. Il ne contenait aucun frontend Next.js avant cette migration. Le backend et PostgreSQL sont conservés ; Next.js est ajouté progressivement dans `anonym-web/`.

## Architecture actuelle

- Backend : Java 21, Spring Boot 3.3.4, Spring Security, JWT, BCrypt, JPA/Hibernate, REST, WebSocket, Actuator et Springdoc.
- Données : PostgreSQL 16 avec Flyway et une migration V1 contenant utilisateurs, profils, liens anonymes, messages, signalements, notifications, sessions, abonnements, paiements et limitations.
- Frontend : Flutter/Dart avec Riverpod, GoRouter, Dio, stockage sécurisé, WebSocket, QR code, export PNG, Inter et animations.
- Infrastructure : Docker Compose local, `Dockerfile.render`, `render.yaml`, scripts de fumée API/WebSocket/admin.

## Fonctionnalités déjà présentes dans le code

- Inscription, connexion, refresh/logout JWT et BCrypt.
- Profil utilisateur, lien anonyme, activation/désactivation.
- Envoi public sans compte, limite de 500 caractères et anti-spam par IP hachée/quota.
- Inbox paginée, filtres lu/non lu, lecture, suppression logique et signalement.
- Notifications persistées et WebSocket privé authentifié.
- Modération/admin, abonnements et paiement Mobile Money explicitement désactivé sans fournisseur.
- Écrans Flutter : auth, accueil, messages, partage, profil, QR code, copie/partage et export story/carré.

## Écarts constatés

- Aucun Next.js/App Router/TypeScript/Tailwind n'existait.
- La page publique était servie par Spring sous `/u/{publicToken}`, sans métadonnées Next.js et sans profil public enrichi.
- `APP_PUBLIC_BASE_URL` construisait des liens backend ; la cible Web nécessite une URL frontend.
- Les endpoints backend ne renvoyaient pas de nom/avatar publics et la recherche username n'existait pas.
- CORS/WebSocket utilisaient encore des origines wildcard par défaut.
- La réinitialisation de mot de passe n'est pas réellement délivrée sans fournisseur email.
- Aucun test Java n'existe dans `src/test` ; Maven indique `No tests to run`.
- Le rate limiting distribué est seulement préparé dans le schéma.
- Render est préparé mais non déployé ; Vercel, Neon, domaine DNS et secrets de production restent externes.

## Vérifications exécutées

| Commande | Résultat |
|---|---|
| `flutter analyze --no-pub` | 0 erreur de compilation, 45 remarques de lint/dépréciations, code 1. |
| `flutter build web --release --no-pub ...` | Build réussi, avertissements Wasm/police Cupertino. |
| `mvn -B test` | `BUILD SUCCESS`, aucun test trouvé. |
| `npm run typecheck` | Réussi après création du frontend Next.js. |
| `npm run build` | Réussi pour le frontend Next.js initial. |
| `npm audit --omit=dev` | 0 vulnérabilité après mise à jour de Zod. |

## Migration requise

1. Conserver Spring Boot/PostgreSQL et ajouter Next.js dans `anonym-web/`.
2. Reproduire les tokens et écrans Flutter sans nouvelle identité visuelle.
3. Ajouter `/u/[username]`, lookup public sécurisé, compatibilité des anciens tokens et métadonnées sociales.
4. Brancher auth, profil, lien, inbox, notifications, WebSocket, partage et export PNG sur l'API réelle.
5. Ajouter tests frontend/backend/intégration, responsive et accessibilité.
6. Restreindre CORS, sécuriser cookies/refresh, rate limiting et configuration production.
7. Déployer le frontend sur Vercel, le backend Docker sur Render et PostgreSQL sur Neon après fourniture des accès.

## Risques et limites

- Les domaines temporaires et le domaine final influencent `SameSite`, CORS, cookies et WebSocket.
- La compatibilité Flutter/anciens liens doit être maintenue durant la transition puis dépréciée explicitement.
- Email reset, FCM et Mobile Money nécessitent des fournisseurs et secrets externes.
- Un déploiement ne peut être déclaré réussi sans URL réelle, variables configurées et parcours production vérifié.
