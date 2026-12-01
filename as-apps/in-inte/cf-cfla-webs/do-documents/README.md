# cf-cfla-webs: Cloudflare helper for your sites

`cf-cfla-webs` does the clicking in the Cloudflare dashboard for you, at a human pace, in your own browser. You make your Cloudflare account and log in by hand once. Then it can list your sites, read DNS records and certificates, set the SSL mode, empty the cache, switch HTTPS and Development Mode, check usage, tokens and bills. Plain words or exact names.

## What it does
- Works in its own Chrome window with its own saved login. You do the login, the 2-step code and the card yourself.
- Sites: list, open, name servers. DNS records and DNSSEC views. SSL mode, edge certificates, security events, rules and traffic views.
- Changes (they need your OK): SSL mode, Always Use HTTPS, Development Mode, empty the cache or one address.
- Account: list, switch, rename. Billing, usage, invoices, members, API token names, audit log, notifications, registered domains, docs, plans, support.
- Risky acts wait for your OK. Adding or removing a site, DNS add, edit or delete, firewall rules, API tokens, domain purchase, card and pay stop before the last click: you finish them.
- Talks plain English: `cf-cfla-webs ask "show sites"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A Cloudflare account that you made yourself, with a domain on it.

## Quick start
1. Log in by hand, once. A Chrome window opens on Cloudflare. Sign in there (you do the sign-in and the 2-step code yourself):
`C:\zz\cf-cfla-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\cf-cfla-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\cf-cfla-webs.exe run site-list`
4. Do it for real:
`C:\zz\cf-cfla-webs.exe run site-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, 2-step, email code).
- It never bypasses a captcha, 2-step or check page, and never types a card number, token or secret.
- It has not been checked against the live dashboard yet: every button name and page path is a guess. Run `cf-cfla-webs map` first; it lists anything that does not match. `cf-cfla-webs jobs` shows which jobs are proven.
- Cloudflare's Self-Serve Subscription Agreement restricts automated agents and scripts that generate automated requests. You accept that risk at `setup --yes`. The app makes no new accounts and refuses mass actions.
- Check plans and limits: `cf-cfla-webs run pricing-open --live`.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
