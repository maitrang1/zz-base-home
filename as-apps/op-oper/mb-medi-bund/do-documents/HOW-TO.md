# How to use mb-medi-bund
Every command runs `E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe`. Add `--json` to any command for one JSON document. A niche is a 4-letter id from `nich_list` in the settings, like `cars`.

## Check the settings
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe stat --nich cars
```
Before the first real `link` it ends with `cars: not built (run link)`. After it, the line shows bundles, listings, media items by status, files and the database file.

## List the media of every bundle
1. Practice run first (writes nothing):
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe link --nich cars
```
2. Real run:
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe link --nich cars --live
```
No internet is used. The line counts bundles (`noca` = no caption, `repost-borrow` = reposts that show their first post's media), media members, `recl` recalled ones (never copied), `no-link` members Zalo has no link for, and media rows `new`, `upd` (link changed), `off` (no longer in a bundle). Run it as often as you like: a run with nothing new changes nothing.

## Download the files
1. Practice run (shows what it would take, downloads nothing):
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe copy --nich cars
```
2. Real run, a few files first:
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe copy --nich cars --live --max 3
```
Output (example):
```
live | cars | picked 3 (run cap 60, day 0/1500) | fetched 3 done 3 reused 0 fail 0 gone 0 left 2010 | 812345 bytes
```
Zalo photos arrive as JPEG XL (`.jxl`), which most sites refuse, so each one is saved as a `.jpg` right after the download (full size, `jpeg_qual`). One that cannot be converted stays `.jxl`. Newest media go first. `reused` = same link already saved, no download. `left` = still waiting. Files land in `data\cars\<2 letters>\<sha256>.<ext>` beside the database. A run ends early at the run cap, the day cap or 10 minutes, and says `cap time` or `cap dayz`; the next run goes on from there.

## Clear old files
Files downloaded more than 24 hours ago (`dele_aged_hour`) are **deleted for good**. There is no trash and no undo. Only files under `data\<id>\` are touched.
1. Practice run (deletes nothing):
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe dele --nich cars
```
2. Real run:
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe dele --nich cars --live
```
Output (example):
```
live | cars | older than 24h: files 63 | deleted 63 already gone 0 skipped 0 | rows 63 | 7712345 bytes freed
```
`already gone` = the file was not on disk any more; its rows are marked anyway. `skipped` = a saved path outside `data\<id>\`; nothing was touched. The hub runs this every 4 minutes after `copy`.
A deleted file is never downloaded again by itself. The only way back is downloading it again, while its link still works:
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe copy --nich cars --live --moved
```

To bring back only some files, name them by their sha256 (comma list, no spaces). Other apps do this, for example pp-post-send before a post:
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe copy --nich cars --live --only <sha256>,<sha256>
```
A file that came back stays for another 24 hours. A dead link stays gone.

## Get one bundle's files back
Copy the bundle id (see "See one bundle"), then:
1. Practice run (shows how many files it would take):
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe down --nich cars --bund 00e6dd8fcaa77c05
```
2. Real run:
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe down --nich cars --bund 00e6dd8fcaa77c05 --live
```
It takes that bundle's deleted, waiting and failed files (a repost gets its first post's), at the same pace and daily cap as `copy`. Recalled files and dead links are skipped. More than 60 files → run it again.

## Check that nothing is missing
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe chek --nich cars
```
Output:
```
chek | cars | built | pb bund 143 members 2013 | noca 4 repost-borrow 6 | new 2013 done 0 fail 0 gone 0 recl 0 off 0 | files 0 bytes 0 | missing 0
```
If `missing` is above 0, it exits 3 and lists up to 20: `bund` (bundle not linked yet), `miss` (media not linked yet), `nolk` (Zalo has no link), `file` (copied file not on disk), `size` (file size changed). The first two go away with `link --live`.

## See one bundle
Copy a bundle id from pb-prod-bund (or `--json` output), then:
```
E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe show 00e6dd8fcaa77c05 --nich cars
```
The first line: id, status, listing or not, group, seller, media count, copied count, and the first post when it is a repost. Then one line per media item: message id#index, kind (`phot`, `vide`, `file`, `othr`), status (`new`, `done`, `fail`, `gone`, or `moved` once `dele` deleted its file), and the file or the link.

## Links stop working
1. Run `stat --nich cars`. Many `gone` or `fail` rows, or `copy` stopping with exit 4, means Zalo refuses the links.
2. Open one link from `show` in a browser. If it opens there but not here, Zalo wants a login: tell the developer, links may need browser cookies.
3. If links expired with age, nothing brings them back: new posts are still saved, newest first.
4. After a fix, retry dead links once: `copy --nich cars --live --gone`.

## Errors
| message | fix |
|---|---|
| bad usage | run `mb-medi-bund help` |
| niche not in the config | add the niche to `nich_list`, or fix the id |
| partner folder not set | copy `part_iden` and `part_fold` from the pb-prod-bund settings |
| pb-prod-bund DB not found | run `pb-prod-bund bund --nich cars --live` first |
| pb-prod-bund DB has an unknown shape | update both apps |
| Zalo store not found / unknown schema | run za-zalo-mess on this PC; update both apps |
| output DB is not usable | right after an update: run `link --nich cars --live` once to upgrade it; otherwise move that file aside by hand and run `link` again |
| another run of this command is active | wait for it to end |
| bundle not found | copy the id from pb-prod-bund |
| copy stopped by the server | wait a few hours; see "Links stop working" |

## Run on another partner
`--pool pa_..:aNNN/bNNN/cNNN` runs on that partner's data; every other setting stays the same.
The car chain does this for every account line in `ac-auto-task/aa-conf-accts.txt`.
