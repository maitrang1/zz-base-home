# pr-prod-rank
Picks which products to promote in Shorts: only products marked live in your product list, best first, a few per time slot. A product comes back only when its price drops.

## What it does
It scores every live product by price against the market, how recently it went live, a recent price drop and its photos, then picks the best ones for the current time slot (2 per slot, 6 per day by default).

## Requirements
Windows, Linux or macOS. The product master (pm-prod-mast) data on the same machine.

## Quick start
```
pr-prod-rank stat --nich cars
pr-prod-rank runz --nich cars
pr-prod-rank runz --nich cars --live
pr-prod-rank list --nich cars
```
`runz` alone is a practice run: it shows the scores and picks and saves nothing.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
