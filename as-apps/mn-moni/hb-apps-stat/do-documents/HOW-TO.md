# How to use hb-apps-stat
Every command below works the same on Windows, Linux and macOS.

## Check everything
```
hb-apps-stat runz
hb-apps-stat runz --live
```
The first line checks and prints the reds without saving. The second saves the board and one event for each change.

## Read the board
```
hb-apps-stat list
hb-apps-stat list --stat redz
hb-apps-stat show puls-04mi
```
Reds come first. `show` prints one app or job with its last changes.

## What red means
- app: its status command did not run, did not exit 0, printed no JSON, or said `"ok": false`.
- job: no log yet, an unreadable last line, the last run failed, or it ran longer ago than `stal_mins`.

## Add an app or a job
Add it to `appz_list` or `jobz_list` in `aa-conf-main.json` (see CONFIG.md). A name you remove shows as gone once.

## Exit codes
0 ok (reds are not a failure) · 1 failed · 2 usage or name not found · 4 blocked (another run, unknown board DB).
