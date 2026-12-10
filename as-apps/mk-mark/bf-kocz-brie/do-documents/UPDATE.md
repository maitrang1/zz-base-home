# UPDATE

## 2026-12-09
Added: first release (0.1.0).
Added: `impo` loads briefs (creator, campaign, kind, start and end day, fee, posts, what to post, template, note) from a CSV or JSONL file, in batches, with a list of refused rows.
Added: `make` fills a contract template and saves the text file, and marks the brief ready.
Added: `move` follows a brief to sent and signed, or cancels it. Sent, signed and cancelled briefs never change.
Added: `list` and `view` show briefs. `outb` writes one event per real change to a file in the outbox folder.
Added: `stat` for counts, `--json` on every command, and a practice run unless `--live`.
