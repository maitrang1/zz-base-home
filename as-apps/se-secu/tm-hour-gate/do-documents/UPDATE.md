# UPDATE

## 2026-12-04
Added: first release (0.1.0).
Added: `chek` — send-hours window check (per channel, with its own timezone offset) plus a rolling-window frequency cap per contact + channel.
Added: `mark` — logs that a send actually happened; never re-checks the gate itself, so `chek` stays the one place that decides.
Added: `stat`, `chan`, `hist`, `outb` to read status, channel windows/caps, one contact's marks, and raw ledger rows.
