# UPDATE

## 2026-12-03
Added: first release (0.1.0).
Added: `upse` saves a welcome text and quick-reply buttons per source tag, channel (Messenger, Zalo, website) and language, with a version and a history.
Added: `pick` chooses the best welcome for a click, falls back to your `*` default, and fills in the name.
Added: the same event id gives the same welcome; one chat is welcomed once per 24 hours.
Added: `miss` shows which ads still use the default; `outb` hands the saved welcomes to the sender; `chek` tests every text against the channel limits.
Added: every write is a practice run until you add `--live`.
