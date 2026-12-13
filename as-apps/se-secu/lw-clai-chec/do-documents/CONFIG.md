# CONFIG

## Program
- File: `aa-conf-main.json`, found beside the app (two folders up from the exe) or given with `--conf <file>`. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
- Run: `lw-clai-chec help`
- Output: the verdict on screen; with `--live` also one line in `clai-audi.ndjson`.
- Built with: Zig 0.17.0, no extra parts.
- A key the app does not know stops it with exit code 2.
- No file found: it warns on screen and uses the built-in lists below.

## Settings
| name | does | default | allowed |
|---|---|---|---|
| data_dirz_wind | folder for the log (Windows) | `E:\.zz-base-part\as-apps\se-secu\lw-clai-chec` | any path |
| data_dirz_unix | folder for the log (Linux, macOS) | `~/.zz-base-part/as-apps/se-secu/lw-clai-chec` | any path, `~` ok |
| text_byte_maxz | longest text accepted, in bytes | 65536 | 1 to 1048576 |
| audi_byte_maxz | log size before it moves to a new file | 52428800 | 4096 or more |
| banz_list | banned phrases (rows below) | 14 rows | at least 1, unique after folding (`cure` = `CURE`) |
| safz_list | safe phrases that clear a `flag` phrase inside them | 100% cotton · 100% polyester · 100% wool | each 1 to 80 bytes, unique, never equal to a banned phrase |

## Banned row (`banz_list`)
| name | does | default | allowed |
|---|---|---|---|
| word | the phrase to catch, accents optional | none | 1 to 80 bytes, must hold a letter, digit, `%` or `#` |
| sevz | level | none (required) | flag, bloc |
| note | why it is risky, shown with each hit | empty | up to 200 bytes |

Default `bloc`: cure · cures · cured · chữa khỏi · chữa dứt điểm · fda approved.
Default `flag`: #1 · number 1 · số 1 · 100%.
These lists are a first draft: check them against the advertising rules for your products.

## Input
`--text "<text>"`, `--file <path>`, or `--file -` (from another program). Text must be UTF-8.

## Output
Verdict on screen (or JSON with `--json`). Log lines only with `--live`.

## Files
| file | in | what |
|---|---|---|
| aa-conf-main.json | app folder | settings and lists |
| clai-audi.ndjson | data folder | log, one line per live check |
| clai-audi_<time>.ndjson | data folder | older log, moved aside when full |
| clai.lock | data folder | exists only during a live run |
