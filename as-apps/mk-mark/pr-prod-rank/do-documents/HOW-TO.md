# How to use pr-prod-rank
Every command below works the same on Windows, Linux and macOS.

## See the ranking now
```
pr-prod-rank runz --nich cars
```
Each product marked live in pm-prod-mast shows its score and why. A product posted by hand counts too: `pm-prod-mast mark <code> live --nich cars --live`. `PICK` = would be picked in the open slot; `done` = picked before; `again` = may come back (price fell) but not in this slot; `thin` = too few photos. Nothing is saved.

## Save the picks
```
pr-prod-rank runz --nich cars --live
```
Running it again in the same slot picks nothing new once the slot is full.

## Read saved picks
```
pr-prod-rank list --nich cars
```

## Reading a score
`price 12% under market +32 · live 3 days +27 · price down 5% +3 · 9 photos +13`: price (40) + freshness (30) + price drop (15) + photos (15). The price is the one buyers see.

## Picking a product again
Lower its price by 3% or more. After 7 days it can be picked again, up to 3 picks in all (`drop_pcnt`, `redo_days`, `redo_maxz` in CONFIG).

## Exit codes
0 ok (also when nothing is picked) · 1 failed · 2 usage, partner not set or unknown niche · 4 blocked (another run, unknown DB).
