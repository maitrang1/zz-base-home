# HOW-TO

Short name used below: `lk` = `~/zz-base-home/as-apps/sa-sale/lk-refe-trac/zig-out/bin/lk-refe-trac` (or the `.exe` on Windows). Every write is a practice run until you add `--live`. Add `--json` to any command for one JSON document.

## Read the codes
1. Run `gv-refe-code outb --live` first, so its outbox has the newest codes.
2. Read them (the folders in `inbx_dirz_*` are used, or give a folder or one `.ndj` file):
```
lk inbx
lk inbx --live
```
Output:
```
inbx | files 1 (already read 0, missing 0) | lines 1 | applied 1 same 0 skipped 0 | bad 0 | live
```
Run it again: files already read are skipped.

## Match orders
1. Make a CSV (or JSONL) file. Required columns: `ordz` `codz` `cust`. Optional: `amnt` `time`.
```
ordz,codz,cust,amnt
SO-1,REFANN01,bob02,150000
SO-2,NOPE99,cy03,90000
```
2. Practice, then save:
```
lk trak orders.csv
lk trak orders.csv --live
```
Output:
```
trak | orders.csv | rows 2 | conf 1 unkn 1 retd 0 same 0 | events 1 | bad 0 | live
```
An order ref already saved counts once (`same`).

## See orders
```
lk list
lk list --matc unkn
lk view SO-1
```

## Send events to the next app
```
lk outb --live
```
One file in the `outbox` folder, one JSON line per confirmed match. Run it again: only new events go out.

## Commands
| Command | Writes? | Does |
|---|---|---|
| `stat` | no | counts |
| `inbx [folder\|file]` | yes | read codes from gv-refe-code's outbox |
| `trak <file>` | yes | match orders to codes |
| `list` · `view <order>` | no | orders with status, one order |
| `outb` | yes | write the outbox file |

## Flags
`--json` · `--conf <file>` · `--live` · `--dry-run` · `--matc pend|conf|unkn|retd` · `--codz` · `--limit <n>` · `--skip <n>` · `--format csv|jsonl` · `--batch <n>`

## When something goes wrong
| You see | Do |
|---|---|
| order is `unkn` | Run `inbx` for the newest codes, then check the code text. |
| order is `retd` | The code was retired before the order. Pay no reward. |
| `another run` | A second run is active. Wait for it to end. |
| exit 3 | Some rows were refused. Read the errors file in the data folder, fix them, load that file again. |
