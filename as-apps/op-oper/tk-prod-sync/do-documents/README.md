# tk-prod-sync
Keep your TikTok Shop product list in step, and see what the shop has taken.

## What it does
tk-prod-sync holds one record per product for a TikTok Shop storefront: a code (sku), title, price in VND, stock and live or hidden. Each change gets a new version and one event in an outbox file for the shop adapter. When the adapter reports back (okay or fail), you load its receipts and the app shows which products are done and which are still PENDING. It never calls TikTok itself. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. No AI is used.

## Quick start
1. Build it:
```
cd ~/zz-base-home/as-apps/op-oper/tk-prod-sync
zig build
```
2. See that it runs:
```
~/zz-base-home/as-apps/op-oper/tk-prod-sync/zig-out/bin/tk-prod-sync stat
```
Output (empty data folder):
```
tk-prod-sync 0.1.0 | read-only | products 0 | live 0 hide 0 | pending sync 0 | receipts 0 | events pending 0 sent 0 | data ~/.zz-base-part/as-apps/op-oper/tk-prod-sync
```
3. Practice adding products (nothing is saved):
```
~/zz-base-home/as-apps/op-oper/tk-prod-sync/zig-out/bin/tk-prod-sync impo products.csv
```
Add `--live` to save. [HOW-TO.md](HOW-TO.md) has the file columns and every task.

Next: [HOW-TO.md](HOW-TO.md) · [CONFIG.md](CONFIG.md)
