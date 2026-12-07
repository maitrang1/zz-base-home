# gv-refe-code
Give each customer their own give-get referral code and link, and see what each code brings.

## What it does
gv-refe-code makes one code per customer per campaign, like `REFANN01` for the customer id `ann01`, or takes your own code. For each code it builds the link the customer shares, with tracking tags. The code carries a referrer reward and a referee reward. You load clicks, referee signups, referee orders and returns from a file, and the app keeps totals per code: clicks, signups, orders, revenue, refunds and net. When a referral program ends for that customer you retire the code. Each new or retired code is saved as an event in an outbox file for the next apps (`lk-refe-trac`, `cs-comm-calc`). Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. No AI is used. It does not pay out rewards or call any shop.

## Quick start
1. Build it:
```
cd ~/zz-base-home/as-apps/sa-sale/gv-refe-code
zig build
```
2. See that it runs:
```
~/zz-base-home/as-apps/sa-sale/gv-refe-code/zig-out/bin/gv-refe-code stat
```
Output (empty directory):
```
gv-refe-code 0.1.0 | read-only | codes 0 | act 0 ret 0 | usage rows 0 | events pending 0 sent 0 | data ~/.zz-base-part/as-apps/sa-sale/gv-refe-code
```
3. Practice issuing codes (nothing is saved):
```
~/zz-base-home/as-apps/sa-sale/gv-refe-code/zig-out/bin/gv-refe-code impo codes.csv
```
Output ends with `dry-run (add --live to apply)`. Run the same command with `--live` to save it for real. [HOW-TO.md](HOW-TO.md) has the file columns and every other task.

Before the first real run, set `link_base` (your landing page), `code_pref` (your brand) and `rfer_dflt`/`refe_dflt` (the real reward amounts) in [CONFIG.md](CONFIG.md).

## Key behavior
- One active code per customer and campaign. Loading the same file again changes nothing (except reward/note updates).
- A code is never given to anyone else, even after it is retired.
- A usage row is counted once, even if the file is loaded twice.
- Usage that arrives more than `retr_grac_days` (default 7) after a code was retired is refused.
- Nothing is deleted.
- Exit codes: 0 ok, 1 failed or not found, 2 wrong input, 3 file finished with some refused rows, 4 refused (code taken, customer already has a code, retired code, busy, file already there).

## Next
- [HOW-TO.md](HOW-TO.md): every task, step by step
- [CONFIG.md](CONFIG.md): every setting
- [UPDATE.md](UPDATE.md): what changed
