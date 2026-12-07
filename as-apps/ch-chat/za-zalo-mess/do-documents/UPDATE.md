# Updates

## 2026-12-07
Added: a way to keep one Chrome open all day instead of opening a new one every 4 minutes: the hub job `zalo-keep` (off until you switch, see HOW-TO "Keep one Chrome open all day"). It waits 15 minutes after a failed end, so a halted or signed-out page is not reopened every minute.
Changed: `watch` now checks every 3 to 5 minutes (was 20 to 60 seconds) and ends after 12 hours (was never), so the hub starts a fresh Chrome twice a day. The chain step `watch --max-checks 1` is not affected.
Changed: `brow_wind_left` may go down to -32000. With a value below -100 `watch` parks the window off-screen; `login`, `probe`, `shape` and `backfill` always show it.
Changed: Chrome now starts with three flags that stop it from slowing down a hidden or off-screen page.

## 2026-12-02
Added: first version. `setup`, `login`, `probe`, `watch`, `backfill`, `seal`, `status`, `stop`. Reads your Zalo Web messages from the page's local data without clicking, stores them locally and writes sealed outbox files.

## 2026-12-05
Changed: renamed from `zl-zalo-mess` to `za-zalo-mess`. New folder layout: one partner folder `pn-part-data/<part_iden>--<part_mail>/APPs-zzOWN.com/ch-chat/za-zalo-mess/` with `prof/<acct>/`, `data/`, `ndjs/yyyy/mm/` (the old `outb/`, `stat/` and `sent/` are gone). New database `data/st-mess-rawz.db` (tables `thre`, `mess`, `medi`, `vers`, `segm`, `metz`, keyed by account). Config keys `part_iden`, `part_mail`, `acct_list`, `ndjs_dirz_path`, `prof_dirz_path`; `outb_dirz_path` and the app-folder `data_loca_*` default are replaced (`data_loca_*` is now the tenant root).
Added: several accounts (`acct_list`, `--acct`), media links on photo, video, voice, file, gif and doodle messages (`medi`, links only), message files `yyyymmdd-<acct>-<thread>-<seq8>.ndj` with `schv` 2, commands `migr` (moves the old data in, dry-run unless `--live`, never deletes) and `shape` (media key shapes, no chat text).


## 2026-12-06
Changed: the data folder moved into shard folders: `pn-part-data/<part_fold>/<part_iden>/APPs-zzOWN.com/ch-chat/za-zalo-mess/` (no email in the path). The new setting `part_fold` (the `fold` from `pn-part-dire view <email>`, like `a000/b000/c000`) replaces `part_mail`; an old config with `part_mail` is refused, so remove it. Move your existing partner folder into its fold folder once, with the app stopped.
Changed: `login` now waits for the QR page to go, for your chat list to load, and 10 more seconds before it closes the window.
Fixed: photo links now read the real Zalo fields (`oriUrl`, `normalUrl`, `thumbUrl`), so photos keep their links and thumbnails.
Fixed: sender names now come from the message itself (`dName`), so they are no longer blank. Group names come from Zalo's local group store. A blank name never replaces a known one. Thread names refresh every cycle.
Changed: when a name changes, the message gets one new `edit` line (up to `name_edit_maxz` per run). A link found later for a photo or card also gets one `edit` line.
Added: card messages (`card`, link card, mini-app card) keep their text and link. New command `names [--live] [--force]` fills old blank names and sends every old message again as an edit, once.
Added: `backfill --force` reads the whole history again and fills names and links of messages stored earlier.
Fixed: the group-store search no longer depends on the 1.5 s module scan, so group names are found on the real page.
Removed: the message files. The app no longer writes `.ndj` files or an `ndjs/` folder, and the `seal` command is gone. The local database is now the only output; other apps read it read-only on the same PC (the log table `vers` has an ever-growing `rowi` to use as a cursor). The settings `ndjs_dirz_path`, `seal_msgs_minz`, `seal_wait_mins` and `seal_file_maxz` are gone too: an old config that still has them is refused, so remove them. `status` no longer shows `unsealed` and `segments`, and `watch` no longer shows `files`. The first start with this version changes the database once (schema 2: drops the `seal` column and the `segm` table); copy `data/st-mess-rawz.db` aside first. Old `ndjs/` files are left where they are. `migr` no longer moves old `outb/` and `sent/` files.
