# CONFIG
Settings live in `aa-conf-main.json` in the app folder. A missing key uses its default. An unknown key stops the run (exit 2). Pass another file with `--conf`.

## Settings
| Name | Does | Default | Allowed |
|---|---|---|---|
| `data_dirz_wind` | data folder on Windows | `E:\.zz-base-home-tena\as-apps\mk-mark\hr-prof-hour` | any path |
| `data_dirz_unix` | data folder on Linux and macOS | `~/.zz-base-home-tena/as-apps/mk-mark/hr-prof-hour` | any path |
| `secr_loca_main` | folder with `oauth.json` | `~/.zz-base-home-secr/as-apps/mk-mark/hr-prof-hour` | any path |
| `vend_pick_main` | where changes go | `outb` | `outb` (files) or `gbpz` (Google) |
| `gbpz_apiz_urlz` | Google API address | `https://mybusinessbusinessinformation.googleapis.com` | URL |
| `gbpz_toke_urlz` | Google token address | `https://oauth2.googleapis.com/token` | URL |
| `loca_list` | your places | empty | list of `{keyz, loca}`; `loca` is `locations/` and digits |
| `hour_file_namz` | hours file name | `hours.json` | a file name |
| `ledg_file_namz` | change log name | `ledger.ndj` | a file name |
| `outb_dire_namz` | folder for saved changes | `outb` | a folder name |
| `zone_offs_mins` | your time zone, minutes from UTC (decides what "today" is) | 420 | -840 to 840 |
| `writ_dayz_maxz` | write attempts per place per day (0 = none allowed) | 6 | 0 and up |
| `writ_wekz_maxz` | write attempts per place per week (0 = none allowed) | 14 | 0 and up |
| `slot_dayz_maxz` | open time slots per day | 3 | 1 to 10 |
| `spec_rows_maxz` | special-day rows per place | 100 | 1 to 500 |
| `spec_span_dayz_maxz` | longest special-day row, in days | 31 | 1 to 366 |
| `spec_ahed_dayz_maxz` | how far ahead a special day may start, in days | 730 | 1 to 1100 |
| `attr_rows_maxz` | attribute rows per place | 100 | 1 to 500 |
| `spec_drop_extra` | remove special days from Google that are not in your file | false | true or false |
| `time_secs` | wait for Google, seconds | 30 | 1 to 600 |
| `list_rows_dflt` | rows shown by `ledg` | 20 | 1 and up |

## Hours file (`hours.json`)
| Field | Does |
|---|---|
| `loca` | a `keyz` from `loca_list` |
| `week` | `mon` to `sun`, all seven; `closed` or slots like `08:00-12:00,13:00-21:00` |
| `spec_list` | rows of `star`, `endz` (dates `YYYY-MM-DD`), `slot` (`closed` or `09:00-12:00`), `note` |
| `attr_list` | rows of `name` (the Google attribute id) and `valu` (`true`, `false`, a word, or a list of words) |

A row must have at least one of `week`, `spec_list`, `attr_list`. A missing part is left alone on Google. An empty `spec_list` changes nothing unless `spec_drop_extra` is true.

## Commands
| Command | Does |
|---|---|
| `status` | health, no network |
| `hours` | check the hours file |
| `sync [--only key] [--live]` | compare with Google, write the difference |
| `ledg [--limit n]` | list changes |
| `sett <key> --as sent\|fail [--live]` | close a change with no clear answer |

Flags for all: `--json` (one JSON answer), `--conf file`. Preview only: `--now <milliseconds>` (not with `--live`).
Exit codes: 0 ok · 1 failed or unsure · 2 usage · 3 hours file has bad rows · 4 blocked.

## Files
| File | Where | What |
|---|---|---|
| `hours.json` | data folder | your hours (you write it) |
| `ledger.ndj` | data folder | every change, one line each; only grows |
| `outb/<place>-<part>.json` | data folder | saved changes in `outb` mode |
| `hrph.lock` | data folder | exists only while a run is going |
| `oauth.json` | secrets folder | Google sign-in; never shared |
