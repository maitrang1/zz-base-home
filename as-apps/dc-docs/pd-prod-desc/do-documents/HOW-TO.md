# How to use pd-prod-desc
Every command below works the same on Windows, Linux and macOS.

## Check the settings
```
pd-prod-desc stat --nich cars
```
Shows the partner folder, the channels and how many copies exist.

## Write the copy
```
pd-prod-desc draf --nich cars
pd-prod-desc draf --nich cars --live
```
The first line is a practice run. The second writes. Run it again any time: only products whose facts, post text or templates changed get a new version. `--max 20` writes at most 20 products this run.

## Read the copy
```
pd-prod-desc list --nich cars --chan shor
pd-prod-desc show cars_QPJ9_WNMY --nich cars
```
`show` prints the title and caption for each channel, plus every older version. The code can be typed in any case, with or without `_`.

## Check nothing is missing
```
pd-prod-desc chek --nich cars
```
Exit 3 lists products with no copy, copy built from old facts, copy over a length cap, a caption that holds its title, or copy left for a product that is no longer for sale.

## Change the wording
Edit the templates in `aa-conf-main.json` (see CONFIG.md), then run `draf --live`: every product gets a new version.

## Read the events (for other apps)
View `copy_fina` holds the current copy; table `evnt` lists `copy_new`, `copy_upd`, `copy_drop` in order.

## Exit codes
0 ok · 1 failed · 2 usage or product not found · 3 chek finding · 4 blocked (another run, pm DB missing or unknown).

## Hand-tasks
1. Fill `cont_line` (the shop's phone or Zalo line) if you want it in every caption.

## Run on another partner
`--pool pa_..:aNNN/bNNN/cNNN` runs on that partner's data; every other setting stays the same.
The car chain does this for every account line in `ac-auto-task/aa-conf-accts.txt`.
