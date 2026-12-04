# da-loca-driv
Keep chosen folders on your computer copied to your own Google Drive, so the people you pick can open them.

## What it does
You pick folders. Each run copies new and changed files to a folder in your Google Drive. Tables (CSV) open as Google Sheets, Word, Excel, PowerPoint and Markdown files open as Google Docs, Sheets and Slides, and everything else (PDF, photos, video, zip) goes up as it is. A changed file keeps the same link, so people you shared it with never need a new one.

## Requirements
- Windows 10+, Linux or macOS.
- A Google account, and a one-time Google app setup (HOW-TO, steps 1-2).

## Quick start
1. Set up the Google app and sign in: HOW-TO steps 1-3.
2. Put your folder in the config: HOW-TO step 4.
3. See what would happen:
```
E:\zz-base-home\as-apps\da-data\da-loca-driv\zig-out\bin\da-loca-driv.exe plan
```
Output:
```
new shop/menu.pdf 8
new shop/notes.md 8
new shop/stock/cars.csv 49
dry-run: 3 new · 0 updated · 0 moved · 0 replaced · 0 filed away · 0 held · 0 same · 0 busy · 0 failed
```
4. Send for real: add `--live` (HOW-TO step 5).

## Key behavior
- Nothing leaves your computer until you add `--live`.
- Files you delete on your computer are moved to `zz-dele-auto` in Drive, never destroyed.
- If many files vanish at once, the run holds them until you add `--yes`.
- The app sees only the files it made in your Drive.

## Next
- [HOW-TO.md](HOW-TO.md): every task, step by step.
- [CONFIG.md](CONFIG.md): every setting.
- [UPDATE.md](UPDATE.md): what changed.
