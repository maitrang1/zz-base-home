# Updates

## 2026-12-01
Added: first release of `mj-mjet-webs`. Jobs for the Mailjet console: account, contact lists and contacts, properties, segments, forms, templates, campaigns (draft, copy, rename, test mail, statistics), message activity, senders, domains, webhooks, users, subaccounts, API key names, plan, usage and billing views, notifications, time zone and help. Run `mj-mjet-webs jobs` for the exact list and classes (auto, needs your OK, you finish).
Added: plain-word mode (`mj-mjet-webs ask "show campaigns"`).
Added: `map` crawls the real console; `gaps` compares it with the jobs; `doctor` checks each job's first button; `gaps matrix` lists every job.
Added: proof level per job (mock, fixture, live) in `jobs` and `status`; `verify <job> fixture|live`.
Added: `alive` watches your login; routines `daily-check` and `history-check`.
Added: Windows and Linux builds.
Changed: nothing yet.
Fixed: nothing yet.
