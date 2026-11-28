# Supabase setup

This project uses its own Supabase project. Do not reuse a database with Bloomhaven Online or CodeDojo.

## Project and environment

1. Create a new Supabase project and select a region near most players.
2. In Project Settings → API, copy the Project URL and anon/publishable key into the matching variables in .env.local. The browser uses only these public values. Never put the service-role key in NEXT_PUBLIC variables or commit secrets.
   Account deletion also needs SUPABASE_SERVICE_ROLE_KEY in the server environment only. The browser never reads this key.
3. Apply supabase/migrations/202611280001_initial_schema.sql in the SQL Editor. For review, first apply it to a disposable project. The SQL has not been applied/verified against a hosted project in this delivery.
4. Restart the Next.js process after changing environment variables.

## Authentication

In Authentication → Providers, enable Email and require email confirmation. Set Site URL to the local development URL; add local and deployed redirect URLs. Confirm password recovery uses the same allowed callback origin. Review email templates, SMTP delivery, password policy, and rate limits before launch.

Sign up in the app, click the confirmation link, then sign in. The database auth trigger creates a profile and competitive-rating row. Profile creation never stores email in the public profile table. For password recovery, request the email from the app and follow the Supabase link.

## Database security and functions

The migration enables RLS, exposes public profiles only when visibility is public, protects owner data, and leaves direct client writes for score, XP, room membership and result tables disabled. The client invokes security-definer RPCs for test issuance/submission and private room operations. Review every function and policy in SQL Editor before using real accounts.

Authenticated test scoring compares submitted text to the server-stored passage and uses server time. This discourages arbitrary score-field edits; it cannot establish that a person physically typed the text. The UI blocks paste, but browser automation remains possible.

Private Realtime channels use room membership policies on realtime.messages. Confirm private channels are enabled in the project and that the migration policies apply. If an authorization error occurs, check the channel topic format, signed-in identity, room membership row, and Supabase Realtime logs. Never switch the room channel to public to work around a policy failure.

## Limits

Free tier quotas and sleep/compute behavior may affect availability and Realtime connections. Measure with expected concurrent users, monitor usage, and upgrade or reduce room sizes if needed. Eight database members per room is a code limit, not a tested throughput guarantee.
