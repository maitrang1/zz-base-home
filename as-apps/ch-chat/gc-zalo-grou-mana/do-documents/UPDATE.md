# UPDATE

## 2026-12-05
Added: first release (0.1.0).
Added: `grup` and `show` keep one row per Zalo group: name as Zalo shows it, audience (customers, dealers, workers, repeat buyers), Zalo account, rules text with versions, active or paused.
Added: `memb` says who should be in, out or deputy; `post` puts a post on the calendar; `load` records many from a JSONL file, all-or-nothing, safe to repeat.
Added: `push` works out what is due (rules post, rules pin, posts, member changes) inside open hours, with per-group post caps and gaps and a per-account daily member cap. A practice run never starts a tool. `--live` hands posts to `sn-send-ledg` and members and pins to `za-zalo-webs`; your own change made meanwhile always wins.
Added: `relay` lets `sn-send-ledg` reach a Zalo group by its id (set up a `zalo_grou` channel, see HOW-TO).
Added: `mark` drops a waiting post or retries a failed post or member; `list` shows groups, members, gaps and posts by state.
Added: `outb` hands finished acts to another app by cursor, phones masked, no post text. `purg` blanks old names and post text.
Added: no hub job ships switched on; nothing runs on a schedule unless you turn it on.
