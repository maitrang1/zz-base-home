# kf-kocz-find
Find creators and see how well each one fits what you sell.

## What it does
kf-kocz-find keeps a list of creators (KOC, nano 1K-10K, micro 10K-100K followers). You load them from a CSV or JSONL file. You write a brief: the words that describe your niche, the places and languages you want, and how much each of niche, region and engagement counts. The app gives every creator a score from 0 to 100 for that brief, and tells you why. You shortlist the best ones with one command. Each shortlist or drop is saved as an event in an outbox file for the next app (`ls-kocz-mast`). Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. No AI is used.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\mk-mark\kf-kocz-find
zig build
```
2. See that it runs:
```
E:\zz-base-home\as-apps\mk-mark\kf-kocz-find\zig-out\bin\kf-kocz-find.exe stat
```
Output (empty directory):
```
kf-kocz-find 0.1.0 | read-only | creators 0 | briefs 0 | scores new 0 shor 0 rejc 0 | events pending 0 sent 0 | data E:\.zz-base-home-tena\as-apps\mk-mark\kf-kocz-find
```
3. Practice saving a brief (nothing is saved):
```
E:\zz-base-home\as-apps\mk-mark\kf-kocz-find\zig-out\bin\kf-kocz-find.exe brie my-brief.json
```
Output ends with `dry-run (add --live to apply)`. Run the same command with `--live` to save it for real. [HOW-TO.md](HOW-TO.md) has the brief file and every other task.

Your data goes to the folder shown after `data` in the status line.

## Key behavior
- A creator is one row per platform and handle. Loading the same file again changes nothing.
- A score is made of three parts: niche (your words found in the name, bio and tags), region (location, audience share or language) and engagement (likes, comments, shares and saves per post, compared with a typical creator of the same size). Scores are whole numbers, the same on every computer.
- A creator you drop by hand stays dropped, even after a new import or a new brief version.
- Nothing is deleted.
- Exit codes: 0 ok, 1 failed, 2 wrong input, 3 import finished with some refused rows, 4 refused (no brief, busy, file already there).

## Next
- [HOW-TO.md](HOW-TO.md): every task, step by step
- [CONFIG.md](CONFIG.md): every setting
- [UPDATE.md](UPDATE.md): what changed
