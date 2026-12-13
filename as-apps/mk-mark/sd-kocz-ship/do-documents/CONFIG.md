# CONFIG

## Program
| What | Value |
|---|---|
| File | `sd-kocz-ship.exe` (Windows) · `sd-kocz-ship` (Linux, macOS) |
| Run | `sd-kocz-ship <command> [flags]` · `sd-kocz-ship help` |
| Output | Text on screen, or one JSON document with `--json` |
| Built with | Zig 0.17.0 and SQLite 3.54.1 |

## Settings
File `aa-conf-main.json`, next to the program or two folders up. Use `--conf <file>` to pick another. An unknown name stops the program. A missing name uses the default below. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

| Name | Default | What it does |
|---|---|---|
| `data_dirz_wind` | `E:\.zz-base-part\as-apps\mk-mark\sd-kocz-ship` | Data folder on Windows |
| `data_dirz_unix` | `~/.zz-base-part/as-apps/mk-mark/sd-kocz-ship` | Data folder on Linux and macOS |
| `busy_msec` | 5000 | How long to wait for a busy database (100-600000) |
| `sqli_sync_mode` | FULL | Database safety level (FULL is safest) |
| `impo_batc_rows` | 1000 | Rows saved per step during an import |
| `impo_rows_maxz` | 2000000 | Most rows one file may have |
| `impo_errs_maxz` | 10000 | Most refused rows kept in the errors file |
| `impo_file_maxz` | 536870912 | Biggest import file in bytes |
| `text_byte_maxz` | 4096 | Longest text field in bytes |
| `list_rows_dflt` | 50 | Rows `list` shows when you give no `--limit` |
| `list_rows_maxz` | 1000 | Most rows `list` may show |
| `plat_list` | tiktok, facebook, instagram, youtube | Allowed platforms (lowercase, up to 32) |
| `carr_list` | ghn, ghtk, vtp, jnt, spx, best, hand, othr | Allowed carriers (lowercase, up to 32) |
| `cool_days` | 90 | Days before the same creator can get the same product again; 0 switches it off (max 3650) |
| `orde_dayz_maxz` | 50 | Most new orders per UTC day |
| `qtyz_maxz` | 5 | Most units in one order |
| `cost_maxz` | 500000 | Highest cost an order may carry |
| `late_pack_days` | 3 | Days in `pack` before an order counts as late |
| `late_ship_days` | 7 | Days in `ship` before an order counts as late |
| `outb_dirz` | outbox | Outbox folder inside the data folder |
| `outb_evnt_maxz` | 1000 | Most events per outbox file |

## Data folder
`ship.db` (the orders) · `ship.lock` (a run in progress) · `outbox/` (event files) · `ordr-<id>.errs.txt` and `trak-<id>.errs.txt` (refused rows). Back up the whole folder. Never edit `ship.db` by hand.
