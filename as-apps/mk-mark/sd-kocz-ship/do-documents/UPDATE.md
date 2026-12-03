# UPDATE

## 2026-12-03
Added: first release (0.1.0).
Added: `impo` loads sample orders from a CSV or JSONL file, in batches, with a list of refused rows.
Added: a cool-down per creator and product, and a daily cap on new orders.
Added: `move` moves one order along new, pack, ship, dlvd (or canc, retn, lost). A step off the path is refused.
Added: `trak` applies carrier updates from a file.
Added: `list` (with `--late`) and `view` (name, phone and address hidden unless `--full`).
Added: `outb` writes ship, delivered, cancel, return and lost events to one file in the outbox folder.
Added: `stat` for counts, `--json` on every command, and a practice run unless `--live`.
