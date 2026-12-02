# po-pola-webs: Polar dashboard helper

`po-pola-webs` does the clicking in the Polar dashboard for you, at a human pace, in your own browser. You make your Polar account and log in by hand once. Then it can show your products, orders, subscriptions, customers, analytics and payouts, create products, benefits, discounts and checkout links, and manage who is in your organization.

## What it does
- Works in its own Chrome window with its own saved login. You do the login and the 2-step code yourself.
- Products: list, open, create (name, description, price). Benefits, discounts, meters, checkout links: list; create benefit, discount and link.
- Sales: orders, subscriptions, customers (list, open; add a customer). Analytics, home and finance views, payout list.
- Account: list and switch organizations, create, rename. Members, token names, webhooks, custom fields, settings, docs, pricing, support, changelog.
- Risky acts wait for your OK. Archive, delete, cancel, refund, payout, payout account, tokens and webhook secrets stop before the last click: you finish them.
- Talks plain English: `po-pola-webs ask "show products"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A Polar account that you made yourself (try the sandbox first).

## Quick start
1. Log in by hand, once. A Chrome window opens on Polar. Sign in there (you do the sign-in and the 2-step code yourself):
`C:\zz\po-pola-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\po-pola-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\po-pola-webs.exe run product-list`
4. Do it for real:
`C:\zz\po-pola-webs.exe run product-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, 2-step, email code).
- It never bypasses a captcha, 2-step or check page, and never types or reads a card number, password, token, webhook secret or bank detail.
- It has not been checked against the live dashboard yet: every button name and page path is a guess. Run `po-pola-webs map` first; it lists anything that does not match. `po-pola-webs jobs` shows which jobs are proven.
- No Polar rule for or against browser automation was found, and Polar may suspend an account it finds in breach of its terms. You accept that risk at `setup --yes`. The app makes no new accounts and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
