# Updates

## 2026-12-02
Added: first release of `os-payo-webs` (version 0.1.0). 64 jobs (42 run by themselves, 8 need your OK, 14 you finish): account (sign-in page, sign-out, profile, organizations, verification status), overview, payment channels (list, view, create, linked bank, webhook view, set and sample test), keys and bank link as hand rows, transactions (list, find, filter, view), payment links (list, view, create, cancel), payouts (orders, balance), reports, plan, fees, credit, invoices, members, notifications and help.
Added: Vietnamese and English button names; Vietnamese stop phrases (locked account, OTP, session expired).
Added: plain-word mode (`os-payo-webs ask "show transactions"`).
Added: `map` crawls the real dashboard; `gaps` compares it with the jobs; `doctor` checks each job's first button; `gaps matrix` lists every job.
Added: proof level per job (mock, fixture, live) in `jobs` and `status`; `verify <job> fixture|live`.
Added: `alive` watches your login; routines `daily-check` and `money-guard`.
Added: Windows and Linux builds.
Changed: nothing yet.
Fixed: nothing yet.
