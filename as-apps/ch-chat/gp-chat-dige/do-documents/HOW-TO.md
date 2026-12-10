# How to use gp-chat-dige
Every command below works the same on Windows, Linux and macOS.

## Digest a day
```
gp-chat-dige dige
gp-chat-dige dige --live
gp-chat-dige dige --day 2026-12-08 --live
```
No day = yesterday (your local time). Without `--live` nothing is saved. Running a day again replaces its digest.

## Read saved digests
```
gp-chat-dige list
gp-chat-dige show 2026-12-08
```
BUSY = at least `busy_minz` messages that day.

## Turn the AI summary on
Set `"enab": true` under `ai_call` in `aa-conf-main.json`. It runs only with `--live`, only for busy groups, and is kept when no new message came in.

## Exit codes
0 ok · 1 failed · 2 usage, partner not set, or no digest for that day · 4 blocked (another run, za store missing or unknown, unknown digest DB).
