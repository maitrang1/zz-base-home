# CONFIG

## Program
- File: `aa-conf-main.json`, found beside the app (two folders up from the exe) or given with `--conf <file>`. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
- Run: `cn-cons-ledg help`
- Output: results on screen; with `--live` also one line in `cons-ledg.ndjson`.
- Built with: Zig 0.17.0, no extra parts.
- A key the app does not know stops it with exit code 2.

## Settings
| name | does | default | allowed |
|---|---|---|---|
| data_dirz_wind | folder for the ledger (Windows) | `E:\.zz-base-part\as-apps\se-secu\cn-cons-ledg` | any path |
| data_dirz_unix | folder for the ledger (Linux, macOS) | `~/.zz-base-part/as-apps/se-secu/cn-cons-ledg` | any path, `~` ok |
| word_byte_maxz | longest consent wording, in bytes | 1000 | 1 to 8000 |
| ledg_byte_maxz | ledger size above which every check says no | 268435456 | 4096 or more |
| expi_dayz | days an opt-in stays valid (0 = never expires) | 0 | 0 to 36500 |
| chan_list | channels you may record | zalo_oa, zalo_zns, zalo (personal chat), messenger, email, sms | at least 1; a-z, 0-9, `_`, up to 40; no repeats |
| purp_list | purposes you may record | mark, care, news | same rules |

## Input
Ids and names on the command line (see HOW-TO). The wording is plain UTF-8 text.

## Output
Text on screen (or JSON with `--json`). The ledger gets one line per live grant or revoke.

## Files
| file | in | what |
|---|---|---|
| aa-conf-main.json | app folder | settings |
| cons-ledg.ndjson | data folder | the ledger, one line per row, never rewritten |
| cons.lock | data folder | exists only during a live run |
