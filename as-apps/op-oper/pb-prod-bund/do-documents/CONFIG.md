# CONFIG

## Program
| | |
|---|---|
| File | `E:\zz-base-home\as-apps\op-oper\pb-prod-bund\zig-out\bin\pb-prod-bund.exe` |
| Run | `pb-prod-bund <stat|bund|chek|show> [--nich id] [--live] [--json] [--conf file]` |
| Output | one line per command, or one JSON document with `--json` |
| Built with | Zig 0.17.0, SQLite 3.54.1 (built in) |

## Settings
File `aa-conf-main.json` beside the app folder (or `--conf <file>`). A missing file = the defaults below. An unknown key stops the app (exit 2). The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| name | does | default | allowed |
|---|---|---|---|
| data_loca_wind | data root on Windows | `E:\.zz-base-part` | a folder |
| data_loca_unix | data root on Linux and macOS | `~/.zz-base-part` | a folder |
| part_iden | your partner id | empty | letters, digits, `_`, `-` |
| part_fold | your partner folder | empty | `aNNN/bNNN/cNNN` |
| nich_list | the niches, by 4-letter id | `{}` | up to 50 |
| nich_list.<id>.sold_word | words that mark a sold line | `[]` | up to 200, each 1-64 bytes |
| burs_gap_secs | photos closer than this are one burst | 60 | 1-3600 |
| link_gap_secs | a burst and a caption closer than this belong together | 480 | 10-3600, not below burs_gap_secs |
| bund_grac_secs | a seller quiet this long (chat time) closes the product | 600 | 10-86400, not below link_gap_secs |
| habi_minz | clear past cases before a seller's habit counts | 3 | 1-1000 |
| habi_pcnt | share of one side that makes a habit (%) | 80 | 51-100 |
| repo_days_maxz | a same caption within this many days is a repost | 7 | 0-365 (0 = off) |
Changing any setting except the first four makes `bund` stop (exit 4) on an existing database.

## Input
Read-only, in your partner folder (`<data root>\pn-part-data\<part_fold>\<part_iden>\APPs-zzOWN.com\`):
- `ai-mind\vi-text-clea\data\te-text-clea-<id>.db`: cleaned texts and fields.
- `ch-chat\za-zalo-mess\data\st-mess-rawz.db`: photo and recall times.

## Output
`op-oper\pb-prod-bund\data\pb-prod-bund-<id>.db` in the same partner folder:
| table | holds |
|---|---|
| bund | one row per product: caption text, seller, times, status (`done`, `noca` no caption, `recl` all recalled), warnings, repost of |
| bund_mess | which messages and photos make each product |
| bund_fild | fields (year, price, km...) per product |
| evnt | sold lines |
| orph | lines and photos that belong to no product, with why (`alone`, `recl`, `sold` = the photo of a sold line) |
| bund_fina (view) | bund + message, photo and repost counts |

## Files
`run.lock` in the output folder during a real run.
