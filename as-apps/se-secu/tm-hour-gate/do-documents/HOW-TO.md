# HOW-TO

Short name used below: `tm-hour-gate` = `E:\zz-base-home\as-apps\se-secu\tm-hour-gate\zig-out\bin\tm-hour-gate.exe`

## Hand-tasks
None yet. This cell needs no sign-up, no key. The owner tunes `open_hour`/`close_hour`/`cap_count`/`cap_dayz` per channel when a real send flow is wired to call it.

## Before a send: check the gate
```
tm-hour-gate chek --cont u1 --chan zalo_oa
```
Exit 0 = allowed. Exit 3 = refused: `code` in the JSON output says `outside_hours` (the channel's send-hours window is closed right now) or `cap_hit` (this contact is already at the channel's cap for the rolling window). Add `--json` for a machine-readable verdict, `--now <ms>` only in tests to fix the clock.

## After a real send: log it
```
tm-hour-gate mark --cont u1 --chan zalo_oa --live
```
Only call this once a send has actually gone out (through `sn-send-ledg` or directly). `mark` does not re-check the gate — it just logs the fact, so the next `chek` for this contact sees it. Drop `--live` to dry-run first (shows the row that would be appended, writes nothing).

## See the channels
```
tm-hour-gate chan
```
Lists every channel's send-hours window, its timezone offset, and its cap.

## See one contact's history
```
tm-hour-gate hist --cont u1
tm-hour-gate hist --cont u1 --chan zalo_oa
```

## Status
`tm-hour-gate stat` shows channel count and ledger row count. `tm-hour-gate outb --after N` pages raw ledger rows for debugging.
