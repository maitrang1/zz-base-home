# CONFIG

## Program
| | |
|---|---|
| File | `E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe` |
| Run | `pm-prod-mast <stat|impo|list|show|mark|chek> [code] [status] [--nich id] [--live] [--stat s] [--max N] [--json] [--conf file]` |
| Output | one line per command (list and show: a few lines), or one JSON document with `--json` |
| Built with | Zig 0.17.0, SQLite 3.54.1 (built in) |

## Settings
File `aa-conf-main.json` beside the app folder (or `--conf <file>`). A missing file = the defaults below. An unknown key stops the app (exit 2).
| name | does | default | allowed |
|---|---|---|---|
| data_loca_wind | data root on Windows | `E:\.zz-base-part` | a folder |
| data_loca_unix | data root on Linux and macOS | `~/.zz-base-part` | a folder |
| part_iden | your partner id | empty | letters, digits, `_`, `-` |
| part_fold | your partner folder | empty | `aNNN/bNNN/cNNN` |
| dele_root_wind | the trash on Windows, where mb-medi-bund moves old photo copies (read only) | `E:\zz-base-home\zz-dele-auto` | a folder |
| dele_root_unix | the trash on Linux and macOS | `~/zz-base-home/zz-dele-auto` | a folder |
| nich_list | the niches, by 4-letter id, each with the settings below | `{}` | up to 50 |
| file_maxz_mebi | biggest photo copied (MiB) | 30 | 1-500 |
| list_maxz | most products `list` shows (unless `--max`) | 50 | 1-1000 |
| quot_call | the AI market-price check, see below | off | object |

## Niche settings
Inside `nich_list.<id>`. An unknown key stops the app (exit 2).
| name | does | default | allowed |
|---|---|---|---|
| medi_prod_maxz | photos copied per product (0 = none) | 12 | 0-100 |
| band_minz | products of one brand + model + year needed for a typical price | 3 | 2-1000 |
| typo_fact | a price this many times above or below the typical price is a typo | 10 | 2-100 |
| priv_pcnt | public price when a post has only the seller's price: that price x this percent, rounded up to 1,000,000; 0 = off | 102 | 0-200 |
| trim_list | trim names per `"brand|model"` (up to 50), each `"Name|other spelling"`; a car with no list has no trim | empty | text |

## quot_call
The market price (`pric_mark`) comes from the AI with web search (the Claude Code CLI). It is off until `enab` is true. An unknown key stops the app (exit 2).
| name | does | default | allowed |
|---|---|---|---|
| enab | turn the AI market price on | false | true, false |
| clau_exec | the Claude Code CLI | claude | up to 300 characters |
| clau_argz | its arguments (the prompt goes on stdin; `{p}` puts it in an argument); must name the web tools | none | up to 30 |
| time_secs | longest wait for one answer | 300 | 5-3600 |
| call_dayz | most AI calls a day (asked calls count, failed or not; an ask the AI tool never answered does not) | 80 | 0-10000 |
| call_runz | most products asked in one run | 4 | 1-1000 |
| hour_chek | hours a good answer (high or mid) stays fresh | 24 | 1-8760 |
| hour_retr | hours before a weak or failed answer is asked again | 3 | 1-8760 |

## Files
| what | where |
|---|---|
| our database | `<data root>\pn-part-data\<part_fold>\<part_iden>\APPs-zzOWN.com\op-oper\pm-prod-mast\data\pm-prod-mast-<niche>.db` |
| our photos | same folder: `<niche>\<2 letters>\<sha256>.<ext>` |
| lock | same folder: `run-prod.lock` (impo, mark) · `run-quot.lock` (quot) |
| groups (read-only) | dd-dupe-find `dd-dupe-find-<niche>.db` |
| text, seller, fields (read-only) | pb-prod-bund `pb-prod-bund-<niche>.db` |
| photos (read-only) | mb-medi-bund `mb-medi-bund-<niche>.db` and its photo folder (or the trash copy) |
