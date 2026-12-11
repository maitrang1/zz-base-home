# UPDATE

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
