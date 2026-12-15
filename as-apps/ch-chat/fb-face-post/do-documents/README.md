# fb-face-post
Post one text with photos or video to Facebook: your profile, your groups, a page, or Marketplace.

You write the text in a file, pick the files, and see a preview. Nothing is posted until you add `--live`. The same post never goes to the same place twice.

## What you need
- fb-face-webs set up and logged in
- A text file (UTF-8) and your photos

## Quick start
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe prof --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --text E:\post.txt --media E:\car.jpg
```
You see a preview that starts with "dry-run (nothing posted, nothing saved)". Add `--live` to post.

## Good to know
- A car goes on the vehicle form (`--cars`), and can be rehearsed first (`--rehearse`).
- `cars` picks the best ready car for you, then rehearses or posts it.
- Posts go out slowly: a few per run, with pauses between.
- The first block, error or unclear result stops the run.
- A record of what was sent stays in the partner's data folder.

## Next
[How to](HOW-TO.md) · [Settings](CONFIG.md) · [What changed](UPDATE.md)
