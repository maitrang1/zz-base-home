# HOW-TO

Short name used below: `sn-send-ledg` = `E:\zz-base-home\as-apps\ch-chat\sn-send-ledg\zig-out\bin\sn-send-ledg.exe`

## Send one message
```
sn-send-ledg send --idem order-1001 --chan zalo_oa --cont u1 --purp mark --kind mesg --text "Xin chào" --live
```
`--idem` is a unique key for this one send (an order number works). Same key again = nothing is sent. Without `--live` it only runs the checks.

## Text from a file
Use `--file C:\path\msg.txt` instead of `--text`.

## What the exit code means
0 = sent (or already sent, or the dry run passed) · 1 = the sender said it did not send, safe to run again with the same key · 2 = wrong command or flag · 4 = blocked (a guard said no, cap reached, no sender set, an earlier send is unsure, damaged ledger).

## An unsure send
When the sender gives an unclear answer or takes too long, the key is frozen. See them:
```
sn-send-ledg pend
```
Check by hand if the message went out, then close it:
```
sn-send-ledg settl --idem order-1001 --as sent --live
```
Use `--as fail` if it did not go out; then the key can be sent again.

## See one send
```
sn-send-ledg show --idem order-1001
```

## Channels and caps
```
sn-send-ledg chan
```
Shows each channel, its daily cap, how many were used today (UTC), guards and sender.

## Get JSON
Add `--json` to any command. You get one JSON document with `ok`, `cmd`, `exit`.

## Errors
| Message | Fix |
|---|---|
| channel not listed / kind not allowed here | run `chan`, use a listed name |
| no send command | set `send_argv` for the channel in the config |
| daily cap reached | wait for tomorrow (UTC) or raise `cap_dayz` |
| a guard said no | read the log line above it; fix the cause |
| earlier send is unsure | check by hand, then `settl` |
| send ledger unreadable | nothing is sent; check `send-ledg.ndjson` by hand |
| another run is active | wait for the other `--live` run to end |
Exit codes: 0 ok · 1 not sent · 2 usage · 4 blocked.
