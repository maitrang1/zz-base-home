# hs-flas-sche
Plan flash deals per channel, start and stop them on time.

## What it does
hs-flas-sche holds one record per flash deal: a channel, a sku, the normal price, the deal price in VND, and a start and end time. `tick` starts the deals whose time came and stops the ended ones, each with one event in an outbox file for the channel adapters. When an adapter reports back (okay or fail), you load its receipts and the app shows which deals are still WAIT. It never calls a channel itself. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. No AI is used.

## Quick start
1. Build it:
```
cd ~/zz-base-home/as-apps/mk-mark/hs-flas-sche
zig build
```
2. See that it runs:
```
~/zz-base-home/as-apps/mk-mark/hs-flas-sche/zig-out/bin/hs-flas-sche stat
```
3. Practice planning deals (nothing is saved):
```
~/zz-base-home/as-apps/mk-mark/hs-flas-sche/zig-out/bin/hs-flas-sche impo deals.csv
```
Add `--live` to save. [HOW-TO.md](HOW-TO.md) has the file columns and every task.

Next: [HOW-TO.md](HOW-TO.md) · [CONFIG.md](CONFIG.md)
