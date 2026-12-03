# bp-busi-prof
Post your offers on your Google Business Profile. One post per offer, once, on time.

## What it does
You write your offers in one small file. bp-busi-prof posts each due offer once. It never posts twice, holds posts that break your rules (banned claims, night hours, too many posts a day), and keeps a record of every post. Every run is a practice run until you add `--live`. If Google is not set up yet, it saves each post as a file you can paste by hand.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. Internet only for live Google posts.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\mk-mark\bp-busi-prof
zig build
```
2. Check that it runs:
```
E:\zz-base-home\as-apps\mk-mark\bp-busi-prof\zig-out\bin\bp-busi-prof.exe status
```
Output (no offers yet):
```
bp-busi-prof 0.1.0 | read-only | vend outb | locations 0 | offers 0 (bad 0) | ledger sent 0 pend 0 unsu 0 fail 0 | signin no | window open | data E:\.zz-base-home-tena\as-apps\mk-mark\bp-busi-prof
```
3. Add your place and offers: see HOW-TO.md.

## Key behavior
Practice run by default. One post per offer. A post with no clear answer is never sent again until you say so.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
