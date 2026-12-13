# UPDATE

## 2026-12-12 (0.4.1)
- Changed: JPEG XL photos are no longer a dead end: `mb-medi-bund` now keeps them as `.jpg`, and purged `.jxl` ones are downloaded again before posting.

## 2026-12-12 (0.4.0)
- Changed: photos are read from mb-medi-bund's folder. A photo already purged there is downloaded again just before a live post.
- New: settings `mbzz_exez_wind` and `mbzz_exez_unix`.
- Removed: JPEG XL conversion and the `phot_chan` setting. Only real JPEG or PNG photos are posted.

## 2026-12-11 (0.3.0)
1. The queue no longer has time slots: every ready post is taken, oldest first. Hours and daily caps are fb-face-webs settings.
2. A listing gets up to 10 photos (was 1). Needs fb-face-webs built 2026-12-11 or later.
3. `runz` prints at most `list_maxz` lines; `--json` lists all.
4. After the channel tool says blocked, it is left alone for `rest_mins` (60), so its browser does not open every run.

## 2026-12-10 (0.2.0)
1. The Marketplace price is now pm-prod-mast's public price (`pric_publ`, pm 0.4.0+).

## 2026-12-09 (0.1.0)
1. First version: `stat`, `runz`, `list`, `settle`.
2. Posts due Marketplace items through fb-face-webs and tells pq-prod-queu.
3. A post cut off mid-way blocks later runs until you settle it, so nothing is posted twice.
4. A JPEG XL photo now uses its px-imag-batc JPEG (config `phot_chan`, default fbmp), so photos that were blocked become ready.
5. After a confirmed post, the product is marked `live` in pm-prod-mast (config `pmzz_exez_*`). Best effort: a refusal is logged, never retried.
