# CONFIG

## Program
| | |
|---|---|
| File | `E:\zz-base-home\as-apps\op-oper\mb-medi-bund\zig-out\bin\mb-medi-bund.exe` |
| Run | `mb-medi-bund <stat|link|copy|dele|chek|show> [--nich id] [--live] [--max N] [--gone] [--moved] [--json] [--conf file]` |
| Output | one line per command, or one JSON document with `--json` |
| Built with | Zig 0.17.0, SQLite 3.54.1 (built in) |

## Settings
File `aa-conf-main.json` beside the app folder (or `--conf <file>`). A missing file = the defaults below. An unknown key stops the app (exit 2).
| name | does | default | allowed |
|---|---|---|---|
| data_loca_wind | data root on Windows | `E:\.zz-base-part` | a folder |
| data_loca_unix | data root on Linux and macOS | `~/.zz-base-part` | a folder |
| part_iden | your partner id | empty | letters, digits, `_`, `-` |
| part_fold | your partner folder | empty | `aNNN/bNNN/cNNN` |
| nich_list | the niches, by 4-letter id | `[]` | each once |
| host_list | the only sites files are downloaded from (and their subdomains) | `["zdn.vn","zadn.vn"]` | bare lowercase domains |
| plai_http | allow `http://` links too (tests only) | false | true, false |
| user_agen | browser name sent with each download (empty = built-in) | empty | text |
| fetc_tmoz_secs | give up on one download after | 60 | 5-600 |
| file_maxz_mebi | biggest file kept (MiB) | 300 | 1-4096 |
| copy_runz_maxz | most files per run | 60 | 1-1000 |
| copy_dayz_maxz | most downloads per 24 hours | 1500 | 1-20000 |
| copy_tryz | tries before a failed file stops | 4 | 1-20 |
| back_base_secs | wait after the first fail (doubles each try, at most 1 day) | 600 | 60-86400 |
| runz_maxz_secs | longest run (the shipped file sets 120) | 600 | 30-3600 |
| gone_stop_rowz | dead links in a row that stop the run | 10 | 1-1000 |
| pace_shor_mill | usual wait between downloads (ms) | 2500 | 500-60000 |
| pace_long_mill | long wait, now and then (ms) | 20000 | pace_shor_mill-600000 |
| pace_long_pcnt | share of long waits (%) | 20 | 1-50 |
| dele_aged_hour | `dele` moves a file once its first download is older than this (hours) | 24 | 1-8760 |
| dele_root_wind | trash folder on Windows (`dele` moves files here; a cleaner deletes them later) | `E:\zz-base-home\zz-dele-auto` | a folder |
| dele_root_unix | trash folder on Linux and macOS | `~/zz-base-home/zz-dele-auto` | a folder |

## Input
Read-only, in your partner folder (`<data root>\pn-part-data\<part_fold>\<part_iden>\APPs-zzOWN.com\`):
- `op-oper\pb-prod-bund\data\pb-prod-bund-<id>.db`: bundles and their media members.
- `ch-chat\za-zalo-mess\data\st-mess-rawz.db`: media links.

## Output
`op-oper\mb-medi-bund\data\mb-medi-bund-<id>.db` in the same partner folder:
| table | holds |
|---|---|
| bund | one row per bundle: seller, times, status (`done`, `noca`), repost of, whose media it shows, listing or not |
| medi | one row per media item: link, kind, status (`new`, `done`, `fail`, `gone`), tries, file, sha256, size, type, when `dele` moved its file (0 = still here) |
| fetc | one row per download: time, result code, bytes, milliseconds |
| bund_medi (view) | each bundle with its media (a repost with none: its first post's) |
| bund_fina (view) | bund + media and copied counts |
| file_list (view) | every saved file still here (not moved by `dele`) |
Files: `op-oper\mb-medi-bund\data\<id>\<2 letters>\<sha256>.<ext>`. `dele` moves them to the same path under the trash folder: `<trash>\pn-part-data\<part_fold>\<part_iden>\APPs-zzOWN.com\op-oper\mb-medi-bund\data\<id>\...`.

## Files
`run-link.lock` / `run-copy.lock` (copy and dele) in the output folder during a run. `data\<id>\tmpz\*.part` while a file downloads.
