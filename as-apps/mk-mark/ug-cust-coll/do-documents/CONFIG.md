# CONFIG

## Program
| What | Value |
|---|---|
| File | `ug-cust-coll.exe` (Windows) · `ug-cust-coll` (Linux, macOS) |
| Run | `ug-cust-coll <command> [flags]` · `ug-cust-coll help` |
| Output | Text on screen, or one JSON document with `--json` |
| Built with | Zig 0.17.0 and SQLite 3.54.1 |

## Settings
File `aa-conf-main.json`, next to the program or two folders up. Use `--conf <file>` to pick another. An unknown name stops the program. A missing name uses the default below. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

| Name | Default | What it does |
|---|---|---|
| `data_dirz_wind` | `E:\.zz-base-part\as-apps\mk-mark\ug-cust-coll` | Data folder on Windows |
| `data_dirz_unix` | `~/.zz-base-part/as-apps/mk-mark/ug-cust-coll` | Data folder on Linux and macOS |
| `busy_msec` | 5000 | How long to wait for a busy database (100-600000) |
| `sqli_sync_mode` | FULL | Database safety level (FULL is safest) |
| `impo_batc_rows` | 1000 | Rows saved per step during a file load |
| `impo_rows_maxz` | 2000000 | Most rows one file may have |
| `impo_errs_maxz` | 10000 | Most refused rows kept in the errors file |
| `impo_file_maxz` | 536870912 | Biggest file in bytes |
| `text_byte_maxz` | 4096 | Longest note in bytes |
| `list_rows_dflt` | 50 | Rows `list` shows when you give no `--limit` |
| `list_rows_maxz` | 1000 | Most rows `list` may show |
| `chan_list` | zalo mess tkvn fbmp mail site | Allowed channels (lowercase) |
| `cont_maxz` | 40 | Longest contact id (8-64) |
| `camp_maxz` | 32 | Longest campaign name (4-64) |
| `path_maxz` | 512 | Longest asset path in bytes (16-4096) |
| `size_maxz` | 10737418240 | Biggest asset size in bytes |
| `expr_days_maxz` | 3650 | How far ahead a permission may end, in days (1-36500) |
| `scop_list` | web ads social store | Allowed use scopes (lowercase) |
| `outb_dirz` | outbox | Outbox folder inside the data folder |
| `outb_evnt_maxz` | 1000 | Most events per outbox file |

## Data folder
`ugcc.db` (requests, receipts, events) · `ugcc.lock` (a run in progress) · `outbox/` (event files) · `impo-<id>.errs.txt`, `cons-<id>.errs.txt`, `recv-<id>.errs.txt` and `trak-<id>.errs.txt` (refused rows). Back up the whole folder. Never edit `ugcc.db` by hand.
