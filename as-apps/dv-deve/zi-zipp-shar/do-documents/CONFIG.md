# zi-zipp-shar settings and files

## Program
- File: `~/zz-base-home/as-apps/dv-deve/zi-zipp-shar/zig-out/bin/zi-zipp-shar` (Windows: `.exe`)
- Settings file: `aa-conf-main.json`, found next to the program, or one or two folders up. Use `--conf <file>` to pick another. A missing file means the defaults below. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
- Built with: Zig 0.17.0, no other parts.
- Exit codes: 0 ok · 1 failed · 2 wrong use or bad settings · 3 a secret was found · 4 another run is active.

## Commands
| Command | Does | Writes |
|---|---|---|
| `stat` | counts zips and staged folders | nothing |
| `stag <folder>` | copies a folder without junk | only with `--live` |
| `pack <folder>` | zips a folder | only with `--live` |
| `list <zip>` | prints the zip contents | nothing |

Flags: `--live` · `--dry-run` (default) · `--json` (stat, list) · `--out <file>` (pack) · `--depth <1-16>` (list) · `--conf <file>` · `--help`.

## Settings
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | data folder on Windows | `E:\.zz-base-part\as-apps\dv-deve\zi-zipp-shar` | any path |
| data_dirz_unix | data folder on Linux and macOS | `~/.zz-base-part/as-apps/dv-deve/zi-zipp-shar` | any path, `~` allowed |
| skip_dirz | folder names never packed | .git .zig-cache zig-out node_modules .share_zip zz-dele-auto __pycache__ .venv .claude | names, no `/` |
| skip_nams | file names never packed | config.secrets.json .env Thumbs.db .DS_Store | names |
| skip_extz | extensions never packed | .log .bak .tmp .part .lock .swp | start with `.` |
| scan_wordz | words that start a secret check | secret token password passwd apikey api_key api-key private_key bearer | words |
| scan_fake | a value with one of these counts as a fake | your example sample xxxx fake change placeholder dummy < { | words |
| scan_minl | shortest value counted as a secret | 16 | 8 to 256 |
| scan_maxk | files over this many KB are not scanned | 1024 | 1 to 65536 |
| list_deep | default levels for `list` | 4 | 1 to 16 |
| file_maxm | biggest file, MB | 64 | 1 to 2048 |
| zipp_maxm | biggest zip, MB | 256 | 1 to 4000 |

## Files
| Path (inside the data folder) | What |
|---|---|
| `share-zip/<name>.zip` | the packed zip |
| `share-zip/stage/<name>/` | the staged copy |
| `zz-dele-auto/` | replaced zips and stage folders, never deleted |
| `run.lock` | present only while a run writes |

## Secret check
It reads text files up to `scan_maxk` KB. It flags a private key block, an AWS key id, a token that starts with `ghp_`, `github_pat_`, `xoxb-`, `sk-ant-` or `sk-`, and a secret word followed by a real-looking value (letters and digits, long enough, no fake word). It prints the file, line and rule, never the value. It helps; it does not prove a folder is clean.
