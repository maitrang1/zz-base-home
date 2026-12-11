# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). An unknown key stops the app.

## Program
| key | default | meaning |
|---|---|---|
| data_loca_wind / data_loca_unix | `E:\.zz-base-part` / `~/.zz-base-part` | data root on Windows / other OS |
| part_iden | (empty) | partner id (`pa_...`); copy it from the mb-medi-bund config |
| part_fold | (empty) | partner folder `aNNN/bNNN/cNNN`; copy it from the mb-medi-bund config |
| list_maxz | 50 | rows `list` shows by default (1-1000) |

## Settings
| key | default | meaning |
|---|---|---|
| nich_list | `["cars"]` | niches it converts for (lowercase letters and digits) |
| pres_list | `["fbmp:2048:88", "zalo:1600:85", "site:1920:82"]` | channel presets `name:longest side:JPEG quality`: name 4 lowercase letters, side 320-8192 px, quality 40-100; photos are never enlarged |
| run_maxz | 40 | JPEG files made per live run (1-1000) |
| utcz_mins | 420 | local time in minutes from UTC (times shown) |

## Files
Read only: `<partner folder>/op-oper/mb-medi-bund/data/mb-medi-bund-<nich>.db` and `<partner folder>/op-oper/pm-prod-mast/data/pm-prod-mast-<nich>.db`, with the photos they list. Written: `<partner folder>/de-desi/px-imag-batc/data/<nich>/<preset>/<2 hex>/<hash>.jpg`, `px-imag-batc-<nich>.db`, and `run-conv.lock` while a live run is active.
