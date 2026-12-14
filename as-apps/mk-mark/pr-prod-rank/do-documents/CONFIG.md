# CONFIG
File: `aa-conf-main.json`. An unknown key stops the app. Looked for in this order: `--conf <file>`, beside the app, then the app folder it was built from (so the installed command works from any folder). The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

## Program
| key | default | meaning |
|---|---|---|
| data_loca_wind / data_loca_unix | `E:\.zz-base-part` / `~/.zz-base-part` | data root on Windows / other OS |
| part_iden | (empty) | partner id (`pa_...`); copy it from the pm-prod-mast config |
| part_fold | (empty) | partner folder `aNNN/bNNN/cNNN`; copy it from the pm-prod-mast config |
| list_maxz | 50 | rows `runz` and `list` show (1-1000) |

`--pool pa_...:aNNN/bNNN/cNNN` replaces `part_iden` and `part_fold` for one run.

## Settings
| key | default | meaning |
|---|---|---|
| nich_list | `{"cars": {...}}` | niches it ranks (lowercase letters and digits), each with its own settings below; `{}` = cars with the defaults |
| utcz_mins | 420 | local time in minutes from UTC (times shown by `stat`) |

## Per niche (inside `nich_list`)
| key | default | meaning |
|---|---|---|
| pric_maxz / fres_maxz / drop_maxz / phot_maxz | 40 / 30 / 15 / 15 | most points for price, newness, price drop, photos (0-100) |
| fres_days | 30 | days since first seen that a product still earns newness points (1-365) |
| pric_band | 20 | percent under market, or percent price drop, that earns all points (1-90) |
| drop_days | 30 | days a price drop keeps earning points (1-365) |

## Files
Read only: `<partner folder>/op-oper/pm-prod-mast/data/pm-prod-mast-<nich>.db`. Written: `<partner folder>/mk-mark/pr-prod-rank/data/pr-prod-rank-<nich>.db` + `run-rank.lock` while a live run is active.
