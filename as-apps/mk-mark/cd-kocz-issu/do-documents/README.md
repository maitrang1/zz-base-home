# cd-kocz-issu
Give each creator their own discount code and link, and see what each code brings.

## What it does
cd-kocz-issu makes one code per creator per campaign, like `KOCANN` for the handle `ann`, or takes your own code. For each code it builds the link the creator shares, with tracking tags. You load clicks, orders and returns from a file, and the app keeps totals per code: clicks, orders, revenue, refunds and net. When a deal ends you retire the code. Each new or retired code is saved as an event in an outbox file for the next app (`ls-kocz-mast`). Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. No AI is used. It does not pay creators or create codes inside a shop.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\mk-mark\cd-kocz-issu
zig build
```
2. See that it runs:
```
E:\zz-base-home\as-apps\mk-mark\cd-kocz-issu\zig-out\bin\cd-kocz-issu.exe stat
```
Output (empty directory):
```
cd-kocz-issu 0.1.0 | read-only | codes 0 | act 0 ret 0 | usage rows 0 | events pending 0 sent 0 | data E:\.zz-base-home-tena\as-apps\mk-mark\cd-kocz-issu
```
3. Practice issuing codes (nothing is saved):
```
E:\zz-base-home\as-apps\mk-mark\cd-kocz-issu\zig-out\bin\cd-kocz-issu.exe impo codes.csv
```
Output ends with `dry-run (add --live to apply)`. Run the same command with `--live` to save it for real. [HOW-TO.md](HOW-TO.md) has the file columns and every other task.

Before the first real run, set `link_base` (your landing page) and `code_pref` (your brand) in [CONFIG.md](CONFIG.md).

## Key behavior
- One active code per creator and campaign. Loading the same file again changes nothing.
- A code is never given to anyone else, even after it is retired.
- A usage row is counted once, even if the file is loaded twice.
- Usage that arrives more than `retr_grac_days` (default 7) after a code was retired is refused.
- Nothing is deleted.
- Exit codes: 0 ok, 1 failed or not found, 2 wrong input, 3 file finished with some refused rows, 4 refused (code taken, creator already has a code, retired code, busy, file already there).

## Next
- [HOW-TO.md](HOW-TO.md): every task, step by step
- [CONFIG.md](CONFIG.md): every setting
- [UPDATE.md](UPDATE.md): what changed
