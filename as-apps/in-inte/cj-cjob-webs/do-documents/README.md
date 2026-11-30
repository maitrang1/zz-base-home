# cj-cjob-webs: cron-job.org helper

`cj-cjob-webs` does the clicking in the cron-job.org console for you, at a human pace, in your own browser. You make your cron-job.org account and log in by hand once. Then it can show, create, edit, switch on and off, and run your cron jobs, read their history, and keep your folders, status pages and notification settings.

## What it does
- Works in its own Chrome window with its own saved login. You do the login and the 2-step code yourself.
- Cron jobs: list, open, create (title, address, schedule), change the address or the schedule, rename, switch on or off, run once now, copy, move to a folder.
- History: run history and next run times of a job. Folders and status pages: list, create.
- Settings: failure emails on or off, time zone, API key names (never the keys), docs, FAQ.
- Risky acts wait for your OK. Delete (job, folder, status page, account), API keys and the sustaining-member payment stop before the last click: you finish them.
- Talks plain English: `cj-cjob-webs ask "show jobs"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A cron-job.org account that you made yourself.

## Quick start
1. Log in by hand, once. A Chrome window opens on cron-job.org. Sign in there (you do the sign-in and any 2-step code yourself):
`C:\zz\cj-cjob-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\cj-cjob-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\cj-cjob-webs.exe run job-list`
4. Do it for real:
`C:\zz\cj-cjob-webs.exe run job-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, 2-step, email code).
- It never bypasses a captcha, 2-step or check page, and never types a password, API key or secret.
- It has not been checked against the live console yet: every button name and page path is a guess. Run `cj-cjob-webs map` first; it lists anything that does not match. `cj-cjob-webs jobs` shows which jobs are proven.
- cron-job.org offers a REST API for automation. This app does not use it: it works through the console pages. Driving the console by program may go against its terms. You accept that risk at `setup --yes`. The app makes no new accounts and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
