# Settings
## Program
| Item | Value |
|---|---|
| File | `aa-conf-main.json` in the app folder |
| Run | `zig-out/bin/pp-prod-part(.exe) <command>` |
| Output | text, or JSON with `--json` |
| Built with | Zig 0.17.0, SQLite |

## Settings
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_loca_wind | data root on Windows | E:\.zz-base-part | path |
| data_loca_unix | data root elsewhere | ~/.zz-base-part | path |
| part_iden | partner id | empty | letters, digits, _ - |
| part_fold | partner folder | empty | a000/b000/c000 |
| pool_iden | partner id that holds the product list | same as part_iden | letters, digits, _ - |
| pool_fold | folder of that partner | same as part_fold | a000/b000/c000 |
| nich_list.<id>.cate_list.<name>.from | what the category reads | none | group, seller, bran, modl, year, stat, trim, engn, price, spec:<field> |
| ...<name>.band_list | range edges (price, year) | none | up to 30 ascending numbers |
| ...<name>.only_list | only these values (group, bran). Group: the Zalo group id; `{"id": "note"}` or `["id"]` | empty = all | list |
| ...<name>.drop | also leave out products with no listed value | false | true, false (needs only_list) |
| ...<name>.unit | divides the value before ranging | 1 | 1 or more |
| desc.ai_on | `desc` rewrites with AI (off: source wording, your contact and lines) | false | true, false |
| desc.prompt | your writing instruction for the AI, one line per item; the number rules and checks stay | built-in instruction | list, up to 4000 characters |
| desc.tone | writing style for the AI | friendly, clear, short | text |
| desc.contact | contact part of the last line; empty = `desc` skips the partner | empty | one line |
| desc.opening, desc.closing | your own lines before and after | empty | text |
| desc.chan | which pd-prod-desc channel to start from | shor | channel id |
| desc.blan | keep blank lines; false = none, in the text and in `desc-<niche>.txt` | true | true, false |
| desc.cont | add the last line (price, contact, code); false = no last line, `desc.contact` not needed | true | true, false |
| desc.raw_tail | closing part that `raw` adds, such as `Lh: 0900_000_000`; empty = `raw` skips the partner | empty | one line |
| desc.raw_join | what `raw` puts between the seller lines | `, ` | text |
| smar.chai_orde | AI tools in order | ["clau", "llam"] | clau, llam |
| smar.clau_exec, smar.llam_exec | program names or paths | claude, llama-cli | text |
| smar.clau_argz, smar.llam_argz | their arguments; `{p}` = the prompt, else it goes on input | see file | list |
| smar.time_secs | wait per answer | 120 | 5-600 |
| smar.call_maxz | cars rewritten per run (`--max` overrides) | 20 | 1-1000 |
| smar.titl_maxz, smar.body_maxz | longest title and description | 100, 1500 | 20-300, 100-5000 |
| utcz_mins | local time offset | 420 | -720 to 840 |
| list_maxz | rows shown | 50 | 1-1000 |

With `band_list` [500, 800] and `unit` 1000000 the values are `<500`, `500-799`, `800+` (millions).

## Partner file
Another partner (`--part`, `--fold`) has its own `aa-conf-main.json` in its `op-oper/pp-prod-part/` partner folder. It holds `nich_list` and `desc` only; any other setting is refused. It does not take over your `desc` settings.

Your own partner folder may hold the same file with `desc` only. `desc` reads it in place of the app file's `desc`; `nich_list` there is refused. Without this file the command stops.

Removing a category hides it at once. Old rows stay in the database, switched off, and are not in `memb_fina`.

## Input
`pd-prod-data-<niche>.db` of the pool partner, read only. Nothing else is read from other apps. It is as fresh as the last `pd-prod-data runz`.

## Output
`pp-prod-part-<niche>.db`, view `memb_fina` (private code, public code, category, value).

## Files
`desc-<niche>.txt`: the current sale texts, ready to copy. `raw-<niche>/`: one editable text file per car from `raw` (`<code>.check.txt` = read it for an address first). `run-part.lock`, `run-desc.lock` or `run-raw.lock` while a live run works.
