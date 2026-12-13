# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). An unknown key stops the app. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

## Program
| key | default | meaning |
|---|---|---|
| data_dirz_wind / data_dirz_unix | `E:\.zz-base-part\as-apps\da-data\rv-reti-poli` / `~/.zz-base-part/as-apps/da-data/rv-reti-poli` | move log folder on Windows / other OS |
| tena_root_wind / tena_root_unix | `E:\.zz-base-part` / `~/.zz-base-part` | the data root every rule folder is under |
| trsh_dirz_wind / trsh_dirz_unix | `E:\zz-base-home\zz-dele-auto` / `~/zz-base-home/zz-dele-auto` | the one trash; must end in `zz-dele-auto` and exist |
| list_maxz | 100 | rows `list` shows by default (1-1000) |

## Settings
| key | default | meaning |
|---|---|---|
| utcz_mins | 420 | local time in minutes from UTC (clash names, times shown) |

## Rules
`rule_list.<name>` (lowercase letters, digits, `-`), empty by default = nothing moves:
| key | default | meaning |
|---|---|---|
| fold | (required) | folder under the data root, `/` between parts, e.g. `pn-part-data/a000/b000/c000/<partner>/APPs-zzOWN.com/op-oper/mb-medi-bund/media` |
| patt | `*` | file name pattern, at most one `*` (e.g. `*.jpg`, `log-*`) |
| days | (required) | moves files last changed more than this many days ago (1-36500) |
| recu | true | also look in sub-folders |
| maxz | 500 | most files moved per run (1-100000); the rest wait for the next run |

Never moved, whatever the rule: `*.db *.db-wal *.db-shm *.db-journal *.sqlite *.sqlite3 *.lock`, symlinks, `.git` and `zz-dele-auto` folders.

## Files
`<data folder>/rv-reti-poli.db` + `run-reti.lock` while a live run is active. Moved files: `<trash>/<data root folder name>/<fold>/<path>`.
