# lk-refe-trac
See which referral code brought each order.

## What it does
lk-refe-trac reads the codes that `gv-refe-code` issued, then reads a file of orders and matches each order to its code. Each order ends up confirmed, unknown (code not found) or retired (code was retired more than the grace days before the order). Each confirmed match is saved as an event in an outbox file for `cs-comm-calc`. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. No AI is used. It does not pay anyone or call any shop.

## Quick start
1. Build it:
```
cd ~/zz-base-home/as-apps/sa-sale/lk-refe-trac
zig build
```
2. See that it runs:
```
~/zz-base-home/as-apps/sa-sale/lk-refe-trac/zig-out/bin/lk-refe-trac stat
```
Output (empty data folder):
```
lk-refe-trac 0.1.0 | read-only | codes 0 (act 0 ret 0) | orders 0 | conf 0 unkn 0 retd 0 pend 0 | events pending 0 sent 0 | files read 0 | data ~/.zz-base-part/as-apps/sa-sale/lk-refe-trac
```
3. Practice reading the codes (nothing is saved):
```
~/zz-base-home/as-apps/sa-sale/lk-refe-trac/zig-out/bin/lk-refe-trac inbx
```
Add `--live` to save. [HOW-TO.md](HOW-TO.md) has every task.

Next: [HOW-TO.md](HOW-TO.md) · [CONFIG.md](CONFIG.md)
