# How to use pp-prod-part
`pp` below means `E:\zz-base-home\as-apps\op-oper\pp-prod-part\zig-out\bin\pp-prod-part.exe`.

## Sort the products
```
pp runz --nich cars
pp runz --nich cars --live
```
Run it again whenever the product list changes.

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

## Errors
| Message | Fix |
|---|---|
| nothing saved yet | run `runz --live` first |
| unknown category | check the name in `cate_list` |
| product not found | check the code, then run `runz --live` |
| no product list | run pm-prod-mast first, or check `pool_iden` and `pool_fold` |
| this partner has no settings file | create the file named in the message |
| no Zalo message DB | run za-zalo-mess first, or remove the group line |
| no spec sheet DB | run pt-prod-temp first, or remove the `spec:` lines |
| another run is active | wait, then run again |

## Automatic updates
The scheduler sorts every listed partner again every 4 minutes. To add a partner to it, add one more command to the `prod-part` step in `ac-auto-task`.
