# Updates

## 2026-12-02
Added: first release of `ur-urob-webs` (version 0.1.0). 56 jobs: account (sign-in page, sign-out, profile, settings, name, time zone), monitors (list, view, add website, keyword, ping, port and heartbeat, rename, interval, pause, resume, info, uptime, events, delete), incidents, status pages, maintenance windows, alert integrations (email, webhook, test), team, API key names, plan, usage, invoices and help.
Added: plain-word mode (`ur-urob-webs ask "show monitors"`).
Added: `map` crawls the real dashboard; `gaps` compares it with the jobs; `doctor` checks each job's first button; `gaps matrix` lists every job.
Added: proof level per job (mock, fixture, live) in `jobs` and `status`; `verify <job> fixture|live`.
Added: `alive` watches your login; routines `daily-check` and `cost-guard`.
Added: Windows and Linux builds.
Changed: nothing yet.
Fixed: nothing yet.
