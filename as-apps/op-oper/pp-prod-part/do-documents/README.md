# pp-prod-part
Sorts products into categories: Zalo group, brand, car type, price range and more. Each partner sorts the same product list their own way.

## What it does
It reads the product list, applies the partner's rules in the settings file and saves which product is in which category. It never changes your product list. A product with no data for a rule goes to "unknown".

It can also write each partner their own sale title and description (`desc`), with AI, ready to copy and paste.

## Requirements
Windows, Linux or macOS. Product list (pm-prod-mast), Zalo messages (za-zalo-mess) and spec sheets (pt-prod-temp) on the same machine. For `desc`: sale copy (pd-prod-desc), plus Claude Code or llama.cpp when AI is on.

## Quick start
```
E:\zz-base-home\as-apps\op-oper\pp-prod-part\zig-out\bin\pp-prod-part.exe runz --nich cars
E:\zz-base-home\as-apps\op-oper\pp-prod-part\zig-out\bin\pp-prod-part.exe runz --nich cars --live
E:\zz-base-home\as-apps\op-oper\pp-prod-part\zig-out\bin\pp-prod-part.exe list --nich cars --cate body
```
The first command is a practice run that saves nothing. Part of its output:
```
dry-run (nothing saved) | niche cars | products 201 | memberships 1619
body: suv 119 · sedan 32 · unknown 23 · mpv 11 · hatch 8 · pickup 7 · +1 more
price: 500-799 78 · <500 47 · 800-999 32 · 1000-1499 18 · 1500+ 14 · unknown 12
```

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md)
