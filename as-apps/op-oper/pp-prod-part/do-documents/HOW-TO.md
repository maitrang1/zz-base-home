# How to use pp-prod-part
`pp` below means `E:\zz-base-home\as-apps\op-oper\pp-prod-part\zig-out\bin\pp-prod-part.exe`.

## Sort the products
```
pp runz --nich cars
pp runz --nich cars --live
```
Run it again whenever the product list changes. The products come from the last `pd-prod-data` join.

## See the values of a category
```
pp list --nich cars --cate brand
```

## See the products with one value
```
pp list --nich cars --cate body=suv
```
Each line shows the public code and the private code.

## See one product
```
pp show cars_FYNV_USHM --nich cars
```

## Check the saved result is current
```
pp chek --nich cars
```

## Add a category
Open `aa-conf-main.json` in the app folder, add one line under `cate_list`, then run `runz --live`.
```
"fuel": { "from": "spec:fuel_type" },
```

## Sort for another partner
Every partner sorts the same product pool with their own categories.

1. Create this file:
```
E:\.zz-base-part\pn-part-data\<aNNN>\<bNNN>\<cNNN>\<partner id>\APPs-zzOWN.com\op-oper\pp-prod-part\aa-conf-main.json
```
2. Paste this, then keep, change or add lines. Seller and Zalo group names are left out; add them only if this partner may see them.
```
{
"nich_list": {
"cars": {
"cate_list": {
"brand": { "from": "bran" },
"model": { "from": "modl" },
"year": { "from": "year" },
"status": { "from": "stat" },
"body": { "from": "spec:body_type" },
"price": { "from": "price", "band_list": [500, 800, 1000, 1500], "unit": 1000000 }
}
}
}
}
```
3. Practice run, then save:
```
pp runz --nich cars --part <partner id> --fold <aNNN/bNNN/cNNN>
pp runz --nich cars --part <partner id> --fold <aNNN/bNNN/cNNN> --live
```
To share only some Zalo groups or brands, change these lines inside `cate_list`:
```
"group": { "from": "group", "only_list": { "g0000000000000000001": "My group" } },
"brand": { "from": "bran", "only_list": ["vinfast", "mazda"], "drop": true },
```
For a group, the id on the left is what counts; the name on the right is a note for you. With `"drop": true`, products with no listed value are left out completely; without it they stay, just with no line for that category.

`list`, `show` and `chek` take the same `--part` and `--fold`. To hide seller or group lines later: `pp show` and `pp list` stop showing them as soon as you remove them from the file. Run `--live` again so the saved result drops them too.

## Write sale texts for a partner
1. Fill in `desc` in the `aa-conf-main.json` of that partner's `op-oper\pp-prod-part\` partner folder. Yours holds `desc` only, your categories stay in the app folder's file:
```
"desc": { "ai_on": true, "tone": "friendly, honest, short sentences", "contact": "Zalo: 0900_000_000", "opening": "", "closing": "" }
```
2. Practice run (counts only, no AI):
```
pp desc --nich cars
```
3. Write 5 cars, then read them:
```
pp desc --nich cars --max 5 --live
```
4. Open `desc-cars.txt` in the partner's `op-oper\pp-prod-part\data\` folder and copy what you need.
5. Happy with it? Run step 3 without `--max 5`; each run does up to 20 cars. Run it again until "left for next run" is 0.

For another partner add `--part <partner id> --fold <aNNN/bNNN/cNNN>` to each command.

To change how the AI writes, edit the `prompt` lines inside `desc`:
```
"prompt": [
"Rewrite this Vietnamese used-car listing (title and description) in natural Vietnamese for a sales post.",
"Title in plain words."
],
```
The next `desc --live` rewrites that partner's cars with the new instruction.

For a text with no blank lines and no last line (price, contact, code), add `"blan": false, "cont": false` inside `desc`. Changing either one rewrites that partner's cars.

Only new or changed cars are rewritten. The price and car code stay as they were (unless `cont` is false). If the AI changes a number or adds a link, the original wording is kept. Claims are not checked. Read the text before you post it.

## Send the seller's own words

1. In that partner's settings file, add `"raw_tail": "Lh: 0900_000_000"` inside `desc`, with their real number.
2. Look first (nothing is saved, no AI):

```
pp raw --nich cars --max 2
```

3. Write the files (add `--part` and `--fold` for another partner):

```
pp raw --nich cars --live
```

4. Open `data\raw-cars\`, edit any file, then send the ones you want. A file is never written over. To make one again, move it elsewhere and run again.

The seller's price stays in the text. Phone numbers and addresses are cut by rules, then checked by AI (`ai_on`). Read each file before you send it, above all `.check.txt` files.

## Errors
| Message | Fix |
|---|---|
| nothing saved yet | run `runz --live` first |
| unknown category | check the name in `cate_list` |
| product not found | check the code, then run `runz --live` |
| no joined product DB | run `pd-prod-data runz --nich cars --live`, or check `pool_iden` and `pool_fold` |
| the joined product DB lacks a needed table or column | run `pd-prod-data stat --nich cars`, fix the missing source, then `pd-prod-data runz --nich cars --live` |
| this partner has no settings file | create the file named in the message |
| another run is active | wait, then run again |
| partner skipped: no contact | fill in `desc.contact` for that partner |
| "AI silent" above 0 | check that `claude` runs in a terminal, then run again |

## Automatic updates
The scheduler sorts every listed partner again every 4 minutes. To add a partner to it, add one more command to the `prod-part` step in `ac-auto-task`.

## Run on another partner
`--pool pa_..:aNNN/bNNN/cNNN` uses that partner's own cars and categories. For another partner, `desc.contact` from the main settings is left empty; set it in that partner's settings file.
The car chain does this for every account line in `ac-auto-task/aa-conf-accts.txt`.
