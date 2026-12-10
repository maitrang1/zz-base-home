# fk-kocz-scor
Check how likely a creator's followers are fake, before you pay them.

## What it does
You load public numbers per creator from a CSV or JSONL file: followers, following, posts, account age, average likes and comments, how many comments are unique or spam, recent growth, and whether the profile has a bio and picture. The app scores each creator from 0 (looks real) to 100 (looks bought), gives a verdict (`clea`, `warn`, `risk`, or `unkn` when too few numbers are known) and lists the reasons. You can sort by risk. Every score or verdict change is saved as an event in an outbox file for the next app. Every write is a practice run until you add `--live`. The score is a hint, not proof.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. No AI is used. The app never visits a profile: you bring the numbers.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\mk-mark\fk-kocz-scor
zig build
```
2. See that it runs:
```
E:\zz-base-home\as-apps\mk-mark\fk-kocz-scor\zig-out\bin\fk-kocz-scor.exe stat
```
Output (empty directory):
```
fk-kocz-scor 0.1.0 | read-only | creators 0 | clea 0 warn 0 risk 0 unkn 0 | events pending 0 sent 0 | data E:\.zz-base-part\as-apps\mk-mark\fk-kocz-scor
```
3. Practice loading a file (nothing is saved):
```
E:\zz-base-home\as-apps\mk-mark\fk-kocz-scor\zig-out\bin\fk-kocz-scor.exe impo creators.csv
```
Output ends with `dry-run (add --live to apply)`. Run the same command with `--live` to save it for real. [HOW-TO.md](HOW-TO.md) has the file columns and every other task.

Your data goes to the folder shown after `data` in the status line.

## Key behavior
- One row per creator (platform + handle). Loading the same file again changes nothing.
- A number left empty means unknown: its rule is skipped. In a later file it keeps the saved number.
- Score = points from 9 fixed rules, capped at 100. The reasons show which rules gave points.
- Cut-offs for `warn` and `risk` are settings you can change.
- Nothing is deleted.
- Exit codes: 0 ok, 1 failed or not found, 2 wrong input, 3 import finished with some refused rows, 4 refused (busy, database clash, outbox file already there).

## Next
- [HOW-TO.md](HOW-TO.md): every task, step by step
- [CONFIG.md](CONFIG.md): every setting
- [UPDATE.md](UPDATE.md): what changed
