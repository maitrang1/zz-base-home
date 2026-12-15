# UPDATE

## 2026-12-16 (0.7.1)
1. Ready now counts photos that are still on disk. It reads mb-medi-bund (read-only) and matches each product's photos to files that were downloaded and not moved to the trash. A car with 5 photos in pm but 1 file left shows `local photos 1`.
2. New setting `redy_disk` (cars: true), see CONFIG.md. No mb-medi-bund DB = photos are counted from pm, and the run says so.

## 2026-12-16 (0.7.0)
1. New: every ranked product is flagged ready or not, with what is missing (price, text, photos; cars also brand, model, year). `list --redy` shows ready products only; `stat` counts them.
2. Same score now ranks the newest first seen first, then the one with more photos.
3. New settings `redy_phot_minz` (3) and `redy_spec` (cars: true), see CONFIG.md. The saved ranking gets the flag on the next live run.

## 2026-12-15 (0.6.0)
1. New: bonus points for margin, fast-selling models, price range, low km for the car's age, model year and listed features; points off for slow sellers and sellers silent for 14 days. Scores have no top limit.
2. A price more than 35% under market no longer earns price points.
3. Every value is in `aa-conf-main.json` (see CONFIG.md); the four old rules are unchanged.

## 2026-12-14 (0.5.0)
1. Added: `--pool` ranks another account's products, each account on its own.

## 2026-12-12 (0.4.0)
1. Changed: it now only ranks. Every product not sold or hidden gets a place; no more picks, time slots or daily limits.
2. Newness now counts from the day a product was first seen.
3. Removed settings: `slot_list`, `slot_maxz`, `day_maxz`, `medi_minz`, `drop_pcnt`, `redo_days`, `redo_maxz`, `same_maxz`. Delete them from your own config file or the app will not start.

## 2026-12-12 (0.3.0)
1. The list of products now comes from pm-prod-mast alone: every product marked `live`, also ones you posted by hand.
2. Freshness now counts from the day a product was marked live; a repost does not reset it.

## 2026-12-12 (0.2.1)
1. Fixed: the installed command said `partner folder not set` unless you passed `--conf`. It now finds the app's settings from any folder.

## 2026-12-12 (0.2.0)
1. Renamed from rf-prom-rank; your saved picks moved with it.
2. New score: price buyers see vs market, freshness, recent price drop, photos. Reposts no longer add points.
3. A product can be picked again after its price drops (3%, 7 days, 3 picks in all).
4. Products with fewer than 3 photos are not picked; one pick per model in a slot.
5. Settings are per niche in `nich_list`.
6. Fixed: a practice run no longer changes the pick database.

## 2026-12-09 (0.1.0)
1. First version: `stat`, `runz`, `list`.
2. Scores products live on Marketplace by price vs market, freshness and sale odds.
3. Picks per time slot and per day, each product once.
