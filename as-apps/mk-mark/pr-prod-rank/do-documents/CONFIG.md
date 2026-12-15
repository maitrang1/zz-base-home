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
| undr_cut | 35 | percent under market that earns no price points (1-90) |
| marg_maxz / marg_full | 20 / 20 | most margin points / triệu of margin (public price minus the seller's own price) that earns all of them |
| dem1_maxz / dem1_list | 20 / empty | points and models ("brand model", lower case) that sell fastest |
| dem2_maxz / dem2_list | 10 / empty | the same, second tier |
| rang_maxz / rang_lowz / rang_high | 10 / 300 / 700 | points when the public price (triệu) is inside |
| kmzz_maxz / kmzz_year | 15 / 15000 | most points for low km / the km a year a car is expected to have |
| year_maxz | 10 | points for this year's model, one less per year old |
| feat_each / feat_maxz / feat_list | 3 / 15 / empty | points per feature found in the post / most points / rows ("word" or "word\|other word") |
| slow_maxz / slow_list | 10 / empty | points taken off / rows ("brand model", "brand *" = any model, "x*" = starts with x) |
| mute_days / mute_maxz | 14 / 15 | days without a seller post / points taken off |
| redy_phot_minz | 3 | photos (0-50) a product needs to be flagged ready |
| redy_spec | false (cars: true) | also needs brand, model and year to be ready |
| redy_disk | false (cars: true) | count only photos still on disk (read from the mb-medi-bund DB), not the photos pm lists. No mb DB: pm count, and the run says so |

No score has a top limit: points add up and a score can be negative.

## Files
Read only: `<partner folder>/op-oper/pm-prod-mast/data/pm-prod-mast-<nich>.db`. Written: `<partner folder>/mk-mark/pr-prod-rank/data/pr-prod-rank-<nich>.db` + `run-rank.lock` while a live run is active.
