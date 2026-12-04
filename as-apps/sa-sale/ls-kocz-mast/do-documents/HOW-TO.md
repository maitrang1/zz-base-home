# HOW-TO
Short name used below: `ls` = `E:\zz-base-home\as-apps\sa-sale\ls-kocz-mast\zig-out\bin\ls-kocz-mast.exe`. Every write is a practice run until you add `--live`. Add `--json` to any command for one JSON document.

## Add or update creators
1. Make a CSV (or JSONL) file. Required columns: `plat` `hand`. Optional: `name` `kind` `tier` `agen` `tags` `foll` `link` `stat` `note`.
```
plat,hand,name,kind,tier,tags
tiktok,ann.beauty,Ann,koc,nano,genz beauty
facebook,bob,Bob,kol,macr,
```
- `plat` must be in `plat_list`. `hand` is the creator's handle.
- `kind`: `koc` `kol` `expert` `celeb` `virtual`. Empty on a new row becomes `koc`; empty on an existing row keeps it.
- `tier`: any word in `tier_list`, or empty to leave unset or unchanged.
- `tags`: space, comma or `|` separated words, up to 8, lowercase.
- `stat`: any of `pros shor cont nego actv paus done drop bloc`, or empty to keep. A new creator with no `stat` starts at `pros`.
2. Practice, then save:
```
ls impo creators.csv
ls impo creators.csv --live
```
Refused rows are listed on screen and, with `--live`, saved in a `kocz-<id>.errs.txt` file in the data folder. The exit code is 3 when some rows were refused. Loading the same row again changes only the fields you filled in.

## Read in what the other apps did
```
ls inbx --live
```
With no path, this reads the three folders in `inbx_dirz_wind`/`inbx_dirz_unix` (set in `CONFIG.md` to `kf-kocz-find`, `sd-kocz-ship` and `cd-kocz-issu`'s outbox folders). Pass one `.ndj` file or one folder to read just that:
```
ls inbx E:\.zz-base-home-tena\as-apps\mk-mark\cd-kocz-issu\outbox --live
```
A file already read in full (same size as last time) is skipped. Shortlisted, sampled and issued events move a creator's status forward automatically; a `drop` event before any shortlist is ignored (the creator was never really on the list).

## Save a deal
1. Make a file. Required columns: `plat` `hand` `camp`. Optional: `kind` `star` `endd` `fee` `dlvr` `stat` `note`.
```
plat,hand,camp,kind,star,endd,fee,dlvr
tiktok,ann.beauty,tet26,once,2026-12-01,2026-12-20,3000000,2
```
- `kind`: `once` `long` `amba` `rost`. `star`/`endd`: `YYYY-MM-DD`, or empty. The end is never before the start.
- Saving a new or changed deal with status `open` (the default) bumps the creator one step toward `actv`.
2. Practice, then save:
```
ls deal deals.csv
ls deal deals.csv --live
```

## Look at creators
```
ls list
ls list --stat actv --plat tiktok
ls list --tier nano --tag genz
ls view tiktok:ann.beauty
```
`list` shows each creator with open deals, fee total and simple result counts. `view` also shows the link, note, all result counters and the last deals and status history.

## See deals ending soon
```
ls dues
ls dues --days 7
```
Shows open deals ending within the window (default `dues_days_dflt`), soonest first, including ones already late.

## Move a creator's status by hand
```
ls move tiktok:ann.beauty --to paus --note "on break"
ls move tiktok:ann.beauty --to paus --note "on break" --live
```
Any status is allowed except moving a creator out of `bloc` — that is final; add the creator again under a clearly different handle only if it is truly someone else.

## Send events to the next app
```
ls outb
ls outb --live
```
One file in the `outbox` folder, one JSON line per event: `kocz.mast.stat` (status changed) or `kocz.mast.deal` (deal saved). Run it again: only new events go out.

## Commands
| Command | Writes? | Does |
|---|---|---|
| `stat` | no | counts |
| `impo <file>` | yes | add or update creators |
| `inbx [path]` | yes | read upstream outbox events |
| `deal <file>` | yes | save deals |
| `move <id\|plat:hand>` | yes | set a creator's status by hand |
| `list` · `view` · `dues` | no | creators with results, one creator's card, deals ending soon |
| `outb` | yes | write the outbox file |

## Flags
`--json` · `--conf <file>` · `--live` · `--dry-run` (the default for writes; with `--live` it is refused) · `--stat` · `--plat` · `--kind` · `--tier` · `--tag` · `--to` · `--days <n>` · `--limit <n>` · `--skip <n>` · `--note` · `--format csv|jsonl` · `--batch <n>`

## When something goes wrong
| You see | Do |
|---|---|
| `creator is blocked` | That creator is final. Add a new one only if it is a different person. |
| `not found` | Check the id with `list`, or the platform:handle spelling. |
| `bad event line` | The inbox file is not a real outbox .ndj from one of the three apps; check the path. |
| `another run` | A second run is active. Wait for it to end. |
| `db file clash` | `mast.db` is not ours. Move it aside by hand, then rerun. |
