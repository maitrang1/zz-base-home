# UPDATE

## 2026-12-07
Added: first release (0.1.0).
Added: `impo` issues one code per customer per campaign from a CSV or JSONL file. Codes are made from the customer id, or you give your own.
Added: a tracked link per code, shown by `view`.
Added: a referrer reward and a referee reward on every code (integer minor units).
Added: `trak` loads clicks, referee signups, referee orders and returns per code, each row counted once.
Added: `list` and `view` show totals: clicks, signups, orders, revenue, refunds and net.
Added: `retr` retires a code. Late usage after the grace days is refused.
Added: `outb` writes issue and retire events to one file in the outbox folder.
Added: `stat` for counts, `--json` on every command, and a practice run unless `--live`.
