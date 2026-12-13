# mb-medi-bund
Attach every product bundle's photos, videos and files to their Zalo links, and keep a local copy of each file.

## What it does
pb-prod-bund groups a seller's chat into one bundle per product, but it only knows message ids. mb-medi-bund finds each media message's Zalo link and lists it under its bundle. A repost with no photos of its own shows the photos of its first post. Then it downloads each file once, slowly, like a person would, and stores it by its content. The same photo sent twice is kept once. Zalo links can stop working, so a local copy keeps the product's photos safe. It uses fixed rules, no AI. It never writes the sources and never sends anything. Its own downloaded files are deleted after 24 hours.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. pb-prod-bund must have built the niche's database first (`pb-prod-bund bund --nich cars --live`). `link` needs no internet; `copy` does.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\op-oper\mb-medi-bund
zig build
```
2. Check the settings:
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe stat --nich cars
```
Output:
```
mb-medi-bund 0.1.0 | read-only | partner ready | niches cars | hosts zdn.vn,zadn.vn | run 60 day 1500 tries 4 timeout 60s cap 300MiB | cars: not built (run link)
```
3. Practice run (writes nothing):
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe link --nich cars
```
Output:
```
dry-run | cars | pb rowi 4849 | bund 143 new 143 upd 0 off 0 noca 4 repost-borrow 6 | members 2013 recl 0 no-link 0 | medi new 2013 upd 0 off 0 | out E:\.zz-base-part\pn-part-data\a000\b000\c000\pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze\APPs-zzOWN.com\op-oper\mb-medi-bund\data\mb-medi-bund-cars.db
```
4. Real run: add `--live`. Then download a few files and check:
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe copy --nich cars --live --max 3
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe chek --nich cars
```

## Key behavior
- `link`, `copy`, `down` and `dele` are a practice run until you add `--live`.
- `down --bund <bundle id>` downloads one bundle's deleted or waiting files again.
- `copy` waits a few seconds (sometimes longer) between downloads, and stops at 60 files a run and 1500 a day by default.
- A dead link (404, 403) is marked `gone` and never tried again unless you add `--gone`. A rate limit (429) or a login wall (401) stops the run (exit 4).
- Bundles with no caption (`noca`) get their media too, but they are marked "not a listing".
- `dele` deletes files downloaded more than 24 hours ago, for good. `copy --moved` can only download them again, if the link still works.
- `chek` recounts everything and exits 3 if a media item or a file is missing.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
