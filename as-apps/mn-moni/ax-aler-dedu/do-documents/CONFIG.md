# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). An unknown key stops the app. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

## Program
| key | default | meaning |
|---|---|---|
| data_dirz_wind / data_dirz_unix | `E:\.zz-base-part\as-apps\mn-moni\ax-aler-dedu` / `~/.zz-base-part/as-apps/mn-moni/ax-aler-dedu` | our DB folder on Windows / other OS |
| hb_dbzz_wind / hb_dbzz_unix | the hb-apps-stat DB | the health board DB (read-only) |
| list_maxz | 50 | incidents `list` shows by default (1-1000) |

## Settings
| key | default | meaning |
|---|---|---|
| utcz_mins | 420 | local time in minutes from UTC |
| dbnc_mins | 10 | minutes a red must last before its alert is ready (0-1440) |
| esca_mins | 120 | still red this long = one reminder (0 = never) |
| quie_from / quie_toto | 22 / 7 | quiet hours, local (equal = none); alerts wait for the end |

## Files
`<data folder>/ax-aler-dedu.db` + `run-aler.lock` while a live run is active.
