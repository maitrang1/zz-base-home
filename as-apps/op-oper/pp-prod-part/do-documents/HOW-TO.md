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

## Sort another partner
```
pp runz --nich cars --part <partner id> --fold <folder like a000/b000/c000>
```

## Errors
| Message | Fix |
|---|---|
| nothing saved yet | run `runz --live` first |
| unknown category | check the name in `cate_list` |
| product not found | check the code, then run `runz --live` |
| no product list | run pm-prod-mast first, or check the partner |
| no Zalo message DB | run za-zalo-mess first, or remove the group line |
| no spec sheet DB | run pt-prod-temp first, or remove the `spec:` lines |
| another run is active | wait, then run again |
