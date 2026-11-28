# Multiplayer test instructions

Multiplayer requires Supabase environment variables, the SQL migration, two verified accounts, and separate browser/device sessions. This build implements casual private rooms; public matchmaking, ranked Elo, and rematches are not included.

## Two-client test

1. Open the deployed/staging app in Browser A and Browser B using separate accounts. Verify both email addresses.
2. In A, choose Race → Create Private Room. Record the 16-character invitation code.
3. In B, enter the code and join. Confirm the lobby shows only those actually connected through Realtime Presence. It must not display fabricated users or counts.
4. Mark both clients ready. The host should be able to start only after both membership rows are ready.
5. Start from A. Confirm both clients receive the same server-selected passage and start timestamp/countdown.
6. Type different portions on both clients. Confirm the presence progress, WPM, and accuracy update without the page reloading.
7. Complete the full passage on each client. Confirm each result comes from submit_private_race, is written once, and checks the shared passage, accuracy, elapsed time, and plausible speed.
8. Disconnect B during a race, reconnect, and inspect whether it re-enters the room and resumes the active race data. Record any lost progress; this behavior still needs production hardening.
9. Attempt an unknown invitation code, a ninth room member, a room join while signed out, an early race submission, duplicate result submission, and a forged partial passage. These should be rejected or unqualified.

## Expected current limits

The project includes RPCs for room creation/join, readiness, host start, leave, and casual result submission. It does not currently include matchmaking, ratings, final placement calculation, rematch, or long-term abandoned-member cleanup. Browser anti-cheat cannot stop API-level automation. No cross-client test has been run in this workspace because no Supabase project credentials were supplied.
