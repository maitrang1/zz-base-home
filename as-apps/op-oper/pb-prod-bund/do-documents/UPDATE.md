# UPDATE

## 2026-12-14 (0.2.0)
- New: `--pool pa_..:aNNN/bNNN/cNNN` runs on that partner's data; every other setting stays the same.

## 2026-12-10 (0.1.0, field refresh)
- Fixed: when the text app reads old messages again, finished bundles now take the new price, distance or year. Photos and captions stay as they are.

## 2026-12-09 (0.1.0, late photos)
- Fixed: photos that reach the store hours after their caption (sent just before it) now join that car's bundle, with the warning `late`, instead of making a separate caption-less bundle and leaving the car without photos. Nothing else of the bundle changes. Photos newer than the car's last bundle, and follow-up texts, are not affected. No database move is needed. Bundles already split wrongly stay as they are until the database is rebuilt.

## 2026-12-07 (0.1.0, sold photos)
- Fixed: the photo a seller sends right before a sold line (up to `burs_gap_secs`, no caption between) was added to the car posted before it. It now stays with the sold line as an orphan (`sold`). An existing database stops with exit 4: move it aside once and run again.

## 2026-12-07 (0.1.0, settings)
- Changed: a caption now finds its photos up to 8 minutes away (was 4), and a product closes after 10 quiet minutes (was 5), so a slowly typed caption no longer loses its photos. An existing database must be moved aside once and rebuilt.

## 2026-12-07 (0.1.0)
- Added: `bund` groups a niche's chat texts and photo times into one bundle per product, with sold events, reposts and orphans; practice run unless `--live`.
- Added: `chek` recounts every message and lists any with no place (exit 3).
- Added: `show` prints one bundle; `stat` prints the settings and counts.
