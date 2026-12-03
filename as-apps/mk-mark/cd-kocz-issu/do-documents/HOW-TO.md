# HOW-TO

Short name used below: `cd` = `E:\zz-base-home\as-apps\mk-mark\cd-kocz-issu\zig-out\bin\cd-kocz-issu.exe`. Every write is a practice run until you add `--live`. Add `--json` to any command for one JSON document.

## Issue codes
1. Make a CSV (or JSONL) file. Required columns: `plat` `hand` `camp`. Optional: `codz` `pctz` `note`.
```
plat,hand,camp,pctz
tiktok,ann.beauty,tet26,15
facebook,bob,tet26,
```
- `plat` must be in `plat_list`. `hand` is the creator's handle. `camp` is a short campaign word (a-z 0-9 . _ -, up to 24).
- `codz` empty: the app makes one from `code_pref` and the handle, like `KOCANNBEAUTY`. If it is taken, it adds 2, 3 and so on.
- `codz` given: 4 to `code_lenz_maxz` letters or digits. It must not be used by anyone, ever.
- `pctz`: discount percent, 0 to `pctz_maxz`. Empty means `pctz_dflt` for a new code, and "keep it" for an existing one.
2. Practice, then save:
```
cd impo codes.csv
cd impo codes.csv --live
```
Refused rows are listed on screen and, with `--live`, saved in an `issu-<id>.errs.txt` file in the data folder. The exit code is 3 when some rows were refused. Loading the same file again changes nothing; a new discount or note updates the code.

## Give the creator their link
```
cd view KOCANNBEAUTY
```
Shows the link: `link_base?ref=KOCANNBEAUTY&utm_source=tiktok&utm_medium=creator&utm_campaign=tet26`.

## Load clicks, orders and returns
Columns: `codz` `kind` `refz`. Optional: `qtyz` (default 1) `amnt` (default 0) `time` (default now).
```
codz,kind,refz,qtyz,amnt
KOCANNBEAUTY,clik,2026-12-03,120,
KOCANNBEAUTY,ordr,SO-1001,1,300000
KOCANNBEAUTY,retn,SO-1001,1,300000
```
- `kind`: `clik` (clicks, no amount), `ordr` (orders and revenue), `retn` (returned orders and refund).
- `refz`: your own id for the row, like the order id or the day. The same code, kind and ref are counted once.
```
cd trak usage.csv
cd trak usage.csv --live
```

## Look at codes
```
cd list
cd list --stat act --plat tiktok
cd list --hand ann.beauty
cd view KOCANNBEAUTY
```
`list` shows clicks, orders and net revenue per code. `view` also shows the link, revenue, refunds and the note.

## Retire a code
```
cd retr KOCANNBEAUTY --note "deal ended"
cd retr KOCANNBEAUTY --note "deal ended" --live
```
The code stays in the list as `ret`. Usage later than `retr_grac_days` after this is refused. The creator can get a new code for the same campaign with `impo`.

## Send events to the next app
```
cd outb
cd outb --live
```
One file in the `outbox` folder, one JSON line per event: `kocz.code.issu` or `kocz.code.retr`. Run it again: only new events go out.

## Commands
| Command | Writes? | Does |
|---|---|---|
| `stat` | no | counts |
| `impo <file>` | yes | issue codes |
| `trak <file>` | yes | add clicks, orders, returns |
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
