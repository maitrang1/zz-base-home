# UPDATE

## 2026-12-09
Added: first release (0.1.0).
Added: `impo` loads public numbers per creator (followers, engagement, comment quality, growth) from a CSV or JSONL file and scores each creator 0-100.
Added: a verdict per creator: clea, warn, risk, or unkn when too few numbers are known, with the reasons.
Added: `list` sorts by risk and filters by verdict or platform. `view` shows one creator with the reasons.
Added: `outb` writes one event per score or verdict change to a file in the outbox folder.
Added: `stat` for counts per verdict, `--json` on every command, and a practice run unless `--live`.
