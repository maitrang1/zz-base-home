# UPDATE

## 2026-12-09
Added: first release (0.1.0).
Added: `impo` plans live sessions from a CSV or JSONL file; a host in two overlapping sessions is refused.
Added: `pins` pins products with a script line to a planned session.
Added: `tick` writes reminder, start, pin and stop events on time, one each, and marks missed sessions.
Added: `outb` writes the events for the host tools; `trak` loads their receipts.
Added: `list` and `view` show pins and what is still WAIT.
Added: `retr` cancels a session. Nothing is ever deleted.
Added: `stat` for counts, `--json` on every command, and a practice run unless `--live`.
