# pb-prod-bund
Turn a seller's chat stream into one bundle per product: caption, photos, fields.

## What it does
Sellers post a car as a burst of photos and a caption, in any order, and the next car a minute later. pb-prod-bund reads the cleaned texts of a niche (from vi-text-clea) and the photo times of the Zalo store (from za-zalo-mess), and groups them into bundles: one per product, with its caption, follow-up lines, photo ids and fields like year and price. Sold lines become sold events (a photo sent just before one stays with it, never with another car), reposts point to the first post, and every message lands in exactly one place, so nothing is lost. It uses fixed rules, no AI. It never writes the sources and never sends anything.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. vi-text-clea must have built the niche's database first (`vi-text-clea sync --nich cars --live`).

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\op-oper\pb-prod-bund
zig build
```
2. Check the settings:
```
E:\zz-base-home\as-apps\op-oper\pb-prod-bund\zig-out\bin\pb-prod-bund.exe stat --nich cars
```
Output:
```
pb-prod-bund 0.1.0 | read-only | partner ready | niches cars | burst 60s link 480s grace 600s habit 3/80% repost 7d | cars: built rowi 4831 bund 142 evnt 12 orph 15 | E:\.zz-base-part\pn-part-data\a000\b000\c000\pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze\APPs-zzOWN.com\op-oper\pb-prod-bund\data\pb-prod-bund-cars.db
```
3. Practice run (writes nothing):
```
E:\zz-base-home\as-apps\op-oper\pb-prod-bund\zig-out\bin\pb-prod-bund.exe bund --nich cars
```
Output:
```
dry-run | cars | rowi 4831 > 4831 (water 4831) | text 0 phot 0 edit 0 recl 0 | keys 0 bund 0 noca 0 repo 0 evnt 0 orph 0 open 0 warn 0 | out E:\.zz-base-part\pn-part-data\a000\b000\c000\pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze\APPs-zzOWN.com\op-oper\pb-prod-bund\data\pb-prod-bund-cars.db
```
All zeros means everything is already grouped. New messages show up as counts above 0.
4. Real run: add `--live`. Then check that nothing is missing:
```
E:\zz-base-home\as-apps\op-oper\pb-prod-bund\zig-out\bin\pb-prod-bund.exe chek --nich cars
```

## Key behavior
- Writes are a practice run until you add `--live`.
- A product is closed once its seller has been quiet for 10 minutes of chat time. A closed bundle is never split again; an edit only updates its text and fields; a recall is marked and kept.
- Every command but `stat` needs `--nich <id>`; the id must be in `nich_list` in the settings. There is no default niche.
- If you change a split setting or a sold word, `bund` stops (exit 4) instead of mixing two setups in one database.
- `chek` recounts everything and exits 3 if a message has no place.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
