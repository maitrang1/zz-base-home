# Updates

## 2026-12-03
Added
- First release: `stat`, `tran` and `chek`.
- Each finished language prints a `DONE:<lang>` line.
- A language that fails writes no file, so English never fills a translated slot.
- An older translation moves aside instead of being overwritten.
Changed
- Bullets, dashes and spaces around code are no longer sent to the model, which removes most `- -` and question-mark damage.
