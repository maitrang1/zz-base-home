# HOW-TO

Short name used below: `sd` = `E:\zz-base-home\as-apps\mk-mark\sd-kocz-ship\zig-out\bin\sd-kocz-ship.exe`. Every write is a practice run until you add `--live`. Add `--json` to any command for one JSON document.

## Load orders
1. Make a CSV (or JSONL) file. Required columns: `plat` `hand` `sku`. Optional: `refz` `rond` `qtyz` `costz` `name` `phon` `addr` `carr` `trak` `note`.
```
plat,hand,sku,qtyz,name,phon,addr
tiktok,ann,serum-30ml,1,Ann Lee,0901234567,1 A St Q1
facebook,bob,serum-30ml,2,Bob Tran,0907654321,2 B St
```
- `plat` must be in `plat_list`. `hand` is the creator's handle. `sku` is a short product code.
- No `refz` means the app makes one from plat, hand, sku and `rond` (round, default `r1`).
- Phone: 8 to 15 digits, a leading `+` is fine. Spaces are dropped.
2. Practice, then save:
```
sd impo orders.csv
sd impo orders.csv --live
```
Refused rows are listed on screen and, with `--live`, saved in an `ordr-<id>.errs.txt` file in the data folder. The exit code is 3 when some rows were refused. Loading the same file again changes nothing; a `new` order gets merged with new data, a later one is left alone.

## Move an order
```
sd move 1 --to pack --live
sd move 1 --to ship --carr ghn --trak GH123456 --live
sd move 1 --to dlvd --note "left at door" --live
```
- Use the order number or its `refz`.
- Allowed steps: new > pack > ship > dlvd. `canc` from new or pack. `retn` or `lost` from ship.
- A step that skips the path is refused (exit 4). Pack without name, phone and address is refused. Ship without carrier and tracking is refused.
- `--time` sets when it really happened (an ISO date or a number of milliseconds). No `--time` means now.

## Apply carrier updates from a file
Columns: `stat` plus `ordr` (number) or `refz`. Optional: `carr` `trak` `note` `time`.
```
ordr,stat,carr,trak
1,ship,ghn,GH123456
2,dlvd,,
```
```
sd trak updates.csv
sd trak updates.csv --live
```
A row that asks for a step off the path is refused and counted (exit 3). A row that repeats the current status is fine and changes nothing.

## Look at orders
```
sd list
sd list --stat ship --limit 20
sd list --late
sd view 1
sd view 1 --full
```
`--late` shows packed orders older than `late_pack_days` and shipped orders older than `late_ship_days`. `view` hides name, phone and address; `--full` shows them. Use `--full` only when you must.

## Send events to the next app
```
sd outb
sd outb --live
```
One file in the `outbox` folder, one JSON line per event: `kocz.samp.ship`, `.dlvd`, `.canc`, `.retn`, `.lost`. No name, phone or address inside. Run it again: only new events go out.

## Commands
| Command | Writes? | Does |
|---|---|---|
| `stat` | no | counts, late orders |
| `impo <file>` | yes | load orders |
| `move <id\|ref> --to <step>` | yes | move one order |
| `trak <file>` | yes | apply carrier updates |
| `list` · `view` | no | orders, one order with history |
| `outb` | yes | write the outbox file |

## Flags
`--json` · `--conf <file>` · `--live` · `--dry-run` (the default for writes; with `--live` it is refused) · `--stat` · `--late` · `--limit <n>` · `--skip <n>` · `--full` · `--to` · `--carr` · `--trak` · `--note` · `--time` · `--format csv|jsonl` · `--batch <n>`

## Exit codes
0 ok · 1 failed · 2 wrong input · 3 file finished with refused rows · 4 refused (wrong step, missing data, cool-down, cap, busy, file already there).

## When something goes wrong
| You see | Do |
|---|---|
| `order is not ready for that step` | Fill the missing name, phone, address, carrier or tracking, then move again. |
| `sample refused: cooldown` | The creator already has that product. Cancel the old order or wait. |
| `sample refused: daily cap` | Wait for tomorrow (UTC) or raise `orde_dayz_maxz`. |
| `another run` | A second run is active. Wait for it to end. |
| `bad platform` | Add the platform to `plat_list` or fix the file. |
