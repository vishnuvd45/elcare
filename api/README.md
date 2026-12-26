# elcare

Monorepo for the AI ElderCare Platform.

## Structure
- api/        Node.js + Express + (later) Prisma
- app-mobile/ React Native (Expo) app (placeholder)
- app-web/    React (Vite) web dashboard (placeholder)
- infra/      Docker, deploy scripts, IaC in future
- shared/     Shared types/utils

## Quick start
- API: cd api && npm i && npm run dev
- Web: cd app-web && npm i && npm run dev (after replacing with Vite)
- Mobile: cd app-mobile && npm i && (replace with Expo project)
