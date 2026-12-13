# pl-chat-link settings

## Program
| Item | Value |
|---|---|
| File | `zig-out\bin\pl-chat-link.exe` (Windows) or `zig-out/bin/pl-chat-link` |
| Run | `pl-chat-link <command> [flags]`; `pl-chat-link help` lists every command |
| Output | lines on screen; `--json` gives one JSON document with `ok`, `cmd`, `exit`, and `dry_run` for writes |
| Built with | Zig 0.17.0, SQLite (included) |

## Settings
The settings file is `aa-conf-main.json` beside the program (or one or two folders up), or the file you name with `--conf`. No file = the defaults below. An unknown name stops the program. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | Data folder on Windows | `E:\.zz-base-part\as-apps\op-oper\pl-chat-link` | any folder |
| data_dirz_unix | Data folder on Linux and macOS | `~/.zz-base-part/as-apps/op-oper/pl-chat-link` | any folder; `~` = your home |
| busy_msec | How long to wait for a busy database, in ms | 5000 | 100 to 600000 |
| sqli_sync_dire | How hard the database flushes to disk | FULL | NORMAL, FULL, EXTRA |
| link_host_list | Sites a pay link may point at | `pay.payos.vn` | 1 to 16 lowercase site names |
| amnt_minz | Smallest amount, whole VND | 1000 | 1 or more |
| amnt_maxz | Largest amount, whole VND | 500000000 | up to 9007199254740991 |
| amnt_unit | Unit after amounts in messages | đ | up to 8 bytes, may be empty |
| desc_byte_maxz | Longest description | 25 | 1 to 255 |
| idzz_byte_maxz | Longest event id, order ref and chat id, in bytes | 128 | 1 to 512 |
| text_link_tmpl | Message with the pay link | `Link thanh toán đơn {order} ({amount}): {url}` | must hold `{url}` |
| text_paid_tmpl | Message after payment | `Đã nhận {amount} cho đơn {order}. Cảm ơn bạn!` | any one-line text |
| text_canc_tmpl | Message after a cancel | `Link thanh toán đơn {order} đã được hủy.` | any one-line text |
| text_expd_tmpl | Message after expiry | `Link thanh toán đơn {order} đã hết hạn. Nhắn shop để nhận link mới.` | any one-line text |
| list_rows_dflt | Orders shown by `list` | 50 | 1 up to the max below |
| list_rows_maxz | Most orders one `list` can show | 1000 | 1 or more |
| outb_rows_maxz | Most rows one `outb` can show | 500 | 1 or more |

Messages may use `{order}`, `{amount}` (like `150.000đ`) and `{url}`, nothing else, up to 1000 bytes.

## Input
- On the command line: `--evid`, `--kind`, `--ord`, `--chan`, `--cid`, `--amnt`, `--desc`, `--url`, `--code`, `--expi`, `--at`.
- Load files: `.jsonl`, one JSON object per line with `evid`, `kind`, `at` (time in ms) and the fields that kind needs (`ord`, `chan`, `cid`, `amnt`, `desc`, `url`, `code`, `expi`). Up to 1 MiB per file.

## Output
- `even`, `load`: one summary line; `even` adds the message text. Exit 0 ok, 2 bad input or wrong step, 3 amount differs (or order not found), 4 blocked.
- `outb`: one JSON line per change, with chat, chat id, amounts, link and text.

## Files
In the data folder:
| File | Holds |
|---|---|
| link.db (+ link.db-wal, link.db-shm) | every order, every event and the outbox |
| link.lock | present only while a saving run is active |
