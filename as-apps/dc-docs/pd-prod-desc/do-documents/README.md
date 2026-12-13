# pd-prod-desc
Sale copy writer: a title and a caption per channel (`shor` = every small post) for every product the shop is about to post.

## What it does
Reads the product master (pm-prod-mast) and writes copy from your templates, one per channel (Facebook Marketplace and Shorts to start). Only the asking price is shown; the seller's own price never is. It uses no AI, so it can never make up a phone number, a link or a price. Every version is kept. It never posts anything.

## Requirements
Windows, Linux or macOS. pm-prod-mast run at least once.

## Quick start
```
pd-prod-desc stat --nich cars
pd-prod-desc draf --nich cars
pd-prod-desc draf --nich cars --live
pd-prod-desc list --nich cars
pd-prod-desc show cars_QPJ9_WNMY --nich cars
pd-prod-desc chek --nich cars
```
The first `draf` is a practice run: it shows what would be written and writes nothing.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
