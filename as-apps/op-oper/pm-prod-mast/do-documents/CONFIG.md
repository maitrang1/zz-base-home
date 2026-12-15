# CONFIG

## Program
| | |
|---|---|
| File | `E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe` |
| Run | `pm-prod-mast <stat|impo|list|show|mark|chek> [code] [status] [--nich id] [--live] [--stat s] [--max N] [--json] [--conf file]` |
| Output | one line per command (list and show: a few lines), or one JSON document with `--json` |
| Built with | Zig 0.17.0, SQLite 3.54.1 (built in) |

## Settings
File `aa-conf-main.json` beside the app folder (or `--conf <file>`). A missing file = the defaults below. An unknown key stops the app (exit 2). The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| name | does | default | allowed |
|---|---|---|---|
| data_loca_wind | data root on Windows | `E:\.zz-base-part` | a folder |
| data_loca_unix | data root on Linux and macOS | `~/.zz-base-part` | a folder |
| part_iden | your partner id | empty | letters, digits, `_`, `-` |
| part_fold | your partner folder | empty | `aNNN/bNNN/cNNN` |
| nich_list | the niches, by 4-letter id, each with the settings below | `{}` | up to 50 |
| list_maxz | most products `list` shows (unless `--max`) | 50 | 1-1000 |
| quot_call | the AI market-price check, see below | off | object |

## Niche settings
Inside `nich_list.<id>`. An unknown key stops the app (exit 2).
| name | does | default | allowed |
|---|---|---|---|
| medi_prod_maxz | photos recorded per product (0 = none) | 12 | 0-100 |
| band_minz | products of one brand + model + year needed for a typical price | 3 | 2-1000 |
| typo_fact | a price this many times above or below the typical price is a typo | 10 | 2-100 |
| priv_pcnt | public price when a post has only the seller's price: that price x this percent, rounded up to 1,000,000; 0 = off | 102 | 0-200 |
| cond_name | condition given to every car that has none (empty = none); a car that already has one keeps it | Very good | up to 60 characters |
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

## cove_call
The cover photo of each ready car comes from the AI (the Claude Code CLI): it opens the photo files itself and picks the best one. It is off until `enab` is true. An unknown key stops the app (exit 2). A hand pin (`cove <code> --pin <hash>`) needs no AI.
| name | does | default | allowed |
|---|---|---|---|
| enab | turn the AI cover pick on | false | true, false |
| clau_exec | the Claude Code CLI | claude | up to 300 characters |
| clau_argz | its arguments (the prompt goes on stdin; `{p}` puts it in an argument); must allow the Read tool | none | up to 30 |
| time_secs | longest wait for one answer | 240 | 5-3600 |
| call_dayz | most AI calls a day (an ask the AI tool never answered does not count) | 40 | 0-10000 |
| call_runz | most products asked in one run | 4 | 1-1000 |
| hour_retr | hours before a product whose pick failed is asked again (a product is otherwise asked again only when its photo set changes) | 3 | 1-8760 |
| photo_maxz | most photos the AI sees for one product (the oldest first) | 12 | 2-40 |
| hour_chek | not used by cove | 24 | 1-8760 |

## Files
| what | where |
|---|---|
| our database | `<data root>\pn-part-data\<part_fold>\<part_iden>\APPs-zzOWN.com\op-oper\pm-prod-mast\data\pm-prod-mast-<niche>.db` |
| photos | no files here: the DB keeps each photo's Zalo URL, hash and path under mb-medi-bund's photo folder |
| lock | same folder: `run-prod.lock` (impo, mark) · `run-quot.lock` (quot) · `run-cove.lock` (cove) |
| groups (read-only) | dd-dupe-find `dd-dupe-find-<niche>.db` |
| text, seller, fields (read-only) | pb-prod-bund `pb-prod-bund-<niche>.db` |
| photos (read-only) | mb-medi-bund `mb-medi-bund-<niche>.db` (links only) |

## loca-list.json
Each car's location comes from the Zalo group it was posted in. The file is in the partner's data folder (next to the database):

```
{
"g1234567890": { "name": "Group name", "loca": "Cầu Giấy, Hà Nội" }
}
```

- The key is the group id; `name` is only a label for you.
- A car posted in several groups takes the newest post's group that has a `loca`.
- There is no default: no file, or no listed group, leaves the location empty.
- Edits apply to every car on the next run. A broken file stops the run.
