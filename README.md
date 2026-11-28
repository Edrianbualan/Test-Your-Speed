# Test Your Speed V1

Next.js 15, React, TypeScript, Tailwind CSS 4, and Supabase-ready schema starter.
Version 1.0.0. This release is a playable local typing prototype; it does not yet connect the backend.

## Run

Use Node.js 20+. Copy .env.example to .env.local, optionally add a dedicated Supabase project URL and anon key, then run npm install, npm run dev, and visit http://localhost:3000. npm run build creates the production build.

Guest practice works without Supabase. Auth, saved profiles, XP, daily challenges, validated leaderboards and genuine multiplayer are pending. The leaderboard intentionally shows an empty state until actual server data is connected; no online player count is fabricated.

## Score formulas

- Timer starts at first non-empty typing input. Time mode ends at zero; passage mode ends when the passage is entered.
- Correct characters are matching characters at the same passage index. Current incorrect characters are mismatches in the current string.
- Accuracy = correct/current typed characters × 100.
- Net WPM = correct characters / 5 / elapsed minutes. Raw WPM = current typed characters / 5 / elapsed minutes. Display values round to whole WPM.
- Backspace edits input. Historical corrected errors are not tracked; no consistency series is calculated yet.

## Supabase setup and security

Create a separate Supabase project and apply supabase/migrations/202611280001_initial_schema.sql. Configure email verification and password recovery in Supabase Auth. Only the project URL and anon/publishable key belong in browser configuration. Never expose a service-role key.

The migration is a first schema/RLS pass. Before launch, implement trusted Edge Functions or RPC for profile creation, test issuance/validation, XP/achievement rewards, matchmaking, room membership, match results and rating updates. Use private Realtime channels with server-checked room membership. Clients must not set qualified scores, winners, XP, or ratings. Browser anti-cheat can flag obvious paste/speed anomalies but cannot prove a person typed.

## Hosting limits

Vercel Hobby and Supabase Free can support a small prototype within current quotas. Free tiers may have sleep, compute, bandwidth and realtime limits. Eight players per room is a design target, not a verified capacity. Confirm current provider plan limits before launch.

## Multiplayer validation plan (pending implementation)

After multiplayer is implemented, use two authenticated accounts on separate devices: create a private room, join by code, verify actual membership, ready both, compare countdown/start time and progress, disconnect/reconnect, and inspect server-computed results. Attempt unauthorized joins and duplicate/forged submissions. This prototype has no multiplayer tests and makes no production multiplayer claim.

## GitHub/Vercel

Initialize a new repository for this project only, push source and migration to your GitHub remote, import it to Vercel, configure the two public Supabase environment variables, and deploy. Set the Supabase Auth site URL and redirect allowlist to the deployed domain.
