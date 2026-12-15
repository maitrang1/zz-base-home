# UPDATE

## 2026-12-16 (0.9.0)
1. New: `cove` picks each ready car's cover photo with the AI (the Claude Code CLI opens the photo files and chooses). The pick (photo hash + Zalo URL + why) is kept per car in a new table `cove` (schema step 8). Off until `cove_call.enab` is true.
2. A car is asked again only when its photo set changes; a failed pick comes back after `hour_retr` hours and never replaces an older good cover.
3. `cove <code> --pin <hash> --live` sets a cover by hand. It needs no AI and is never re-picked.
4. `chek` now reports a cover that is not one of the car's photos.
5. Your pd-prod-data copy follows on its next rebuild (pd-prod-data 0.6.0 lists the cover photo first).

## 2026-12-15 (0.8.0)
- Added: each car now has a location, taken from the Zalo group it was posted in (`loca-list.json`, see CONFIG.md). No default: unlisted groups leave it empty. `show` prints it.

## 2026-12-15 (0.7.0)
- Added: each car now has its odometer in both km and miles, and a condition (setting `cond_name`, "Very good" unless you change it). `show` prints them. Cars you already have are filled in on the next run.
- Changed: photos kept per car went from 12 to 20 in the shipped settings.

## 2026-12-14 (0.6.0)
- New: `--pool pa_..:aNNN/bNNN/cNNN` runs on that partner's data; every other setting stays the same.

## 2026-12-12 (0.5.0)
- Changed: photos are no longer copied. Each photo keeps its Zalo URL, hash and mb-medi-bund path; the old copies were deleted for good.
- Removed: settings `dele_root_wind`, `dele_root_unix`, `file_maxz_mebi`; delete them from your own config file or the app will not start.

## 2026-12-12 (0.4.2)
- Added: a later post that only says how much the price came off ("thu xuống 20") now lowers the product's price by that amount. A price under one tenth of the one before counts as money off.

## 2026-12-11
- Added: `--part pa_.. --fold aNNN/bNNN/cNNN` (always both) to work on another partner than the one in the settings. Not for `impo` or `quot`.
- Added: `list` shows each product's market price and its first photo (`pric_mark`, `phot` in `--json`).

## 2026-12-10 (config)
- Innova Cross versions HEV, V and G are recognized (setting only).

## 2026-12-10 (0.4.1)
- Fixed: a market price far from your asking price, from pages that do not name the model, is no longer used.
- Added: the market price search uses the trim and engine when known.
- Changed: `quot --live` exits 1 when the AI tool does not answer or is paused, so the health board shows it.

## 2026-12-10 (0.4.0)
- Added: a public price per product (`pric_publ`): the post's public price, else the seller's price x `priv_pcnt` (102%) rounded up to 1,000,000; 0 = none.
- Added: trim and engine read from the post text (`trim`, `engn`); empty when the post does not prove them. Trim names come from `trim_list`.
- Changed: a proven trim links the matching spec sheet instead of the "base" one.
- Changed: the database gets the new columns on the first real run (`--live`). Needs pd-prod-desc 0.4.0 and pp-post-send 0.2.0 to be read.

## 2026-12-10 (0.3.4)
- Fixed: a dropped post no longer overrides a live one (model, price, spec sheet).
- Changed: a new model year also drops the old market price and asks again.

## 2026-12-10 (0.3.3)
- Fixed: when a product's brand or model changes, its old market price is dropped and asked again first.

## 2026-12-10 (0.3.2)
- Fixed: no more blank products from posts pb-prod-bund has dropped.
- Changed: an AI answer that found no listings is saved as `low`, not `fail`.
- Changed: if the AI tool gives no answer, the ask does not use the daily cap; asking pauses for 1 hour.
- Changed (our settings): a good price is asked again after 7 days, a weak or failed one after 3 days.

## 2026-12-10 (0.3.1)
- Fixed: a product no longer keeps a spec sheet link that pt-prod-temp has hidden (its group changed to another car). Needs pt-prod-temp 0.4.0; until its database is upgraded, the links you have are kept.

## 2026-12-09 (0.3.0)
- Added: `quot` asks the AI (Claude Code CLI with web search) for each product's current market price. Every answer is kept in a new history table (`hist_note`: price, range, listings seen, sources, your asking price, km, year, band median, cost). Off until `quot_call.enab`; capped by `call_dayz` and `call_runz`; each product once a day (`hour_chek`).
- Added: `show` prints the newest checks with the gap between your asking price and the market price.
- Changed: the market price is no longer the median of your own products. `impo` never touches it. The setting `mark_minz` is gone (remove it from `aa-conf-main.json`: an unknown key stops the app).
- Changed: the database gets the `hist_note` table on the first real run (`--live`).

## 2026-12-08 (0.2.0)
- Added: each product links to its spec sheet in pt-prod-temp (or the nearest trim's sheet). `show` prints the sheet and its values; `stat` counts linked products; `chek` flags a link to a sheet pt-prod-temp no longer has.
- Added: market price per product = the middle price of the same brand + model + year, once 5 products have a price (setting `mark_minz`).
- Changed: no pt-prod-temp yet, or an older one, is fine: the run goes on and keeps the links it has.
- Changed: the database gets 4 new columns on the first real run (`--live`); a practice run on an older database asks for that first.

## 2026-12-08 (0.1.0)
- Added: `impo` turns each dd-dupe-find group into one lifelong product with a private and a public code, adds every post, keeps price history, the newest text and fields, a typical price per brand + model + year with a typo flag, and marks sold from dd-dupe-find's sold lines. Practice run unless `--live`.
- Added: up to 12 photos per product copied from mb-medi-bund (or its trash), checked by sha256.
- Added: two products found to be the same car join into the older one; both codes keep working.
- Added: `mark` sets a product's status by hand; `list`, `show` and `stat` read; `chek` recounts and lists any gap (exit 3).
- Added: the `evnt` table, one row per change, for other apps to read.
