# Vercel deployment

1. Push this project to a new GitHub repository as described in GITHUB_SETUP.md.
2. Import that repository into Vercel. Framework preset should detect Next.js; use npm install and npm run build.
3. Add NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY to the Vercel project environment for Preview and Production. Redeploy after changes.
   Optionally add SUPABASE_SERVICE_ROLE_KEY as a server-only environment variable to enable account deletion. Never prefix it with NEXT_PUBLIC_ or expose it in client bundles.
4. Add the Vercel production domain and any preview domain used for testing to Supabase Auth redirect URLs. Set Auth Site URL to the production origin.
5. Deploy a preview and test guest practice, registration/verification, password reset, database result submission, invite room creation/join, Realtime permissions, and two-client races before promoting.

Vercel Hobby and Supabase Free can be useful for a small prototype. Usage quotas, inactivity behavior, build limits, database capacity, and Realtime concurrency can change. Review the current plan dashboards and provider terms before launch. This delivery is not deployed; live multiplayer performance is not claimed.
