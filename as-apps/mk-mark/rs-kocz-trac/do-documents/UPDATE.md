# UPDATE

## 2026-12-09
Added: first release (0.1.0).
Added: `impo` loads daily rows (creator, campaign, day, views, leads, orders, cost) from a CSV or JSONL file, in batches, with a list of refused rows.
Added: `list` shows one line per creator with totals and the cost per 1000 views, per lead and per order. Sort and filter by platform, campaign and dates.
Added: `view` shows one creator: total, each campaign, and the latest days.
Added: `outb` writes one event per real change to a file in the outbox folder.
Added: `stat` for counts, `--json` on every command, and a practice run unless `--live`.
