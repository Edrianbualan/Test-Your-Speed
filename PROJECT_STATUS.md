# Project status — 1.0.0

## Implemented
- Responsive typing practice, live validation and metrics, guest mode, local stats/history, themes, keyboard visualization, ranks, PWA manifest/static cache.
- Supabase Auth UI for registration, login, reset request, session handling, plus profile bootstrap trigger.
- Server-issued authenticated test runs and server-side result recomputation, qualification checks, XP transaction, and starter achievement award logic.
- Initial RLS schema for profiles, passages, results, XP, achievements, ratings, rooms/memberships, matches, friends, blocks, reports, settings, and challenges.
- Private room presence, shared countdown/passages, race progress and server result functions.
- Username search, friend request/response/removal, block/report server functions, public profile editing, and account deletion endpoint.

## Partial
- Rankings query verified scores and filter by period and standardized test duration when connected to Supabase. No live service is configured here, so the queries are not live-verified.
- Guest rank and XP use local qualification checks and are provisional; only server-verified timed results feed public rankings.
- Local analytics show WPM sessions; accuracy chart, personal key heatmap, and server history sync remain.
- Auth has signup/sign-in/reset and a server-only deletion endpoint. Profile supports display name, preset avatar, biography, and visibility; banner/colors/title customization are pending.
- Daily 30-second accuracy challenge is server-awarded once per day for signed-in players; challenge retrieval and award logic are not live-verified.
- Private room create/join/readiness RPCs, private Presence/Broadcast lobby, synchronized host start, reconnect recovery, progress updates, and server-checked casual race result submission are wired. Live two-client verification remains pending.

## Not implemented / unverified
- Public matchmaking/rematch, online friend status/unblock/moderation tooling, ranked rating, complete accessibility audit.
- Live Supabase migration application, Auth provider configuration, Vercel deployment.
- Mobile browser end-to-end test and cross-network reconnection testing.

## Verification on 2026-11-29
- npm test: 4 tests passed, 0 failed.
- npm run lint: passed (tsc --noEmit).
- npm run build: passed.
- npm audit --omit=dev: 0 vulnerabilities.
- Supabase SQL: not applied to a project; functions/policies unverified against hosted Postgres.
- Private race flow with separate real clients: not run; Supabase project not configured.
- Browser tests: not run.
