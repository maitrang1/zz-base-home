# CONFIG
File: `aa-conf-main.json`. An unknown key stops the app. Looked for in this order: `--conf <file>`, beside the app, then the app folder it was built from.

## Program
Run: `pd-prod-data help`. Built with Zig and SQLite.

## Settings
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_loca_wind / data_loca_unix | data root | `E:\.zz-base-part` / `~/.zz-base-part` | folder |
| part_iden | account's partner id | empty | `pa_...` |
| part_fold | partner folder | empty | `aNNN/bNNN/cNNN` |
| nich_list | niches | `["cars"]` | lowercase words |
| sorc_list | databases to join: `name`, `base` (`part` = partner folder, `data` = data root), `path` (`{nich}` = niche) | pm, mb, rank, desc (the shipped file also lists text, pb, dd, pt, zalo) | 1-10, must include `pm` |
| sale_stat | statuses that count as for sale | `["draf","redy","live"]` | lowercase words |
| list_maxz | rows `list` shows | 50 | 1-1000 |
| phot_mini | fewest `ok` photos a car needs; fewer = `photos` in `miss` | 2 | 1-20 |

## Input
The databases in `sorc_list`, read-only.

## Output
`<partner folder>/op-oper/pd-prod-data/data/pd-prod-data-<nich>.db`.

## Files
| File | What |
|---|---|
| `pd-prod-data-<nich>.db` | the joined database |
| `run-join.lock` | stops two live runs at once |
