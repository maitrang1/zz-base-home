# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). An unknown key stops the app. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

## Program
| key | default | meaning |
|---|---|---|
| data_dirz_wind / data_dirz_unix | `E:\.zz-base-part\as-apps\mn-moni\hb-apps-stat` / `~/.zz-base-part/as-apps/mn-moni/hb-apps-stat` | board DB folder on Windows / other OS |
| repo_wind / repo_unix | `E:\zz-base-home` / `~/zz-base-home` | repo root (app exes are found under it) |
| hub_logz_wind / hub_logz_unix | `E:\.zz-base-part\ac-auto-task\task-log` / `~/.zz-base-part/ac-auto-task/task-log` | the scheduler's log folder |
| list_maxz | 100 | rows `list` shows by default (1-1000) |

## Settings
| key | default | meaning |
|---|---|---|
| utcz_mins | 420 | local time in minutes from UTC (log lines are local time) |
| tool_secs | 30 | timeout per app check (5-600) |

## Apps
`appz_list.<name>` (lowercase letters, digits, `-`): `path` = the app folder from the repo root (exe = `<path>/zig-out/bin/<last part>`), `argz` = its read-only status command (default `["stat", "--json"]`, 1-10 words, never `--live`).

## Jobs
`jobz_list.<id>` = a hub job or chain step id: `stal_mins` (default 60, 1-100000) = red when the last run is older.

## Files
`<data folder>/hb-apps-stat.db` + `run-stat.lock` while a live run is active.
