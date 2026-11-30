# gc-ggcr-webs: Google Cloud Run helper

`gc-ggcr-webs` does the clicking in the Google Cloud console for you, at a human pace, in your own browser. You make your Google account and log in by hand once. Then it can show and deploy Cloud Run services and jobs, check logs, costs and quotas, manage budgets, and show who has access.

## What it does
- Works in its own Chrome window with its own saved login. You do the login, the 2-step code and the card yourself.
- Cloud Run services: list, open, deploy a container, deploy a new revision, send traffic to the latest revision, set the most instances, make private or public, see revisions, logs and charts.
- Cloud Run jobs: list, create, run, see runs. Domains: list, map, remove.
- Projects, APIs, budgets with alerts, cost reports, quotas, billing overview, free credits, invoices.
- Access: who has a role, give or remove a role, service accounts.
- Risky acts wait for your OK. Delete, shut down, pay, card and activate stop before the last click: you finish them.
- Talks plain English: `gc-ggcr-webs ask "show services"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A Google account that you made yourself, and a Google Cloud project.

## Quick start
1. Log in by hand, once. A Chrome window opens on Google. Sign in there (you type the password and the 2-step code yourself):
`C:\zz\gc-ggcr-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\gc-ggcr-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\gc-ggcr-webs.exe run svc-list`
4. Do it for real:
`C:\zz\gc-ggcr-webs.exe run svc-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (captcha, 2-step, "this browser is not secure" sign-in block).
- It never bypasses a captcha, 2-step or the sign-in block, and never types a card number, key or secret value.
- It never opens a service to the internet unless you run `svc-public`.
- It has not been checked against the live console yet. Run `gc-ggcr-webs map` first; it lists anything that does not match. `gc-ggcr-webs jobs` shows which jobs are proven.
- Google Cloud terms may not allow program-driven console use. You accept that risk at `setup --yes`. The app makes no new accounts and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
