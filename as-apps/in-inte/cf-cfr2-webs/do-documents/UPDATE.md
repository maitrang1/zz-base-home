# Updates

## 2026-11-30
Added: first release of `cf-cfr2-webs` (version 0.1.0). 50 jobs (35 run by themselves, 8 need your OK, 7 you finish): account (list, switch, rename), Workers (list, view, create, rollback, delete), cron triggers (list, add, remove), Workers Logs on/off, domains, deploy, log, metric and variable views, KV, D1, R2 and Queues lists, billing and usage, members, API token names, settings, audit log and help.
Added: plain-word mode (`cf-cfr2-webs ask "show workers"`).
Added: `map` crawls the real dashboard; `gaps` compares it with the jobs; `doctor` checks each job's first button; `gaps matrix` lists every job.
Added: proof level per job (mock, fixture, live) in `jobs` and `status`; `verify <job> fixture|live`.
Added: `alive` watches your login; routines `daily-check` and `cost-guard`.
Added: Windows and Linux builds.
Changed: nothing yet.
Fixed: nothing yet.
