# CONFIG

## Program
| What | Value |
|---|---|
| File | `lv-plan-shee.exe` (Windows) · `lv-plan-shee` (Linux, macOS) |
| Run | `lv-plan-shee <command> [flags]` · `lv-plan-shee help` |
| Output | Text on screen, or one JSON document with `--json` |
| Built with | Zig 0.17.0 and SQLite 3.54.1 |

## Settings
File `aa-conf-main.json`, next to the program or two folders up. Use `--conf <file>` to pick another. An unknown name stops the program. A missing name uses the default below. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

| Name | Default | What it does |
|---|---|---|
| `data_dirz_wind` | `E:\.zz-base-part\as-apps\mk-mark\lv-plan-shee` | Data folder on Windows |
| `data_dirz_unix` | `~/.zz-base-part/as-apps/mk-mark/lv-plan-shee` | Data folder on Linux and macOS |
| `busy_msec` | 5000 | How long to wait for a busy database (100-600000) |
| `sqli_sync_mode` | FULL | Database safety level (FULL is safest) |
| `impo_batc_rows` | 1000 | Rows saved per step during a file load |
| `impo_rows_maxz` | 2000000 | Most rows one file may have |
| `impo_errs_maxz` | 10000 | Most refused rows kept in the errors file |
| `impo_file_maxz` | 536870912 | Biggest file in bytes |
| `text_byte_maxz` | 4096 | Longest note or script in bytes |
| `list_rows_dflt` | 50 | Rows `list` shows when you give no `--limit` |
| `list_rows_maxz` | 1000 | Most rows `list` may show |
| `chan_list` | tkvn spvn lzvn fbmp site | Allowed channels (lowercase) |
| `host_maxz` | 32 | Longest host name (4-64) |
| `skuz_maxz` | 40 | Longest sku (8-64) |
| `titl_maxz` | 255 | Longest session title in bytes (16-1024) |
| `pins_maxz` | 200 | Highest pin order (1-1000) |
| `remi_list` | 60 10 | Reminder leads in minutes before the start (0-6 numbers, 1-1440 each) |
| `dura_minz` | 5 | Shortest session in minutes |
| `dura_maxz` | 360 | Longest session in minutes |
| `hori_days` | 60 | How many days ahead a session may start |
| `outb_dirz` | outbox | Outbox folder inside the data folder |
| `outb_evnt_maxz` | 1000 | Most events per outbox file |

## Data folder
`plan.db` (sessions, pins, receipts, events) · `plan.lock` (a run in progress) · `outbox/` (event files) · `impo-<id>.errs.txt`, `pins-<id>.errs.txt` and `trak-<id>.errs.txt` (refused rows). Back up the whole folder. Never edit `plan.db` by hand.
