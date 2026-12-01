# ac-acfr-webs: Amazon CloudFront helper

`ac-acfr-webs` does the clicking in the AWS console for Amazon CloudFront, at a human pace, in your own browser. You make your AWS account and log in by hand once. Then it can show your distributions, origins, behaviors, cache clears, policies, functions and reports, turn a distribution on or off, clear cached files, and check your plan, free-tier usage and bills.

## What it does
- Works in its own Chrome window with its own saved login. You do the login, the MFA code and the card yourself.
- Distributions: list, open, origins, behaviors, error pages, logging, enable, disable. Cache clears (invalidations): list, create.
- Origin access settings, cache and header policies, CloudFront Functions, key stores, public keys, key groups, VPC origins.
- Reports: monitoring, cache statistics, popular objects, usage, viewers. Also certificates, web ACLs and CloudWatch logs and metrics.
- Money and access: flat-rate plan, free-tier usage, bills, cost, budgets, invoices, IAM users and roles, access key page.
- Risky acts wait for your OK. Creating a distribution, changing the plan, and every delete stop before the last click: you finish them.
- Talks plain English: `ac-acfr-webs ask "show distributions"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- An AWS account that you made yourself.

## Quick start
1. Log in by hand, once. A Chrome window opens on the AWS sign-in page. Sign in there (account, MFA and any passkey are yours):
`C:\zz\ac-acfr-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\ac-acfr-webs.exe setup --yes`
3. See what a job would do (nothing is clicked yet):
`C:\zz\ac-acfr-webs.exe run dist-list`
4. Do it for real:
`C:\zz\ac-acfr-webs.exe run dist-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, MFA, email code).
- It never bypasses a captcha, MFA or check page, and never types a card number, access key or secret.
- It has not been checked against the live console yet: every button name and page path is a guess. Run `ac-acfr-webs map` first; it lists anything that does not match. `ac-acfr-webs jobs` shows which jobs are proven.
- The AWS console is a single-page app: pages change by the part after `#` in the address. The app handles that.
- AWS has an API and a CLI for this. This app is the human-pace console route and never calls them. Your use of automation on the console is your risk, accepted at `setup --yes`. The app makes no new accounts and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
