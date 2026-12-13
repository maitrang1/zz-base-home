# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). An unknown key stops the app. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

## Program
| key | default | meaning |
|---|---|---|
| data_dirz_wind / data_dirz_unix | `E:\.zz-base-part\as-apps\da-data\db-data-back` / `~/.zz-base-part/as-apps/da-data/db-data-back` | log folder on Windows / other OS (never scanned) |
| tena_root_wind / tena_root_unix | `E:\.zz-base-part` / `~/.zz-base-part` | the data root searched for databases |
| back_dirz_wind / back_dirz_unix | `E:\.zz-base-part\as-apps\da-data\db-data-back\back` / `~/.zz-base-part/as-apps/da-data/db-data-back/back` | where the daily sets go (never scanned) |
| trsh_dirz_wind / trsh_dirz_unix | `E:\zz-base-home\zz-dele-auto` / `~/zz-base-home/zz-dele-auto` | the one trash; must end in `zz-dele-auto` and exist |
| list_maxz | 100 | rows `list` shows by default (1-1000) |

## Settings
| key | default | meaning |
|---|---|---|
| keep_sets | 7 | daily sets kept; older ones move to the trash (1-365) |
| skip_list | `prof bkup .git .zig-cache zig-cache zig-out zz-dele-auto node_modules` | folder names never searched (any case; names only, no `/`) |
| size_maxz_mb | 4096 | databases bigger than this are skipped (1-1048576) |
| utcz_mins | 420 | local time in minutes from UTC (set names, times shown) |

## Files
`<data folder>/db-data-back.db` + `run-back.lock` while a live run is active. Copies: `<backups>/<yyMMdd>/<path under the data root>`. Old sets: `<trash>/<data root folder name>/<backup path>/<yyMMdd>`.
