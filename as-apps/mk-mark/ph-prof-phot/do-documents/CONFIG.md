# CONFIG
Settings live in `aa-conf-main.json` in the app folder. A missing key uses its default. An unknown key stops the run (exit 2). Pass another file with `--conf`.

## Settings
| Name | Does | Default | Allowed |
|---|---|---|---|
| `data_dirz_wind` | data folder on Windows | `E:\.zz-base-home-tena\as-apps\mk-mark\ph-prof-phot` | any path |
| `data_dirz_unix` | data folder on Linux and macOS | `~/.zz-base-home-tena/as-apps/mk-mark/ph-prof-phot` | any path |
| `secr_loca_main` | folder holding `oauth.json` | `~/.zz-base-home-secr/as-apps/mk-mark/ph-prof-phot` | any path |
| `vend_pick_main` | where an upload goes | `outb` | `outb` (files) or `gbpz` (Google) |
| `gbpz_apiz_urlz` | Google API address | `https://mybusiness.googleapis.com` | a URL |
| `gbpz_toke_urlz` | Google sign-in address | `https://oauth2.googleapis.com/token` | a URL |
| `loca_list` | your places | empty | list of `{keyz, acct, loca}` |
| `phot_file_namz` | photos file name | `photos.json` | a file name |
| `phot_dire_namz` | photos folder name | `photos` | a folder name, not the outbox |
| `ledg_file_namz` | upload record name | `ledger.ndj` | a file name |
| `outb_dire_namz` | outbox folder name | `outb` | a folder name |
| `zone_offs_mins` | your time zone, minutes from UTC | 420 | -840 to 840 |
| `uplo_dayz_maxz` | uploads per place per day | 2 | 0 (off) and up |
| `uplo_wekz_maxz` | uploads per place per 7 days | 5 | 0 (off) and up |
| `size_byte_minz` | smallest photo, bytes | 10240 | 10240 and up |
| `size_byte_maxz` | biggest photo, bytes | 5242880 | up to 5242880 |
| `dims_pixe_minz` | fewest pixels on a side | 250 | 250 to 10000 |
| `desc_byte_maxz` | longest caption, bytes | 300 | 1 to 1500 |
| `phot_rows_maxz` | rows in the photos file | 500 | 1 to 5000 |
| `fres_dayz_maxz` | days before a place counts as stale | 30 | 1 to 365 |
| `list_page_maxz` | Google pages read by `fresh` (100 photos each) | 10 | 1 to 100 |
| `time_secs` | wait for an answer, seconds | 60 | 1 to 600 |
| `list_rows_dflt` | rows shown by `ledg` | 20 | 1 and up |

## Photos file (`photos.json`)
| Field | Does |
|---|---|
| `phot_list[].idzz` | the photo's name for good: a-z 0-9 - _, up to 40 |
| `phot_list[].loca` | must match a `loca_list` key |
| `phot_list[].file` | path inside the photos folder (`food/pho.jpg`) |
| `phot_list[].cate` | COVER, PROFILE, LOGO, EXTERIOR, INTERIOR, PRODUCT, AT_WORK, FOOD_AND_DRINK, MENU, COMMON_AREA, ROOMS, TEAMS or ADDITIONAL (default) |
| `phot_list[].desc` | optional caption |
| `phot_list[].star` | optional first day, `YYYY-MM-DD` |
| `phot_list[].rank` | upload order, lower first (default 100) |

## Commands
| Command | Does |
|---|---|
| `status` | health, no network |
| `photos [--day D]` | check the photos file and every photo |
| `upload [--only idzz] [--live]` | upload due photos in order, within the caps |
| `fresh [--only loca]` | days since the newest photo per place |
| `ledg [--limit n]` | what was uploaded, pending or unsure |
| `sett <key> --as sent\|fail [--live]` | settle an upload with no clear answer |

Flags for all: `--json` (one JSON answer), `--conf file`. Preview only: `--day D`, `--now ms`.
Exit codes: 0 ok · 1 failed or unsure · 2 usage · 3 photos file bad, or a place is stale · 4 blocked (cap off, changed photo, lock, sign-in missing).

## Files
| File | Where | What |
|---|---|---|
| `photos.json` | data folder | your photo list (you write it) |
| `photos/` | data folder | your photos (you put them there; never changed) |
| `ledger.ndj` | data folder | every upload, one line each; only grows |
| `outb/<place>-<id>.jpg` + `.json` | data folder | photo copies and notes, outbox mode |
| `phph.lock` | data folder | exists only while a live run is going |
| `oauth.json` | secrets folder | your Google sign-in (you write it; never printed) |
