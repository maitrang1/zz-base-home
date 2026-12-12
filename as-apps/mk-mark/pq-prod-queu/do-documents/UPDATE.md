# UPDATE

## 2026-12-12 (0.2.2)
1. The AI label path is gone: every post gets the bot label. The database drops its source column (a backup of the old file was kept).

## 2026-12-12 (0.2.1)
1. Reads de-desc-gene 0.12.0: its copy view no longer has a source column (the AI rewrite is gone). Items now always start as rule copy.

## 2026-12-11 (0.2.0)
1. No more time slots: a post that passed the checks is ready at once, oldest first. Posting hours and daily caps are set in the channel app.
2. No more yes or no asks, also for AI-written copy. The label stays.
3. A label tool that is busy no longer blocks a post for good; it is tried again.
4. On first run, old slotted, asked and expired items are checked and labeled again.

## 2026-12-11 (0.1.2)
1. A car you drop stays dropped when its text changes.
2. A car keeps its place in line when its text changes, instead of going to the back.
3. A missed post time is replaced with a new one, so late posts do not go out all at once.

## 2026-12-10 (0.1.1)
1. A car already sent is no longer queued again when its price or wording changes, so it is not listed twice.

## 2026-12-09 (0.1.0)
1. First version: `stat`, `runz`, `list`, `show`, `mark`.
2. Each copy is checked for banned claims, labeled and asked of a person before it gets a slot.
3. Slots per channel inside posting hours, a few a day.
