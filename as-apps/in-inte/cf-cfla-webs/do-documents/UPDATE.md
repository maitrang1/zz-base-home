# Updates

## 2026-11-30
Added: first release of `cf-cfla-webs` (version 0.1.0) for Cloudflare R2. 52 jobs (34 run by themselves, 6 need your OK, 12 you finish): account (list, switch, rename), R2 overview, buckets (list, view, create, settings, metrics), objects (list, find, upload, delete), public r2.dev access (off, on), custom domains, CORS, lifecycle rules, event notifications and bucket lock, R2 API token names, billing, usage, invoices, members, audit log and help.
Added: plain-word mode (`cf-cfla-webs ask "show buckets"`).
Added: `map` crawls the real dashboard; `gaps` compares it with the jobs; `doctor` checks each job's first button; `gaps matrix` lists every job.
Added: proof level per job (mock, fixture, live) in `jobs` and `status`; `verify <job> fixture|live`.
Added: `alive` watches your login; routines `daily-check` and `cost-guard`.
Added: Windows and Linux builds.
Changed: nothing yet.
Fixed: nothing yet.
