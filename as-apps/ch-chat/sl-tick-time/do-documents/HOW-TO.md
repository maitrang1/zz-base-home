# How to use sl-tick-time
Every command below starts with `E:\zz-base-home\as-apps\ch-chat\sl-tick-time\zig-out\bin\sl-tick-time.exe`. Shortened here to `sl-tick-time`. Writes are a practice run until you add `--live`. Add `--json` to any command for one machine-readable answer.

## Record one event
```
sl-tick-time even --chan msgr --cid chat-77 --kind in --evid evt-1 --live
```
- `--chan`: `msgr`, `zalo`, `site` or `mail`.
- `--cid`: the chat or thread id, as it came from the channel.
- `--kind`: `in` (the customer wrote), `out` (you replied), or `done` (you closed the chat without replying — a phone call, a cancel, nothing more to say).
- `--evid`: the event id. Required. The same id twice with the same data writes nothing new; the same id with different data is refused (exit 4).
- `--who`: only on `out`, `bot` or `human`. Leave it out on `in` and `done`. A bot reply still stops the clock unless you turn off `bott_stop` (see [CONFIG](CONFIG.md)).
- `--at <ms>`: the event's own time (UTC milliseconds). Leave it out to use now.
Output shows whether the chat is waiting afterward:
```
in | msgr | chat chat-77 | who - | 2026-12-03 09:00 | evid evt-1 | recorded | waiting since 2026-12-03 09:00
```

## Record many events from a file
One JSON object per line: `evid`, `chan`, `cid`, `kind`, `at` (ms), and `who` only on an `out`.
```
{"evid":"e1","chan":"zalo","cid":"u-9","kind":"in","at":1796000000000}
{"evid":"e2","chan":"zalo","cid":"u-9","kind":"out","who":"human","at":1796000120000}
```
```
sl-tick-time load --file events.jsonl --live
```
All or nothing: one bad line, or one event id that clashes with stored data, and nothing is written. A repeated line (already stored, identical) is skipped and counted.
Output: `load | events.jsonl | lines 2 | new 2 | repeat 0 | chats 1 | recorded`

## See who is waiting right now
```
sl-tick-time wait
sl-tick-time wait --chan msgr --limit 20
```
Oldest wait first. Exit 0 if none is past target, exit 3 if at least one is (breach or escalate).

## Raise alerts
```
sl-tick-time scan --live
```
For every waiting chat, compares the open-hours time elapsed against the channel's target and writes one alert per level the first time it is reached (warn at `warn_pcnt`% of target, breach at 100%, escalate at `esca_pcnt`%). Run it often — the hub job `tick-scan` does this every minute (shipped off, see [CONFIG](CONFIG.md)).
Output: `scan | waiting 2 | new alerts 1 (warn 1, breach 0, escalate 0) | recorded`

## Hand the alerts to another app
```
sl-tick-time outb --after 0 --limit 100
```
One JSON line per alert. Each line has `seqz`; next time use `--after <that number>`. With `--json` you get one page: `items` and `next`.

## See how well you are doing
```
sl-tick-time repo
sl-tick-time repo --from 1796000000000 --to 1796600000000 --chan msgr
```
Default window: the last 7 days. Per channel and for all channels: how many waits started, how many were answered, closed (by `done`), or still open, on-time count and %, and average / p50 / p90 reply time in business minutes.

## Errors
| Message | Fix |
|---|---|
| bad usage | Run `sl-tick-time help` |
| bad channel | Use msgr, zalo, site or mail |
| bad kind | Use in, out or done |
| bad who | Only on out; use bot or human |
| bad event id / bad chat id | Letters, digits, `.` `_` `:` `-`, within `idzz_byte_maxz` |
| bad time | Whole UTC milliseconds, after 2026-01-01, not far in the future |
| bad report window | `--from` must be before `--to`, and no wider than `span_days_maxz` days |
| bad load file | Missing, too big, or too many lines |
| bad line in the load file | Fix the line named in the message; nothing was written |
| event id reused | The same `--evid` came with different data; use a new id |
| another run is active | Wait for the other run to end |
| database file clash | `tick.db` is not ours; move it aside |
