# ls-kocz-mast
Keep one true record per creator, fed from your other creator tools.

## What it does
ls-kocz-mast owns one record per creator: name, platform, handle, kind (koc, kol, expert, celebrity, virtual), tier, agency, tags, follower count, link, status and note. You add creators by hand from a file, and the app reads the outbox files of `kf-kocz-find`, `sd-kocz-ship` and `cd-kocz-issu` to move each creator forward through a status funnel (prospect, shortlisted, contacted, negotiating, active) as events arrive. You can also save deals (campaign, dates, fee, deliverables) per creator and campaign, see which deals are ending soon, and move a creator's status by hand, including blocking one for good. The app writes its own status-changed and deal-saved events to an outbox file for the next cell. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. No AI is used. It does not pay creators, score them, ship samples or issue codes.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\sa-sale\ls-kocz-mast
zig build
```
2. See that it runs:
```
E:\zz-base-home\as-apps\sa-sale\ls-kocz-mast\zig-out\bin\ls-kocz-mast.exe stat
```
Output (empty directory):
```
ls-kocz-mast 0.1.0 | read-only | creators 0 | pros 0 shor 0 cont 0 nego 0 actv 0 paus 0 done 0 drop 0 bloc 0 | deals 0 open 0 | inbox events 0 files 0 | events pending 0 sent 0 | data E:\.zz-base-home-tena\as-apps\sa-sale\ls-kocz-mast
```
3. Practice adding creators (nothing is saved):
```
E:\zz-base-home\as-apps\sa-sale\ls-kocz-mast\zig-out\bin\ls-kocz-mast.exe impo creators.csv
```
Output ends with `dry-run (add --live to apply)`. Run the same command with `--live` to save it for real. [HOW-TO.md](HOW-TO.md) has the file columns and every other task.

Before the first real run, check `inbx_dirz_wind` and `inbx_dirz_unix` in [CONFIG.md](CONFIG.md) match where `kf-kocz-find`, `sd-kocz-ship` and `cd-kocz-issu` actually write their outbox files.

## Key behavior
- One record per creator (platform and handle). Loading the same creator row again merges: an empty field keeps what is stored.
- One deal per creator and campaign. Status moves forward on its own (pros > shor > cont > nego > actv); `move` can set any status by hand, except you can never move a creator out of `bloc` once set.
- An inbox event is applied once, even if its file is loaded twice. An outbox file already read in full is skipped on a repeat run.
- Nothing is deleted.
- Exit codes: 0 ok, 1 failed or not found, 2 wrong input, 3 file finished with some refused rows, 4 refused (blocked creator, busy, file already there).

## Next
- [HOW-TO.md](HOW-TO.md): every task, step by step
- [CONFIG.md](CONFIG.md): every setting
- [UPDATE.md](UPDATE.md): what changed
