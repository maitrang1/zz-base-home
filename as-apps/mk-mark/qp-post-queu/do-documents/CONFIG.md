# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). An unknown key stops the app.

## Program
| key | default | meaning |
|---|---|---|
| data_loca_wind / data_loca_unix | `E:\.zz-base-part` / `~/.zz-base-part` | data root on Windows / other OS |
| part_iden / part_fold | empty | partner id and folder (copy from de-desc-gene) |
| list_maxz | 50 | rows `list` shows by default (1-1000) |

## Settings
| key | default | meaning |
|---|---|---|
| utcz_mins | 420 | your local time in minutes from UTC (420 = UTC+7) |
| tool_wind / tool_unix | see file | paths of `lwcc` (lw-clai-chec), `labe` (ai-labe-stam), `apqg` (ap-queu-gate) on Windows / other OS; a bare name = found on PATH |
| tool_secs | 60 | timeout per tool call (5-600) |
| askd_maxz | 10 | items waiting for your answer at once (1-1000) |

## Niche settings
`nich_list.<id>.chan_list.<chan>` (4 lowercase letters each, e.g. `cars` / `shor`). Only channels listed here are queued.
| key | default | meaning |
|---|---|---|
| labl_chan / labl_kind | `facebook` / `post` | channel and kind ai-labe-stam labels for |
| ap_kind | `publish` | ap-queu-gate kind of the ask |
| day_maxz | 6 | posts per local day (1-200) |
| hour_from / hour_toto | 8 / 21 | posting hours, local time |
| gap_mins | 60 | minutes between two posts (1-1440); a post later than this loses its slot and gets a new one |

## Files
Our DB: `<data root>/pn-part-data/<fold>/<part>/APPs-zzOWN.com/mk-mark/qp-post-queu/data/qp-post-queu-<id>.db` + `run-queu.lock` while a live run is active. Source (read-only): `.../dc-docs/de-desc-gene/data/de-desc-gene-<id>.db`.
