# UPDATE

## 2026-12-03
Added: first release (0.1.0).
Added: `even` records one chat event (in/out/done, who, time) and `load` records a batch from a JSONL file, all-or-nothing, safe to repeat.
Added: the wait clock runs only in configured open hours (time zone, hours, weekdays) and stops on a human reply, a bot reply (unless turned off), or `done`.
Added: `scan` raises a warn / breach / escalate alert once per wait, per level; `outb` hands them to another app by cursor; `wait` lists chats waiting now and exits 3 if any is past target.
Added: `repo` reports waits, answered, closed, open, on-time % and avg/p50/p90 reply time per channel and in total.
Added: no message text is ever stored. Every write is a practice run until you add `--live`.
Added: hub job `tick-scan` (every minute), shipped off.
