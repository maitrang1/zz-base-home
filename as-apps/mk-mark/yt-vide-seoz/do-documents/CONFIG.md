# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). An unknown key stops the app. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

## Program
| key | default | meaning |
|---|---|---|
| data_loca_wind / data_loca_unix | `E:\.zz-base-part` / `~/.zz-base-part` | data root on Windows / other OS |
| part_iden | (empty) | partner id (`pa_...`); copy it from the pr-prod-rank config |
| part_fold | (empty) | partner folder `aNNN/bNNN/cNNN`; copy it from the pr-prod-rank config |
| list_maxz | 50 | rows `list` shows by default (1-1000) |

## Settings
| key | default | meaning |
|---|---|---|
| nich_list | `["cars"]` | niches it writes for (lowercase letters and digits) |
| copy_chan | `long` | the pd-prod-desc channel that holds the video (Short) copy (4 lowercase letters; was `shor` before pd 0.2.0) |
| run_maxz | 6 | new texts per live run (1-100) |
| titl_maxz | 100 | title length incl. `#Shorts` (20-100) |
| desc_maxz | 5000 | description length (100-5000) |
| tags_maxz | 15 | tags per video (1-30) |
| tags_chrz | 450 | all tags together, characters (50-500) |
| base_tags | `["xe cũ", "mua bán xe cũ"]` | tags added to every video |
| shor_tag | true | add `#Shorts` to the title |
| cont_line | (empty) | a contact line under every description |
| cpsz_secs | 14 | characters read per second (chapter times, 5-40) |
| utcz_mins | 420 | local time in minutes from UTC (times shown) |

## Files
Read only: `<partner folder>/mk-mark/pr-prod-rank/data/pr-prod-rank-<nich>.db`, `<partner folder>/dc-docs/pd-prod-desc/data/pd-prod-desc-<nich>.db`, `<partner folder>/op-oper/pm-prod-mast/data/pm-prod-mast-<nich>.db`. Written: `<partner folder>/mk-mark/yt-vide-seoz/data/yt-vide-seoz-<nich>.db` + `run-seoz.lock` while a live run is active.
