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
| utcz_mins | local time offset | 420 | -720 to 840 |
| list_maxz | rows shown | 50 | 1-1000 |

With `band_list` [500, 800] and `unit` 1000000 the values are `<500`, `500-799`, `800+` (millions).

## Partner file
Another partner (`--part`, `--fold`) has its own `aa-conf-main.json` in its `op-oper/pp-prod-part/` partner folder. It holds `nich_list` only; any other setting is refused. Without this file the command stops.

Removing a category hides it at once. Old rows stay in the database, switched off, and are not in `memb_fina`.

## Input
pm-prod-mast and za-zalo-mess databases of the pool partner, and the shared pt-prod-temp database, read only.

## Output
`pp-prod-part-<niche>.db`, view `memb_fina` (private code, public code, category, value).

## Files
`run-part.lock` while a live run works.
