# cf-cron-webs: Cloudflare cron helper

`cf-cron-webs` does the clicking in the Cloudflare dashboard for you, at a human pace, in your own browser. You make your Cloudflare account and log in by hand once. Then it can add, list and remove cron triggers on your Workers, create and roll back Workers, check logs and usage, manage domains and show who is in your account.

## What it does
- Works in its own Chrome window with its own saved login. You do the login, the 2-step code and the card yourself.
- Cron triggers: list, add (any cron expression), remove. Workers Logs on or off, to see what each run did.
- Workers: list, open, create a Hello World Worker, roll back, see deploys, logs, charts and the variables section (names only, never values).
- Domains and routes: list, add, remove. Storage lists: KV, D1, R2, Queues.
- Account: list, switch, rename. Billing, usage, invoices, members, API token names, audit log, docs, support.
- Risky acts wait for your OK. Delete, API tokens, plan upgrade, card and pay stop before the last click: you finish them.
- Talks plain English: `cf-cron-webs ask "show workers"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A Cloudflare account that you made yourself.

## Quick start
1. Log in by hand, once. A Chrome window opens on Cloudflare. Sign in there (you do the sign-in and the 2-step code yourself):
`C:\zz\cf-cron-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\cf-cron-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\cf-cron-webs.exe run worker-list`
4. Do it for real:
`C:\zz\cf-cron-webs.exe run worker-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, 2-step, email code).
- It never bypasses a captcha, 2-step or check page, and never types a card number, token, variable value or secret.
- It has not been checked against the live dashboard yet: every button name and page path is a guess. Run `cf-cron-webs map` first; it lists anything that does not match. `cf-cron-webs jobs` shows which jobs are proven.
- Cloudflare's Self-Serve Subscription Agreement restricts automated agents and scripts that generate automated requests. You accept that risk at `setup --yes`. The app makes no new accounts and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
