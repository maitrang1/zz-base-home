# HOW-TO

Short name used below: `lw-disc-chec` = `E:\zz-base-home\as-apps\se-secu\lw-disc-chec\zig-out\bin\lw-disc-chec.exe`

## Set up your campaigns (once)
1. Run `lw-disc-chec stat` and note the `data` folder.
2. In that folder, write `camp-term.json` (format in [CONFIG](CONFIG.md)).
3. Run `lw-disc-chec camp` to see your campaigns. A mistake in the file is named on screen.

## Check a caption
```
lw-disc-chec chek --camp tet26 --plat tiktok --date 2026-01-12 --text "#ad Tết này dùng @zzown, mã LINH10 #zzowntet"
```
- `--plat` is the platform name as written in the campaign's `plat_list` (any case).
- `--date` is the day the post went up; without it, today is used (in the `tzzz_minu` time zone).
- For a long caption, save it to a file and use `--file C:\path\caption.txt` (or `--file -` to read another program's output).

## Fail reasons
| reason | means | fix |
|---|---|---|
| disc_miss | no disclosure found | add "#ad" or "#quangcao" at the start |
| disc_late | the disclosure is past the first `disc_head_maxz` characters | move it to the start |
| disc_nega | a "not an ad" phrase, or a "không / ko / not" word right before the disclosure | remove the denial |
| term_miss | a required tag, @mention or code is missing | add it exactly |
| term_bann | a banned name is in the caption | remove it |
| plat_miss | the campaign has a platform list and `--plat` was not given | pass `--plat` |
| plat_bad | the platform is not in the campaign's list | post on an allowed platform |
| date_out | the post date is outside the campaign dates | repost inside the dates, or fix the terms |
`at N` counts from the start of the cleaned caption (lowercase, no accents, single spaces). With `--json` you get that cleaned text in the `fold` field.

## Platform label instead of a hashtag
If the platform's own "paid partnership" label is on, add `--labl`. The ledger records that you said so.

## Count the post (save a ledger line)
```
lw-disc-chec chek --camp tet26 --plat tiktok --kocz linh --post https://www.tiktok.com/@linh/video/123 --live --text "..."
```
`--live` needs `--kocz` (creator) and `--post` (the post id or link; always pass it the same way). One line goes to `disc-ledg.ndjson`. A post that already passed is not added again (`ledger same`). A post counts by its newest line: if a later check fails (the caption was edited), it no longer counts.

## See past checks
```
lw-disc-chec hist --camp tet26
```
Add `--after 10` to skip the first 10 lines, `--limit 20` to show at most 20.

## Get JSON
Add `--json` to any command. You get one JSON document with `ok`, `cmd`, `exit`.

## Errors
| Message | Fix |
|---|---|
| campaign terms missing or bad | write or fix `camp-term.json`; the line above names the problem |
| bad usage | a flag is missing or wrong; `--live` needs `--kocz` and `--post` |
| bad text input | the caption is empty, not UTF-8, has a hidden right-to-left mark, or is over `text_byte_maxz` |
| bad config | fix the key or phrase named in the message |
| another run is active | wait for the other `--live` run to end |
| ledger unreadable | check `disc-ledg.ndjson`; if it is full, move it aside by hand |
Exit codes: 0 pass · 1 fail · 2 usage · 3 post failed the check · 4 blocked state (lock, ledger).

## Hand-tasks for the owner
1. Approve or edit the disclosure, negation and negation-word lists in `aa-conf-main.json`.
2. Write `camp-term.json` with your real campaigns.
