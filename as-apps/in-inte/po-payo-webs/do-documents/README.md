# po-payo-webs: payOS helper

`po-payo-webs` does the clicking in the payOS merchant dashboard (my.payos.vn) for you, at a human pace, in your own browser. You make your payOS account, verify your organization and sign in by hand once. Then it can check payment channels and webhooks, find orders, make and cancel payment links, read your payout balance, banks, plan and invoices, and show who is in your organization.

## What it does
- Works in its own Chrome window with its own saved login. You do the sign-in, the OTP and the codes yourself.
- Channels: list, open, create, linked bank, webhook view, set and sample test.
- Orders: list, find by code, filter by status, open one.
- Payment links: list, open, create, cancel an unpaid one.
- Payouts, banks, reports: read only. Making a payout, linking a bank and exporting a report stop before the last click.
- Money: plan, fees, credit, invoices. Top-up, plan upgrade, payment method and pay stop before the last click.
- Keys (Client ID, API Key, Checksum Key): the app only opens the tab if you ask; you read them yourself. It never reads them.
- Risky acts wait for your OK. Deletes, keys, banks, payouts, top-ups, plan, card and pay stop before the last click: you finish them.
- Talks plain words: `po-payo-webs ask "show transactions"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A payOS account that you made yourself.

## Quick start
1. Sign in by hand, once. A Chrome window opens on payOS. Sign in there (you do the sign-in and any code yourself):
`C:\zz\po-payo-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\po-payo-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\po-payo-webs.exe run tx-list`
4. Do it for real:
`C:\zz\po-payo-webs.exe run tx-list --live`
The login stays in the app's own browser profile, so later runs need no sign-in until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, OTP, 2-step, email code).
- It never bypasses a captcha, OTP or check page, never types a card number or bank login, never reads keys or buyer lists, and never moves money.
- It has not been checked against the live dashboard yet: every button name (Vietnamese and English) and page path is a guess. Run `po-payo-webs map` first; it lists anything that does not match. `po-payo-webs jobs` shows which jobs are proven.
- The payOS terms of use on automation were not checked: driving the dashboard by program may go against them. You accept that risk at `setup --yes`. The app makes no new accounts, copies no data and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
