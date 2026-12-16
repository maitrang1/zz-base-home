# How to use fb-face-post

## Do the first live run
1. Set up and log in fb-face-webs (its HOW-TO, "First run").
2. Preview a profile post, then add `--live` and check it on Facebook.

## Post to your profile
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe prof --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --text E:\post.txt --media E:\a.jpg,E:\b.jpg --live
```

## Post to groups
1. Save your list as `grou-list.json` in this folder:
```
E:\.zz-base-part\pn-part-data\a000\b000\c000\pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze\APPs-zzOWN.com\ch-chat\fb-face-post\data
```
```
[
{ "url": "https://www.facebook.com/groups/123", "name": "Exact group name", "tags": ["car"], "regi": "north" }
]
```
2. Preview, then add `--live`:
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe grou --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --text E:\post.txt --media E:\a.jpg --tag car
```
3. Run the same command again later: only the groups not yet posted are sent.

## Post on a page you manage
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe page --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --text E:\post.txt --media E:\a.jpg --url https://www.facebook.com/yourpage
```

## List on Marketplace
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe mpla --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --text E:\desc.txt --media E:\a.jpg --title "Toyota Vios 2019" --price 385000000 --tag car
```
`--tag` also ticks those groups in the listing. The location comes from your settings.

## Post the best car
`cars` takes the ready cars best rank first and uses the first one that passes. Without `--rehearse` or `--live` it only previews: posts nothing, saves nothing. The photos are only the ones pi-prod-imgs marked ok, in pd-prod-data's order: pi's cover first, then the seller's oldest first. A car with fewer than 2 ok photos is skipped (`photos` missing).
1. Preview:
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe cars --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze
```
2. Each skipped car shows why: `miss: ...` (blank form lines such as `FUEL_TYPE`), `sent N days ago`, or `unsure: settle it first`. `PICK` shows the car it would post.
3. Rehearse: saves the car's files, fills the real form and stops before **Publish**.
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe cars --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --rehearse
```
4. Happy with it? Add `--live` instead of `--rehearse` to post. The car code goes into the ledger by itself, so the next `cars` knows this car went out.
5. `--code <car code>` posts one car you choose. It still skips a car that is unsure, was sent lately or has blank form lines.
6. Exit 4 means no car is ready. A blank line such as `FUEL_TYPE` is filled in the car file by hand ("The car file"), or the car stays skipped.

## List a car
Cars use Facebook's vehicle form. `--cars` takes one car per file.

### The car file
Save as `E:\cars.txt`:
```
BRAND: Toyota
MODEL: Vios
YEAR: 2019
ODO_KM: 45000
BODY_STYLE: Sedan
FUEL_TYPE: Gasoline
TRANSMISSION: Automatic
CONDITION: Good
LOCATION: Hà Nội
```
| Line | Allowed |
|---|---|
| BODY_STYLE | Coupe, Truck, Pickup, Sedan, Hatchback, SUV, Convertible, Wagon, Minivan, MPV |
| FUEL_TYPE | Diesel, Electric, Gasoline, Flex, Hybrid, Petrol, Plug-in hybrid |
| TRANSMISSION | Automatic, CVT, DCT, Manual |
| CONDITION | Excellent, Very good, Good, Fair, Poor |
| ODO_KM | digits only; under 300 is listed as 300 |
| LOCATION | city; may be left out if the partner has `loca` set |

Give no `--title`: Facebook builds it from year, brand and model. A price of 1 billion or more is typed without its last three zeros, because the form refuses it in full.

1. Preview (opens no browser):
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe mpla --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --cars E:\cars.txt --text E:\desc.txt --media E:\a.jpg,E:\b.jpg --price 385000000
```
2. Rehearse: fills the real form and stops before **Publish**. It prints the path of a screenshot. Facebook may still save your selling location.
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe mpla --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --cars E:\cars.txt --text E:\desc.txt --media E:\a.jpg,E:\b.jpg --price 385000000 --rehearse
```
3. Happy with it? Post:
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe mpla --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --cars E:\cars.txt --text E:\desc.txt --media E:\a.jpg,E:\b.jpg --price 385000000 --live
```
Add `--tag car` to tick your groups, after the first car has gone out fine.
If the form has changed, a live run may stop as "unsure": check Facebook, then "Fix an unsure post".

## See what happened
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe list --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze
```

## Fix an unsure post
1. Look on Facebook: is the post there?
2. Use the key from the list (here `KEY`), with `sent` or `fail`:
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe settle KEY --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --stat sent --live
```
3. If the note shows a `fb-face-webs unlock` command and the post is not there, run that too.

## Errors
| Message | Fix |
|---|---|
| bad car file | Fix the line it names ("The car file") |
| rehearsal failed | Read the lines under it and open the screenshot; nothing was published |
| a post is unsure | "Fix an unsure post", above |
| cars could not read pd-prod-data | Build pd-prod-data, or fix `pdzz_exez_*`; run it with `--json` to see its answer |
| fb-face-webs did not start | Build fb-face-webs, or fix `fbzz_exez_*`; then run again |
| fb-face-webs is blocked | Run `fb-face-webs status`; wait, log in, or give consent |
| had posted it earlier | Same text and file names as before: rename the file or change the text |
| no group to use | Add groups to `grou-list.json` or check `--tag` |
| other region | That group's `regi` differs from yours; it is skipped on purpose |
