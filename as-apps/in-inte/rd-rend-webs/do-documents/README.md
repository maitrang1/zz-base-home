# rd-rend-webs: Render helper

`rd-rend-webs` does the clicking in the Render dashboard for you, at a human pace, in your own browser. You make your Render account and log in by hand once. Then it can show and deploy services, redeploy or restart them, suspend and resume them, check logs and usage, manage domains and show who is in your workspace.

## What it does
- Works in its own Chrome window with its own saved login. You do the login, the 2-step code and the card yourself.
- Services: list, open, deploy from a public Git repo (Free card only), redeploy, rebuild with a clean cache, restart, suspend, resume, set the instances, turn auto-deploy on or off, see events, logs, charts and the environment tab (names only, never values).
- Cron jobs: list, run once. Databases: list and open (Postgres, Key Value). Domains: list, add, remove.
- Environment groups, blueprints, billing, usage, invoices, members, API key names, settings, docs, support.
- Risky acts wait for your OK. Delete, API keys, plan upgrade, card and pay stop before the last click: you finish them.
- Talks plain English: `rd-rend-webs ask "show services"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A Render account that you made yourself.

## Quick start
1. Log in by hand, once. A Chrome window opens on Render. Sign in there (you do the sign-in and the 2-step code yourself):
`C:\zz\rd-rend-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\rd-rend-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\rd-rend-webs.exe run svc-list`
4. Do it for real:
`C:\zz\rd-rend-webs.exe run svc-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, 2-step, email code).
- It never bypasses a captcha, 2-step or check page, and never types a card number, key, env value or secret.
- It has not been checked against the live dashboard yet: every button name and page path is a guess. Run `rd-rend-webs map` first; it lists anything that does not match. `rd-rend-webs jobs` shows which jobs are proven.
- Render's Acceptable Use Policy restricts automated access to its service without written consent. You accept that risk at `setup --yes`. The app makes no new accounts and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
