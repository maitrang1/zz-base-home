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

## See what is ready to publish
```
pr-prod-rank list --nich cars --redy
```
Each row ends with `ready` or `not ready: <what is missing>`, for example `not ready: year, photos 2`. Ready = price, text and enough photos (`redy_phot_minz`); cars also need brand, model and year. With `redy_disk` on (cars), photos are the files still on disk, read from the mb-medi-bund DB (`local photos 1` = one file left); without it, the photos pm-prod-mast lists. Channel form fields (fuel, transmission) are still checked by the poster. The flag appears after the next live run.

## Reading a score
`price 12% under market +32 · seen 3 days +27 · price down 5% +3 · 9 photos +13 · margin +15 · demand +20 · price range +10 · low km +15 · year +8 · features +6 · slow seller -10 · silent seller -15`: price (40) + newness (30) + price drop (15) + photos (15), then the bonuses and penalties that apply (only non-zero ones are shown). The price is the one buyers see. The margin and feature points are counted from the seller's own price and post; only the points are shown. There is no top score: the best car is the one with the most points.

## Exit codes
0 ok (also when there is nothing to rank) · 1 failed · 2 usage, partner not set or unknown niche · 4 blocked (another run, unknown DB).
