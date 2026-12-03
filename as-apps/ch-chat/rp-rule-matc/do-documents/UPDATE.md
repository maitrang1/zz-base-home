# UPDATE

## 2026-12-03
Added: first release (0.1.0).
Added: `upse` saves a rule: keywords, optional not-words, a priority, an answer text and quick-reply buttons, per channel (Messenger, Zalo, website), with a version and a history.
Added: `match` finds the best rule for a customer message (ignores capitals, accents and punctuation) and fills in the name.
Added: the same event id gives the same answer; a message no rule fits exits with 3 and is saved.
Added: `miss` lists the unanswered questions, most asked first; `outb` hands the saved answers to the sender; `chek` tests every rule against the channel limits and finds rules that clash.
Added: every write is a practice run until you add `--live`.
