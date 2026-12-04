# hr-prof-hour
Keep your Google Business Profile opening hours, holiday closings and attributes the same as one file you own. Change the file, run one command, the profile follows.

## What it does
- Reads your hours file: weekly hours, special days (Tet, holidays) and attributes (like wheelchair access).
- Compares it with what Google shows now and writes only the difference.
- Puts your hours back if someone edits them by hand on Google.
- Keeps the special days you added by hand on Google, unless you ask it not to.
- Every run is a practice run until you add `--live`.

## What you need
- Windows, Linux or macOS.
- A Google Business Profile you own.
- For live changes to Google: API access from Google and a sign-in file (steps in HOW-TO). Without them it saves each change as a file you paste by hand.

## Quick start (no Google needed)
1. Put your places in `aa-conf-main.json` and your hours in `hours.json` (HOW-TO, first two parts).
2. Practice run:
```
E:\zz-base-home\as-apps\mk-mark\hr-prof-hour\zig-out\bin\hr-prof-hour.exe sync
```
Output:
```
dry | main:regu | would write
dry | main:spec | would write
dry | main:attr | would write
sync dry-run | locations 1 | would 3 | sent 0 | in sync 0 | blocked 0 | failed 0 | unsure 0
```
3. Save the changes as files:
```
E:\zz-base-home\as-apps\mk-mark\hr-prof-hour\zig-out\bin\hr-prof-hour.exe sync --live
```
The files land in the `outb` folder of your data folder.

## Where things go
Your data folder is `E:\.zz-base-home-tena\as-apps\mk-mark\hr-prof-hour` (Linux and macOS: `~/.zz-base-home-tena/as-apps/mk-mark/hr-prof-hour`). It holds `hours.json`, the ledger of changes and the `outb` folder.

## Next
- [HOW-TO.md](HOW-TO.md) every step, including connecting Google
- [CONFIG.md](CONFIG.md) every setting
- [UPDATE.md](UPDATE.md) what changed
