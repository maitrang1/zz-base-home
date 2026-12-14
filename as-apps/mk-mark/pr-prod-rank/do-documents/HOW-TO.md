# How to use pr-prod-rank
Every command below works the same on Windows, Linux and macOS.

## See the ranking now
```
pr-prod-rank runz --nich cars
```
Every product not yet sold or hidden in pm-prod-mast gets a place, a score and the reason. This is a practice run: nothing is saved.

## Save the ranking
```
pr-prod-rank runz --nich cars --live
```
Each live run replaces the saved ranking. Sold and hidden products drop out.

## Rank another account
```
pr-prod-rank runz --nich cars --pool pa_ID:a000/b000/c000 --live
```

## Read the saved ranking
```
pr-prod-rank list --nich cars
pr-prod-rank list --nich cars --max 200
```

## Reading a score
`price 12% under market +32 · seen 3 days +27 · price down 5% +3 · 9 photos +13`: price (40) + newness (30) + price drop (15) + photos (15). The price is the one buyers see.

## Exit codes
0 ok (also when there is nothing to rank) · 1 failed · 2 usage, partner not set or unknown niche · 4 blocked (another run, unknown DB).
