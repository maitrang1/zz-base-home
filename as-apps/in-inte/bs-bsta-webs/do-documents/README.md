# bs-bsta-webs: Better Stack helper

`bs-bsta-webs` does the clicking in the Better Stack dashboard for you, at a human pace, in your own browser. You make your Better Stack account and sign in by hand once. Then it can create and tune databases and groups, set delete protection and IP rules, bring back deleted databases, read usage and invoices, and show who is in your organization.

## What it does
- Works in its own Chrome window with its own saved login. You do the sign-in (GitHub, Google or email), the codes and the card yourself.
- Databases: list, open, create, copy, info, usage, configuration, delete protection, IP allow rules, deleted list and restore.
- Groups: list, open, create, add or remove a location, update to the latest version.
- Money: plan, usage, invoices, overages on or off. Plan upgrade, card and pay stop before the last click: you finish them.
- Access: members, API token names. Every token create, revoke or invalidate stops before the last click.
- Risky acts wait for your OK. Deletes, tokens, plan upgrade, card, pay and transfer stop before the last click: you finish them.
- Talks plain English: `bs-bsta-webs ask "show databases"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A Better Stack account that you made yourself (free plan, no card to sign up).

## Quick start
1. Sign in by hand, once. A Chrome window opens on Better Stack. Sign in there (you do the sign-in and any code yourself):
`C:\zz\bs-bsta-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\bs-bsta-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\bs-bsta-webs.exe run db-list`
4. Do it for real:
`C:\zz\bs-bsta-webs.exe run db-list --live`
The login stays in the app's own browser profile, so later runs need no sign-in until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, 2-step, email code).
- It never bypasses a captcha, 2-step or check page, and never types a card number or token, and never reads table rows.
- It has not been checked against the live dashboard yet: every button name and page path is a guess. Run `bs-bsta-webs map` first; it lists anything that does not match. `bs-bsta-webs jobs` shows which jobs are proven.
- Better Stack's Terms of Use bar crawling or scraping the service by manual or automated means and placing unreasonable load on it. You accept that risk at `setup --yes`. The app makes no new accounts, copies no data and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
