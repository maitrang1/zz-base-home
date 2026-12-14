# How to use pb-prod-bund
Every command runs `E:\zz-base-home\as-apps\op-oper\pb-prod-bund\zig-out\bin\pb-prod-bund.exe`. Add `--json` to any command for one JSON document. A niche is a 4-letter id from `nich_list` in the settings, like `cars`.

## Check the settings
```
E:\zz-base-home\as-apps\op-oper\pb-prod-bund\zig-out\bin\pb-prod-bund.exe stat --nich cars
```
Output:
```
pb-prod-bund 0.1.0 | read-only | partner ready | niches cars | burst 60s link 480s grace 600s habit 3/80% repost 7d | cars: built rowi 4831 bund 142 evnt 12 orph 15 | E:\.zz-base-part\pn-part-data\a000\b000\c000\pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze\APPs-zzOWN.com\op-oper\pb-prod-bund\data\pb-prod-bund-cars.db
```
Before the first real run it ends with `cars: not built`. After it, the line shows the position read so far, bundles, sold events, orphans and the database file.

## Group new messages into bundles
1. Practice run first (writes nothing):
```
E:\zz-base-home\as-apps\op-oper\pb-prod-bund\zig-out\bin\pb-prod-bund.exe bund --nich cars
```
2. Real run:
```
E:\zz-base-home\as-apps\op-oper\pb-prod-bund\zig-out\bin\pb-prod-bund.exe bund --nich cars --live
```
The line counts what it read and made: `bund` bundles (`noca` = photos with no caption near them), `repo` reposts, `evnt` sold lines, `orph` lines and photos that belong to no product (a sold line's photo too), `open` messages of sellers still posting (taken next run), `warn` bundles worth a look. Run it as often as you like: a run with nothing new changes nothing.

## Check that nothing is missing
```
E:\zz-base-home\as-apps\op-oper\pb-prod-bund\zig-out\bin\pb-prod-bund.exe chek --nich cars
```
Output:
```
chek | cars | built | rowi 4831 (water 4831) behind 0 | mirr 2173 bund 142 noca 4 recl 0 repo 32 evnt 12 orph 15 open 0 | missing 0
```
`behind` = messages vi-text-clea has, not read yet (the next `bund` takes them). If `missing` is above 0, it exits 3 and lists up to 20: kind, account, group, message.

## See one bundle
Copy a bundle id from `bund_iden` (or `--json` output), then:
```
E:\zz-base-home\as-apps\op-oper\pb-prod-bund\zig-out\bin\pb-prod-bund.exe show 00e6dd8fcaa77c05 --nich cars
```
Output (group and seller masked here):
```
00e6dd8fcaa77c05 | done | a001 <group> <seller> | messages 1 photos 3 reposts 0 | repost of ac4f506c552d6260
gear = AT
km = 40000
km_unit = km
pric_priv = 805000000
pric_publ = 820000000
year = 2024
8571069240606 medi befo one
8571069245734 medi befo one
8571069255782 medi befo one
8571071979605 capt  anch
---
Mazda CX8 2.5AT 2WD Premium 2024
Odo 4 vạn km zin full hãng
Chào: 820tr
Thu: 805tr
```
Each member line: message id, kind (`capt` caption, `foll` follow-up, `medi` photo), side of the photos (`befo` before the caption, `aftr` after), and why it joined.

## Add sold words
Add the words to `sold_word` of the niche in the settings. A line with one of them becomes a sold event; a photo sent up to `burs_gap_secs` before it (no caption between) is kept as an orphan with the reason `sold`, never put on another car. Changing the list makes `bund` stop with exit 4: move the old database aside by hand, then run again.

## Errors
| message | fix |
|---|---|
| this command needs --nich <niche> | add `--nich cars` |
| niche not in the config | add the niche to `nich_list`, or fix the id |
| partner folder not set | copy `part_iden` and `part_fold` from the za-zalo-mess settings |
| niche text DB not usable | run `vi-text-clea sync --nich cars --live` first |
| Zalo store not found / unknown schema | run za-zalo-mess on this PC; update both apps |
| settings changed since this DB was built | put the old settings back, or move the old database aside by hand and run again |
| a source was rebuilt | move the old database aside by hand and run again |
| another run is active | wait for it to end |
| bundle not found | copy the id from `bund_iden` |

## Run on another partner
`--pool pa_..:aNNN/bNNN/cNNN` runs on that partner's data; every other setting stays the same.
The car chain does this for every account line in `ac-auto-task/aa-conf-accts.txt`.
