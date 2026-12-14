# UPDATE

## 2026-12-14 (0.7.0)
- New: `--pool pa_..:aNNN/bNNN/cNNN` (repeatable) adds partners to `part_list` for this run; partners are only added, never left out.

## 2026-12-10 (0.6.0)
- Added: field `same_list` on `base` sheets: which of `fuel_type`, `gear_type`, `engn_size` are the same on every version of that model year. Set by `spec load` only; the AI step never fills it.
- Changed: the car template has 59 fields. Run `tmpl --nich cars --live` once.

## 2026-12-10 (0.5.0)
- Fixed: a sheet that holds only a trim name is refused (`spec load`) or counted as a failed try (`spec find`), so the car is asked again.

## 2026-12-10 (0.4.0)
- Fixed: an AI tool that gives no answer no longer uses up a car's tries. The run stops and `spec find` exits 1, so the hub shows it.
- Fixed: `spec sync` hides a product link whose group now means another car (nothing is deleted). The line shows `links ... gone N`.
- Changed: a `fall` link also puts the exact `base` sheet on the miss list, and moves to it once found.
- Changed: the database is upgraded on the first real run (`--live`). Rebuild pm-prod-mast (0.3.1) too.

## 2026-12-09 (0.3.1)
- Fixed: `spec sync` now closes an open miss that no current dd-dupe-find group needs (for example `mazda|cung` after the upstream text fix). The sync line shows `gone N`. Skipped while a partner database is missing.

## 2026-12-08 (0.3.0)
- Added: spec sheets, one per car variant (brand + model + trim + year), in the niche database. `spec load <file.json>` reads sheets from a JSON file (the 174 old sheets map as is: old KEYs and words become field names and codes). `spec show` and `spec list` print them.
- Added: `spec sync` links each partner's dd-dupe-find product group to a sheet. No sheet for that trim: the same brand, model and year is used and marked `fall`. None at all: the variant goes on the miss list (`spec miss`).
- Added: `spec find` asks the AI tool (Claude Code with web search, then llama.cpp) for missing sheets. It is off until `spec_call.enab` is true, with daily and per-run caps. Every answer is checked: same car, 1+ web link, every field and value allowed. A failed answer stays on the miss list with the reason.
- Added: `tmpl --live` saves the template version. Writes are practice runs unless `--live`. One run at a time (`run-writ.lock`).
- Added: settings `part_list`, `spec_call`, and per niche `spec_fild`, `bran_alia`, `modl_alia`. `chek` also checks the sheets. `stat` shows sheet, link and miss counts.
- Added: `spec_call.try_maxz` (default 3): `spec find` skips a miss after that many failed tries and counts it as `skipped after max tries`.
- Added: when `bran_alia` / `modl_alia` rename an open miss's key (a typo in dd-dupe-find), `spec find` closes that miss with no AI call and counts it as `closed by alias`; `spec sync` opens the new key if it has no sheet.
- Never set here: the market price `pric_mark` (pm-prod-mast owns it). The copied old cars stay untouched.

## 2026-12-08 (0.2.0)
- Removed: the `impo-old` command, its `--live` and `--dry-run` flags, and the settings `impo_path_swap`, `impo_blok`, `impo_null`, `phot_fild`, `covr_fild`. The one-time copy is done. A settings file that still has these keys stops the app (exit 2), so remove them.
- Kept: the 431 copied cars and their values, untouched. Each field's `oldk` and `oldv` stay as a record of the copy.
- Changed: every command now only reads the database.

## 2026-12-08 (0.1.0)
- Added: the product template for cars (58 fields, two-word names) in the settings, saved in the niche database with a version number. `tmpl` prints it.
- Added: `impo-old` copies the old zalo-app car files once. It keeps public fields only and turns old words into short codes. It leaves unknown values empty and counts them. It drops lines with a phone, link, plate or VIN, keeps photo fingerprints, and makes one item per car. Practice run unless `--live`.
- Fixed: an old file with no public value is kept but marked gone and counted as `empty` (9 old cars), so `chek` no longer reports them.
- Fixed: placeholder words like `Unknown` or `N/A` (`impo_null` in the settings) are no longer copied as values.
- Fixed: the old file path is saved with `/` only, so a rerun with `\` in the folder no longer marks every item as changed.
- Added: `chek` recounts the database (exit 3 on a gap). `show` prints one item, and `stat` prints the settings and counts.
