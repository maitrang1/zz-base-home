# HOW-TO

Short name used below: `fs` = `E:\zz-base-home\as-apps\mk-mark\fk-kocz-scor\zig-out\bin\fk-kocz-scor.exe`. Every write is a practice run until you add `--live`. Add `--json` to any command for one JSON document.

## Make the creators file
One row = one creator. A CSV needs the column names on the first line.
```
plat,hand,foll,folg,post,acct,like,comm,uniq,spam,grow,bio,pic,note
tiktok,ann,50000,20,3,10,5,1,20,50,80,0,0,checked 2026-12-09
tiktok,bob,20000,300,200,900,800,60,85,3,2,1,1,
```
- `plat`, `hand` are required. `plat` must be in `plat_list` (see CONFIG.md). A leading `@` and capital letters in `hand` are cleaned.
- `foll` followers · `folg` following · `post` number of posts · `acct` account age in days.
- `like`, `comm`: average likes and comments per post.
- `uniq`: percent of comments that are different from each other (0-100). `spam`: percent of comments that look like spam (0-100).
- `grow`: follower growth over the last 7 days, in percent (0-10000).
- `bio`, `pic`: 1 = the profile has a bio / picture, 0 = it has not.
- Leave a number empty when you do not know it. That rule is skipped. The more you fill in, the better the score.
- A JSONL file has one JSON object per line with the same names. An unknown column stops the file.

## Load a file
1. Practice:
```
fs impo creators.csv
```
Output:
```
impo | creators.csv | rows 2 | created 2 updated 0 same 0 | events 2 | bad 0 | dry-run (add --live to apply)
```
2. Save it:
```
fs impo creators.csv --live
```
3. Load the same file again: it says `same 2` and changes nothing.
4. New numbers for a creator: put the creator in a new file with the changed numbers and load it. Empty cells keep the saved numbers.

## Rank creators by risk
```
fs list --sort risk
```
Output:
```
list | sort risk | rows 2
tiktok:ann | score 80 | risk | rules 8 | foll 50000 | engl:25 uniq:20 ...
tiktok:bob | score 0 | clea | rules 8 | foll 20000 | -
```
Options:
- `--verd risk` (or `warn`, `clea`, `unkn`): only that verdict.
- `--plat tiktok`: one platform. `--sort foll`: most followers first. The default is newest first.
- `--limit 20 --skip 20`: the next page.

## See one creator
```
fs view tiktok:ann
```
It shows the score, verdict, reasons and every number saved.

## What the rules mean
| Code | Points | When |
|---|---|---|
| engl | 25 or 10 | likes + comments per follower very low (under 0.30% or 0.80%), at 1000+ followers |
| engh | 10 | engagement over 25% at 10000+ followers |
| foly | 10 | follows 3x more than followers, under 5000 followers |
| uniq | 20 or 8 | few different comments (under 40% or 60%) |
| spam | 15 or 5 | many spam comments (over 30% or 15%) |
| grow | 20 or 10 | followers jumped 50%+ or 20%+ in 7 days |
| newa | 15 | account under 30 days old with 10000+ followers |
| fewp | 10 | under 5 posts with 10000+ followers |
| bio0 / pic0 | 5 each | no bio / no picture |

Verdict: `risk` from 60, `warn` from 30, else `clea`. `unkn` when fewer than 3 rules had numbers.

## Send changes on
1. Practice:
```
fs outb
```
2. Write the file:
```
fs outb --live
```
One file `outbox/scor-<date>-<number>.ndj` holds one event per line (`kocz.fake.scor`). Events are sent once. An existing file is never overwritten.

## If something fails
- Exit 3 on `impo`: some rows were refused. Read the row lines, fix those rows, load that file again.
- Exit 4: another run is active, or a file is in the way. Wait, then retry.
- `bad config`: the name shown in `aa-conf-main.json` is wrong. Fix it or remove the file for defaults.
