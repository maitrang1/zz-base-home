# HOW-TO

Short name used below: `gv` = `~/zz-base-home/as-apps/sa-sale/gv-refe-code/zig-out/bin/gv-refe-code` (or the `.exe` on Windows). Every write is a practice run until you add `--live`. Add `--json` to any command for one JSON document.

## Issue codes
1. Make a CSV (or JSONL) file. Required columns: `plat` `hand` `camp`. Optional: `codz` `rfer` `refe` `note`.
```
plat,hand,camp,rfer,refe
direct,ann01,tet26,50000,20000
site,bob02,tet26,,
```
- `plat` must be in `plat_list`. `hand` is the referring customer's id. `camp` is a short campaign word (a-z 0-9 . _ -, up to 24).
- `codz` empty: the app makes one from `code_pref` and the customer id, like `REFANN01`. If it is taken, it adds 2, 3 and so on.
- `codz` given: 4 to `code_lenz_maxz` letters or digits. It must not be used by anyone, ever.
- `rfer` (referrer reward), `refe` (referee reward): integer minor units, 0 to `rewd_maxz`. Empty means the config default for a new code, and "keep it" for an existing one.
2. Practice, then save:
```
gv impo codes.csv
gv impo codes.csv --live
```
Refused rows are listed on screen and, with `--live`, saved in an `issu-<id>.errs.txt` file in the data folder. The exit code is 3 when some rows were refused. Loading the same file again changes nothing; new rewards or a note update the code.

## Give the customer their link
```
gv view REFANN01
```
Shows the link: `link_base?ref=REFANN01&utm_source=direct&utm_medium=referral&utm_campaign=tet26`.

## Load clicks, signups, orders and returns
Columns: `codz` `kind` `refz`. Optional: `qtyz` (default 1) `amnt` (default 0) `time` (default now).
```
codz,kind,refz,qtyz,amnt
REFANN01,clik,2026-12-03,120,
REFANN01,sign,cust-9001,1,
REFANN01,ordr,SO-1001,1,300000
REFANN01,retn,SO-1001,1,300000
```
- `kind`: `clik` (clicks, no amount), `sign` (referee signups, no amount), `ordr` (referee orders and revenue), `retn` (returned orders and refund).
- `refz`: your own id for the row, like the order id or the day. The same code, kind and ref are counted once.
```
gv trak usage.csv
gv trak usage.csv --live
```

## Look at codes
```
gv list
gv list --stat act --plat direct
gv list --hand ann01
gv view REFANN01
```
`list` shows clicks, signups, orders and net revenue per code. `view` also shows the link, revenue, refunds and the note.

## Retire a code
```
gv retr REFANN01 --note "program ended"
gv retr REFANN01 --note "program ended" --live
```
The code stays in the list as `ret`. Usage later than `retr_grac_days` after this is refused. The customer can get a new code for the same campaign with `impo`.

## Send events to the next apps
```
gv outb
gv outb --live
```
One file in the `outbox` folder, one JSON line per event: `refe.code.issu` or `refe.code.retr`. Run it again: only new events go out.

## Commands
| Command | Writes? | Does |
|---|---|---|
| `stat` | no | counts |
| `impo <file>` | yes | issue codes |
| `trak <file>` | yes | add clicks, signups, orders, returns |
| `retr <code\|id>` | yes | retire a code |
| `list` · `view` | no | codes with totals, one code with its link |
| `outb` | yes | write the outbox file |

## Flags
`--json` · `--conf <file>` · `--live` · `--dry-run` (the default for writes; with `--live` it is refused) · `--stat act|ret` · `--plat` · `--hand` · `--limit <n>` · `--skip <n>` · `--note` · `--format csv|jsonl` · `--batch <n>`

## When something goes wrong
| You see | Do |
|---|---|
| `code already used` | Leave `codz` empty, or pick another code. |
| `already has an active code` | Retire the old code first, or leave `codz` empty. |
| `code is retired` | The row came in after the grace days. Issue a new code. |
| `bad usage ref` | Use a new `refz`, or fix the numbers to match the first load. |
| `another run` | A second run is active. Wait for it to end. |
