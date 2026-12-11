# pq-prod-queu
The publish queue: every sale copy gets a claims check and a bot or AI label here, then waits to be posted.

## What it does
Reads the sale copy from de-desc-gene, one item per product and channel. Each item is checked for banned claims (lw-clai-chec), gets the required label (ai-labe-stam). The poster reads only ready items, oldest first; hours and daily caps are set in the channel app. It never posts anything itself.

## Requirements
Windows, Linux or macOS. de-desc-gene run at least once. lw-clai-chec and ai-labe-stam installed.

## Quick start
```
pq-prod-queu stat --nich cars
pq-prod-queu runz --nich cars
pq-prod-queu runz --nich cars --live
pq-prod-queu list --nich cars --stat redy
pq-prod-queu show cars_QPJ9_WNMY --nich cars
```
The first `runz` is a practice run: it shows what would change, writes nothing and calls no tool.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
