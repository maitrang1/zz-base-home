# UPDATE

## 2026-12-07
Added: first release (0.1.0).
Added: `capt` records one lead and `load` records a file of leads, all-or-nothing, safe to repeat.
Added: consent first: a lead is kept only with a purpose and the exact text the person agreed to; without it nothing personal is kept.
Added: one lead per person: phones in any common form and emails in any case match the same lead; unsure matches are marked `split`, never merged.
Added: `list`, `show` and `tags` show leads (phone and email partly hidden in the list), one person in full, and counts per ad or QR code.
Added: `outb` hands every event to other apps with no personal data; `expo` writes an import file for the partner directory and never writes over a file.
Added: `forg` erases one person on request and keeps the counts.
