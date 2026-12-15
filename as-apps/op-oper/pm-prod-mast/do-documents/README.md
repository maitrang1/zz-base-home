# pm-prod-mast
The product master: one lifelong record per product, with two codes, every post, every price, every status change, and a link to every photo.

## What it does
dd-dupe-find groups listings that show the same car. pm-prod-mast turns each group into one product and keeps it for good. Every product gets two codes: a private code for apps (`pr_` + 33 letters) and a public code people can read out and type (`cars_K3M9_QXH7`, where the last letter catches typos). Each run adds new posts to their product, notes price changes, copies the newest text, seller and fields, builds a typical price per brand + model + year, flags prices that look like a typo, sets a market price once 5 products of that brand + model + year have a price, links each product to its spec sheet in pt-prod-temp, and marks a product sold when dd-dupe-find sees a sold line. It copies up to 12 photos per product from mb-medi-bund, so they stay after mb-medi-bund clears its copies. A post never leaves its product. When two products turn out to be the same car, they join into the older one and both codes keep working. You set the status by hand: `draf` → `redy` → `live` → `sold`, `gone` or `hide`. Every change goes into an events table other apps read. It uses fixed rules, no AI, no internet, and never writes the source databases.

Optional: with the AI turned on (`cove_call`), it also lets the Claude Code CLI look at a ready car's photos and pick the best cover, kept per car (`cove`); you can pin one by hand. And (`quot_call`) it asks the Claude Code CLI (with web search) for each product's current market price, once a day per product, and keeps every answer as price history (`hist_note`). It is off until you set `quot_call.enab`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. dd-dupe-find, pb-prod-bund and mb-medi-bund must have built the niche's databases first. pt-prod-temp is optional: without it, products just have no spec sheet yet.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\op-oper\pm-prod-mast
zig build
```
2. Check the settings:
```
E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe stat --nich cars
```
Output before the first real run:
```
pm-prod-mast 0.3.0 | read-only | partner ready | niches cars | cars: not built (run impo)
```
3. Practice run (writes nothing):
```
E:\zz-base-home\as-apps\op-oper\pm-prod-mast\zig-out\bin\pm-prod-mast.exe impo --nich cars
```
Output:
```
dry-run | cars | listings 174 groups 119 (no caption 8) | products 111 new 111 joined 0 | posts new 166 upd 0 | prices 109 upda 0 sold 4 | bands 2 typo 0 with market price 0 | sheets 50 (other trim 9) | photos added 0 urls filled 0 bad 0 | events 101 | out E:\.zz-base-part\...\pm-prod-mast-cars.db
```
4. Real run: add `--live`. More in [HOW-TO.md](HOW-TO.md), every setting in [CONFIG.md](CONFIG.md).

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
