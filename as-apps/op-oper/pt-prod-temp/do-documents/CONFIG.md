# CONFIG

## Program
| | |
|---|---|
| File | `E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe` |
| Run | `pt-prod-temp <stat|tmpl|chek|show|spec> [<item id>] [load|sync|find|miss|show|list] [<file or key>] [--nich id] [--live|--dry-run] [--max N] [--json] [--conf file]` |
| Output | one line per command (plus listed lines), or one JSON document with `--json` |
| Built with | Zig 0.17.0, SQLite 3.54.1 (built in) |

## Settings
File `aa-conf-main.json` beside the app folder (or `--conf <file>`). A missing file means no niches. An unknown key at any level stops the app (exit 2). The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| name | does | default | allowed |
|---|---|---|---|
| data_loca_wind | data root on Windows | `E:\.zz-base-part` | a folder |
| data_loca_unix | data root on Linux and macOS | `~/.zz-base-part` | a folder |
| nich_list | the niches, by 4-letter id, each with the settings below | `{}` | up to 50 |
| part_list | partners whose dd-dupe-find groups `spec sync` links: `{"part_iden": "pa_...", "part_fold": "a000/b000/c000"}` (from `pn-part-dire view`) | `[]` | up to 500, no repeats |
| spec_call | the AI step of `spec find` (below) | off | |

## AI settings
Inside `spec_call`. `spec find` asks nothing while `enab` is false.
| name | does | default | allowed |
|---|---|---|---|
| enab | turn the AI step on | false | true, false |
| chai_orde | tools to try, in order | `["clau"]` | 1-2 of `clau` (Claude Code), `llam` (llama.cpp; no web, so its answers fail the link check) |
| clau_exec / llam_exec | the tool program (empty = skip it) | `claude` / empty | up to 300 characters |
| clau_argz / llam_argz | its arguments; `{p}` = the prompt, else the prompt goes on stdin | `[]` | up to 30 |
| time_secs | longest wait for one answer | 300 | 5-3600 |
| call_dayz | most calls per day | 20 | 0-10000 |
| call_runz | most calls per run | 5 | 1-1000 |
| try_maxz | failed tries before a miss is skipped (raise it to retry) | 3 | 1-100 |

## Niche settings
Inside `nich_list.<id>`.
| name | does | default | allowed |
|---|---|---|---|
| tmpl_list | the template: one row per field (below) | `[]` | up to 200 rows |
| spec_fild | the fields a spec sheet may hold | `[]` | up to 200 names from tmpl_list |
| bran_alia / modl_alia | brand or model spellings to join, after lowercase and dropping space - . _ / : `[["mercedesbenz", "mercedes"]]` | `[]` | up to 500 pairs, 1-40 characters each |

## Template row
One object in `tmpl_list`. The order of the rows is the template order.
| name | does | default | allowed |
|---|---|---|---|
| name | field name | - | 2 lowercase words of 4, like `gear_type` (second word may hold digits) |
| grup | group | - | 4 lowercase letters |
| kind | value kind | `text` | iden text intz decm enum bool date phon urlz plat vinz boxm list |
| allo | allowed codes | `[]` | enum only, 1-64 codes |
| minz / maxz | number range (0 and 0 = none) | 0 / 0 | minz ≤ maxz |
| lenz | longest text, in characters (0 = 4000) | 0 | 0-100000 |
| from | who may fill it | - | 1-8 of text shee pape sell srcz rule hand pmzz |
| publ | public field (only public fields are stored) | false | true, false |
| desc | meaning | empty | 0-200 characters |
| oldk | the old file KEY it was copied from (history of the 2026-12-08 copy) | empty | capitals, digits, `_` |
| oldv | the old words, one per allo code, same order (history) | `[]` | same length as allo |

## Files
| what | where |
|---|---|
| the niche database | `<data root>\as-apps\op-oper\pt-prod-temp\pt-prod-temp-<niche>.db` (shared, not per partner) |
| the run lock | `<data root>\as-apps\op-oper\pt-prod-temp\run-writ.lock` (only while a `--live` run works) |
| dd-dupe-find input (read-only) | `<data root>\pn-part-data\<part_fold>\<part_iden>\APPs-zzOWN.com\op-oper\dd-dupe-find\data\dd-dupe-find-<niche>.db` |
