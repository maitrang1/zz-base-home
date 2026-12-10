# pt-prod-temp
One shared library per niche: the product template, the public data of each old product, and one spec sheet per car variant.

## What it does
The template lists every field a product can have: 58 for cars, like `bran_name`, `gear_type` and `pric_publ`. For each field it records the kind, the allowed values, who may fill it, and whether it is public. It lives in the settings file and is saved in the niche database with a version number, so nobody needs to guess what a field means. The cars database also holds 431 old cars, copied once on 2026-12-08 (public fields only).

It also keeps one spec sheet per variant (brand + model + trim + year): body, seats, fuel, gearbox, engine and so on, each with its web source. `spec sync` links every product group found by dd-dupe-find to a sheet, so pm-prod-mast can read the specs. A variant with no sheet goes on a miss list. The optional AI step (off by default) searches the web for missing sheets and keeps only answers that pass a strict check. The market price (`pric_mark`) is never set here.

Every write is a practice run unless you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. For the AI step only: Claude Code (`claude`) on the PATH.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\op-oper\pt-prod-temp
zig build
```
2. See the counts:
```
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe stat --nich cars
```
3. Practice a link run (changes nothing):
```
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe spec sync --nich cars
```
Output (after the old sheets were loaded):
```
spec sync | cars | dry-run | partners 1 (no dd DB 0) | groups 95 (no brand/model/year 16) | hit 15 fall 8 miss 72 (new 66) | links new 23 upd 0 same 0 | E:\.zz-base-part\as-apps\op-oper\pt-prod-temp\pt-prod-temp-cars.db
```
4. Check the database:
```
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe chek --nich cars
```
More in [HOW-TO.md](HOW-TO.md), every setting in [CONFIG.md](CONFIG.md).

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).
