# UPDATE

## 2026-12-03
Added: first release (0.1.0).
Added: `send` runs the checks, writes a pending line, calls the channel sender once and writes the result; the same key never sends twice.
Added: guards per channel (consent and label by default), a daily cap per channel, and a time limit for every call.
Added: `pend`, `settl` and `show` to see, close and read unsure or finished sends.
Added: a damaged ledger, a missing sender or a missing cap all mean "not sent".
