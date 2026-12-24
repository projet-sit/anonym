# ANONYM Web

Frontend Web Next.js de la plateforme ANONYM. L'interface est en français et conserve les tokens visuels du client Flutter existant.

## Développement local

```powershell
Copy-Item .env.example .env.local
npm install
npm run dev
```

Variables :

- `NEXT_PUBLIC_API_URL` : URL Spring Boot terminée par `/api/v1`.
- `NEXT_PUBLIC_APP_URL` : URL publique du frontend.

## Vérifications

```powershell
npm run typecheck
npm run lint
npm test
npm run build
npm run test:e2e
```

Les E2E utilisent Playwright Chromium et testent la page publique d'accueil ainsi que l'absence de débordement sur mobile. Les scénarios nécessitant PostgreSQL et le backend doivent être lancés avec la stack Docker locale.
