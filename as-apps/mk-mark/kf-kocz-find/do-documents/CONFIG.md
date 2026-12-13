# CONFIG

## Program
| | |
|---|---|
| File | `kf-kocz-find.exe` (Windows) · `kf-kocz-find` (Linux, macOS) |
| Run | `kf-kocz-find <command> [flags]` · `kf-kocz-find help` |
| Output | Text on screen, or one JSON document with `--json` |
| Built with | Zig 0.17.0 and SQLite 3.54.1 |

## Settings
File `aa-conf-main.json`, next to the program or two folders up. Use `--conf <file>` to pick another. An unknown name stops the program. A missing name uses the default below. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

| Name | Default | What it does |
|---|---|---|
| `data_dirz_wind` | `E:\.zz-base-part\as-apps\mk-mark\kf-kocz-find` | Data folder on Windows |
| `data_dirz_unix` | `~/.zz-base-part/as-apps/mk-mark/kf-kocz-find` | Data folder on Linux and macOS |
| `busy_msec` | 5000 | How long to wait for a busy database (100-600000) |
| `sqli_sync_mode` | FULL | Database safety level (FULL is safest) |
| `impo_batc_rows` | 1000 | Rows saved per step during an import |
| `impo_rows_maxz` | 2000000 | Most rows one file may have |
| `impo_errs_maxz` | 10000 | Most refused rows kept in the errors file |
| `impo_file_maxz` | 536870912 | Biggest import file in bytes |
| `text_byte_maxz` | 4096 | Longest text field in bytes |
| `list_rows_dflt` | 50 | Rows `list` shows when you give no `--limit` |
| `list_rows_maxz` | 1000 | Most rows `list` may show |
| `plat_list` | tiktok, facebook, instagram, youtube | Allowed platforms |
| `tier_list` | tiny 0 · nano 1000 · micr 10000 · macr 100000 | Size groups by followers; names are 4 letters, start at 0, rise |
| `bnch_list` | tiktok nano 1618 · facebook nano 924 | Typical engagement (in basis points, 100 = 1%) per platform and tier |
| `bnch_dflt_bpsz` | 870 | Typical engagement when no entry matches |
| `nich_hits_full` | 3 | Niche words needed for a full niche score (a shorter brief list needs all its words) |
| `samp_minz` | 3 | Fewest posts for an engagement score |
| `regi_lang_scor` | 50 | Region score when only the language matches |
| `weig_nich_dflt` · `weig_regi_dflt` · `weig_enga_dflt` | 50 · 20 · 30 | Brief weights when the brief gives none; must add up to 100 |
| `shor_minz_dflt` | 60 | Lowest total to shortlist, when the brief gives none |
| `shor_maxz_dflt` | 50 | Most shortlisted per brief, when the brief gives none |
| `outb_dirz` | outbox | Outbox folder inside the data folder |
| `outb_evnt_maxz` | 1000 | Most events per outbox file |

The typical-engagement numbers come from AnyMind 2026 (Vietnam) for TikTok and Facebook nano creators and HypeAuditor for the default. They are the only dated figures found; change them if you have better ones.

## Commands
| Command | Writes? | Does |
|---|---|---|
| `stat` | no | counts |
| `brie [name\|file.json]` | file.json only | list, show or save a brief |
| `impo <file>` | yes | load creators |
| `scor` | yes | score again |
| `list` · `view` | no | ranking, one creator |
| `shor` · `drop` | yes | shortlist, drop |
| `outb` | yes | write the outbox file |

## Flags
`--json` · `--conf <file>` · `--live` · `--dry-run` (the default for writes; with `--live` it is refused) · `--brief <name>` · `--stat new|shor|rejc` · `--min <0-100>` · `--limit <n>` · `--skip <n>` · `--format csv|jsonl` · `--batch <n>` · `--help`
