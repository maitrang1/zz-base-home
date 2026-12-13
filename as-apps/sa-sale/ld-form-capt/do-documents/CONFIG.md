# ld-form-capt settings

## Program
| Item | Value |
|---|---|
| File | `zig-out\bin\ld-form-capt.exe` (Windows) or `zig-out/bin/ld-form-capt` |
| Run | `ld-form-capt <command> [flags]`; `ld-form-capt help` lists every command |
| Output | lines on screen; `--json` gives one JSON document with `ok`, `cmd`, `exit`, and `dry_run` for writes |
| Built with | Zig 0.17.0, SQLite (included) |

## Settings
The settings file is `aa-conf-main.json` beside the program (or one or two folders up), or the file you name with `--conf`. No file = the defaults below. An unknown name stops the program. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | Data folder on Windows | `E:\.zz-base-part\as-apps\sa-sale\ld-form-capt` | any folder |
| data_dirz_unix | Data folder on Linux and macOS | `~/.zz-base-part/as-apps/sa-sale/ld-form-capt` | any folder; `~` = your home |
| busy_msec | How long to wait for a busy database, in ms | 5000 | 100 to 600000 |
| sqli_sync_dire | How hard the database flushes to disk | FULL | NORMAL, FULL, EXTRA |
| phon_ctry_code | Country code for phones written without one | 84 | 1 to 3 digits, not starting with 0 |
| purp_list | Consent purposes you accept | mark, care, news | a list of lowercase words |
| name_byte_maxz | Longest name, in bytes | 120 | 1 to 1024 |
| word_byte_maxz | Longest consent text, in bytes | 500 | 1 to 4096 |
| tagz_byte_maxz | Longest source tag, in bytes | 80 | 1 to 512 |
| idzz_byte_maxz | Longest event id and chat id, in bytes | 128 | 1 to 512 |
| list_rows_dflt | Leads shown by `list` and `tags` | 50 | 1 up to the max below |
| list_rows_maxz | Most leads one `list` can show | 1000 | 1 or more |
| outb_rows_maxz | Most rows one `outb` can show | 500 | 1 or more |
| expo_rows_maxz | Most leads in one export file | 100000 | 1 to 10000000 |

## Input
- On the command line: `--evid`, `--src`, `--tag`, `--phon`, `--mail`, `--name`, `--cid`, `--purp`, `--word`, `--at`.
- Load files: `.jsonl`, one JSON object per line with `evid`, `src`, `tag`, `at` (time in ms) and `phon` or `mail`; `name`, `cid`, `purp`, `word` are optional. Up to 1 MiB per file.

## Output
- `capt`, `load`, `forg`, `expo`: one summary line. Exit 0 ok, 2 bad input, 3 refused or split (or lead not found), 4 blocked.
- `expo`: a `.jsonl` file the partner directory imports (`mail`, `full_name`, `phon`, `meta`).
- `outb`: one JSON line per event, with no name, phone or email.

## Files
In the data folder:
| File | Holds |
|---|---|
| lead.db (+ lead.db-wal, lead.db-shm) | every lead, every event and the outbox |
| lead.lock | present only while a saving run is active |
