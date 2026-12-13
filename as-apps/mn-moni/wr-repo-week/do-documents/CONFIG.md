# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). An unknown key stops the app. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

## Program
| key | default | meaning |
|---|---|---|
| data_loca_wind / data_loca_unix | `E:\.zz-base-part` / `~/.zz-base-part` | data root on Windows / other OS |
| part_iden | (empty) | partner id (`pa_...`); copy it from the pq-prod-queu config |
| part_fold | (empty) | partner folder `aNNN/bNNN/cNNN`; copy it from the pq-prod-queu config |
| fbzz_acct_wind / fbzz_acct_unix | `E:\.zz-base-part\as-apps\ch-chat\fb-face-webs\acct` / `~/.zz-base-part/as-apps/ch-chat/fb-face-webs/acct` | the fb-face-webs accounts folder (one sub-folder per account) |
| list_maxz | 52 | weeks `list` shows by default (1-1000) |

## Settings
| key | default | meaning |
|---|---|---|
| nich_list | `["cars"]` | niches whose publish queue is reported (lowercase letters and digits) |
| utcz_mins | 420 | local time in minutes from UTC (week edges, dates shown) |

## Files
Read only: `<partner folder>/mk-mark/pq-prod-queu/data/pq-prod-queu-<nich>.db` and `<fb accounts folder>/<acct>/stat/fb-state.db`. Written: `<partner folder>/mn-moni/wr-repo-week/data/wr-repo-week.db` + `run-repo.lock` while a live run is active.
