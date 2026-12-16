# pi-prod-imgs
Lets AI look at your car photos once and tell you which photos are safe to use.

## What it does
For each car for sale, the app looks at its photos and saves a short verdict for every photo: safe to use (`ok`), never post (`doc`: papers, ID cards, screenshots, or anything doubtful), or keep back (`hold`: people, too many photos, unsupported file). It also guesses the car's brand and model from the photos, and picks the three best cover photos. A guess is only a hint: it never replaces the brand or model from the seller's text. Until a photo has a verdict, other apps must wait.

## Requirements
- The product list from `pd-prod-data` is built (it holds the cars and their photos).
- A local llama.cpp vision server (port 4008) and/or the Claude Code app, installed and logged in (the AI looks at the photos; the server is asked first). AI is off until you turn it on.

## Quick start
1. Check the setup. This reads only:
```
E:\zz-base-home\as-apps\op-oper\pi-prod-imgs\zig-out\bin\pi-prod-imgs.exe stat
```
```
cars | AI off | source DB found | photos judged 0 (ok 0 · doc 0 · hold 0) | cars summarized 0 | last 0
```
2. Practice run. It calls no AI and saves nothing:
```
E:\zz-base-home\as-apps\op-oper\pi-prod-imgs\zig-out\bin\pi-prod-imgs.exe look --nich cars
```
```
dry-run (no AI call, nothing saved) | AI off | cars 196 | photos 432 | judged 0 | to judge 432 | AI calls 55 | ok 0 | doc 0 | hold 0 | silent 0 | lost 0 | over cap 0 | left for next run 49 | car summaries changed 0
```
3. To let AI look at photos, see [HOW-TO](HOW-TO.md): turn AI on, then try one car first.

## Key behavior
- Any doubt about a photo means `doc`. A missed paper is worse than a skipped car photo.
- Each photo is judged once. The same photo in two posts shares one verdict.
- One run makes at most 6 AI calls (each call looks at up to 10 photos), so a big backlog clears over many runs.
- Photos are copied to a work folder for the AI and emptied right after.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md)
