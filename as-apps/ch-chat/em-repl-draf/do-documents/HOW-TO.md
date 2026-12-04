# How to use em-repl-draf
Every command below starts with `E:\zz-base-home\as-apps\ch-chat\em-repl-draf\zig-out\bin\em-repl-draf.exe`. Shortened here to `em-repl-draf`. Writes are a practice run until you add `--live`. Add `--json` to any command for one machine-readable answer.

## Add a chat message or a review
```
em-repl-draf add --kind chat --chan zalo --cid u5 --evid z-12 --text "Shop mở cửa mấy giờ?" --live
em-repl-draf add --kind revi --chan gbiz --cid r77 --evid g-901 --star 2 --text "Food was cold and slow" --live
```
- `--kind chat` takes `--chan msgr`, `zalo`, `site` or `mail` and needs `--text`.
- `--kind revi` takes `--chan gbiz` (Google Business Profile), `fbpg` (Facebook page) or `shop` (marketplace) and needs `--star 1`-`5`. Text is optional (star-only reviews).
- `--cid`: the contact, thread or reviewer id. `--evid`: the message or review id. The same id with the same data writes nothing new; with different data it is refused (exit 4).
- `--ctx`: earlier messages in the chat, for the AI. Optional.
- `--at <ms>`: when it came in (UTC milliseconds). Leave it out to use now. Due = `--at` + 1 hour (chat) or 24 hours (review).
Output:
```
add | chat | zalo | cid u5 | evid z-12 | due 2026-12-04 06:26Z | recorded
```

## Add many from a file
One JSON object per line: `evid`, `kind`, `chan`, `cid`, `at`, and `text`, `star`, `ctx` as the kind needs.
```
{"evid":"z-12","kind":"chat","chan":"zalo","cid":"u5","text":"Shop mở cửa mấy giờ?","at":1796000000000}
{"evid":"g-901","kind":"revi","chan":"gbiz","cid":"r77","star":2,"text":"Food was cold and slow","at":1796000000000}
```
```
em-repl-draf load --file items.jsonl --live
```
All or nothing: one bad line or a clashing id, and nothing is written. The message names the line.

## See the queue
```
em-repl-draf list
em-repl-draf list --kind late
em-repl-draf list --kind draf --chan gbiz
```
`--kind`: `open` (default: new + draf), `new`, `draf`, `sent`, `drop`, `late` (open and past due). Soonest due first.
Output:
```
new | revi | gbiz | cid r77 | evid g-901 | star 2 | due 2026-12-01 00:53Z LATE | tries 0 | source -
new | chat | zalo | cid u5 | evid z-12 | star - | due 2026-12-04 06:26Z | tries 0 | source -
```

## Let AI draft (only when AI is on)
```
em-repl-draf draf
em-repl-draf draf --live
em-repl-draf draf --evid g-901 --live
```
The practice run lists what would be drafted and the prompt size. It never calls AI. `--live` drafts each new item, soonest due first, up to `--limit` (default 50). `--evid` redrafts one item (new or draf).
Output:
```
draf | revi | gbiz | cid r77 | evid g-901 | due 2026-12-01 00:53Z | drafted by clau | prompt 990 B
draf | chat | zalo | cid u5 | evid z-12 | due 2026-12-04 06:26Z | drafted by clau | prompt 698 B
```
- `failed`: no AI tool gave a usable draft (exit 1). The item stays new and is tried again next run, up to `smar_tryz_maxz` times.
- `capped`: today's AI attempts hit `smar_call_dayz` (exit 4). The item stays new.
- `skipped`: a person edited or marked the item while AI was running. The person's change wins.
- One `draf --live` at a time. You can keep adding, editing and marking while it runs.

## Read one item
```
em-repl-draf show --evid g-901
```
Output:
```
draf | revi | gbiz | cid r77 | evid g-901 | star 2 | due 2026-12-01 00:53Z LATE | tries 0 | source clau | ai yes | owner -
customer:
Food was cold and slow
draft:
Sorry about the wait. Please message us and we will fix it.
```

## Fix the draft, then record the send
```
em-repl-draf edit --evid g-901 --text "Sorry about the cold food. Please message us so we can make it right." --live
em-repl-draf mark --evid g-901 --kind sent --owner ana --live
em-repl-draf mark --evid z-12 --kind drop --owner ana --live
```
- `edit` works on new or draf items. `source` becomes `hand`; `ai yes` stays if AI wrote an earlier draft.
- `mark --kind sent`: you sent the reply yourself in the real channel. `drop`: no reply needed. Both need `--owner` and are final.

## Hand the changes to another app
```
em-repl-draf outb --after 0 --limit 100
```
One JSON line per draft-ready, sent or dropped change. No text. Each line has `seqz`; next time use `--after <that number>`.
```
{"seqz":4,"evid":"g-901","kind":"revi","chan":"gbiz","cid":"r77","stat":"sent","source":"hand","ai":true,"owner":"ana","at_ms":1796362003710}
```

## Clear old customer text
```
em-repl-draf purg
em-repl-draf purg --days 30 --live
```
Blanks the customer text, context and draft of sent or dropped items last changed more than `--days` ago (default `keep_days_dflt`). The rows stay. An item you never mark keeps its text: drop it when no reply is needed.

## Turn AI on
1. Check Claude Code runs: `claude --version`.
2. In `aa-conf-main.json` next to the exe, set `"smar_mode_enab": true`. Set your tone in `tone_voic_text`, a signature in `tone_sign_text`, and words a draft must never use in `tone_bann_word`.
3. Practice run: `em-repl-draf draf`. Then `em-repl-draf draf --live`.

## Errors
| Message | Fix |
|---|---|
| bad usage | Run `em-repl-draf help` |
| bad channel | Chat: msgr, zalo, site, mail. Review: gbiz, fbpg, shop |
| bad kind | add: chat or revi. mark: sent or drop |
| bad star rating | Reviews need `--star 1`-`5`; chats take none |
| bad text / bad context / bad draft | Plain text, valid UTF-8, under the size limit; a chat needs text |
| bad owner | `mark` needs `--owner` |
| bad event id / bad chat id | Letters, digits, `.` `_` `:` `-`, within `idzz_byte_maxz` |
| bad time | Whole UTC milliseconds, after 2026-01-01, not far in the future |
| wrong item state | `edit`/`mark` need a new or draf item; check it with `show` |
| no such item | Check the id with `list` |
| event id reused | The same `--evid` came with different data; use a new id |
| AI drafting is off | Set `smar_mode_enab` true, or write the draft with `edit` |
| daily AI cap reached | Wait until tomorrow (UTC), raise `smar_call_dayz`, or use `edit` |
| an AI draft failed | Run the AI tool by hand to see why, or use `edit` |
| another run is active | Wait for the other run to end |
| database file clash | `repl.db` is not ours; move it aside |
