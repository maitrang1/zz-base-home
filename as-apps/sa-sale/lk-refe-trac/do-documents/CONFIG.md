# CONFIG

## Program
| What | Value |
|---|---|
| File | `lk-refe-trac.exe` (Windows) · `lk-refe-trac` (Linux, macOS) |
| Run | `lk-refe-trac <command> [flags]` · `lk-refe-trac help` |
| Output | Text on screen, or one JSON document with `--json` |
| Built with | Zig 0.17.0 and SQLite 3.54.1 |

## Settings
File `aa-conf-main.json`, next to the program or two folders up. Use `--conf <file>` to pick another. An unknown name stops the program. A missing name uses the default below. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

| Name | Default | What it does |
|---|---|---|
| `data_dirz_wind` | `E:\.zz-base-part\as-apps\sa-sale\lk-refe-trac` | Data folder on Windows |
| `data_dirz_unix` | `~/.zz-base-part/as-apps/sa-sale/lk-refe-trac` | Data folder on Linux and macOS |
| `busy_msec` | 5000 | How long to wait for a busy database (100-600000) |
| `sqli_sync_mode` | FULL | Database safety level (FULL is safest) |
| `impo_batc_rows` | 1000 | Rows saved per step during a file load |
| `impo_rows_maxz` | 2000000 | Most rows one file may have |
| `impo_errs_maxz` | 10000 | Most refused rows kept in the errors file |
| `impo_file_maxz` | 536870912 | Biggest file in bytes |
| `text_byte_maxz` | 4096 | Longest note in bytes |
| `list_rows_dflt` | 50 | Rows `list` shows when you give no `--limit` |
| `list_rows_maxz` | 1000 | Most rows `list` may show |
| `plat_list` | direct, site, zalo, facebook, shop | Allowed channels (lowercase, up to 32) |
| `amnt_maxz` | 1000000000 | Highest amount on one order row |
| `retr_grac_days` | 7 | Days after a retire that an order still matches the code (0-365) |
| `inbx_dirz_wind` | `E:\.zz-base-part\as-apps\sa-sale\gv-refe-code\outbox` | Folders `inbx` reads on Windows (list) |
| `inbx_dirz_unix` | `~/.zz-base-part/as-apps/sa-sale/gv-refe-code/outbox` | Folders `inbx` reads on Linux and macOS (list) |
| `outb_dirz` | outbox | Outbox folder inside the data folder |
| `outb_evnt_maxz` | 1000 | Most events per outbox file |

## Data folder
`trac.db` (codes and orders) · `trac.lock` (a run in progress) · `outbox/` (event files) · `*.errs.txt` (refused rows). Back up the whole folder. Never edit `trac.db` by hand.
