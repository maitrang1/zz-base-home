# Updates

## 2026-12-16 (0.9.4)
### Changed
- `cars`: when the photos went and the text did not, the text is sent again in the same run, up to `text_tryz_maxz` (3) times with `text_gap_secs` (20 s) between. Before, it waited for the next hub pass (about 9 minutes each time). A block or cap (exit 4) stops at once.

## 2026-12-16 (0.9.3)
### Changed
- `cars` sends a car with one `run post` call (photos, then text, one open Zalo session). Before, two calls opened Zalo twice and the second open could hit the "open in another tab" overlay, so the text failed. Config: `album_argz` is now `post_argz`. If only the text fails, the car stays at "photos" and the next run sends the text.

## 2026-12-16 (0.9.2)
### Added
- A failed or refused (cap) `cars` send now says why (exit code and the sender's last line), also with `--logs-ters`.

## 2026-12-16 (0.9.1)
### Fixed
- `cars` finishes a car whose photos went but whose text did not before it sends any other car.

## 2026-12-16 (0.9.0)
### Added
- `cars_chat` (per partner): `cars` posts to that chat or group. `clou` still uses `self_chat`.

## 2026-12-16 (0.8.0)
### Added
- `cars --pool <paID>:aNNN/bNNN/cNNN` picks whose cars are read for this run. It beats `cars_pool_iden` and `cars_pool_fold`.

## 2026-12-15 (0.7.0)
### Added
- Partner setting `cars_scrb` (off). With it on, `cars` posts the partner's own scrubbed copy from `pd-prod-desc scrb`, never the pool's sale text, and only for cars the partner's `pp-prod-part` sort kept. A car with no ok copy is skipped. A missing copy or sort database stops the run (exit 4).
## 2026-12-15
### Changed
- 0.6.0: `cars` takes the car text from pd-prod-data (the caption, or the title when it is empty), not from `pp-prod-part raw` files. Every ready car is eligible, a car with no text is skipped and counted, `--code` also needs a car in pd-prod-data. The hub step `a011-post` now rebuilds the pool rank and pd-prod-data itself.
- 0.5.0: `cars` sends the best-ranked ready car (rank and ready flag from the pool's `pd-prod-data`), not the oldest new one. A car that is not ready or not for sale is never sent by itself; `--code` still sends any car with a text file. The switch-on "mark old" step is gone: cars that were marked old are eligible again. If the joined DB has no ready flag yet, `cars` holds (exit 4) until pd-prod-data is rebuilt.
- 0.4.0: `cars` finds a car's photos through the pool's `pd-prod-data` database, no longer through `pm-prod-mast`.

## 2026-12-14
### Added
- `cars` sends each new car once to your cloud chat: all its photos as one album, then its text. Not yet proven on real Zalo.
- 0.3.0: `mess` sends one message to one person. A stranger needs a phone number and an opt-in on record.
- `grou` posts text and media to a partner's Zalo groups.
- `clou` sends a post to your own cloud chat (first named `prof`).
- `prof` posts to your profile page through your Android phone, with `--probe` and `--try`. Not yet proven on a real phone.
- `zaoa` publishes an Official Account article.
