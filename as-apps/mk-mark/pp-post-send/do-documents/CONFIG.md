# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). An unknown key stops the app.

## Program
| key | default | meaning |
|---|---|---|
| data_loca_wind / data_loca_unix | `E:\.zz-base-part` / `~/.zz-base-part` | data root on Windows / other OS |
| part_iden | (empty) | partner id (`pa_...`); copy it from the qp-post-queu config |
| part_fold | (empty) | partner folder `aNNN/bNNN/cNNN`; copy it from the qp-post-queu config |
| fbzz_exez_wind / fbzz_exez_unix | fb-face-webs exe in the repo / `fb-face-webs` | the Facebook tool that posts Marketplace listings |
| qpzz_exez_wind / qpzz_exez_unix | qp-post-queu exe in the repo / `qp-post-queu` | the publish queue tool, told each result |
| pmzz_exez_wind / pmzz_exez_unix | pm-prod-mast exe in the repo / `pm-prod-mast` | the product master tool, told `live` after a product is posted |
| tool_secs | 900 | longest wait for one tool run, seconds (10-3600) |
| list_maxz | 50 | rows `list` shows by default, and plan lines `runz` prints (1-1000) |
| phot_chan | `fbmp` | the px-imag-batc preset (4 lowercase letters) whose JPEG replaces a JPEG XL photo; the JPEG tree is read from the px-imag-batc data folder of the niche |

## Settings
| key | default | meaning |
|---|---|---|
| nich_list | `["cars"]` | niches it posts for (lowercase letters and digits) |
| run_maxz | 1 | posts per live run (1-20) |
| rest_mins | 60 | after the channel tool says blocked (quiet hours, daily cap, login), it is not called again for this long (0-1440; 0 = every run) |
| utcz_mins | 420 | local time in minutes from UTC (times shown) |

## Files
Read only: `<partner folder>/mk-mark/qp-post-queu/data/qp-post-queu-<nich>.db`, `<partner folder>/op-oper/pm-prod-mast/data/pm-prod-mast-<nich>.db` and its photo files. Written: `<partner folder>/mk-mark/pp-post-send/data/pp-post-send-<nich>.db` + `run-send.lock` while a live run is active.
