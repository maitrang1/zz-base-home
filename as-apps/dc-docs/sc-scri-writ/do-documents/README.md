# sc-scri-writ
Sale copy writer: a title and a caption per channel (`shor` = every small post) for every product the shop is about to post.

## What it does
Reads the product master (pm-prod-mast) and writes copy from your templates, one per channel (Facebook Marketplace and Shorts to start). Only the asking price is shown; the seller's own price never is. An optional AI rewrite (off by default) makes the text sound natural, and is checked so it can never add a phone number, a link or a price. Every version is kept. It never posts anything.

## Requirements
Windows, Linux or macOS. pm-prod-mast run at least once. Optional: the Claude Code CLI (or a local llama.cpp server) for the AI rewrite.

## Quick start
```
sc-scri-writ stat --nich cars
sc-scri-writ draf --nich cars
sc-scri-writ draf --nich cars --live
sc-scri-writ list --nich cars
sc-scri-writ show cars_QPJ9_WNMY --nich cars
sc-scri-writ chek --nich cars
```
The first `draf` is a practice run: it shows what would be written and writes nothing.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
