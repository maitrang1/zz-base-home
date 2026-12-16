# Updates
## 2026-12-16
### 0.9.1
- Fixed: `--part` together with `--pool` for the same partner now reads that partner's settings file. Before, its rules were skipped and every car passed.

## 2026-12-15
### 0.9.0
- Removed: the `raw` command and the settings `desc.raw_tail` and `desc.raw_join`. `za-zalo-post cars` now reads its text from `pd-prod-data`. A settings file that still has `raw_tail` or `raw_join` is refused: delete those keys. Old `raw-<niche>` files are no longer used.

### 0.8.0
- Changed: everything is now read from the one joined database of `pd-prod-data`. Commands, settings and saved results don't change.
- Two new error messages replace the old per-app ones: no joined product DB, and a missing table or column.

## 2026-12-14
### 0.7.0
- New command `raw`: the seller's own words, phone and address removed, on one line with your closing part, one editable file per car in `raw-cars`. Files are never written over.
- New settings `desc.raw_tail` and `desc.raw_join`.

## 2026-12-14
### 0.6.0
- New: `--pool pa_..:aNNN/bNNN/cNNN` uses that partner's own cars and categories. For another partner, `desc.contact` from the main settings is left empty; set it in that partner's settings file.

## 2026-12-14
### 0.5.0
- New per-partner settings `desc.blan` (false = no blank lines) and `desc.cont` (false = no last line with price, contact and code). Both default to true, so other texts don't change.

## 2026-12-13
### 0.4.0
- New command `desc`: each partner's own sale title and description for their cars, rewritten by AI, with their contact, saved to `desc-cars.txt`.
- New settings `desc` (per partner) and `smar` (AI tools). `desc.prompt` holds your own writing instruction for the AI.

### 0.3.1
- Empty leftover records (no live post, no brand or model) are no longer counted as products.

### 0.3.0
- `only_list`: show only the Zalo groups (by group id) or brands you list.
- `drop`: leave out every product with no listed value.
- The practice run warns when a listed group id matches no group.
- The sorting now runs on its own every 4 minutes, after the products update.

### 0.2.0
- Each partner can sort one shared product pool with their own categories (a settings file per partner).
- New settings `pool_iden` and `pool_fold`.
- `--part` no longer changes where products come from.
- A removed category is hidden at once.

### 0.1.0
### Added
- First version (0.1.0): sorts products into categories by rules, with `stat`, `runz`, `list`, `show` and `chek`.
