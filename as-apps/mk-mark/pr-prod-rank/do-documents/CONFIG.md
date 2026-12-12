# CONFIG
File: `aa-conf-main.json`. An unknown key stops the app. Looked for in this order: `--conf <file>`, beside the app, then the app folder it was built from (so the installed command works from any folder).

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
| nich_list | `{"cars": {...}}` | niches it picks for (lowercase letters and digits), each with its own settings below; `{}` = cars with the defaults |
| slot_list | `[9, 13, 19]` | local hours a pick slot opens (0-23, ascending) |
| slot_maxz | 2 | picks per slot (1-20) |
| day_maxz | 6 | picks per day (1-100) |
| utcz_mins | 420 | local time in minutes from UTC (slots, days) |

## Per niche (inside `nich_list`)
| key | default | meaning |
|---|---|---|
| pric_maxz / fres_maxz / drop_maxz / phot_maxz | 40 / 30 / 15 / 15 | most points for price, freshness, price drop, photos (0-100) |
| fres_days | 30 | days a Marketplace post still earns freshness points (1-365) |
| pric_band | 20 | percent under market, or percent price drop, that earns all points (1-90) |
| drop_days | 30 | days a price drop keeps earning points (1-365) |
| medi_minz | 3 | fewest photos for a product to be picked (0-100) |
| drop_pcnt | 3 | pick a product again only after its price fell this percent (1-90) |
| redo_days | 7 | ... and this many days after its last pick (1-365) |
| redo_maxz | 3 | most picks of one product in all (1-20; 1 = never again) |
| same_maxz | 1 | picks of one brand and model per slot (0-20; 0 = no limit) |

## Files
Read only: `<partner folder>/mk-mark/pp-post-send/data/pp-post-send-<nich>.db` and `<partner folder>/op-oper/pm-prod-mast/data/pm-prod-mast-<nich>.db`. Written: `<partner folder>/mk-mark/pr-prod-rank/data/pr-prod-rank-<nich>.db` + `run-rank.lock` while a live run is active.
