# UPDATE

## 2026-12-04
Added: first release (0.1.0).
Added: `hand` records one ticket event (hand/take/done/back, channel, chat id, owner/reason/ctx as the kind needs) and `load` records a batch from a JSONL file, all-or-nothing, safe to repeat, tracking state within the same file.
Added: one ticket per chat, rebuilt from events: none → open (hand, with reason + context) → take (take, needs owner) → done (done, needs owner) or back to none (back, from open or take, clears everything).
Added: `list` shows the queue at one state, oldest first, filterable by channel and owner; `show` shows one ticket's full state.
Added: `outb` hands every transition to another app by cursor.
Added: no message text is ever stored, only ids, channel, kind, owner, reason and a caller-supplied context snippet. Every write is a practice run until you add `--live`, and a write that doesn't fit the ticket's state is refused before any file or folder is made.
Added: no hub job — this app has no scheduled work of its own.
