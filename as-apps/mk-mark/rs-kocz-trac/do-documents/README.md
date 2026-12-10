# rs-kocz-trac
See what each creator brought you: views, leads, orders, and what each result cost.

## What it does
You load daily numbers per creator and campaign from a CSV or JSONL file: views, leads, orders and the money spent. The app adds them up per creator and shows the cost per 1000 views, per lead and per order. You can sort by newest, views, leads, orders or cost, and filter by platform, campaign or dates. Every real change is saved as an event in an outbox file for the next app. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. No AI is used.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\mk-mark\rs-kocz-trac
zig build
```
2. See that it runs:
```
E:\zz-base-home\as-apps\mk-mark\rs-kocz-trac\zig-out\bin\rs-kocz-trac.exe stat
```
Output (empty directory):
```
rs-kocz-trac 0.1.0 | read-only | rows 0 | creators 0 | campaigns 0 | cost 0 | events pending 0 sent 0 | data E:\.zz-base-part\as-apps\mk-mark\rs-kocz-trac
```
3. Practice loading a file (nothing is saved):
```
E:\zz-base-home\as-apps\mk-mark\rs-kocz-trac\zig-out\bin\rs-kocz-trac.exe impo results.csv
```
Output ends with `dry-run (add --live to apply)`. Run the same command with `--live` to save it for real. [HOW-TO.md](HOW-TO.md) has the file columns and every other task.

Your data goes to the folder shown after `data` in the status line.

## Key behavior
- One row per creator, campaign and day. Loading the same file again changes nothing.
- A number left empty in a file keeps the number already saved. A new row starts at 0.
- Money is in whole dong. Cost per result is cost divided by the count, rounded. No count yet shows `-`.
- The app sums what you give it. Use one source for each column so a "lead" means the same thing every day.
- Nothing is deleted.
- Exit codes: 0 ok, 1 failed or not found, 2 wrong input, 3 import finished with some refused rows, 4 refused (busy, database clash, outbox file already there).

## Next
- [HOW-TO.md](HOW-TO.md): every task, step by step
- [CONFIG.md](CONFIG.md): every setting
- [UPDATE.md](UPDATE.md): what changed
