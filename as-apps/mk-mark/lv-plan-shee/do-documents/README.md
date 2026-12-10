# lv-plan-shee
Plan live-selling sessions: pinned products, scripts and reminders.

## What it does
lv-plan-shee holds the run sheet of your live sessions: a host, a channel, a title, a start and an end. You pin products to a session (order, sku, minutes after the start, a script line). `tick` writes one event for each reminder, start, pin and stop when its time comes, in an outbox file for the host tools. When a tool reports back (okay or fail), you load its receipts and the app shows which sessions are still WAIT. It never calls a platform itself. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. No AI is used.

## Quick start
1. Build it:
```
cd ~/zz-base-home/as-apps/mk-mark/lv-plan-shee
zig build
```
2. See that it runs:
```
~/zz-base-home/as-apps/mk-mark/lv-plan-shee/zig-out/bin/lv-plan-shee stat
```
3. Practice planning sessions (nothing is saved):
```
~/zz-base-home/as-apps/mk-mark/lv-plan-shee/zig-out/bin/lv-plan-shee impo sessions.csv
```
Add `--live` to save. [HOW-TO.md](HOW-TO.md) has the file columns and every task.

Next: [HOW-TO.md](HOW-TO.md) · [CONFIG.md](CONFIG.md)
