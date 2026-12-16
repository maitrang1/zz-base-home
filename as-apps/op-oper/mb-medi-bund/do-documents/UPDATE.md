# UPDATE

## 2026-12-16 (0.6.0)
- Changed: `copy` finishes the oldest waiting bundle first, then the next one, so a car's photos arrive together. Before, the newest photos of every bundle went first and a car could wait 40 minutes.
- New: setting `copy_aged_hour` (24): photos older than this are not downloaded.
- Changed: the shipped `aa-conf-main.json` has shorter waits between downloads (1200 ms, long 8000 ms, 10% long), `copy_runz_maxz` 80, `runz_maxz_secs` 150.

## 2026-12-14 (0.5.0)
- New: `--pool pa_..:aNNN/bNNN/cNNN` runs on that partner's data; every other setting stays the same.

## 2026-12-12 (0.4.0)
- New: `down --bund <bundle id>` downloads one bundle's deleted, waiting and failed files; practice run unless `--live`.
- Fixed: a file downloaded again several times could stop being retried after one network error.
- Fixed: `show` said `moved` for a deleted file whose new download had failed; it now says `fail` or `gone`.
- Changed: an animated JPEG XL stays `.jxl` instead of becoming a single picture.

## 2026-12-12 (0.3.0)
- Changed: a JPEG XL photo is now saved as a `.jpg` (same file name), so it can be viewed and posted anywhere. No `.jxl` copy is kept. A photo that cannot be converted stays `.jxl`.
- New: setting `jpeg_qual` (default 90).

## 2026-12-12 (0.2.0)
- New: `copy --only <sha256,..>` downloads again just the deleted files with those hashes.

## 2026-12-12 (dele)
- Changed: `dele` now **deletes** files downloaded more than 24 hours ago (`dele_aged_hour`) for good, instead of moving them to the trash. No undo.
- Removed: settings `dele_root_wind` and `dele_root_unix`; delete them from your own config file or the app will not start.

## 2026-12-11 (config)
- Changed: one download run now stops after 2 minutes (was 10 minutes), so the 4-minute chain is not held up; the rest is picked up next run (setting only: `runz_maxz_secs`).

## 2026-12-07 (0.1.0, dele)
- Added: `dele` moves files downloaded more than 24 hours ago (`dele_aged_hour`) to the trash folder `zz-dele-auto`, keeping their path; practice run unless `--live`. It never deletes.
- Added: `copy --moved` downloads moved files again. `stat`, `chek` and `show` count and show `moved`.
- Changed: the database gets one new column. Right after this update, `stat`, `chek` and `show` stop with exit 4 until one `link --nich cars --live` upgrades it (the hub does this within 4 minutes).

## 2026-12-07 (0.1.0, redirects)
- Fixed: Zalo moves its photo links to another address (`zdn.vn` → `zadn.vn`), so the first downloads failed with `h301`. `copy` now follows up to 3 moves, and only to sites in `host_list`.

## 2026-12-07 (0.1.0)
- Added: `link` lists every media item (photos, videos, files) of each pb-prod-bund bundle with its Zalo link; a repost with no media shows its first post's. Practice run unless `--live`.
- Added: `copy` downloads each file once at a human pace, with run and day caps, and stores it by its content (same bytes = one file).
- Added: `chek` recounts every item and file and lists any gap (exit 3).
- Added: `show` prints one bundle and its media; `stat` prints the settings and counts.
