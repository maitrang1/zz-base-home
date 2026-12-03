# UPDATE

## 2026-12-03
Added: first release (0.1.0).
Added: `brie` saves a brief from a JSON file, lists briefs, or shows one. A new brief version scores every creator again.
Added: `impo` loads creators from a CSV or JSONL file, in batches, with a list of refused rows.
Added: `scor` scores every creator again. `list` and `view` show the ranking and the reason for each score.
Added: `shor` shortlists the best clean creators up to the brief's limit. `drop` removes one by hand, for good.
Added: `outb` writes shortlist and drop events to one file in the outbox folder.
Added: `stat` for counts, `--json` on every command, and a practice run unless `--live`.
