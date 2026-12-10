# ug-cust-coll
Collect customer photos, videos and reviews, with written permission.

## What it does
ug-cust-coll keeps one record per ask: who you asked (a contact), on which channel, for what (photo, video, text or review), for which campaign. You then record the written permission (scope, the proof id, an optional end date), the file you received (path and sha256), and your approval. Each step that others must act on becomes one event in an outbox file for the adapters. A revoked or expired permission stops the use. Receipts from the adapters show what is still WAIT. It never sends, posts or reads files itself. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. No AI is used.

## Quick start
1. Build it:
```
cd ~/zz-base-home/as-apps/mk-mark/ug-cust-coll
zig build
```
2. See that it runs:
```
~/zz-base-home/as-apps/mk-mark/ug-cust-coll/zig-out/bin/ug-cust-coll stat
```
3. Practice adding asks (nothing is saved):
```
~/zz-base-home/as-apps/mk-mark/ug-cust-coll/zig-out/bin/ug-cust-coll impo asks.csv
```
Add `--live` to save. [HOW-TO.md](HOW-TO.md) has the file columns and every task.

Next: [HOW-TO.md](HOW-TO.md) · [CONFIG.md](CONFIG.md)
