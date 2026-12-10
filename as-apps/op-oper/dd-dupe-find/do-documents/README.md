# dd-dupe-find
Find products posted more than once, group the copies, mark the lowest price of each group, and tie each sold line to its listing.

## What it does
Sellers repost the same car, edit the price, or another seller posts the same car. dd-dupe-find reads the listings pb-prod-bund made and compares them: brand, model, year, engine, plate, VIN, km, price, the text, and the photos. Each likely pair gets a score from 0 to 100 and a label: `dupl` (same product), `same` (maybe the same) or `uniq`. A clear clash, like a different year or plate, is never a duplicate. Copies join into groups, and the listing with the lowest real price in each group is marked `pric_lowe`. A sold line ("Ngừng giao dịch Kia Sorento ...") is matched to the listing it closes. Photos are compared by a tiny fingerprint of a JPEG copy, fetched slowly, like a person would. It uses fixed rules, no AI. It only links listings: it never merges them, never deletes, never writes the sources, and never sends anything.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. pb-prod-bund must have built the niche's database first; mb-medi-bund's database is needed for photos. `find` needs no internet; `hash` does.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\op-oper\dd-dupe-find
zig build
```
2. Check the settings:
```
E:\zz-base-home\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe stat --nich cars
```
Output:
```
dd-dupe-find 0.1.0 | read-only | partner ready | niches cars | hosts zdn.vn,zadn.vn | hash run 40 day 400 tries 4 photos/listing 4 | cars: not built (run find)
```
3. Practice run (writes nothing):
```
E:\zz-base-home\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe find --nich cars
```
Output:
```
dry-run | cars | pb rowi 4850 | listings 145 new 145 upd 0 off 0 recl 0 | branded 130 (learned 9) plate 0 photos 0 | pairs 361: dupl 38 same 20 uniq 303 (new 361 upd 0) | groups 33 listings 77 pric_lowe 31 typo 0 (new 145 upd 0) | sold 4/12 | out E:\.zz-base-part\...\dd-dupe-find-cars.db
```
4. Real run: add `--live`. More in [HOW-TO.md](HOW-TO.md), every setting in [CONFIG.md](CONFIG.md).

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
