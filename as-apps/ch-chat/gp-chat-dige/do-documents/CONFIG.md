# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). An unknown key stops the app. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

## Program
| key | default | meaning |
|---|---|---|
| data_loca_wind / data_loca_unix | `E:\.zz-base-part` / `~/.zz-base-part` | data root on Windows / other OS |
| part_iden | (empty) | partner id, same as za-zalo-mess |
| part_fold | (empty) | partner folder `aNNN/bNNN/cNNN`, same as za-zalo-mess |
| list_maxz | 30 | rows `list` shows by default (1-1000) |

## Settings
| key | default | meaning |
|---|---|---|
| utcz_mins | 420 | local time in minutes from UTC (days are local days) |
| busy_minz | 20 | a chat is BUSY with at least this many messages that day (1-100000) |
| grpz_only | true | digest groups only; false adds 1-1 chats |
| word_maxz | 10 | top words kept per chat (0-50) |
| ques_maxz | 5 | question lines kept per chat (0-50) |
| stop_list | Vietnamese filler words | words never counted (lowercase, up to 500) |

## AI
`ai_call`: `enab` (false) · `exec` ("claude") · `argz` (["-p"]) · `time_secs` (180, 5-3600) · `line_maxz` (300 text lines sent, 10-5000).

## Files
`<root>/pn-part-data/<part_fold>/<part_iden>/APPs-zzOWN.com/ch-chat/gp-chat-dige/data/gp-chat-dige.db` + `run-dige.lock` while a live run is active. Reads `.../ch-chat/za-zalo-mess/data/st-mess-rawz.db`.
