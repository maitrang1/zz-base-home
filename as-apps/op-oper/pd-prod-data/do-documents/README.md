# pd-prod-data
Puts everything about each car in one database.

## What it does
It reads your other product apps' databases and builds one database per account: every table, one full row per car, a public list of cars for sale (each marked ready or not to publish), and each car's photos and videos. It never changes the originals.

## Requirements
Windows, Linux or macOS. The product master (pm-prod-mast) data on the same machine.

## Quick start
```
pd-prod-data stat --nich cars
pd-prod-data runz --nich cars
pd-prod-data runz --nich cars --live
pd-prod-data list --nich cars
pd-prod-data list --nich cars --redy
```
`--redy` shows only the cars ready to publish.
`runz` alone is a practice run: it counts and saves nothing.

**Keep the database on your computer.** It holds seller names and your own prices.

## Next
[How to use](HOW-TO.md) · [Settings](CONFIG.md) · [Changes](UPDATE.md) · [License](LICENSE)

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
