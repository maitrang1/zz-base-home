# CONFIG

## Program
- File: `sl-tick-time` (`sl-tick-time.exe` on Windows)
- Run: `sl-tick-time <command> [flags]` · `sl-tick-time help`
- Output: text on screen, or one JSON document with `--json`. Exit 0 ok · 1 failed · 2 wrong use · 3 finding (`wait`: a chat is past target) · 4 blocked.
- Built with: Zig 0.17.0 and SQLite (built in).

## Settings
Put `aa-conf-main.json` next to the exe (or pass `--conf <file>`). A missing file means the defaults below. An unknown name stops the program. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | Data folder on Windows | `E:\.zz-base-part\as-apps\ch-chat\sl-tick-time` | any path, `~` ok |
| data_dirz_unix | Data folder on Linux and macOS | `~/.zz-base-part/as-apps/ch-chat/sl-tick-time` | any path, `~` ok |
| busy_msec | How long to wait for a busy file | 5000 | 100-600000 |
| sqli_sync_dire | How hard the file is flushed | FULL | NORMAL, FULL, EXTRA |
| tzon_mins | Time zone used for open hours, minutes from UTC | 420 (UTC+7) | -720 to 840 |
| open_mins | Open time, minutes from local midnight | 480 (8:00) | 0 up to `clos_mins` |
| clos_mins | Close time, minutes from local midnight | 1260 (21:00) | above `open_mins`, up to 1440 |
| days_open | Open weekdays, 1=Mon .. 7=Sun, no repeats | 1234567 | 1-7 digits |
| msgr_targ_mins | Messenger reply target, minutes | 15 | 1-43200 |
| zalo_targ_mins | Zalo reply target, minutes | 15 | 1-43200 |
| site_targ_mins | Website reply target, minutes | 5 | 1-43200 |
| mail_targ_mins | Mail reply target, minutes | 240 | 1-43200 |
| warn_pcnt | Warn at this % of the target | 80 | 1-99 |
| esca_pcnt | Escalate at this % of the target | 200 | 101-10000 |
| bott_stop | A bot's reply stops the clock | true | true, false |
| span_days_maxz | Oldest days counted toward one wait's elapsed time | 400 | 1-3660 |
| idzz_byte_maxz | Event id and chat id, in bytes | 128 | 1-512 |
| load_rows_maxz | Most lines a `load` file may have | 100000 | 1-10000000 |
| load_byte_maxz | Largest `load` file, in bytes | 67108864 | 1-1073741824 |
| list_rows_dflt | Rows `wait` shows by default | 50 | 1 up to `list_rows_maxz` |
| list_rows_maxz | Most rows `wait` ever shows | 1000 | 1 and up |
| outb_rows_maxz | Most rows `outb` shows at once | 500 | 1 and up |
The 15-minute Messenger target matches Facebook's old "Very responsive" badge rule (seen in 2020-era help pages; unverified for 2026). All other targets are our own defaults — adjust them to match your own promise.

## Input
Flags: `--chan --cid --kind --who --evid --file --at --from --to --after --limit --conf --json --live --dry-run`. `--at <ms>` is the event's own time on `even`/`load`, and "pretend now" on `scan`/`wait`/`repo`. `--dry-run` with `--live` is refused.

## Output
`even`/`load` JSON: `evid chan cid kind who at_ms mode waiting_since_ms` (or `lines new repeat chats mode` for `load`). `scan` JSON: `waiting new_alerts warn breach escalate at_ms mode`, each alert `chan cid wait_ms elapsed_sec target_sec level`. `wait` JSON: a list of the same alert shape. `outb` JSON: `seqz chan cid wait_ms level elapsed_sec target_sec alerted_ms`, wrapped as `items`/`next` with `--json`. `repo` JSON: `from_ms to_ms at_ms chans total`, each channel `chan waits answered closed open on_time late pct_on_time avg_sec p50_sec p90_sec target_sec`.

## Files
In the data folder: `tick.db` (events, wait state, alerts), `tick.db-wal` and `tick.db-shm` (temporary), `tick.lock` (one write at a time).

## Hub job
A chain `puls-01mi` (every minute) runs id `tick-scan` (`sl-tick-time scan --live`) via `ac-auto-task`, shipped with `on:false` in `aa-auto-task-wi01.json`. Turn it on only after you have set `tzon_mins`, `open_mins`/`clos_mins`/`days_open` and the targets for your shop.
