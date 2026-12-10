# HOW-TO

Short name used below: `bf` = `E:\zz-base-home\as-apps\mk-mark\bf-kocz-brie\zig-out\bin\bf-kocz-brie.exe`. Every write is a practice run until you add `--live`. Add `--json` to any command for one JSON document.

## Make the deals file
One row = one creator, one campaign. A CSV needs the column names on the first line.
```
plat,hand,camp,kind,star,endd,fee,dlvr,post,tmpl,note
tiktok,ann,tet26,once,2026-12-10,2026-12-31,3000000,2,1 reel + 1 story,,first deal
```
- `plat`, `hand`, `camp` are required. `plat` must be in `plat_list` (see CONFIG.md).
- `hand`: the creator's handle. A leading `@` and capital letters are fine.
- `camp`: the campaign word, up to 24 letters, digits, `.`, `_`, `-`. Use the same word everywhere for this deal.
- `kind`: `once` (one-off post), `long` (long contract), `amba` (ambassador), `rost` (always-on roster). Empty = `once`.
- `star` and `endd`: `YYYY-MM-DD`. The end can stay empty (open-ended).
- `fee`: whole dong. `dlvr`: how many posts. `post`: what to post, in words.
- `tmpl`: the name of your own template. Empty = the built-in one.
- An empty value keeps the saved one. A JSONL file has one JSON object per line with the same names.

## Load a file
1. Practice:
```
bf impo deals.csv
```
Output:
```
impo | deals.csv | rows 1 | created 1 updated 0 same 0 | events 1 | bad 0 | dry-run (add --live to apply)
```
2. Save it:
```
bf impo deals.csv --live
```
3. Change a deal: put the new value in a file and load it. Only a draft or ready brief can change. Changing a ready brief sets it back to draft.

## See the briefs
```
bf list
```
Output:
```
list | stat any | rows 1
#1 | tiktok:ann | tet26 | once | 2026-12-10 to 2026-12-31 | fee 3000000 | deliverables 2 | draf
```
Options: `--plat tiktok` · `--camp tet26` · `--stat redy` (draf, redy, sent, sign, canc) · `--limit 20 --skip 20`. `bf view tiktok:ann` shows every brief of one creator.

## Make the contract text
1. Practice (prints the text, saves nothing):
```
bf make tiktok:ann --camp tet26
```
Output starts with:
```
CREATOR BRIEF AND CONTRACT
Campaign: tet26 (one-off)
Creator: ann on tiktok
Term: 2026-12-10 to 2026-12-31
Deliverables: 2 post(s): 1 reel
Fee: 3000000 VND (whole dong)
```
2. Save it and mark the brief ready:
```
bf make tiktok:ann --camp tet26 --live
```
The file is `docs\tiktok-ann-tet26.txt` in the data folder. A brief needs a start day and at least 1 post, or `make` stops with `brief is not ready`.

## Use your own template
1. Make the folder `tmpl` inside the data folder and put `kol-vi.txt` in it. Write plain text with these slots: `{{plat}}` `{{hand}}` `{{camp}}` `{{kind}}` `{{star}}` `{{end}}` `{{fee}}` `{{dlvr}}` `{{post}}` `{{note}}`.
2. Put `kol-vi` in the `tmpl` column of the deal.
3. Run `bf make` again. An unknown slot stops the run with `bad template`.

## Follow the deal
After you sent the file:
```
bf move tiktok:ann --camp tet26 --to sent --live
```
After it is signed: `--to sign`. To cancel (from draft, ready or sent): `--to canc`. Run it without `--live` first to see the move. A sent, signed or cancelled brief never changes. For new terms, use a new campaign word.

## Send changes on
```
bf outb
bf outb --live
```
The second command writes the file. Running it again says `nothing to send`.

## Check the counts
```
bf stat
```

## Errors
| Message | Fix |
|---|---|
| `bad platform - the platform is not in plat_list` | Use a name from `plat_list`, or add it |
| `bad date - not YYYY-MM-DD from 2000 to 2100, or the end is before the start` | Write the day like `2026-12-03`; end on or after start |
| `bad number - not a whole number, negative or over its limit` | Digits only; fee in whole dong |
| `bad deal kind` | Use once, long, amba or rost |
| `bad template` | Template name: letters, digits, `_`, `-`. Slots: see the list above |
| `brief is not ready` | Load the start day (`star`) and `dlvr` (1 or more) |
| `brief is frozen` | Sent, signed and cancelled briefs never change: use a new campaign word |
| `status move not allowed` | Path: draft, ready (by `make`), sent, signed. Cancel from draft, ready or sent |
| `not found - no brief for that creator and campaign, or the template file is missing` | Check with `bf list`; add `--camp` |
| `another run is active` | Wait for the other run to end |
| Exit 3 after `impo` | Some rows were refused: read the row lines, fix them, load that file again |
