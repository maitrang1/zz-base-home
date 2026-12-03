# UPDATE

## 2026-12-03
Added: first release (0.1.0).
Added: `impo` issues one code per creator per campaign from a CSV or JSONL file. Codes are made from the handle, or you give your own.
Added: a tracked link per code, shown by `view`.
Added: `trak` loads clicks, orders and returns per code, each row counted once.
Added: `list` and `view` show totals: clicks, orders, revenue, refunds and net.
Added: `retr` retires a code. Late usage after the grace days is refused.
Added: `outb` writes issue and retire events to one file in the outbox folder.
Added: `stat` for counts, `--json` on every command, and a practice run unless `--live`.
