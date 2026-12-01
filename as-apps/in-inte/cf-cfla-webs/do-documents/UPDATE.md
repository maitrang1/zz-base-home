# Updates

## 2026-12-01
Added: first release of `cf-cfla-webs` (version 0.1.0) for the Cloudflare dashboard of your sites (the gateway: domains, DNS, SSL, cache, security). 56 jobs (36 run by themselves, 9 need your OK, 11 you finish): account (list, switch, rename), sites (list, view, name servers, add, remove), DNS (records, DNSSEC, add, edit, drop), SSL/TLS (mode, certificates, Always Use HTTPS), caching (view, purge all, purge one address, Development Mode), security (rules, events, rule add), rules and traffic views, registered domains, billing, usage, invoices, domain purchase, members, API token names, settings, notifications, help.
Added: plain-word mode (`cf-cfla-webs ask "show sites"`).
Added: `map` crawls the real dashboard; `gaps` compares it with the jobs; `doctor` checks each job's first button; `gaps matrix` lists every job.
Added: proof level per job (mock, fixture, live) in `jobs` and `status`; `verify <job> fixture|live`.
Added: `alive` watches your login; routines `daily-check` and `cost-guard`.
Added: Windows and Linux builds.
Changed: nothing yet.
Fixed: nothing yet.
