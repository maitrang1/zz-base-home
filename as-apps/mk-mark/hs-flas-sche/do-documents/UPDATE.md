# UPDATE

## 2026-12-09
Added: first release (0.1.0).
Added: `impo` plans flash deals from a CSV or JSONL file; overlaps and bad prices are refused.
Added: `tick` starts and stops deals on time, one event each, and marks missed deals.
Added: `outb` writes the events for the channel adapters; `trak` loads their receipts.
Added: `list` and `view` show what is still WAIT.
Added: `retr` cancels a deal. Nothing is ever deleted.
Added: `stat` for counts, `--json` on every command, and a practice run unless `--live`.
