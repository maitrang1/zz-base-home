# UPDATE

## 2026-12-04
Added: first release (0.1.0).
Added: `ask` queues one raw action (money, publish, ai_copy or delete) with a deadline per kind.
Added: `yes`/`no` by a listed approver (never the asking job); `yes` re-checks the saved action is unchanged.
Added: `take` — the asking job uses a `yes` exactly once, only for the same action bytes, within the take window.
Added: `stat`, `kind`, `list`, `show`, `outb` to read status, kinds, asks (by state), one ask (masked action text), and ledger rows.
