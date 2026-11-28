# Project status — 1.0.0

## Completed
- Responsive original dark arena UI with seven theme palettes.
- Local guest typing, passage validation, backspace, timer presets, live net/raw WPM and accuracy, progress, results, retry and passage rotation.
- Initial Supabase schema/RLS migration, environment template and setup notes.

## Partial
- Time and passage tests work. Word mode is a shell and does not enforce target word count.
- Keyboard visualization is static; physical key highlighting and a personal heatmap are not implemented.
- Theme selection works for the current session. Other preference controls do not persist.
- Corrected error history, consistency, graphs, XP, achievements, rank qualification, profiles and analytics are not implemented.
- Schema has first-pass tables and policies; trusted writes and privacy-aware authorization remain.

## Pending / untested
- Supabase Auth flows and persistent profiles.
- Realtime rooms, matchmaking, synchronized starts, reconnects, server-validated results and ratings.
- Real leaderboards, friends, moderation, daily challenges, PWA, mobile-specific categories and accessibility audit.
- Browser tests and multi-client multiplayer tests.

## Test results
- Automated tests: not run.
- Browser tests: not run.
- Production build: attempted, blocked because dependencies did not finish installing; next executable was unavailable.
- Multiplayer: not implemented or tested.
