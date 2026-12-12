# pr-prod-rank
Picks which products to promote in Shorts: only products already on Marketplace and still for sale, best first, a few per time slot, each one once.

## What it does
It scores every product you posted on Marketplace by price against the market, how fresh the post is and how likely it is to sell, then picks the best ones for the current time slot (2 per slot, 6 per day by default).

## Requirements
Windows, Linux or macOS. The poster (pp-post-send) and product master (pm-prod-mast) data on the same machine.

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
