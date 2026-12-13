# CONFIG

## Program
- File: `aa-conf-main.json`, found beside the app (two folders up from the exe) or given with `--conf <file>`. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
- Run: `sn-send-ledg help`
- Output: results on screen; with `--live` also lines in `send-ledg.ndjson`.
- Built with: Zig 0.17.0, no extra parts.
- A key the app does not know stops it with exit code 2.

## Settings
| name | does | default | allowed |
|---|---|---|---|
| data_dirz_wind | folder for the ledger (Windows) | `E:\.zz-base-part\as-apps\ch-chat\sn-send-ledg` | any path |
| data_dirz_unix | folder for the ledger (Linux, macOS) | `~/.zz-base-part/as-apps/ch-chat/sn-send-ledg` | any path, `~` ok |
| text_byte_maxz | longest text, in bytes | 8000 | 1 to 20000 |
| ledg_byte_maxz | ledger size above which every send is refused | 268435456 | 4096 or more |
| cmdz_secs_maxz | seconds each guard or sender call may take | 30 | 1 to 600 |
| chan_list | the channels (rows below) | zalo_oa, messenger, email | at least 1, names unique |

## Channel row (`chan_list`)
| name | does | default | allowed |
|---|---|---|---|
| chan_name | channel name you pass in `--chan` | none | a-z, 0-9, `_`, up to 40 |
| kind_list | kinds this channel accepts | none | mesg, post (at least one) |
| cap_dayz | most sends per UTC day | 0 (= nothing is allowed) | 0 to 1000000 |
| gard_list | guard commands, each a list of words; all must exit 0 | consent + label guards | 1 to 16 commands |
| send_argv | the sender command (a list of words); empty = none | empty | up to 40 words |

In a command, the words after the first may hold `{cont}` `{chan}` `{purp}` `{kind}` `{text}`; they are replaced by the real values. The first word (the program) is never replaced. No shell is used: each word reaches the program as one argument.

Sender exit codes: 0 = sent · 1 or 2 = not sent (safe to retry) · anything else, a timeout or a crash = unsure (the key is frozen until `settl`).

## Input
`--text "<text>"` or `--file <path>` or `--file -`; ids and names on the command line (see HOW-TO).

## Output
Text on screen (or JSON with `--json`). The ledger gets a line per step of a live send.

## Files
| file | in | what |
|---|---|---|
| aa-conf-main.json | app folder | settings |
| send-ledg.ndjson | data folder | the ledger, one line per step, never rewritten |
| send.lock | data folder | exists only during a live run |
