# Updates

## 2026-11-29
Added: `jobs` now shows the proof level of each job (mock or live-label).
Added: Claude skill folder `or-orac-webs` in `sk-skil-tool`.

## 2026-11-27
Added: first release of `or-orac-webs`. 74 jobs for account, access, money, budgets, servers, networks, disks, buckets, databases, cost, limits and help.
Added: plain-word mode (`or-orac-webs ask "show instances"`).
Added: `or-orac-webs map` crawls the live console and lists buttons that do not match.
Added: routines `daily-check` and `free-guard`; pauses for captcha, MFA, email link, card.
Added: Windows, Linux and macOS builds.
Changed: nothing yet.
Fixed: you no longer have to log in again for every command: Oracle login cookies are kept for 7 days (`sess_keep_dayz`).
Added: window size settings `brow_wind_*` (default 400x900).
Added: the page reader now looks inside iframes and waits for "Loading..." (the Oracle console needs it). `snap` also saves frame info.
Fixed: `doctor` no longer stops on one unreachable page.
Checked live (read-only): 8 jobs match the real console; many labels and paths still need fixing.
