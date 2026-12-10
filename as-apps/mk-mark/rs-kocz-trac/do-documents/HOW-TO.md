# HOW-TO

Short name used below: `rt` = `E:\zz-base-home\as-apps\mk-mark\rs-kocz-trac\zig-out\bin\rs-kocz-trac.exe`. Every write is a practice run until you add `--live`. Add `--json` to any command for one JSON document.

## Make the results file
One row = one creator, one campaign, one day. A CSV needs the column names on the first line.
```
plat,hand,camp,day,view,lead,ordr,cost,note
tiktok,ann,tet26,2026-12-01,1000,10,2,500000,first week
tiktok,ann,tet26,2026-12-02,2000,5,1,250000,
```
- `plat`, `hand`, `camp`, `day` are required. `plat` must be in `plat_list` (see CONFIG.md).
- `hand`: the creator's handle. A leading `@` and capital letters are fine; they are cleaned.
- `camp`: the campaign word, up to 24 letters, digits, `.`, `_`, `-`. Use the same word as in the creator's deal.
- `day`: `YYYY-MM-DD`, 2000 to 2100.
- `view`, `lead`, `ordr`: whole numbers. `cost`: whole dong, no dots or commas.
- An empty number keeps the saved one. A new row starts at 0.
- Use one source for each column (for example: views from the platform report, leads from your form, orders from your order list).
- A JSONL file has one JSON object per line with the same names.
- An unknown column stops the file.

## Load a file
1. Practice:
```
rt impo results.csv
```
Output:
```
impo | results.csv | rows 2 | created 2 updated 0 same 0 | events 2 | bad 0 | dry-run (add --live to apply)
```
2. Save it:
```
rt impo results.csv --live
```
3. Load the same file again: it says `same 2` and changes nothing.
4. A corrected number for an old day: put that day in a new file with the new number and load it. The old number is replaced.

## See results per creator
```
rt list
```
Output:
```
list | sort last | rows 1
tiktok:ann | * | days 2 | views 3000 leads 15 orders 3 | cost 750000 | per 1000 views 250000 lead 50000 order 250000 | last 2026-12-02
```
Options:
- `--sort view` (or `lead`, `ordr`, `cost`): biggest first. The default is newest first.
- `--plat tiktok` · `--camp tet26` · `--from 2026-12-01 --to 2026-12-31`: only those rows are added up.
- `--limit 20 --skip 20`: the next page.
`-` means there is no count yet (no views, leads or orders), so the cost cannot be divided.

## See one creator
```
rt view tiktok:ann
```
It shows the total, one line per campaign, and the latest days.

## Send changes on
1. Practice:
```
rt outb
```
2. Write the file:
```
rt outb --live
```
Output:
```
outb | events 2 | seq 1-2 | remaining 0 | E:\.zz-base-part\as-apps\mk-mark\rs-kocz-trac\outbox\rslt-20261209T072910Z-00000001.ndj | live
```
Running it again says `nothing to send`.

## Check the counts
```
rt stat
```

## Errors
| Message | Fix |
|---|---|
| `bad platform - the platform is not in plat_list` | Use a name from `plat_list`, or add it |
| `bad date - not YYYY-MM-DD from 2000 to 2100...` | Write the day like `2026-12-03`, and a real day |
| `bad number - not a whole number, negative or over its limit` | Digits only; money in whole dong |
| `bad campaign` | Letters, digits, `.`, `_`, `-`, up to 24 |
| `bad input file - ... an unknown column` | Use only the column names above |
| `not found - no result rows for that creator` | Check the name with `rt list`; the form is `tiktok:ann` |
| `bad sort - not one of last view lead ordr cost` | Pick one of those words |
| `another run is active` | Wait for the other run to end |
| `outbox file exists` | Wait one second and run again |
| Exit 3 after `impo` | Some rows were refused: read the row lines, fix them, load that file again |
