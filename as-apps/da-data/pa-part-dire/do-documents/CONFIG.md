# CONFIG

## Program
| | |
|---|---|
| File | `pa-part-dire.exe` (Windows) · `pa-part-dire` (Linux, macOS) |
| Run | `pa-part-dire <command> [flags]` · `pa-part-dire help` |
| Output | Text on screen, or one JSON document with `--json` |
| Built with | Zig 0.17.0 and SQLite 3.54.1 |

## Settings
File `aa-conf-main.json`, next to the program or two folders up. Use `--conf <file>` to pick another. An unknown name stops the program.
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | Data folder on Windows | `E:\.zz-base-home-tena\as-apps\da-data\pa-part-dire` | any path |
| data_dirz_unix | Data folder on Linux and macOS | `~/.zz-base-home-tena/as-apps/da-data/pa-part-dire` | any path, `~` ok |
| busy_msec | How long to wait for another run | 5000 | 100 to 600000 |
| sqli_sync_dire | How hard the partner list is saved | FULL | NORMAL, FULL, EXTRA |
| sqli_sync_file | How hard each partner file is saved | NORMAL | NORMAL, FULL, EXTRA |
| prov_enab | Make a private file for each new partner | true | true, false |
| impo_batc_rows | Rows saved together in an import | 1000 | 1 to 100000 |
| impo_rows_maxz | Most rows in one import | 2000000 | 1 and up |
| impo_errs_maxz | Most refused rows listed | 10000 | 1 and up |
| impo_file_maxz | Biggest import file, in bytes | 536870912 | 1 and up |
| meta_byte_maxz | Biggest extra-data text per partner | 8192 | 2 to 1048576 |
| name_byte_maxz | Longest name, in bytes | 200 | 1 to 4096 |
| keyz_retr_maxz | Tries to find a free internal number | 8 | 1 to 100 |
| list_rows_dflt | Partners shown by `list` | 50 | 1 up to the max below |
| list_rows_maxz | Most partners per `list` | 1000 | 1 and up |

## Input
- Email, name, host and `meta` (a small JSON object) on the command line.
- Import files: `.csv` (header row with `email`, and optionally `name`, `meta`, `host`) or `.jsonl` (one JSON object per line with the same names). One row per line.

## Output
Lines on screen. With `--json`: one document with `ok`, `cmd`, `exit`, and for writes `dry_run`. A refusal adds `code` and `msg`.

## Files
In the data folder:
| File | What it is |
|---|---|
| `dire.db` | The partner list and the history |
| `users/<2 letters>/<id>.db` | One private file per partner |
| `part.lock` | Present while a write runs |
| `import-<id>.ckpt` | Where a saved import stopped |
| `import-<id>.errs.txt` | Rows the last import refused |
