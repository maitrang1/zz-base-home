# pr-prod-rank
Ranks every product you have not sold yet, best first.

## What it does
It scores each product in your product list by price against the market, how new it is, a recent price drop and its photos, plus your margin, how fast the model sells, price range, km for its age, model year and listed features (slow sellers and silent sellers lose points), then saves the ranking. It also marks each product ready or not to publish (price, text, photos still on disk; cars also brand, model, year) and says what is missing. It only ranks and flags: it picks and posts nothing.

## Requirements
Windows, Linux or macOS. The product master (pm-prod-mast) data on the same machine.

## Quick start
```
pr-prod-rank stat --nich cars
pr-prod-rank runz --nich cars
pr-prod-rank runz --nich cars --live
pr-prod-rank list --nich cars
```
`runz` alone is a practice run: it shows the ranking and saves nothing.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
