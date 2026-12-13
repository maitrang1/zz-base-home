# CONFIG

## Program
- File: `cm-welc-mess` (`cm-welc-mess.exe` on Windows)
- Run: `cm-welc-mess <command> [flags]` · `cm-welc-mess help`
- Output: text on screen, or one JSON document with `--json`. Exit 0 ok · 1 failed · 2 wrong use · 3 finding (`chek`) · 4 blocked.
- Built with: Zig 0.17.0 and SQLite (built in).

## Settings
Put `aa-conf-main.json` next to the exe (or pass `--conf <file>`). A missing file means the defaults below. An unknown name stops the program. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | Data folder on Windows | `E:\.zz-base-part\as-apps\ch-chat\cm-welc-mess` | any path, `~` ok |
| data_dirz_unix | Data folder on Linux and macOS | `~/.zz-base-part/as-apps/ch-chat/cm-welc-mess` | any path, `~` ok |
| busy_msec | How long to wait for a busy file | 5000 | 100-600000 |
| sqli_sync_dire | How hard the file is flushed | FULL | NORMAL, FULL, EXTRA |
| lang_dflt | Language used when none is asked or none matches | vi | 2 lowercase letters |
| name_dflt | Name used when `--name` is empty | bạn | 1 to `name_byte_maxz` bytes |
| quie_hour | Hours before the same chat is welcomed again in a channel | 24 | 0-8760 (0 = off) |
| msgr_body_maxz | Messenger text, in characters | 300 | 1-20000 |
| msgr_repl_maxz | Messenger buttons per welcome | 13 | 0-100 |
| msgr_rtit_maxz | Messenger button title, in characters | 20 | 1-200 |
| zalo_body_maxz | Zalo text, in characters | 2000 | 1-20000 |
| zalo_repl_maxz | Zalo buttons per welcome | 5 | 0-100 |
| zalo_rtit_maxz | Zalo button title, in characters | 30 | 1-200 |
| site_body_maxz | Website text, in characters | 500 | 1-20000 |
| site_repl_maxz | Website buttons per welcome | 6 | 0-100 |
| site_rtit_maxz | Website button title, in characters | 40 | 1-200 |
| payl_byte_maxz | Button payload, in bytes | 1000 | 1-8192 |
| tagz_byte_maxz | Source tag, in bytes | 64 | 1-256 |
| idzz_byte_maxz | Event id and chat id, in bytes | 128 | 1-512 |
| name_byte_maxz | Name, in bytes | 100 | 1-1024 |
| list_rows_dflt | Rows `list` and `miss` show | 50 | 1 up to `list_rows_maxz` |
| list_rows_maxz | Most rows `list` and `miss` ever show | 1000 | 1 and up |
| outb_rows_maxz | Most rows `outb` shows at once | 500 | 1 and up |
Limits checked 2026-12-03: Messenger buttons 13 and title 20 are from Meta's docs. The Zalo text limit comes from third-party guides. The Zalo button limits and the Messenger welcome text cap are best guesses: check them before you rely on them.

## Input
Flags: `--tag --chan --lang --body --repl --stat --evid --cid --name --at --after --limit --skip --conf --json --live --dry-run`. `--at <ms>` pretends "now" (UTC milliseconds) for replays and tests. `--dry-run` with `--live` is refused.

## Output
Welcome JSON (from `pick` and `outb`): `tagz` source tag you asked for · `tmtg` tag of the text used · `chan` · `lang` · `tkey` template number · `levl` 0 own text, 1 default language, 2 `*` default, 3 `*` default language · `text` · `repl` (list of `title`, `payload`) · `botz` always true · `evid` · `cidz` · `repe` true on a repeat.

## Files
In the data folder: `welc.db` (templates, served welcomes, history), `welc.db-wal` and `welc.db-shm` (temporary), `welc.lock` (one write at a time).
