# ANONYM — Conception de la migration Web

> Date : 2026-12-24  
> Statut : proposition soumise à validation  
> Audit source : `documentation/AUDIT_WEB_MIGRATION.md`

## Intention

Transformer ANONYM en plateforme Web accessible directement depuis un navigateur, tout en conservant l'interface approuvée, les données existantes et le backend Spring Boot. Le résultat attendu est un frontend Next.js/React/TypeScript livré par Vercel, connecté au backend Java livré par Render et à PostgreSQL hébergé sur Neon.

L'utilisateur final doit pouvoir créer un compte, gérer son tableau de bord, partager son lien personnel, recevoir des messages anonymes en temps réel et publier des visuels de partage sans installer d'application mobile. Un visiteur non authentifié doit pouvoir ouvrir une URL publique et envoyer un message immédiatement.

## Objectifs

- Reproduire fidèlement le design Flutter existant : palette, Inter, espacements, cartes, boutons, navigation, animations, mode clair/sombre et hiérarchie des écrans.
- Créer un frontend Next.js App Router responsive à partir de 320 px, avec une navigation adaptée mobile, tablette et desktop.
- Conserver le backend Spring Boot, les contrats REST utiles et la migration Flyway existante.
- Rendre la page publique canonique disponible sous `/u/[username]`, avec profil public, formulaire anonyme et métadonnées sociales.
- Préserver les anciens liens `/u/[publicToken]` par résolution et redirection compatible.
- Implémenter l'authentification Web sans exposer de refresh token dans JavaScript ou `localStorage`.
- Assurer les états loading, empty, success, error, disabled et validation pour chaque flux.
- Fournir un WebSocket reconnectable avec récupération HTTP en cas de déconnexion.
- Reproduire l'éditeur de partage avec export PNG carré 1080×1080 et story 1080×1920, sans révéler l'expéditeur.
- Préparer les builds et la documentation de déploiement Vercel, Render et Neon.

## Hors périmètre

- Réécrire le backend Java en Node.js ou déplacer la logique métier dans Next.js.
- Supprimer immédiatement le projet Flutter ou produire un APK/iOS ; Flutter reste une référence de design et un rollback temporaire, mais n'est pas déployé dans la cible finale.
- Inventer ou simuler un fournisseur Mobile Money, FCM, email transactionnel, domaine DNS ou secret de production.
- Réinitialiser PostgreSQL, supprimer des données ou effectuer une migration destructive.
- Ajouter une identité visuelle différente, des écrans marketing génériques ou des fonctionnalités sans rapport avec les flux ANONYM.

## Contraintes

- Tous les textes utilisateur et documents restent en français ; identifiants techniques, code, commentaires et conventions API restent en anglais.
- Le backend reste responsable de l'authentification, de l'autorisation, des messages, de la modération, de la base et de la source de vérité.
- Les pages dashboard, inbox, compte et autres espaces privés ne doivent pas être indexées.
- Les pages publiques ne doivent jamais exposer email, IP, téléphone ou identité privée d'un expéditeur.
- Toute modification de schéma passe par une migration Flyway additive, revue avant exécution.
- Les secrets sont injectés par l'environnement Vercel/Render/Neon et ne sont jamais commités.
- La livraison production exige un build réussi et une vérification fraîche des parcours critiques ; une préparation locale ne vaut pas déploiement.

## Approches considérées

### A — Migration progressive “strangler” — choisie

Créer `anonym-web/` comme application Next.js autonome dans le monorepo, sans modifier Flutter dans un premier temps. Le frontend Web réutilise l'API Spring, puis le backend reçoit uniquement les adaptations nécessaires : profil public enrichi, lookup username, compatibilité des tokens, cookies de refresh, CORS strict et endpoints manquants réellement requis.

Cette approche conserve un rollback simple, protège l'interface existante et permet de valider chaque flux indépendamment. Elle implique temporairement deux clients, mais seul Next.js sera livré comme produit Web final.

### B — Remplacement direct de Flutter Web

Créer Next.js puis supprimer rapidement le chemin Web Flutter. Cette option réduit la durée de coexistence mais rend le rollback et la comparaison visuelle plus difficiles. Elle augmente le risque de régression lors d'une migration de grande ampleur.

### C — Ajouter un BFF Next.js complet

Faire transiter toutes les API privées par des Route Handlers Next.js. Cette option peut masquer davantage les tokens, mais ajoute une couche opérationnelle sur Vercel, complexifie le WebSocket et risque de dupliquer des règles d'autorisation. Elle n'est pas retenue pour le cœur métier ; seuls de petits Route Handlers de session pourront être utilisés si nécessaire pour les cookies.

## Architecture cible

```text
Navigateur
   │ HTTPS
   ├── Vercel : Next.js App Router /u/[username], auth, dashboard, partage
   │       │ REST public et privé + WebSocket sécurisé
   └───────┼──────────────────────────────────────────────┐
           ▼                                              ▼
   Render : Spring Boot /api/v1                    Vercel metadata/SSR
           │
           ▼
   Neon PostgreSQL + Flyway
```

### Frontend Next.js

Le projet `anonym-web/` utilise App Router, TypeScript, Tailwind CSS basé sur les tokens ANONYM, React Hook Form, Zod, TanStack Query et Lucide React. Un wrapper `apiClient` basé sur `fetch` centralise `NEXT_PUBLIC_API_URL`, les headers, les erreurs normalisées, les retries limités pour les réveils Render et le refresh de session.

Organisation proposée :

- `app/(auth)/...` : connexion, inscription, mot de passe oublié et reset.
- `app/(dashboard)/dashboard`, `messages`, `share`, `profile`, `settings` : espaces privés.
- `app/u/[username]/page.tsx` : page publique SSR/ISR, formulaire anonyme et métadonnées dynamiques.
- `app/u/[username]/opengraph-image.tsx` : aperçu social brandé sans données privées.
- `app/sitemap.ts` et `app/robots.ts` : SEO public et exclusion des espaces privés.
- `components/anonym/*` : boutons, cartes, champs, navigation, messages, états et modales réutilisables.
- `features/*` : auth, dashboard, messages, sharing, profile, notifications et settings.
- `lib/api/*` : contrats TypeScript, client HTTP, validation et mapping d'erreurs.
- `lib/auth/*` : session mémoire, refresh cookie et garde de routes.
- `lib/realtime/*` : WebSocket, heartbeat, reconnexion et invalidation TanStack Query.

La page publique est rendue côté serveur pour la vitesse et les crawlers, puis hydrate seulement le formulaire. Le formulaire poste directement à l'API Java publique, conformément à la séparation métier ; il ne nécessite aucun compte.

### Identité et responsive

Les tokens Flutter deviennent des variables CSS TypeScript/Tailwind :

- primaire clair `#6B21A8`, primaire sombre `#8B5CF6` ;
- secondaire `#A855F7` / `#C084FC` ;
- fonds `#F8FAFC` / `#0F172A` ;
- surfaces `#FFFFFF` / `#1E293B` ;
- Inter, poids 400/500/600/700 ;
- rayons 8/12/16/24 px et ombres existantes.

La navigation conserve les quatre sections Accueil, Messages, Partager et Profil. Sur desktop, elle devient une navigation latérale ou horizontale selon la largeur, sans changer les libellés ni la hiérarchie. Sur mobile, elle reste une barre basse utilisable. Les contrôles tactiles gardent une cible minimale accessible et aucun écran ne doit provoquer de débordement horizontal.

### Authentification Web

Le backend reste source de vérité. Le flux recommandé est :

1. `register`/`login` renvoient l'access token court et établissent un refresh token dans un cookie `HttpOnly`, `Secure`, `SameSite` adapté au domaine.
2. L'access token reste en mémoire côté client ; il n'est pas écrit dans `localStorage`.
3. Au rechargement ou à l'expiration, `refresh` utilise le cookie, effectue la rotation déjà supportée par le backend et remet l'access token en mémoire.
4. `logout` révoque la session et efface le cookie.
5. Pour conserver la compatibilité Flutter pendant la transition, le backend accepte temporairement le body `refreshToken` existant ; le nouveau frontend n'utilise que le cookie.

Si les domaines temporaires Vercel/Render empêchent un cookie cross-site sûr, le frontend utilise le même flux avec un access token mémoire et un endpoint de session dédié, sans persister le refresh token dans le navigateur. Le choix effectif sera validé contre les domaines réels avant production.

Le WebSocket est ouvert avec un access token court déjà présent en mémoire, reconnecté avec backoff borné et heartbeat `ping`/`pong`. Les journaux backend doivent exclure la query string du WebSocket. Une reconnexion invalide les queries messages/notifications et récupère la source HTTP ; le WebSocket ne constitue jamais l'unique livraison d'un message.

### API et backend

Les routes existantes sous `/api/v1` sont conservées. Les changements ciblés sont :

- ajouter une lecture publique par username renvoyant seulement `username`, `displayName`, `avatarUrl`, `biography`, `isActive` et les informations nécessaires au formulaire ; jamais `email` ou données de l'expéditeur ;
- faire de `/u/{username}` la route canonique et résoudre les anciens tokens pour redirection/compatibilité ;
- permettre la gestion contrôlée du username avec validation, unicité et compatibilité des anciens liens ;
- faire générer les liens publics par l'URL frontend, pas par l'URL API ;
- ajouter cookies de refresh, CORS explicite avec credentials si nécessaire et headers de sécurité ;
- compléter les endpoints de settings et de publications persistées seulement si l'interface existante les utilise réellement ;
- appliquer un rate limiting robuste aux endpoints publics/authentification, avec une solution compatible Render/Neon et sans dépendance à la mémoire d'une seule instance ;
- conserver Flyway V1 et ajouter des migrations V2+ additives après revue.

Les DTO publics sont contractuels et testés pour empêcher toute régression de confidentialité. Les erreurs restent sûres et en français côté interface, avec codes techniques stables côté API.

### Données et Neon

La base actuelle est conservée. Le déploiement Neon utilise SSL et les variables secrètes de connexion. Le backend accepte les variables déjà utilisées (`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`) et la documentation donnera leur équivalent Neon (`DATABASE_URL`, `DATABASE_USERNAME`, `DATABASE_PASSWORD`) si le fournisseur les expose ainsi. Flyway s'exécute au démarrage du backend avec `ddl-auto=validate`.

### Partage d'images

Le rendu Web reprend les cinq modèles Flutter avec un composant de canvas/DOM isolé. L'export est testé sur les deux dimensions exactes, en PNG, avec le texte utilisateur échappé et sans champ d'identité d'expéditeur. Le bouton `navigator.share` est utilisé lorsqu'il existe ; sinon téléchargement PNG et copie de légende restent disponibles. La limitation navigateur et les erreurs d'export sont affichées dans l'interface.

## SEO et confidentialité

- `generateMetadata` récupère les données publiques du profil et produit titre, description, canonical et Open Graph/Twitter Card.
- L'image de partage est brandée ANONYM et ne contient aucune donnée privée.
- `sitemap.xml` ne référence que les routes publiques explicitement autorisées ; les dashboards ont `noindex`.
- `robots.txt` bloque les routes privées et les endpoints API.
- Les pages publiques renvoient une réponse rapide avec cache contrôlé ; le formulaire reste connecté au backend Java.

## Déploiement cible

### Vercel

- Root Directory : `anonym-web`.
- Build : `npm ci` puis `npm run build`.
- Variable obligatoire : `NEXT_PUBLIC_API_URL=https://api.anonym.app/api/v1` ou URL Render temporaire.
- Variable obligatoire : `NEXT_PUBLIC_APP_URL=https://anonym.app` ou URL Vercel temporaire.
- Preview et production utilisent des variables distinctes.
- Aucun secret backend n'est exposé dans les variables `NEXT_PUBLIC_*`.

### Render

- Conserver le Dockerfile multi-étapes non-root et le healthcheck.
- `SPRING_PROFILES_ACTIVE=prod`, `PORT`, DB, `JWT_SECRET`, URL frontend, CORS strict.
- Mettre à jour le Blueprint pour l'URL frontend et supprimer `*` des origines de production.
- Vérifier `GET /api/v1/actuator/health`, migration Flyway, CORS, login, public message et WebSocket après déploiement.

### Domaine

Le domaine réel n'est pas supposé acquis. Avec `anonym.app` et `api.anonym.app`, prévoir DNS selon les instructions Vercel/Render, HTTPS automatique, CORS limité à `https://anonym.app` et cookies adaptés à `.anonym.app`. Tant que le domaine n'est pas fourni, les URL temporaires des deux plateformes sont utilisées et documentées.

## Validation et tests

### Frontend

- tests unitaires des schémas Zod, client API, session et mapping d'erreurs ;
- tests de composants pour auth, formulaire public, inbox, partage et états loading/error/empty ;
- tests Playwright sur desktop et mobile pour login, public message, messages, WebSocket reconnect, partage et export ;
- vérification des breakpoints 320, 768, 1024 et 1440 px, sans débordement.

### Backend

- tests Spring des DTO publics et de la confidentialité ;
- tests auth/refresh/cookies, autorisation message, username lookup et lien inactif ;
- tests d'intégration PostgreSQL/Flyway ;
- tests WebSocket token invalide, abonnement autorisé, reconnexion et push persisté ;
- tests rate limiting et erreurs sûres.

### Production

- build Next.js et image Docker ;
- health backend et connexion Neon ;
- CORS/HTTPS/cookies sur les domaines réels ;
- parcours complet inscription → lien → message anonyme → inbox → notification → partage ;
- vérification Chrome, Firefox, Edge et Safari, desktop et mobile.

## Critères d'acceptation

La migration est déclarée prête seulement si :

1. Next.js est le frontend livré et toutes les routes principales se chargent après rafraîchissement direct.
2. L'interface reproduit la référence Flutter sans changement gratuit d'identité visuelle.
3. `/u/[username]` affiche le profil public, permet l'envoi sans compte et fournit des previews sociales correctes.
4. Les anciens `/u/[publicToken]` restent fonctionnels ou redirigent sans perte.
5. L'authentification, les autorisations, les messages, la récupération HTTP et le WebSocket sont vérifiés.
6. Les images carré/story sont exportées aux dimensions exactes sans identité d'expéditeur.
7. Les tests et builds requis ont été exécutés avec résultats observés.
8. Vercel, Render et Neon sont réellement déployés et leurs URL/variables restantes sont documentées.

## Décisions restantes contrôlées

- Les versions exactes des dépendances seront celles compatibles avec le lockfile généré au moment du scaffolding ; aucune version majeure ne sera introduite sans vérification.
- Les accès Vercel, Render, Neon et DNS seront fournis par l'utilisateur ou configurés manuellement ; aucun secret ne sera deviné.
- Le fournisseur d'email, FCM et Mobile Money reste optionnel et hors du chemin critique tant qu'il n'est pas configuré.
