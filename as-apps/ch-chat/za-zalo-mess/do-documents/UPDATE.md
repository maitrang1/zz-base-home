# Updates

## 2026-12-02
Added: first version. `setup`, `login`, `probe`, `watch`, `backfill`, `seal`, `status`, `stop`. Reads your Zalo Web messages from the page's local data without clicking, stores them locally and writes sealed outbox files.

## 2026-12-05
Changed: renamed from `zl-zalo-mess` to `za-zalo-mess`. New folder layout: one partner folder `pn-part-data/<part_iden>--<part_mail>/APPs-zzOWN.com/ch-chat/za-zalo-mess/` with `prof/<acct>/`, `data/`, `ndjs/yyyy/mm/` (the old `outb/`, `stat/` and `sent/` are gone). New database `data/st-mess-rawz.db` (tables `thre`, `mess`, `medi`, `vers`, `segm`, `metz`, keyed by account). Config keys `part_iden`, `part_mail`, `acct_list`, `ndjs_dirz_path`, `prof_dirz_path`; `outb_dirz_path` and the app-folder `data_loca_*` default are replaced (`data_loca_*` is now the tenant root).
Added: several accounts (`acct_list`, `--acct`), media links on photo, video, voice, file, gif and doodle messages (`medi`, links only), message files `yyyymmdd-<acct>-<thread>-<seq8>.ndj` with `schv` 2, commands `migr` (moves the old data in, dry-run unless `--live`, never deletes) and `shape` (media key shapes, no chat text).


## 2026-12-06
Changed: the data folder moved into shard folders: `pn-part-data/<part_fold>/<part_iden>/APPs-zzOWN.com/ch-chat/za-zalo-mess/` (no email in the path). The new setting `part_fold` (the `fold` from `pn-part-dire view <email>`, like `a000/b000/c000`) replaces `part_mail`; an old config with `part_mail` is refused, so remove it. Move your existing partner folder into its fold folder once, with the app stopped.
Changed: `login` now waits for the QR page to go, for your chat list to load, and 10 more seconds before it closes the window.
Fixed: photo links now read the real Zalo fields (`oriUrl`, `normalUrl`, `thumbUrl`), so photos keep their links and thumbnails.
