# UPDATE

## 2026-12-16 (0.8.0)
1. Changed: `car` and `media.txt` use only photos pi-prod-imgs marked `ok`. A `doc`, `hold` or `pending` photo is left out and counted (`dropped doc N hold N pending N`). No pi verdict means `pending`, so an unscanned car has no photos until pi runs.
2. New: the photo pi picked as cover (`look_cov1`) goes first when it is an `ok` photo of that car (`cover <hash>`). The rest keep seller order.
3. New: config `phot_mini` (default 2, 1-20). A car with fewer `ok` photos gets `photos` in `miss` and `car` exits 3.
4. `list`, `sale_fina` and `medi_fina` are unchanged.

## 2026-12-16 (0.7.0)
1. New: source `pi` (pi-prod-imgs, the AI photo judge). `medi_fina` gets `look` (`ok`, `doc`, `hold` or `pending`), `kind` and `cscr` (cover score) per photo. A photo with no verdict, an unknown verdict or no `pi` database is `pending`, never `ok`.
2. New: `full_fina` gets the photo guess: `look_bran`, `look_modl`, `look_bcon`, `look_mcon`, `look_bdif`, `look_mdif`, `look_mixd`, `look_cov1`, `look_cov2`, `look_cov3` (empty when there is no guess).
3. `sale_fina`, `list` and `car` are unchanged: no app skips a photo by its verdict yet. Only `look = 'ok'` may be posted once they do.

## 2026-12-16 (0.6.1)
1. Removed: photos are no longer listed cover first. `medi_fina` and `media.txt` are back to the seller order (oldest first). A separate app will pick covers.

## 2026-12-16 (0.5.0)
1. New: every car carries pr-prod-rank's ready flag and what is missing (`redy`, `miss`) in `full_fina` and `sale_fina`. A car is ready when it has a price, text, enough photos on disk, and for cars brand, model and year.
2. New: `list --redy` shows ready cars only. Each `list` row ends with `ready`, `not ready: <what is missing>` or `ready unknown` (no rank yet, or an older rank database); the first line shows how many are ready.
3. The flag appears after the next rebuild that follows a live pr-prod-rank run.

## 2026-12-15 (0.4.0)
1. New: `car <code>` saves one car's form, description and photo list for a Marketplace listing.

## 2026-12-15 (0.3.0)
1. Added: Zalo chats as a source (`zalo_*` tables). The database holds private chats and stays on this device; `sale_fina` is unchanged.
2. Changed: renamed from `pj-prod-join` to `pd-prod-data` (app, skill, database file, hub step `prod-data`).

## 2026-12-14 (0.2.0)
1. Removed: `pp-prod-part` as a source, and with it the `body` and `pric_rang` columns and the `part_*` tables.
2. Fixed: `list` shows how many cars are for sale, not only how many rows it prints.
3. Fixed: a file that is not ours is now left byte for byte.

## 2026-12-14 (0.1.0)
1. Added: first version: `stat`, `runz`, `list`. One database per account with every car detail, a public for-sale list and each car's media.
