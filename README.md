# Test Your Speed

**Version 1.0.0** · Next.js 15 · React 19 · TypeScript · Tailwind CSS 4 · Supabase Auth/PostgreSQL/Realtime starter.

## Run locally

1. Install Node.js 20 or later.
2. Copy .env.example to .env.local. Add your dedicated Supabase Project URL and anon/publishable key to enable accounts and validated test submission. Guest typing works without them.
3. Run npm install, npm run dev, then open http://localhost:3000.
4. Run npm test, npm run lint, and npm run build.

Do not add a Supabase service-role key to browser environment variables. SUPABASE_SERVICE_ROLE_KEY is used only by the server-side account deletion endpoint; keep it server-only. No credentials are included in this archive.

## What works

- Guest timed and passage practice with English and Filipino text, numbers, and programming passages.
- Live correct/error feedback, Backspace editing, keyboard visualizer, timer, net/raw WPM and accuracy.
- Local history, charts, personal best, local XP/levels, seven themes, mobile layout, installable manifest, and safe static asset caching.
- Supabase email registration/verification, sign-in, reset email, profile creation trigger, and session persistence when valid project variables are set.
- Authenticated standardized timed tests request a server-issued run ID. submit_typing_test recomputes metrics against the stored passage using server elapsed time, writes the result, applies qualification/XP checks, and unlocks a starter set of achievements. Guest and non-timed sessions stay local.
- Initial RLS-protected schema, passages, result/XP/rank/friend/room tables, score RPCs and private room create/join RPCs. Rankings filter verified scores by time period and test duration.
- A daily 30-second, 95%-accuracy challenge gives a one-time server-side XP bonus to eligible signed-in users.

## Not yet complete

- The browser currently saves guest sessions locally. Authenticated test starts/submissions are sent to Supabase, but profile history/XP is not yet loaded back into the visible dashboard.
- Private room create/join, member readiness, private Realtime Presence/Broadcast, host-started synchronized passage/countdown, progress presence, reconnect recovery, and server-side casual race result checks are wired in code. They have not been tested against a configured Supabase project or two separate clients. Public matchmaking, rematches, and rating updates are not implemented. No simulated players are shown.
- Username search, friend requests/accept/decline/remove, block/report RPCs and a no-DM friends UI are included. Online friend status, unblock controls, and moderation review tooling remain.
- Full settings persistence, keystroke heatmaps, error correction history, consistency graph, and custom text modes remain unfinished.
- Account deletion UI uses the server-only service key route; configure SUPABASE_SERVICE_ROLE_KEY only in server environments for that action.
- Anti-cheat is limited: server time and stored passages prevent arbitrary score fields, but browser code cannot prove human input or prevent automation. Ranked play needs paste detection, rate limits, race issuance and independent multi-client review.

## Score rules

- WPM uses the standard five-character word. Net WPM = correct matching characters divided by 5 and elapsed minutes. Raw WPM = all current typed characters divided by 5 and elapsed minutes.
- Accuracy = matching typed characters divided by current typed characters × 100. A mismatch lowers net WPM. Backspace removes the mistyped character from the current string; historical corrected errors are not tracked yet.
- Client display rounds WPM to whole numbers. The server stores two decimal places.
- Server qualification currently requires at least 95% accuracy, 20 typed characters, plausible speed (≤300 WPM), and elapsed time within a five-second tolerance of the configured timed run. Only standardized timed tests qualify for server XP/leaderboards.

## Supabase setup

1. Create a separate Supabase project for Test Your Speed.
2. Set .env.local values from Project Settings → API.
3. Apply supabase/migrations/202611280001_initial_schema.sql in the SQL editor or Supabase CLI.
4. Configure Auth email verification, password recovery, Site URL, and redirect URLs for localhost and the deployed Vercel domain. supabase/config.toml is a local starter.
5. In Auth, verify email templates and rate limits. Test account creation, verification, sign-in, and reset from separate addresses.
6. Configure private Realtime channel authorization before implementing rooms. Do not publish room progress through public channels.

The SQL migration has not been applied to a live Supabase project in this workspace. Review it in a disposable project before production. Room Realtime authorization and casual result RPCs are included in the migration but remain unverified against hosted Supabase; competitive rating updates are not implemented.

Step-by-step guides are in docs/SUPABASE_SETUP.md, docs/MULTIPLAYER_TESTING.md, docs/GITHUB_SETUP.md, and docs/VERCEL_DEPLOYMENT.md.

## Multiplayer test plan

Two-client validation remains pending. Use two verified accounts on separate devices and networks; create a private room with A; join by code with B; verify only actual Presence members are listed; ready both; compare shared passage and server start timestamp; type simultaneously; disconnect/reconnect one client; verify server-computed results; attempt unauthorized join and duplicate/forged completion. Do not claim production multiplayer until this passes.

## Deployment

Create a new Git repository for this project only, commit source/migrations (never .env.local), push to GitHub, import to Vercel, and set the two public Supabase environment variables. Configure Supabase Auth redirect URLs. Vercel Hobby and Supabase Free are prototype options; quotas, sleeping, and Realtime connection limits may constrain usage. The eight-person room table target is not measured capacity.
