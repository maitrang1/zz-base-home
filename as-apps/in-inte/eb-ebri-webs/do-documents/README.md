# eb-ebri-webs: Amazon EventBridge helper

`eb-ebri-webs` does the clicking in the AWS console for Amazon EventBridge, at a human pace, in your own browser. You make your AWS account and log in by hand once. Then it can show your event buses, rules, schedules, pipes, archives and replays, turn rules, schedules and pipes on or off, send a test event, and check free-tier usage and bills.

## What it does
- Works in its own Chrome window with its own saved login. You do the login, the MFA code and the card yourself.
- Event buses: list, open, create, send a test event. Rules: list, open, targets, metrics, enable, disable.
- Schedules (EventBridge Scheduler) and schedule groups, pipes (start, stop), archives, replays (cancel), API destinations, connections, global endpoints, schema registries, partner event sources, CloudWatch log groups and metrics.
- Money and access: free-tier usage, bills, cost, budgets, invoices, IAM users and roles, access key page.
- Risky acts wait for your OK. Creating a rule, schedule, pipe, archive or replay, and every delete, stop before the last click: you finish them.
- Talks plain English: `eb-ebri-webs ask "show rules"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- An AWS account that you made yourself.

## Quick start
1. Log in by hand, once. A Chrome window opens on the AWS sign-in page. Sign in there (account, MFA and any passkey are yours):
`C:\zz\eb-ebri-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\eb-ebri-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\eb-ebri-webs.exe run bus-list`
4. Do it for real:
`C:\zz\eb-ebri-webs.exe run bus-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, MFA, email code).
- It never bypasses a captcha, MFA or check page, and never types a card number, access key or secret.
- It has not been checked against the live console yet: every button name and page path is a guess. Run `eb-ebri-webs map` first; it lists anything that does not match. `eb-ebri-webs jobs` shows which jobs are proven.
- The AWS console is a single-page app: pages change by the part after `#` in the address. The app handles that.
- AWS has an API and a CLI for this. This app is the human-pace console route and never calls them. Your use of automation on the console is your risk, accepted at `setup --yes`. The app makes no new accounts and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
