# HOW-TO

Short name used below: `kf` = `E:\zz-base-home\as-apps\mk-mark\kf-kocz-find\zig-out\bin\kf-kocz-find.exe`. Every write is a practice run until you add `--live`. Add `--json` to any command for one JSON document.

## Write a brief
A brief is a small JSON file. Only `name` and `nich_list` are required.
```
{
"name": "skincare-hcm",
"nich_list": ["skincare", "serum", "da dau"],
"nich_excl": ["gambling"],
"regi_list": ["ho chi minh", "sai gon"],
"lang_list": ["vi"],
"plat_list": ["tiktok", "facebook"],
"foll_minz": 1000,
"foll_maxz": 100000,
"weig_nich": 50,
"weig_regi": 20,
"weig_enga": 30,
"shor_minz": 60,
"shor_maxz": 50,
"need_enga": false
}
```
- `foll_maxz` 0 means no top limit.
- `name`: lowercase letters, digits and `-`, up to 40.
- Words match whole words, with or without Vietnamese accents. A word needs 3 or more letters.
- Empty `regi_list` and `lang_list` mean "anywhere", so region scores 100.
- The three weights must add up to 100.
- `nich_excl`: a creator with one of these words is rejected.
- `need_enga`: true rejects creators with no engagement numbers.
- An unknown key is refused.

## Save a brief
1. Practice:
```
kf brie skincare-hcm.json
```
2. Save it, and score every creator again:
```
kf brie skincare-hcm.json --live
```
Saving the same file again changes nothing. A changed file makes version 2 and scores everyone again.

## See the briefs
```
kf brie
kf brie skincare-hcm
```

## Load creators
File columns (any order, `plat` and `hand` required): `plat hand name foll post_samp view_aver like_aver comm_aver shar_aver save_aver bioz tags loca lang audi_regi_perc link srcz seen`. CSV needs a header line. JSONL is one object per line with the same names. Missing numbers stay "unknown", never 0.
1. Practice:
```
kf impo creators.csv
```
2. Load for real:
```
kf impo creators.csv --live
```
Refused rows are counted and listed in `import-<id>.errs.txt` in the data folder; exit code is 3 when there are any. Loading the same file again changes nothing. A row with an older `seen` date than the stored one is skipped.

## Score again
After you change settings in the config, or to be sure:
```
kf scor --live
```

## See the ranking
```
kf list --brief skincare-hcm --min 60 --limit 20
kf list --stat shor
```
`--stat` is `new`, `shor` or `rejc`. `--brief` can be left out when there is only one brief.

## See why a creator scored what it did
```
kf view tiktok:ngoc.beauty
```
The line `n=2/3 r=loca e=1200/1618 t=nano` means: 2 of 3 niche words found, region matched by location, engagement 1200 bps against a typical 1618, tier nano.

## Shortlist
```
kf shor
kf shor --live
```
Takes the best creators with status `new` and a total at or above `shor_minz`, until `shor_maxz` are shortlisted.

## Drop one creator
```
kf drop tiktok:ngoc.beauty --live
```
A drop is final: new imports and new brief versions never bring the creator back for that brief.

## Send to the next app
```
kf outb
kf outb --live
```
Writes `outbox\kocz-<date>-<number>.ndj` in the data folder, one line per shortlist or drop event, and marks them sent. At most `outb_evnt_maxz` lines per file; run again for the rest.

## Check the numbers
```
kf stat
```

## If something goes wrong
| Message | What to do |
|---|---|
| another run is active | wait for it to end, then run again |
| no brief | save a brief first (`brie`) |
| several briefs exist | add `--brief <name>` |
| bad platform / handle | the platform must be in `plat_list` in the config |
| outbox file already exists | a file with the same name is in the way; move it and run again |
