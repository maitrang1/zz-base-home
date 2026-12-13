# CONFIG

## Program
- File: `rp-rule-matc` (`rp-rule-matc.exe` on Windows)
- Run: `rp-rule-matc <command> [flags]` · `rp-rule-matc help`
- Output: text on screen, or one JSON document with `--json`. Exit 0 ok · 1 failed · 2 wrong use · 3 finding (`chek` problems, or `match` found no rule) · 4 blocked.
- Built with: Zig 0.17.0 and SQLite (built in).

## Settings
Put `aa-conf-main.json` next to the exe (or pass `--conf <file>`). A missing file means the defaults below. An unknown name stops the program. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | Data folder on Windows | `E:\.zz-base-part\as-apps\ch-chat\rp-rule-matc` | any path, `~` ok |
| data_dirz_unix | Data folder on Linux and macOS | `~/.zz-base-part/as-apps/ch-chat/rp-rule-matc` | any path, `~` ok |
| busy_msec | How long to wait for a busy file | 5000 | 100-600000 |
| sqli_sync_dire | How hard the file is flushed | FULL | NORMAL, FULL, EXTRA |
| name_dflt | Name used when `--name` is empty | bạn | 1 to `name_byte_maxz` bytes |
| msgr_body_maxz | Messenger text, in characters | 2000 | 1-20000 |
| msgr_repl_maxz | Messenger buttons per answer | 13 | 0-100 |
| msgr_rtit_maxz | Messenger button title, in characters | 20 | 1-200 |
| zalo_body_maxz | Zalo text, in characters | 2000 | 1-20000 |
| zalo_repl_maxz | Zalo buttons per answer | 5 | 0-100 |
| zalo_rtit_maxz | Zalo button title, in characters | 30 | 1-200 |
| site_body_maxz | Website text, in characters | 1000 | 1-20000 |
| site_repl_maxz | Website buttons per answer | 6 | 0-100 |
| site_rtit_maxz | Website button title, in characters | 40 | 1-200 |
| kwdz_rows_maxz | Keywords (and not-words) per rule | 50 | 1-500 |
| kwdz_byte_maxz | One keyword, in bytes after folding | 64 | 1-256 |
| prio_maxz | Highest `--prio` | 1000 | 0-100000 |
| scan_rows_maxz | Most active rules `match` reads (best priority first) | 2000 | 1-100000 |
| msgz_byte_maxz | Customer message bytes read (the rest is cut) | 2000 | 1-65536 |
| mtxt_byte_maxz | Bytes of an unanswered question kept | 200 | 1-4096 |
| payl_byte_maxz | Button payload, in bytes | 1000 | 1-8192 |
| rulz_byte_maxz | Rule name and intent word, in bytes | 64 | 1-256 |
| idzz_byte_maxz | Event id and chat id, in bytes | 128 | 1-512 |
| name_byte_maxz | Name, in bytes | 100 | 1-1024 |
| list_rows_dflt | Rows `list` and `miss` show | 50 | 1 up to `list_rows_maxz` |
| list_rows_maxz | Most rows `list` and `miss` ever show | 1000 | 1 and up |
| outb_rows_maxz | Most rows `outb` shows at once | 500 | 1 and up |
Limits checked 2026-12-03: Messenger text (under 2000), 13 buttons and title 20 are from Meta's docs. The Zalo text limit comes from third-party guides. The Zalo button limits are best guesses (a third-party note says 5 buttons): check them before you rely on them. The website limits are our own defaults.

## Input
Flags: `--rule --chan --kw --not --prio --intn --body --repl --stat --evid --cid --name --msg --at --after --limit --skip --conf --json --live --dry-run`. `--kw`, `--not` and `--repl` can be repeated. `--at <ms>` pretends "now" (UTC milliseconds) for replays and tests. `--dry-run` with `--live` is refused.

## Output
Answer JSON (from `match` and `outb`): `rulz` rule name · `intn` intent · `chan` · `mtch` the keyword that fit (accents removed) · `text` · `repl` (list of `title`, `payload`) · `botz` always true · `matc` false when no rule fit · `evid` · `cidz` · `repe` true on a repeat. `outb` wraps each answer as `rply` with `seqz` and `served_ms`.

## Files
In the data folder: `rule.db` (rules, answered and missed messages, history), `rule.db-wal` and `rule.db-shm` (temporary), `rule.lock` (one write at a time).
