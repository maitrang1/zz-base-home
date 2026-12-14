# How to use dd-dupe-find
Every command runs `E:\zz-base-home\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe`. Add `--json` to any command for one JSON document. A niche is a 4-letter id from `nich_list` in the settings, like `cars`.

## Check the settings
```
E:\zz-base-home\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe stat --nich cars
```
Before the first real `find` it ends with `cars: not built (run find)`. After it, the line shows listings, photos by status, pairs by label, groups, `pric_lowe` and sold lines matched.

## Find duplicates
1. Practice run first (writes nothing):
```
E:\zz-base-home\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe find --nich cars
```
2. Real run:
```
E:\zz-base-home\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe find --nich cars --live
```
No internet is used. The line counts listings (`branded` = brand found, `learned` = model learned from other listings), pairs by label, groups, `pric_lowe` winners, `typo` prices skipped, and sold lines matched (`4/12`). Run it as often as you like: a run with nothing new changes nothing.

## Fingerprint the photos
1. Practice run first (fetches nothing):
```
E:\zz-base-home\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe hash --nich cars
```
2. Real run, a few photos only:
```
E:\zz-base-home\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe hash --nich cars --live --max 3
```
It takes the first 4 photos of each listing (`phot_bund_maxz`), newest listings first, waits between photos like a person, and stops at 40 a run and 400 a day. `gone` = the link is dead. `bad` = not a plain JPEG (never retried). `STOPPED h429` or `h401` = Zalo asked to slow down or log in: exit 4, wait before the next run. Then run `find --live` again so photos count.

## Look at one listing
```
E:\zz-base-home\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe show 0123456789abcdef --nich cars
```
Shows its keys, its group, its pairs with score, label and reason, and the group's members by price.

## Check nothing is missing
```
E:\zz-base-home\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe chek --nich cars
```
Exit 0 = all good. Exit 3 = a gap; up to 20 are listed (missing listing, wrong group size, not one `pric_lowe`, label that does not fit its score, sold line with no row).

## Photo links stop working
`hash` ends with `STOPPED h429` (slow down), `STOPPED h401` (login wall) or `STOPPED gone` (10 dead links in a row), exit 4. Nothing more is fetched that run.
1. Wait a few hours; never re-run in a loop.
2. Check the counts:
```
E:\zz-base-home\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe stat --nich cars
```
3. Many `gone` = old links expired: only new listings get photos. `find` still works on text and keys.

## Exit codes
0 ok · 1 fail · 2 usage (bad command or setting) · 3 chek found a gap · 4 blocked (lock held, pb-prod-bund or mb-medi-bund database missing, `hash` stopped by Zalo).

## Hand-tasks
1. After the hub's next `bund-cars` run (or a hand run of `hash --nich cars --live --max 3`): `stat --nich cars`. Expect photos `done` above 0. Any `h401`, `h403` or `h429` → tell the developer.

## Run on another partner
`--pool pa_..:aNNN/bNNN/cNNN` runs on that partner's data; every other setting stays the same.
The car chain does this for every account line in `ac-auto-task/aa-conf-accts.txt`.
