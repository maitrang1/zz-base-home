# How to use pr-prod-rank
Every command below works the same on Windows, Linux and macOS.

## See the ranking now
```
pr-prod-rank runz --nich cars
```
Each product live on Marketplace shows its score and why. `PICK` = would be picked in the open slot; `done` = picked before. Nothing is saved.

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
`price 12% under market +32 · posted 3 days ago +27 · seen 2x, 9 photos +17`: price (0-40) + freshness (0-30) + sale odds (0-30).

## Exit codes
0 ok (also when nothing is picked) · 1 failed · 2 usage, partner not set or unknown niche · 4 blocked (another run, unknown DB).
