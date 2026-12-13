# CONFIG

## Program
- File: `hf-huma-queu` (`hf-huma-queu.exe` on Windows)
- Run: `hf-huma-queu <command> [flags]` · `hf-huma-queu help`
- Output: text on screen, or one JSON document with `--json`. Exit 0 ok · 1 failed · 2 wrong use or wrong ticket state · 4 blocked.
- Built with: Zig 0.17.0 and SQLite (built in).

## Settings
Put `aa-conf-main.json` next to the exe (or pass `--conf <file>`). A missing file means the defaults below. An unknown name stops the program. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | Data folder on Windows | `E:\.zz-base-part\as-apps\ch-chat\hf-huma-queu` | any path, `~` ok |
| data_dirz_unix | Data folder on Linux and macOS | `~/.zz-base-part/as-apps/ch-chat/hf-huma-queu` | any path, `~` ok |
| busy_msec | How long to wait for a busy file | 5000 | 100-600000 |
| sqli_sync_dire | How hard the file is flushed | FULL | NORMAL, FULL, EXTRA |
| ctxz_byte_maxz | Context snippet length, in bytes | 300 | 1-8192 |
| rsnz_byte_maxz | Reason text length, in bytes | 80 | 1-4096 |
| ownr_byte_maxz | Owner id length, in bytes | 64 | 1-512 |
| idzz_byte_maxz | Event id and chat id, in bytes | 128 | 1-512 |
| list_rows_dflt | Rows `list` shows by default | 50 | 1 up to `list_rows_maxz` |
| list_rows_maxz | Most rows `list` ever shows | 1000 | 1 and up |
| outb_rows_maxz | Most rows `outb` shows at once | 500 | 1 and up |
All limits are our own defaults, not a vendor standard — adjust them to match what your channels actually send.

## Input
Flags: `--chan --cid --kind --owner --reason --ctx --evid --file --at --after --limit --conf --json --live --dry-run`. `--at <ms>` is each event's own time. `--dry-run` with `--live` is refused.

## Output
`hand`/`load` JSON: `evid chan cid kind owner reason ctx at_ms mode stat` (`stat` = the state after the write; on a dry-run, the state it would leave) (or `lines new repeat chats mode` for `load`). `list`/`show` JSON: `chan cid stat owner reason ctx since_ms`, `list` wrapped as a `data` array. `outb` JSON: `seqz chan cid stat owner reason at_ms`, wrapped as `items`/`next` with `--json`. `stat` JSON: `appz vers mode data_path db_have events open taken done notify`.

## Files
In the data folder: `hand.db` (events, ticket state, notify outbox), `hand.db-wal` and `hand.db-shm` (temporary), `hand.lock` (one write at a time).

## Hub job
None. This app has no scheduled work — see `do-docs-deve/az-rule.txt` item 12. A future notifier reads `outb` on its own schedule.
