# UPDATE
Newest first.

## 2026-12-14
Fixed: a very slow call that timed out could crash the run.

## 0.1.0 (2026-12-04)
First release.
- Checks every photo against Google's rules: JPG or PNG, 10 KB to 5 MB, at least 250 x 250 pixels.
- Uploads due photos in your order, once each, at most 2 a day and 5 a week per place by default; the rest wait for a later day.
- Two modes: Google (official API) or an outbox folder with photo copies and notes for hand upload.
- `fresh` tells you how many days since the newest photo, whether a cover is set, and how many photos are queued.
- A changed photo, kind or caption under the same id is refused, never uploaded twice.
- Practice run by default; `--live` uploads.
