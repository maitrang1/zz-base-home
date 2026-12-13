# CONFIG

## Program
- File: `em-repl-draf` (`em-repl-draf.exe` on Windows)
- Run: `em-repl-draf <command> [flags]` · `em-repl-draf help`
- Output: text on screen, or one JSON document with `--json`. Exit 0 ok · 1 an AI draft failed · 2 wrong use, bad input, no item or wrong state · 4 blocked (id reused, lock, AI off, daily AI cap).
- Built with: Zig 0.17.0 and SQLite (built in).

## Settings
Put `aa-conf-main.json` next to the exe (or pass `--conf <file>`). A missing file means the defaults below. An unknown name stops the program. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | Data folder on Windows | `E:\.zz-base-part\as-apps\ch-chat\em-repl-draf` | any path, `~` ok |
| data_dirz_unix | Data folder on Linux and macOS | `~/.zz-base-part/as-apps/ch-chat/em-repl-draf` | any path, `~` ok |
| busy_msec | How long to wait for a busy file | 5000 | 100-600000 |
| sqli_sync_dire | How hard the file is flushed | FULL | NORMAL, FULL, EXTRA |
| idzz_byte_maxz | Event id and chat id length, in bytes | 128 | 1-512 |
| text_byte_maxz | Customer text length, in bytes | 4000 | 1-65536 |
| ctxz_byte_maxz | Earlier-messages context length, in bytes | 2000 | 1-65536 |
| draf_byte_maxz | Draft length, in bytes | 1000 | 1-16384 |
| ownr_byte_maxz | Owner name length, in bytes | 64 | 1-512 |
| chat_duez_secs | A chat is due this long after it came in | 3600 | 60-2592000 |
| revi_duez_secs | A review is due this long after it came in | 86400 | 60-2592000 |
| list_rows_dflt | Rows `list` (and `draf`) handle by default | 50 | 1 up to `list_rows_maxz` |
| list_rows_maxz | Most rows `list` ever shows | 1000 | 1 and up |
| outb_rows_maxz | Most rows `outb` shows at once | 500 | 1 and up |
| keep_days_dflt | `purg` blanks text of finished items older than this | 30 | 1-3650 |
| smar_mode_enab | AI drafts on or off | false | true, false |
| smar_chai_orde | AI tools to try, in order | `["clau","llam"]` | `clau`, `llam` |
| smar_clau_exec | Claude Code CLI program | `claude` | a program name or path |
| smar_clau_argz | Its arguments; no `{p}` = the prompt goes on stdin | `["-p","--tools","","--strict-mcp-config","--no-session-persistence"]` | list of text |
| smar_llam_exec | llama.cpp program | `llama-cli` | a program name or path |
| smar_llam_argz | Its arguments; `{p}` = where the prompt goes | `["-p","{p}","-n","300","--no-display-prompt"]` | list of text |
| smar_time_secs | Time limit per AI run | 90 | 5-900 |
| smar_call_dayz | Most AI attempts per day (UTC) | 50 | 1-100000 |
| smar_tryz_maxz | AI attempts per item before it waits for a person | 3 | 1-20 |
| prom_byte_maxz | Prompt size limit, in bytes | 12000 | 1000-30000 |
| tone_voic_text | How replies should sound | Warm, short and polite. Plain text, no markdown. Answer in the customer's language. | up to 2000 bytes |
| tone_sign_text | Signature the AI adds | (none) | up to 200 bytes |
| tone_bann_word | Words a draft must never contain (any case); a draft with one fails | `[]` | list of non-empty text |
All limits are our own defaults, not a vendor standard. The 24-hour review target is common advice, not a Google rule.

## Input
Flags: `--kind --chan --cid --evid --text --star --ctx --owner --file --at --after --limit --days --conf --json --live --dry-run`. `--at <ms>` is the item's own time. `--dry-run` with `--live` is refused.

## Output
`add` JSON: `evid kind chan cid star at_ms due_ms mode`. `load` JSON: `file lines new repeat mode`. `draf` JSON: a `data` list of `evid kind chan cid due_ms mode tool prompt_bytes` (`mode` = would draft, drafted, failed, skipped, capped). `edit`/`mark` JSON: `evid kind chan cid stat source ai owner mode`. `list` JSON: a `data` list of `evid kind chan cid stat star due_ms late tries source ai`. `show` JSON: those plus `at_ms owner purged text ctx draft`. `outb` JSON: `seqz evid kind chan cid stat source ai owner at_ms`, as `items`/`next` with `--json`. `purg` JSON: `days cutoff_ms items mode`. `stat` JSON: `appz vers mode data_path db_have ai_on ai_chain ai_today ai_cap items new draft sent drop late notify`.

## Files
In the data folder: `repl.db` (items, AI attempts, outbox), `repl.db-wal` and `repl.db-shm` (temporary), `repl.lock` (one write at a time), `draf.lock` (one `draf --live` batch at a time).

## Hub job
None ships. If you want drafts on a schedule, add `em-repl-draf draf --live` (and `em-repl-draf purg --live` daily) to `ac-auto-task` yourself, after AI is on and tested.
