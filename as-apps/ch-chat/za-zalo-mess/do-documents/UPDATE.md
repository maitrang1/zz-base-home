# Updates

## 2026-12-14 (0.2.0)
- New: `--pool pa_..:aNNN/bNNN/cNNN --acct <alias>` runs on that partner's folder and account, with no extra settings file.

## 2026-12-14 (one file per partner)
Changed: `aa-conf-main.json` now holds only app-wide settings. Each partner has `aa-conf-<acct>.json` (partner and accounts), picked with `--conf`; without it, commands stop with `partner not set`.

## 2026-12-10 (catch-up after the PC was off)
Fixed: messages that Zalo filled in a few minutes after the first check could be skipped for good. After a pause of more than 15 minutes the app now stays in catch-up for 3 hours and re-reads every chat back to the last good check minus 24 hours.
Added: before the first read the app waits until the chat counts stop changing (45 seconds at most, 120 while catching up).
Added: `status` answers `ok: false` for 24 hours after a chat showed a history gap, or when nothing new came for 6 daytime hours. New fields `quiet_day_min` and `catching_up`.
Added settings: `catch_hold_mins`, `sync_calm_secs`, `sync_max_secs`, `sync_long_secs`, `news_quiet_hour`, `news_day_hour`, `utc_plus_hour`.

## 2026-12-10
Added: `status` now shows why `watch` last ended badly (`last bad end`), how long since the last good check (`last good check`), and the median lag (`lag p50`) next to p90. If there has been no good check for more than 90 minutes, `status` answers `ok: false` with a message, so the health board turns red.

## 2026-12-09
Added: gap-free capture. When a conversation changed, the app now reads older pages until it meets the newest message it already stored, so a burst bigger than one page (for example after the PC was off) is no longer cut off. After a pause of more than 15 minutes it also reads back `late_hour` hours (default 24) before that message, to catch messages that Zalo delivered late with an old time. A big catch-up is spread over several rounds (cap `fill_page_maxz` messages per conversation per round) and nothing is skipped. `status` shows `open gaps` (JSON `gap_open`): conversations where Zalo's page itself starts after our newest stored message, so something may be missing that the page no longer holds.
Changed (hub): the owner went back to the chain. The job `puls-zalo` is deleted, `zalo-mess` is the first step of `puls-04mi` again, and `zalo-keep` is off (never both on). The gap fill (`late_hour`, `open gaps`) stays and works with the chain too.
Removed (hub): the dispatcher line `zalo-keep` in `ba-cmds-wind.bat` and `sh-cmds-linu.sh`, and its tests (nothing calls it). Dispatcher tests: Windows 94 pass, Linux 81 pass.
Added: `status` shows how late messages reach the store: `photo lag p90`, `text lag p90` (minutes, messages sent in the last 24 hours) and `last capture` (minutes ago). The JSON has `photo_lag_p90_min`, `text_lag_p90_min`, `last_capt_age_min`.
Changed (hub, trial): the capture job `puls-zalo` is off and the standing watch `zalo-keep` is on (one Chrome stays open), because the stored data shows Zalo's page gets photos hours late during a 9-second run. Check `photo lag p90` in `status` after a day (under 30 minutes = it works). To go back: `zalo-keep` off, `puls-zalo` on. `rere_hour` stays 0.
Added: setting `rere_hour` (0 = off, up to 168). When above 0, every check also re-reads the newest page of each conversation that has a stored message from the last N hours, even if its message count did not change. Off by default; turn it on only after the late-photo test in HOW-TO shows Zalo's page had the photos.
Changed: the setting `chek_deadl_mins` is now `chek_dead_mins` (same meaning, same default 720; every key name uses 4-letter words). A config file that still has the old name stops with "unknown config key": rename it once.
Changed (hub): the capture step `zalo-mess` has its own 4-minute job `puls-zalo` instead of being the first step of the long chain, so Zalo is read every 4 minutes even when the slow steps of the chain take longer.

## 2026-12-07
Added: a way to keep one Chrome open all day instead of opening a new one every 4 minutes: the hub job `zalo-keep` (not in the job file now; the 4-minute chain is the live way, see HOW-TO "Keep one Chrome open all day" to switch). It waits 15 minutes after a failed end, so a halted or signed-out page is not reopened every minute.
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
