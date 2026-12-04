# zi-zipp-shar

Turn a tool folder into one clean zip you can share. It leaves out junk, stops when it finds a secret, and lists what is really inside.

## What it does
- Copies a folder to a safe staging spot without logs, backups, builds or `node_modules`.
- Checks every text file for secret-like values, such as tokens and passwords.
- Packs the folder into one zip. The same files always give the same zip.
- Lists the real files in a zip, so you never guess a file list.

Nothing is deleted. A replaced zip moves to a `zz-dele-auto` folder.

## Requirements
- Windows or Linux (macOS builds, not tested).
- No other tools. It writes the zip itself.

## Quick start
1. Pick the folder you want to share. Example: `~/zz-base-home/as-apps/ws-webs/aa-zown-dcom/funcs`.
2. Check what would be copied. Nothing is written yet:
```
~/zz-base-home/as-apps/dv-deve/zi-zipp-shar/zig-out/bin/zi-zipp-shar stag ~/zz-base-home/as-apps/ws-webs/aa-zown-dcom/funcs
```
3. Add `--live` to copy it. Fix any `FIND` line in the copy, then run `pack ... --live` and `list`. Steps are in HOW-TO.

Your zips land in `~/.zz-base-home-tena/as-apps/dv-deve/zi-zipp-shar/share-zip/` (Windows: `E:\.zz-base-home-tena\...`).

## Next
- [HOW-TO.md](HOW-TO.md) every command, step by step
- [CONFIG.md](CONFIG.md) every setting and file
- [UPDATE.md](UPDATE.md) what changed
