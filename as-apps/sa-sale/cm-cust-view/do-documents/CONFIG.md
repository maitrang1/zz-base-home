# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). An unknown key stops the app. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

## Program
| key | default | meaning |
|---|---|---|
| data_loca_wind / data_loca_unix | `E:\.zz-base-part` / `~/.zz-base-part` | data root on Windows / other OS |
| part_iden | (empty) | partner id, same as za-zalo-mess |
| part_fold | (empty) | partner folder `aNNN/bNNN/cNNN`, same as za-zalo-mess |
| dire_dbzz_wind / dire_dbzz_unix | `E:\.zz-base-part\as-apps\da-data\pn-part-dire\data.db` / `~/.zz-base-part/as-apps/da-data/pn-part-dire/data.db` | the partner directory DB (read-only) |
| list_maxz | 50 | rows `list` shows by default (1-1000) |

## Settings
| key | default | meaning |
|---|---|---|
| utcz_mins | 420 | local time in minutes from UTC (times shown) |

## Files
`<root>/pn-part-data/<part_fold>/<part_iden>/APPs-zzOWN.com/sa-sale/cm-cust-view/data/cm-cust-view.db` + `run-cust.lock` while a live run is active. Reads `.../ch-chat/za-zalo-mess/data/st-mess-rawz.db`.
