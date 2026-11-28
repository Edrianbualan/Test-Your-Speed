# GitHub setup

1. Create an empty private or public GitHub repository named test-your-speed.
2. From this project directory, run git init, git add ., git commit -m "Build Test Your Speed v1", git branch -M main, git remote add origin YOUR_REPOSITORY_URL, and git push -u origin main.
3. Confirm .env.local, node_modules, and .next are ignored by .gitignore. Commit only .env.example with blank values.
4. Use GitHub Actions or Vercel checks for pull requests. Do not add Supabase service-role secrets to client-side builds.

This workspace has no GitHub remote configured, so no repository was created or pushed.
