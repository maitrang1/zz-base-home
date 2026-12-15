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

## Let AI rewrite the copy
Off by default, and on per partner. Two switches must both be on: `"enab": true` under `rewr_call` in the app's `aa-conf-main.json`, and the same in the partner's own file `<partner>/dc-docs/pd-prod-desc/data/aa-conf-main.json`:
```
{"rewr_call": {"enab": true, "runz": 5, "dayz": 200}}
```
`runz` (calls per run) and `dayz` (calls per day) are optional there; leave them out to use the app's numbers. No partner file = no AI for that partner.
```
pd-prod-desc rewr --nich cars
pd-prod-desc rewr --nich cars --live
pd-prod-desc draf --nich cars --live
```
The first line only counts and lists the cars waiting. The second asks the AI (the run and day caps in force for this partner). The third puts the answers into the copy. An answer that adds a number, phone, link or claim, or names the wrong fuel or gearbox in the title, is thrown away and your template text stays.

How the AI writes is set in `tt-titl-rewr.txt` (title) and `de-desc-rewr.txt` (description), in the app folder. For one partner only, put a file with the same name in that partner's data folder.

## Edit one partner's copy
Create `desc-edit.json` in the partner's `dc-docs/pd-prod-desc/data/` folder (`stat` shows it):
```
{"cont_line": "Zalo 09xx", "cars": {
"cars_QPJ9_WNMY": {"titl": "My title", "capt": "My description"}
}}
```
Every field is optional. Your words beat the AI and the templates. Price, contact and code are added for you. Run `draf --live` to apply. If the car's facts change later, `chek` lists it as `edit`.

## Scrub the seller's own text (one partner)
Off by default. In that partner's `data/aa-conf-main.json` put `"cont_line"` (their own contact line) and `"scrb": {"enab": true, "ai_chek": true, "pool": "pa_..:a000/b000/c000"}`; for the AI check also set `"scrb_enab": true` under `rewr_call` in the app file.
```
pd-prod-desc scrb --nich cars --pool pa_..:a000/b000/c000
pd-prod-desc scrb --nich cars --pool pa_..:a000/b000/c000 --max 20 --live
```
The first only lists the cars waiting. The second takes each ready car's own seller text, drops contact, address and plate lines, the seller's name, phones, links, plates and chassis numbers, keeps at most 3 paragraphs, asks the AI once whether a person, phone or place is left (it never rewrites), and adds the partner's `cont_line`. A car that is empty after the rules, still holds a long number, or fails the AI check is `held`: it is saved with the reason and must not be posted. Nothing posts the result yet.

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
