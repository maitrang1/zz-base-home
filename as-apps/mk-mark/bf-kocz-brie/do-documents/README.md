# bf-kocz-brie
Turn each creator deal into a brief and a contract text, ready to send.

## What it does
You load your deals from a CSV or JSONL file: creator, campaign, start and end day, fee, number of posts and what to post. The app keeps one brief per creator and campaign. One command fills a contract template with those facts and saves a text file you can send. The default template has the ad-label rule and the no-fake-results rule built in. You can write your own template. The app follows each brief from draft to ready, sent and signed (or cancelled). A sent, signed or cancelled brief never changes. Every real change is saved as an event in an outbox file for the next app. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. No AI is used. The app never sends or signs anything.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\mk-mark\bf-kocz-brie
zig build
```
2. See that it runs:
```
E:\zz-base-home\as-apps\mk-mark\bf-kocz-brie\zig-out\bin\bf-kocz-brie.exe stat
```
Output (empty directory):
```
bf-kocz-brie 0.1.0 | read-only | briefs 0 | draf 0 redy 0 sent 0 sign 0 canc 0 | events pending 0 sent 0 | data E:\.zz-base-part\as-apps\mk-mark\bf-kocz-brie
```
3. Practice loading a file (nothing is saved):
```
E:\zz-base-home\as-apps\mk-mark\bf-kocz-brie\zig-out\bin\bf-kocz-brie.exe impo deals.csv
```
Output ends with `dry-run (add --live to apply)`. Run the same command with `--live` to save it for real. [HOW-TO.md](HOW-TO.md) has the file columns and every other task.

Your data goes to the folder shown after `data` in the status line.

## Key behavior
- One brief per creator and campaign. Loading the same file again changes nothing.
- A value left empty in a file keeps the value already saved.
- A brief is ready when it has a start day and at least 1 post.
- Changing a ready brief sets it back to draft, so you make the text again.
- The default template is a plain starting point, not legal advice. Have it checked for your country.
- Nothing is deleted.
- Exit codes: 0 ok, 1 failed or not found, 2 wrong input, 3 import finished with some refused rows, 4 refused (busy, frozen or not-ready brief, database clash, outbox file already there).

## Next
- [HOW-TO.md](HOW-TO.md): every task, step by step
- [CONFIG.md](CONFIG.md): every setting
- [UPDATE.md](UPDATE.md): what changed
