# cf-cfla-webs: Cloudflare R2 helper

`cf-cfla-webs` does the clicking in the Cloudflare R2 dashboard for you, at a human pace, in your own browser. You make your Cloudflare account and log in by hand once. Then it can list, create and inspect buckets, find and upload files, turn public access off, connect or disconnect domains, check usage and bills and show who is in your account.

## What it does
- Works in its own Chrome window with its own saved login. You do the login, the 2-step code and the card yourself.
- Buckets: list, open, create, settings, storage and operation charts.
- Objects: list, find by name start, upload one file. It never reads file contents.
- Public access and domains: turn the r2.dev address off, list and disconnect custom domains. Views of CORS, lifecycle rules, notifications and bucket lock.
- Account: list, switch, rename. Billing, usage, invoices, members, R2 API token names, audit log, docs, pricing, support.
- Risky acts wait for your OK. Deleting objects or buckets, making a bucket public, connecting a domain, rules, API tokens, card and pay stop before the last click: you finish them.
- Talks plain English: `cf-cfla-webs ask "show buckets"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A Cloudflare account that you made yourself, with R2 turned on (R2 asks for a card, even for the free tier).

## Quick start
1. Log in by hand, once. A Chrome window opens on Cloudflare. Sign in there (you do the sign-in and the 2-step code yourself):
`C:\zz\cf-cfla-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\cf-cfla-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\cf-cfla-webs.exe run bucket-list`
4. Do it for real:
`C:\zz\cf-cfla-webs.exe run bucket-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, 2-step, email code).
- It never bypasses a captcha, 2-step or check page, and never types a card number, token, S3 key or secret.
- It has not been checked against the live dashboard yet: every button name and page path is a guess. Run `cf-cfla-webs map` first; it lists anything that does not match. `cf-cfla-webs jobs` shows which jobs are proven.
- Cloudflare's Self-Serve Subscription Agreement restricts automated agents and scripts that generate automated requests. You accept that risk at `setup --yes`. The app makes no new accounts and refuses mass actions.
- Free tier: 10 GB a month, 1 million write and 10 million read operations; past that R2 charges. Check `cf-cfla-webs run pricing-open --live`.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
