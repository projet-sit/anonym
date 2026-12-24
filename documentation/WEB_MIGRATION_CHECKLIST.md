# ANONYM — Checklist de migration Web

## Audit et conception

- [x] Audit du dépôt, architecture, stack et Git.
- [x] Conception de migration progressive validée.
- [x] Branche `migration/web-anonym` créée.
- [x] Plan d'implémentation enregistré.

## Frontend Next.js

- [x] Socle Next.js App Router, TypeScript et tokens ANONYM.
- [x] Page d'accueil et navigation initiale.
- [x] Authentification UI : connexion, inscription, récupération.
- [x] Page publique `/u/[username]` avec soumission anonyme.
- [x] Compatibilité de résolution des anciens tokens côté route Web.
- [x] Dashboard, inbox et mutations message branchés à l'API.
- [x] Profil, lien personnel, copie et activation/désactivation.
- [x] WebSocket avec heartbeat, reconnexion et resynchronisation Query.
- [x] Éditeur partage carré/story et export PNG navigateur.
- [x] Métadonnées, Open Graph, robots et sitemap de base.
- [x] Tests E2E exécutés avec Chromium desktop et mobile.
- [ ] Authentification réellement vérifiée sur domaines déployés.
- [ ] Parité visuelle complète vérifiée sur toutes les tailles et pages.

## Backend

- [x] Endpoint profil public sans email/donnée d'expéditeur.
- [x] Résolution username et token technique pour l'envoi public.
- [x] Cookie refresh HttpOnly configurable.
- [x] CORS credentials activé pour configuration explicite.
- [x] Tests unitaires du contrat public (2 tests).
- [x] Username management de base avec validation et conservation du token legacy.
- [ ] Rate limiting distribué production.
- [ ] Password reset transactionnel avec fournisseur email.
- [ ] Tests d'intégration WebSocket, auth cookie et PostgreSQL.

## Déploiement

- [x] Projet Vercel créé, variables production configurées et frontend déployé.
- [ ] Intégration GitHub Vercel installée pour les déploiements automatiques.
- [ ] Backend Render déployé et healthcheck vérifié.
- [x] Configuration Neon PostgreSQL avec SSL et migrations Flyway conservées préparée.
- [ ] CORS production configuré avec l'origine frontend réelle.
- [ ] DNS/HTTPS configurés si le domaine est fourni.
- [ ] Parcours production complet vérifié.
