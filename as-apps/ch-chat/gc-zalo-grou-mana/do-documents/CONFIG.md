# CONFIG

## Program
- File: `gc-zalo-grou-mana` (`gc-zalo-grou-mana.exe` on Windows)
- Run: `gc-zalo-grou-mana <command> [flags]` · `gc-zalo-grou-mana help`
- Output: text on screen, or one JSON document with `--json`. Exit 0 ok · 1 an act failed · 2 wrong use, bad input, no group or item, wrong state · 4 blocked (post id reused, lock, a tool said blocked).
- `relay` exits in the send path's terms: 0 sent · 1 not sent · 2 wrong use · 3 unsure.
- Built with: Zig 0.17.0 and SQLite (built in).

## Settings
Put `aa-conf-main.json` next to the exe (or pass `--conf <file>`). A missing file means the defaults below. An unknown name stops the program. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | Data folder on Windows | `E:\.zz-base-part\as-apps\ch-chat\gc-zalo-grou-mana` | any path, `~` ok |
| data_dirz_unix | Data folder on Linux and macOS | `~/.zz-base-part/as-apps/ch-chat/gc-zalo-grou-mana` | any path, `~` ok |
| busy_msec | How long to wait for a busy file | 5000 | 100-600000 |
| sqli_sync_dire | How hard the file is flushed | FULL | NORMAL, FULL, EXTRA |
| idzz_byte_maxz | Group and post id length, in bytes | 48 | 8-60 |
| name_byte_maxz | Group name length, in bytes | 100 | 1-512 |
| whoz_byte_maxz | Member name or phone length, in bytes | 100 | 1-512 |
| text_byte_maxz | Post text length, in bytes | 3000 | 1-20000 |
| rule_byte_maxz | Rules text length, in bytes | 3000 | 1-20000 |
| list_rows_dflt | Rows `list` shows | 50 | 1 to list_rows_maxz |
| list_rows_maxz | Most rows `list --limit` allows | 1000 | 1 or more |
| outb_rows_maxz | Most rows `outb --limit` allows | 500 | 1 or more |
| keep_days_dflt | Days before `purg` blanks names and text | 90 | 1-3650 |
| when_days_maxz | How far ahead a post may be set | 366 | 1-3650 |
| tzon_mins | Your time zone, minutes from UTC | 420 (Vietnam) | -720 to 840 |
| hour_open | First hour acts may run (local) | 8 | 0-23 |
| hour_shut | Hour acts stop (local) | 21 | above hour_open, up to 24 |
| post_cap_dayz | Posts per group per day | 2 | 1-50 |
| post_gapz_mins | Minutes between posts in one group | 120 | 0-1440 |
| memb_cap_dayz | Member changes per Zalo account per day (tries count) | 20 | 1-500 |
| push_limt_dflt | Acts per `push` | 5 | 1-100 |
| tryz_maxz | Failed tries before giving up | 3 | 1-20 |
| runz_secs_maxz | Seconds a tool may run before it counts as failed | 600 | 5-3600 |
| acct_dflt | Zalo account id for new groups | main | a-z, 0-9, `-`, 1-16 |
| rule_pinz_enab | Pin the rules after posting them | true | true, false |
| pinz_text_maxz | Bytes of the rules start used to find the message to pin | 40 | 8-200 |
| send_exec | Program for posts and rules | sn-send-ledg | a program name or path |
| send_argz | Its arguments; must hold `{idem}` | `send --idem {idem} --chan zalo_grou --cont {gid} --purp grou --kind post --file - --live` | 1-40 words |
| zalo_exec | Program for members, pins and `relay` | za-zalo-webs | a program name or path |
| addm_argz | Add a member; must hold `{name}` `{who}` | `run addmember {name} {who} --acct {acct} --live --force` | 1-40 words |
| delm_argz | Remove a member; must hold `{name}` `{who}` | `run delmember {name} {who} --acct {acct} --live --force` | 1-40 words |
| depu_argz | Make a deputy; must hold `{name}` `{who}` | `run deputy {name} {who} --acct {acct} --live --force` | 1-40 words |
| pinm_argz | Pin the rules; must hold `{name}` `{text}` | `run pinmsg {name} {text} --acct {acct} --live` | 1-40 words |
| rely_argz | `relay`'s send; must hold `{name}` `{text}` | `run send {name} {text} --acct {acct} --live --force` | 1-40 words |

## Slots in tool arguments
A slot is a whole word: `{idem}` the send key (`gc-<pid>` or `gc-rule-<gid>-<version>`) · `{gid}` group id · `{name}` group name · `{who}` member · `{text}` post or pin text · `{acct}` Zalo account. Any other `{...}` word stops the program. If `send_argz` has no `{text}`, the text goes on the tool's stdin.

## Data files
In the data folder: `grou.db` (+ `-wal`, `-shm`), `grou.lock`, `push.lock`. Back up `grou.db` with the app stopped.
