# ph-prof-phot
Keep your Google Business Profile photos fresh. Upload real photos in your order, a few at a time, and get told when a profile goes stale.

## What it does
You put photos in one folder and list them in one small file: which place, which kind (cover, logo, inside, food...), a caption, from which day, in which order. ph-prof-phot checks every photo against Google's rules (JPG or PNG, 10 KB to 5 MB, at least 250 x 250 pixels), then uploads due photos one by one, at most 2 a day and 5 a week per place by default, so your profile gets a steady stream of new photos. A photo is uploaded once, never twice. The `fresh` check tells you how many days since the newest photo and how many are still queued. Every run is a practice run until you add `--live`. If Google is not set up yet, it copies each photo to an outbox folder with a note, to upload by hand.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. Internet only for live Google uploads and for `fresh` in Google mode.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\mk-mark\ph-prof-phot
zig build
```
2. Check that it runs:
```
E:\zz-base-home\as-apps\mk-mark\ph-prof-phot\zig-out\bin\ph-prof-phot.exe status
```
Output (nothing set up yet):
```
ph-prof-phot 0.1.0 | read-only | vend outb | locations 0 | photos 0 (bad 0) | folder no | ledger sent 0 pend 0 unsu 0 fail 0 | signin no | caps 2/day 5/week | data E:\.zz-base-home-tena\as-apps\mk-mark\ph-prof-phot
```
3. Add your place and photos: see HOW-TO.md.

## Key behavior
Practice run by default. One upload per photo. Your photo files are never changed. An upload with no clear answer is never sent again until you say so. Google has no way to reorder your gallery; your order decides which photo goes up first, and the COVER, PROFILE and LOGO kinds set the main photos.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
