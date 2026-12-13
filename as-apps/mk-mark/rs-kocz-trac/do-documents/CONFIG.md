# CONFIG

## Program
| | |
|---|---|
| File | `rs-kocz-trac.exe` (Windows) · `rs-kocz-trac` (Linux, macOS) |
| Run | `rs-kocz-trac <command> [flags]` · `rs-kocz-trac help` |
| Output | Text on screen, or one JSON document with `--json` |
| Built with | Zig 0.17.0 and SQLite 3.54.1 |

## Settings
File `aa-conf-main.json`, next to the program or two folders up. Use `--conf <file>` to pick another. An unknown name stops the program. A missing name uses the default below. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

| Name | Default | What it does |
|---|---|---|
| `data_dirz_wind` | `E:\.zz-base-part\as-apps\mk-mark\rs-kocz-trac` | Data folder on Windows |
| `data_dirz_unix` | `~/.zz-base-part/as-apps/mk-mark/rs-kocz-trac` | Data folder on Linux and macOS |
| `busy_msec` | 5000 | How long to wait for a busy database (100-600000) |
| `sqli_sync_mode` | FULL | Database safety level (NORMAL, FULL, EXTRA) |
| `impo_batc_rows` | 1000 | Rows saved per step during an import (1-100000) |
| `impo_rows_maxz` | 2000000 | Most rows one file may have |
| `impo_errs_maxz` | 10000 | Most refused rows kept in the errors file |
| `impo_file_maxz` | 536870912 | Biggest import file in bytes |
| `text_byte_maxz` | 4096 | Longest note in bytes (16-65536) |
| `list_rows_dflt` | 50 | Rows `list` shows when you give no `--limit` |
| `list_rows_maxz` | 1000 | Most rows `list` may show |
| `plat_list` | tiktok, facebook, instagram, youtube, xiaohongshu | Allowed platforms (lowercase words, up to 32) |
| `cost_maxz` | 1000000000000 | Biggest money amount in one row, in dong |
| `cntz_maxz` | 10000000000 | Biggest views, leads or orders in one row |
| `camp_rows_view` | 31 | How many latest days `view` shows |
| `outb_dirz` | outbox | Outbox folder name inside the data folder |
| `outb_evnt_maxz` | 1000 | Most events in one outbox file |

## Input
A CSV (first line = column names) or JSONL file. Columns: `plat hand camp day` (required) and `view lead ordr cost note` (optional). Day is `YYYY-MM-DD`.

## Output
Text lines, or JSON with `--json`. Events go to `outbox/rslt-<date>-<number>.ndj`, one JSON object per line.

## Files
In the data folder: `trac.db` (the numbers) · `trac.lock` (a live run) · `outbox/` · `impo-<id>.errs.txt` (refused rows of one import).
