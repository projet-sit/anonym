# ANONYM Web Migration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Deliver a responsive Next.js web platform that preserves the approved ANONYM experience, integrates the existing Spring Boot API, supports public anonymous messages and real-time inbox updates, and is ready for Vercel, Render and Neon deployment.

**Architecture:** Add `anonym-web/` as a separate Next.js App Router application in the existing monorepo. Keep Spring Boot and PostgreSQL as the business/data source of truth; make only additive backend changes required for public username URLs, secure Web authentication, production CORS and missing Web contracts. Keep Flutter untouched during migration and remove it from the final delivery path only after Web parity is verified.

**Tech Stack:** Next.js App Router, React, TypeScript, Tailwind CSS, React Hook Form, Zod, TanStack Query, native Fetch API, Lucide React, WebSocket, Spring Boot 3.3.4, Java 21, PostgreSQL, Flyway, Docker, Vercel and Render.

**Spec:** `docs/superpowers/specs/2026-12-24-anonym-web-migration-design.md`

## Global Constraints

- Preserve the existing ANONYM visual identity and user-facing French content.
- Keep Spring Boot responsible for authentication, authorization, business logic, messages, moderation and database access.
- Do not delete Flutter, reset PostgreSQL, commit secrets or create a native mobile application.
- Use `/u/[username]` as the canonical public route and preserve old `/u/[publicToken]` links.
- Never expose sender identity, IP, email, phone or private data to message recipients.
- Use additive Flyway migrations only; review before production execution.
- Do not claim deployment or test success without fresh command output.

## Review Focus

- A public profile lookup must never return email or sender metadata — owned by Task 3 backend contract tests.
- A username change must preserve old public links and reject collisions — owned by Task 3 integration tests.
- A Render cold start or transient network failure must show a bounded retry/error state — owned by Task 2 client tests and Task 9 browser tests.
- A WebSocket disconnect must not lose messages — owned by Task 5 reconnect and HTTP resynchronization tests.
- A story/square export must use exact dimensions and never render sender identity — owned by Task 7 export tests.

---

### Task 1: Create the Next.js application shell and design tokens

**Files:**
- Create: `anonym-web/package.json`, `anonym-web/tsconfig.json`, `anonym-web/next.config.ts`, `anonym-web/postcss.config.mjs`, `anonym-web/tailwind.config.ts`
- Create: `anonym-web/app/layout.tsx`, `anonym-web/app/globals.css`, `anonym-web/app/page.tsx`
- Create: `anonym-web/components/anonym/*`, `anonym-web/lib/design/*`, `anonym-web/public/*`
- Modify: `.gitignore`, `README.md`
- Test: `anonym-web/tests/smoke/home.spec.ts`

**Interfaces:**
- Produces: a bootable Next.js app with French copy, Inter typography, ANONYM color/radius/shadow tokens, accessible base controls and responsive 320/768/1024/1440 layouts.

- [ ] Scaffold the app with the current stable compatible Next.js/React/TypeScript versions and install only the declared UI/form/query/icon dependencies.
- [ ] Encode the Flutter theme values as CSS variables and Tailwind utilities; do not invent new colors or typography.
- [ ] Build reusable `AnonymButton`, `AnonymCard`, `AnonymTextField`, `EmptyState`, loading and error components with keyboard/focus states.
- [ ] Add an initial Playwright smoke test and run `npm run build` and the smoke test against the local app.

### Task 2: Implement API contracts, validation and Web session handling

**Files:**
- Create: `anonym-web/lib/api/client.ts`, `anonym-web/lib/api/errors.ts`, `anonym-web/lib/api/types.ts`, `anonym-web/lib/api/*.ts`
- Create: `anonym-web/lib/validation/*.ts`, `anonym-web/lib/auth/session.ts`, `anonym-web/components/auth/AuthProvider.tsx`
- Create: `anonym-web/app/api/session/route.ts` if required by the cookie bridge
- Test: `anonym-web/tests/unit/api-client.test.ts`, `anonym-web/tests/unit/validation.test.ts`, `anonym-web/tests/unit/session.test.ts`

**Interfaces:**
- Produces: typed functions for auth, profile, links, public message, messages, notifications, subscriptions and payments; Zod schemas; in-memory access-token session; bounded retry policy for transient 5xx/network failures.

- [ ] Define API response/request types from the existing Spring contracts and mark sensitive fields as server-only.
- [ ] Implement forms validation with Zod and React Hook Form-compatible schemas.
- [ ] Implement login/register/refresh/logout so refresh tokens are HttpOnly where the deployment domain permits and never persisted in `localStorage`.
- [ ] Normalize backend errors to stable codes and French UI messages without leaking server internals.
- [ ] Run unit tests and a TypeScript/build check.

### Task 3: Add public username profiles and backward-compatible backend contracts

**Files:**
- Modify: `anonym-backend/src/main/java/com/anonym/backend/publicapi/PublicMessageController.java`
- Modify: `anonym-backend/src/main/java/com/anonym/backend/publicapi/PublicPageController.java`
- Modify: `anonym-backend/src/main/java/com/anonym/backend/profile/ProfileService.java`, `ProfileDTOs.java`
- Modify: `anonym-backend/src/main/java/com/anonym/backend/auth/AuthService.java` and relevant repositories
- Create: `anonym-backend/src/main/resources/db/migration/V2__web_public_username.sql` only if schema support is required
- Test: `anonym-backend/src/test/java/com/anonym/backend/publicapi/*Test.java`, auth/profile integration tests
- Create: `anonym-web/app/u/[username]/page.tsx`, `anonym-web/app/u/[username]/loading.tsx`, `anonym-web/app/u/[username]/error.tsx`

**Interfaces:**
- Produces: `GET /api/v1/public/profiles/{username}` with only public profile data; `POST /api/v1/public/messages/{username}` or an equivalent documented resolver; canonical `/u/[username]`; old token links remain resolvable.

- [ ] Add a public DTO containing username, display name, avatar URL, biography and active state only.
- [ ] Resolve usernames and legacy tokens without changing existing message ownership or data.
- [ ] Add username validation/uniqueness handling and preserve the legacy token as an alias when usernames change.
- [ ] Make backend-generated public URLs use the frontend app URL.
- [ ] Render the public page server-side, validate the anonymous form, submit directly to Java, and display success/error/disabled states.
- [ ] Add dynamic metadata, canonical URL and branded Open Graph/Twitter image without private data.
- [ ] Run backend tests, `mvn -B test`, and public-page Playwright tests.

### Task 4: Reproduce authentication and application navigation

**Files:**
- Create: `anonym-web/app/(auth)/login/page.tsx`, `register/page.tsx`, `forgot-password/page.tsx`, `reset-password/page.tsx`
- Create: `anonym-web/app/(dashboard)/layout.tsx`, `dashboard/page.tsx`, `messages/page.tsx`, `share/page.tsx`, `profile/page.tsx`, `settings/page.tsx`
- Create: `anonym-web/components/navigation/*`, `anonym-web/components/auth/*`
- Test: `anonym-web/tests/e2e/auth.spec.ts`, navigation component tests

**Interfaces:**
- Consumes: Task 2 auth/session and Task 1 design components.
- Produces: responsive route guards, French auth flows and the four-section dashboard shell matching Flutter.

- [ ] Reproduce splash/loading, login, register and forgot-password screens using the existing spacing, colors and copy hierarchy.
- [ ] Implement mobile bottom navigation and desktop/tablet navigation without horizontal overflow.
- [ ] Protect private routes and redirect unauthenticated visitors to login while preserving the intended destination.
- [ ] Add explicit loading, empty, error, disabled and validation states.
- [ ] Run desktop/mobile Playwright auth and navigation journeys.

### Task 5: Implement dashboard, inbox, notifications and real-time updates

**Files:**
- Create: `anonym-web/features/dashboard/*`, `anonym-web/features/messages/*`, `anonym-web/features/notifications/*`
- Create: `anonym-web/lib/realtime/notification-socket.ts`
- Modify: backend WebSocket/CORS configuration only where required for browser security
- Test: `anonym-web/tests/unit/notification-socket.test.ts`, `anonym-web/tests/e2e/messages.spec.ts`, backend WebSocket tests

**Interfaces:**
- Consumes: Task 2 API/session and Task 4 dashboard shell.
- Produces: dashboard statistics, recent activity, notification panel, paginated inbox, read/unread filters, read/delete/report actions and a reconnectable private WebSocket.

- [ ] Use TanStack Query for dashboard/messages/notifications with invalidation after mutations.
- [ ] Implement the inbox message card and detail interactions from Flutter, preserving anonymous sender treatment.
- [ ] Implement WebSocket authentication, heartbeat, bounded exponential reconnect and connection status.
- [ ] On reconnect or missed events, refetch notifications/messages from HTTP and deduplicate by message ID.
- [ ] Verify an anonymous message is persisted, received over WebSocket when connected, and recovered after disconnect.

### Task 6: Implement profile, public link, settings and account controls

**Files:**
- Create: `anonym-web/features/profile/*`, `anonym-web/features/settings/*`
- Modify: backend profile/settings controllers and services only for missing required contracts
- Test: frontend profile/settings tests and backend authorization tests

**Interfaces:**
- Consumes: Task 2 API/session and Task 4 shell.
- Produces: profile editing, username management, public link copy/share, QR code, link activation, theme/notification/privacy settings and safe logout/account controls.

- [ ] Reproduce profile card, avatar fallback, QR modal, link state and existing Premium presentation.
- [ ] Add username change with collision and legacy-link behavior from Task 3.
- [ ] Implement settings only against real backend contracts; do not leave decorative controls.
- [ ] Use browser Clipboard/Web Share with fallbacks and accessible feedback.
- [ ] Test authorization and failure states for every mutation.

### Task 7: Rebuild the message-sharing editor and image export

**Files:**
- Create: `anonym-web/features/sharing/*`, `anonym-web/components/sharing/*`
- Create: `anonym-web/lib/sharing/export-image.ts`, `anonym-web/lib/sharing/templates.ts`
- Test: `anonym-web/tests/unit/export-image.test.ts`, `anonym-web/tests/e2e/sharing.spec.ts`

**Interfaces:**
- Consumes: Task 2 message API and Task 5 message selection.
- Produces: five existing visual templates, response editor, square/story preview, exact PNG export, download, caption copy and native share fallback.

- [ ] Reproduce the Flutter templates and controls using the same ANONYM tokens.
- [ ] Ensure only the received message content and optional user response render; no sender identity or private metadata can enter the canvas.
- [ ] Export exact 1080×1080 and 1080×1920 PNGs and test dimensions/filename/content.
- [ ] Handle unsupported `navigator.share`, blocked downloads and export failures with visible French feedback.

### Task 8: Harden backend production configuration and database safety

**Files:**
- Modify: `anonym-backend/src/main/resources/application.yml`, `application-prod.yml`
- Modify: `anonym-backend/src/main/java/com/anonym/backend/config/SecurityConfig.java`, `WebSocketConfig.java`
- Create: backend rate-limit implementation/tests if the existing reserved table is insufficient
- Modify: `render.yaml`, `anonym-backend/Dockerfile.render`, `documentation/SECURITY.md`
- Test: backend security/integration tests and Docker build

**Interfaces:**
- Consumes: frontend origins and cookie/WebSocket decisions from Tasks 2–5.
- Produces: strict production CORS, health check, secure headers, safe cookie settings, rate limiting, non-root image and documented environment variables.

- [ ] Keep local defaults usable but require explicit production secrets and origins.
- [ ] Set CORS credentials/origins deliberately; eliminate wildcard production configuration.
- [ ] Keep JWT/refresh rotation and add cookie clearing/revocation behavior without breaking legacy Flutter clients during transition.
- [ ] Protect public/auth endpoints from abuse with a bounded, multi-instance-safe rate-limit strategy.
- [ ] Run `mvn -B test`, Docker build and health/configuration checks.

### Task 9: SEO, accessibility, performance and browser verification

**Files:**
- Modify: `anonym-web/app/layout.tsx`, `app/sitemap.ts`, `app/robots.ts`, public metadata files
- Modify: `anonym-web/components/anonym/*` and page components for semantics/focus states
- Create: `anonym-web/tests/e2e/responsive.spec.ts`, `accessibility.spec.ts`
- Create/modify: `documentation/WEB_MIGRATION_CHECKLIST.md`

**Interfaces:**
- Consumes: all frontend routes and public profile implementation.
- Produces: indexed public profiles, non-indexed private routes, accessible controls, responsive verification and a maintained migration checklist.

- [ ] Add canonical URLs, sitemap, robots, OG/Twitter metadata and a branded preview image.
- [ ] Verify keyboard navigation, labels, focus, contrast, reduced motion and touch target sizes.
- [ ] Test 320/768/1024/1440 viewports and major Chromium/Firefox/WebKit projects where available.
- [ ] Record each completed requirement and remaining external blocker in the checklist.

### Task 10: Production builds, deployment preparation and final verification

**Files:**
- Create/modify: `anonym-web/.env.example`, `anonym-web/vercel.json` only if required
- Modify: `README.md`, `documentation/DEPLOYMENT.md`, `documentation/API.md`, `documentation/ARCHITECTURE.md`
- Modify: `render.yaml` with final non-secret deployment values
- Test: complete frontend/backend/integration command set

**Interfaces:**
- Consumes: all previous tasks and external Vercel/Render/Neon credentials supplied by the user.
- Produces: production-ready artifacts, French deployment guide, actual deployed URLs or an explicit external-access blocker.

- [ ] Run frontend lint/typecheck/unit/E2E/build commands and backend tests/build/Docker checks from clean working state.
- [ ] Configure Vercel preview/production variables without committing secrets.
- [ ] Configure Render service, Neon connection, CORS, app URL and health check.
- [ ] Verify the deployed workflow: public profile → anonymous message → authenticated inbox → WebSocket notification → sharing export.
- [ ] Update the checklist and final report with exact commands, observed outputs, deployed URLs and remaining risks.

## Self-review coverage

- Public profile privacy, username aliases, authentication, responsive layout, real-time recovery, image export, SEO and deployment are each assigned to a task with a verification step.
- No task deletes Flutter or changes the existing database destructively.
- Interfaces are ordered so API/session contracts precede pages, and messages precede sharing.
- Production deployment is the final task and is blocked from being claimed successful without live verification.
