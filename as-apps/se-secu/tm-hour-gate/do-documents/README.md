# tm-hour-gate

The send-hours + frequency gate: before a job sends to a contact, it asks here whether the channel is open right now and the contact isn't over its cap (e.g. Zalo OA 2-3 messages a week). After a real send goes out, the job logs that fact here too.

## What it does
`chek --cont <id> --chan <channel>` returns allowed or refused (outside the channel's send-hours window, or the contact is at/over its rolling frequency cap). `mark --cont <id> --chan <channel> --live` records that a send actually happened, so the next `chek` sees it. `mark` never re-decides the gate — `chek` is the only place that allows or refuses.

## Requirements
Windows, Linux or macOS. No sign-up, no keys: just run the CLI from the job that is about to send.

## Quick start
1. Before sending, check the gate:
```
E:\zz-base-home\as-apps\se-secu\tm-hour-gate\zig-out\bin\tm-hour-gate.exe chek --cont u1 --chan zalo_oa
```
2. If allowed, send through the real channel (`sn-send-ledg` or similar), then log it:
```
E:\zz-base-home\as-apps\se-secu\tm-hour-gate\zig-out\bin\tm-hour-gate.exe mark --cont u1 --chan zalo_oa --live
```
3. See the channel windows and caps:
```
E:\zz-base-home\as-apps\se-secu\tm-hour-gate\zig-out\bin\tm-hour-gate.exe chan
```

## Key behavior
- Send-hours is checked first: outside the window refuses even if the contact is under its cap.
- The frequency cap is a rolling window (e.g. 3 sends in the trailing 7 days), not a calendar reset.
- `mark` only logs a fact; it never refuses on its own, so a caller cannot get a different answer from `mark` than from `chek`.
- No message text or customer content is ever stored — only the contact id, channel, and timestamp.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
