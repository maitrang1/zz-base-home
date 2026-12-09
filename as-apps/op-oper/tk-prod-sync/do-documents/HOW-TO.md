# HOW-TO

Short name used below: `tk` = `~/zz-base-home/as-apps/op-oper/tk-prod-sync/zig-out/bin/tk-prod-sync` (or the `.exe` on Windows). Every write is a practice run until you add `--live`. Add `--json` to any command for one JSON document.

## Add or change products
1. Make a CSV (or JSONL) file. Required columns: `shop` `skuz` `titl` `pric` `stoc`. Optional: `stat` (live or hide) `note`.
```
shop,skuz,titl,pric,stoc
tkvn,cars_aaaa_bbbb,Toyota Vios 2019,450000000,1
tkvn,cars_cccc_dddd,Honda City 2020,520000000,1
```
- `shop` must be in `shop_list`. `pric` is whole VND, 1 or more. `stoc` is 0 or more.
- A row without `stat` keeps the stored status (new = live). An empty `note` keeps the old note.
2. Practice, then save:
```
tk impo products.csv
tk impo products.csv --live
```
Output:
```
impo | products.csv | rows 2 | created 2 updated 0 same 0 | events 2 | bad 0 | live
```
Run it again: every row is `same` and no new event is made.

## Send events to the shop adapter
```
tk outb
tk outb --live
```
One file in the `outbox` folder, one JSON line per event: `tkps.prod.push` or `tkps.prod.hide`. Run it again: only new events go out.

## Load the shop's receipts
1. Make a file from the adapter's answers. Required: `skuz` `kind` `refz`. Optional: `vers` `remo` `time`. `kind` is `okay` or `fail`; `refz` is one id per call; `remo` is the shop's product id.
```
skuz,kind,refz,vers,remo
cars_aaaa_bbbb,okay,call-1,1,7001
cars_cccc_dddd,fail,call-2,1,
```
2. Load it:
```
tk trak receipts.csv --live
```
An okay receipt marks that version as done. A fail receipt is only counted.

## See the state
```
tk list --stat pend
tk list --shop tkvn --stat hide
tk view cars_aaaa_bbbb
```
`PENDING` means the shop has not taken the newest version yet.

## Hide a product
```
tk retr cars_aaaa_bbbb
tk retr cars_aaaa_bbbb --live
```
It becomes hidden, gets a new version and one hide event. Nothing is deleted.

## Commands
| Command | Writes? | Does |
|---|---|---|
| `stat` | no | counts |
| `impo <file>` | yes | add or change products |
| `trak <file>` | yes | load shop receipts |
| `retr <sku\|id>` | yes | hide a product |
| `list` · `view` | no | products with sync state, one product |
| `outb` | yes | write the outbox file |

## Flags
`--json` · `--conf <file>` · `--live` · `--dry-run` (the default for writes; with `--live` it is refused) · `--stat live|hide|pend` · `--shop` · `--sku` · `--limit <n>` · `--skip <n>` · `--format csv|jsonl` · `--batch <n>`

## When something goes wrong
| You see | Do |
|---|---|
| `bad shop` | Add the shop to `shop_list` in the config, or fix the name. |
| `sku is in another shop` | Use a new sku, or hide the old product first. |
| `bad price` | Use whole VND, 1 or more, within `pric_maxz`. |
| `bad receipt ref` | The same ref came with other numbers. Use a new ref. |
| `not found` | Check the sku with `tk list`. |
| `another run` | A second run is active. Wait for it to end. |
| exit 3 | Some rows were refused. Read the errors file in the data folder, fix them, load that file again. |
