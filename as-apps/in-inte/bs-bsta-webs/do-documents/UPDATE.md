# Updates

## 2026-12-02
Added: first release of `bs-bsta-webs` (version 0.1.0). 69 jobs (45 run by themselves, 14 need your OK, 10 you finish): account (sign-in page, sign-out, profile, notification rules, teams), monitors (list, view, create, pause, unpause, delete, status, availability, response times, configuration), heartbeats (list, view, create, pause, unpause, delete), maintenance (list, schedule, end), incidents (list, view, acknowledge, resolve), status pages (list, view, create, resources, report, delete), on-call and escalation views, telemetry source and dashboard lists, members, API token names, integrations list, billing, plan, usage, invoices, team settings, audit log and help.
Added: plain-word mode (`bs-bsta-webs ask "show monitors"`).
Added: `map` crawls the real dashboard; `gaps` compares it with the jobs; `doctor` checks each job's first button; `gaps matrix` lists every job.
Added: proof level per job (mock, fixture, live) in `jobs` and `status`; `verify <job> fixture|live`.
Added: `alive` watches your login; routines `daily-check` and `cost-guard`.
Added: Windows and Linux builds.
Changed: nothing yet.
Fixed: nothing yet.
