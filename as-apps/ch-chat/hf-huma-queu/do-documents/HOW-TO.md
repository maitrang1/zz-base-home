# How to use hf-huma-queu
Every command below starts with `E:\zz-base-home\as-apps\ch-chat\hf-huma-queu\zig-out\bin\hf-huma-queu.exe`. Shortened here to `hf-huma-queu`. Writes are a practice run until you add `--live`. Add `--json` to any command for one machine-readable answer.

## Hand, claim, resolve, return (one event)
```
hf-huma-queu hand --chan msgr --cid c1 --kind hand --evid e1 --reason "angry, wants refund" --ctx "order:1029" --live
hf-huma-queu hand --chan msgr --cid c1 --kind take --evid e2 --owner linh --live
hf-huma-queu hand --chan msgr --cid c1 --kind done --evid e3 --owner linh --live
hf-huma-queu hand --chan msgr --cid c1 --kind back --evid e4 --live
```
- `--chan`: `msgr`, `zalo`, `site` or `mail`.
- `--cid`: the chat or thread id, as it came from the channel.
- `--kind`: `hand` (bot asks for a human), `take` (owner claims), `done` (resolved), `back` (returned to the bot).
- `--evid`: the event id. Required. The same id twice with the same data writes nothing new; the same id with different data is refused (exit 4).
- `--owner`: required on `take` and `done`, forbidden on `hand` and `back` (ticket has no owner yet, or is leaving one).
- `--reason` / `--ctx`: only on `hand`. `ctx` is your own short snippet (ids/kinds), never message text, capped by `ctxz_byte_maxz`.
- `--at <ms>`: the event's own time (UTC milliseconds). Leave it out to use now.
- A kind that doesn't fit the ticket's current state (e.g. `take` with no open ticket) is refused, exit 2, nothing written — checked before `--live` creates anything.
Output:
```
hand | msgr | chat c1 | owner - | evid e1 | recorded | state open
```

## Record many events from a file
One JSON object per line: `evid`, `chan`, `cid`, `kind`, `at` (ms), and `owner`/`reason`/`ctx` as the kind needs.
```
{"evid":"e1","chan":"zalo","cid":"u-9","kind":"hand","reason":"price question","ctx":"sku:44","at":1796000000000}
{"evid":"e2","chan":"zalo","cid":"u-9","kind":"take","owner":"an","at":1796000060000}
```
```
hf-huma-queu load --file events.jsonl --live
```
All or nothing: one bad line, a clashing event id, or a transition that doesn't fit a chat's state anywhere in the file, and nothing is written. A repeated line (already stored, identical) is skipped and counted. Transitions are checked in file order, so a `hand` then `take` for the same new chat in one file is fine.

## See the queue
```
hf-huma-queu list --kind open
hf-huma-queu list --kind take --owner linh --limit 20
```
Oldest claim-or-open first. Filter by channel and owner.

## See one ticket
```
hf-huma-queu show --chan msgr --cid c1
```
Output:
```
take | msgr | chat c1 | owner linh | reason angry, wants refund | since 1767225700000 | ctx order:1029
```
A chat with no ticket shows state `none` (exit 0). A wrong channel name is refused (exit 2).

## Hand the transitions to another app
```
hf-huma-queu outb --after 0 --limit 100
```
One JSON line per transition. Each line has `seqz`; next time use `--after <that number>`. With `--json` you get one page: `items` and `next`.

## Errors
| Message | Fix |
|---|---|
| bad usage | Run `hf-huma-queu help` |
| bad channel | Use msgr, zalo, site or mail |
| bad kind | Use hand, take, done or back |
| bad owner | Required on take/done, forbidden on hand/back, within `ownr_byte_maxz` |
| bad reason / bad ctx | Only on hand, within `rsnz_byte_maxz` / `ctxz_byte_maxz` |
| bad event id / bad chat id | Letters, digits, `.` `_` `:` `-`, within `idzz_byte_maxz` |
| bad time | Whole UTC milliseconds, after 2026-01-01, not far in the future |
| bad ticket state | The kind doesn't fit the chat's current state; use `show` to check it first |
| bad load file | Missing, too big, or too many lines |
| bad line in the load file | Fix the line named in the message; nothing was written |
| event id reused | The same `--evid` came with different data; use a new id |
| another run is active | Wait for the other run to end |
| database file clash | `hand.db` is not ours; move it aside |
