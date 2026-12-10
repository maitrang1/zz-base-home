# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). An unknown key stops the app.

## Program
| key | default | meaning |
|---|---|---|
| data_loca_wind / data_loca_unix | `E:\.zz-base-part` / `~/.zz-base-part` | data root on Windows / other OS |
| part_iden | (empty) | partner id (`pa_...`); copy it from the pp-post-send config |
| part_fold | (empty) | partner folder `aNNN/bNNN/cNNN`; copy it from the pp-post-send config |
| list_maxz | 50 | picks `list` shows by default (1-1000) |

## Settings
| key | default | meaning |
|---|---|---|
| nich_list | `["cars"]` | niches it picks for (lowercase letters and digits) |
| slot_list | `[9, 13, 19]` | local hours a pick slot opens (0-23, ascending) |
| slot_maxz | 2 | picks per slot (1-20) |
| day_maxz | 6 | picks per day (1-100) |
| fres_days | 30 | days a Marketplace post still earns freshness points (1-365) |
| pric_band | 20 | percent under market that earns the full price score (1-90) |
| utcz_mins | 420 | local time in minutes from UTC (slots, days) |

## Files
Read only: `<partner folder>/mk-mark/pp-post-send/data/pp-post-send-<nich>.db` and `<partner folder>/op-oper/pm-prod-mast/data/pm-prod-mast-<nich>.db`. Written: `<partner folder>/mk-mark/rf-prom-rank/data/rf-prom-rank-<nich>.db` + `run-rank.lock` while a live run is active.
