# How to use pm-prod-mast
Every command runs `E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe`. Add `--json` to any command for one JSON document. A niche is a 4-letter id from `nich_list` in the settings, like `cars`.

## Check the settings
```
E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe stat --nich cars
```
Before the first real `impo` it ends with `cars: not built (run impo)`. After it, the line shows products by status, posts, prices, photos, price bands, typo prices and events.

## Bring in new products
1. Run dd-dupe-find `find --live` first, so its groups are fresh.
2. Practice run (writes nothing):
```
E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe impo --nich cars
```
3. Real run:
```
E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe impo --nich cars --live
```
No internet is used. `no caption` = groups with no captioned post in pb-prod-bund (photos with no text, or posts it dropped): skipped until a caption comes. `joined` = products that turned out to be the same car. `photos added` = new photo links; `urls filled` = older rows that just got their URL. Run it as often as you like: a run with nothing new changes nothing.

## List products
```
E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe list --nich cars --stat draf --max 20
```
Newest post first. `--stat` = draf, redy, live, sold, gone or hide.

## Another partner's products
Add both: `--part` (the partner id) and `--fold` (its folder), from `pn-part-dire view`.
```
E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe list --nich cars --part pa_PASTE_ID --fold a000/b000/c000
```

## Look at one product
```
E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe show cars_K3M9_QXH7 --nich cars
```
Shows its snapshot (with the odometer in km and miles, the condition and the location), the typical price and the market price for its brand + model + year, its spec sheet from pt-prod-temp (`sheet none` if pt has not linked it yet; `(other trim)` = the nearest sheet of the same brand, model and year) with the sheet's values, and its timeline: posts, prices, status changes, photos. Type the code any way you like: `cars-k3m9 qxh7` works too. A typo in the code is refused, never matched to the wrong product. A joined code leads to the product it joined.

## Get the market price (AI)
Turn it on first: `quot_call.enab` = true in `aa-conf-main.json` (see CONFIG.md).
1. Practice run: lists the products that are due. It asks nothing.
```
E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe quot --nich cars
```
2. Real run: add `--live` (and `--max 2` to try a few). The hub already runs it after `impo`, a few products per run, each product once a day. Exit 1 = the AI tool did not answer (paused 1 hour).
3. `show <code>` prints the newest checks: market price, range, listings seen, your asking price and the gap in percent, sources. A `low` answer is saved but never becomes the market price. A price more than 40% off your asking price, from pages that never name the model, is dropped.

## Pick a cover photo (AI)
Turn it on first: `cove_call.enab` = true in `aa-conf-main.json` (see CONFIG.md). A car is asked when it is `redy` or `live` and has 2 or more photos on disk.
1. Practice run: lists the cars that would be asked. It asks nothing.
```
E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe cove --nich cars
```
2. Real run: add `--live` (and `--max 2` to try a few, or a car code to do one car). The AI opens the photo files and picks the best cover. Exit 1 = the AI tool did not answer (paused 1 hour).
3. Pick by hand instead (no AI, never changed later): find the photo hash in `show`, then:
```
E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe cove cars_K3M9_QXH7 --pin PASTE_HASH --nich cars --live
```
4. Your pd-prod-data copy lists the cover first after its next rebuild; fb-face-post then posts it as the first photo.

## Set a product's status
1. Practice run:
```
E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe mark cars_K3M9_QXH7 live --nich cars
```
2. Real run: add `--live`. Status: `draf` (new), `redy` (checked), `live` (on sale), `sold`, `gone` (seller pulled it), `hide`. Your status wins: a later sold line from dd-dupe-find only marks it sold once, when it first shows up.

## Check nothing is missing
```
E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe chek --nich cars
```
Exit 0 = all good. Exit 3 = a gap; up to 20 are listed (dd listing with no post, post with no product, product with no post or no status history, bad code, joined product with posts left, photo row with no URL).

## Read the events (for other apps)
The `evnt` table in `pm-prod-mast-cars.db` holds one row per change: `new`, `pric`, `upda`, `sold`, `hide`, `stat`, `mrgd`. Keep the last `rowi` you read and ask for rows above it.

## Exit codes
0 ok · 1 fail · 2 usage (bad command or setting, product not found) · 3 chek found a gap · 4 blocked (lock held, a source database missing or of another niche).

## Hand-tasks
None left. The first real run was done on 2026-12-08. Since then the hub runs `impo --live` every 4 minutes as step `prod-cars` in chain `puls-04mi`, right after `spec-cars` (so pt-prod-temp links the new dd groups first).

## Run on another partner
`--pool pa_..:aNNN/bNNN/cNNN` runs on that partner's data; every other setting stays the same.
The car chain does this for every account line in `ac-auto-task/aa-conf-accts.txt`.
