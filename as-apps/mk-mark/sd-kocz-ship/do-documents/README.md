# sd-kocz-ship
Track the free samples you send to creators, from "new" until they arrive.

## What it does
sd-kocz-ship keeps one row for each sample order. You load orders from a CSV or JSONL file. Each order moves along one path: new, pack, ship, dlvd (delivered). It can also be cancelled (before shipping), returned or lost (after shipping). The app refuses a move that skips a step, and it refuses a sample when the same creator already got the same product recently or the daily cap is reached. Carrier updates come in from a file. Each ship, delivered, cancelled, returned or lost step is saved as an event in an outbox file for the next app (`ls-kocz-mast`). The recipient's name, phone and address are hidden on screen unless you ask. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. No AI is used. It does not buy labels or take payments.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\mk-mark\sd-kocz-ship
zig build
```
2. See that it runs:
```
E:\zz-base-home\as-apps\mk-mark\sd-kocz-ship\zig-out\bin\sd-kocz-ship.exe stat
```
Output (empty directory):
```
sd-kocz-ship 0.1.0 | read-only | orders 0 | new 0 pack 0 ship 0 dlvd 0 canc 0 retn 0 lost 0 | late 0 | events pending 0 sent 0 | data E:\.zz-base-home-tena\as-apps\mk-mark\sd-kocz-ship
```
3. Practice loading orders (nothing is saved):
```
E:\zz-base-home\as-apps\mk-mark\sd-kocz-ship\zig-out\bin\sd-kocz-ship.exe impo orders.csv
```
Output ends with `dry-run (add --live to apply)`. Run the same command with `--live` to save it for real. [HOW-TO.md](HOW-TO.md) has the file columns and every other task.

Your data goes to the folder shown after `data` in the status line.

## Key behavior
- An order has one reference (`refz`). Loading the same file again changes nothing.
- The path is fixed: new > pack > ship > dlvd. Cancel from new or pack. Return or lost from ship. A finished order never changes.
- To pack, an order needs a name, phone and address. To ship, it needs a carrier and a tracking code.
- The same creator cannot get the same product again inside `cool_days` (default 90). No more than `orde_dayz_maxz` new orders per day (default 50).
- Name, phone and address are masked unless you use `view --full`. They are never in `list`, logs or events.
- Nothing is deleted.
- Exit codes: 0 ok, 1 failed, 2 wrong input, 3 file finished with some refused rows, 4 refused (wrong step, missing data, cool-down, cap, busy, file already there).

## Next
- [HOW-TO.md](HOW-TO.md): every task, step by step
- [CONFIG.md](CONFIG.md): every setting
- [UPDATE.md](UPDATE.md): what changed
