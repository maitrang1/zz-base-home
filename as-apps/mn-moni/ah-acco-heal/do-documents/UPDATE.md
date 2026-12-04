# UPDATE

## 2026-12-04
Added: first release (0.1.0).
Added: `load` takes one line per ad account (Meta, Google, TikTok or any platform); a wrong line stops the whole load.
Added: `chek` warns about disabled or reviewed accounts, failed payments, spending limits, low prepaid money, expiring cards, disapproved or limited ads, single-admin accounts, accounts owned by a person, and unverified businesses; exit code 3 when anything is critical.
Added: old account data (over 26 hours) is critical, so a stopped feed never looks healthy.
Added: `chek --live` saves alert events once, with a reminder every 24 hours; `outb` lists them for a message tool.
Added: `drop` to stop watching an account, `acco` and `stat` to see what is loaded.
Added: `chek --file` checks a file of account lines without saving anything.
