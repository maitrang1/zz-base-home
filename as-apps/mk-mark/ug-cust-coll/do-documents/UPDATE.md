# UPDATE

## 2026-12-09
Added: first release (0.1.0).
Added: `impo` records asks for photos, videos, texts and reviews, one ask event each.
Added: `cons` records the written permission (scope, proof id, end date); `recv` records the received file.
Added: `appr`, `rjct` and `deny` for the owner's decision; approval writes one use event.
Added: `retr` and `expi` revoke a permission; an approved asset gets one stop event.
Added: `outb` writes the events for the adapters; `trak` loads their receipts.
Added: `list` and `view` show what is still WAIT.
Added: `stat` for counts, `--json` on every command, and a practice run unless `--live`.
