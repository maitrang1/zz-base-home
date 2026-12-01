# mj-mjet-webs: Mailjet helper

`mj-mjet-webs` does the clicking in the Mailjet console for you, at a human pace, in your own browser. You make your Mailjet account and log in by hand once. Then it can show your contact lists, contacts, templates, campaigns and statistics, add one contact, make a draft campaign, send yourself a test mail, and check your senders, domains, webhooks and plan.

## What it does
- Works in its own Chrome window with its own saved login. You do the login and the 2-step code yourself.
- Contacts: lists, contacts, properties, segments, forms. Add or unsubscribe one contact at a time.
- Templates and campaigns: list, open, make an empty template or a draft campaign, copy, rename, send a test mail to yourself, read opens and clicks.
- Senders, domains, webhooks, users, API key names (never the keys).
- Statistics, message activity, plan, usage, billing views, help pages.
- Risky acts wait for your OK. Sending or scheduling a campaign, every delete, contact import, API key create or reset, plan upgrade and closing the account stop before the last click: you finish them.
- Talks plain English: `mj-mjet-webs ask "show campaigns"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A Mailjet account that you made yourself.

## Quick start
1. Log in by hand, once. A Chrome window opens on Mailjet. Sign in there (you do the sign-in and any 2-step code yourself):
`C:\zz\mj-mjet-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\mj-mjet-webs.exe setup --yes`
3. See what a job would do (nothing is changed yet):
`C:\zz\mj-mjet-webs.exe run camp-list`
4. Do it for real:
`C:\zz\mj-mjet-webs.exe run camp-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It never sends a campaign. Even `camp-send` only opens the review box: you click Send.
- It stops and tells you when it needs you (check page, captcha, 2-step, email code, suspended account).
- It never bypasses a captcha, 2-step or check page, and never types a password, API key or secret.
- It has not been checked against the live console yet: every button name and page path is a guess. Run `mj-mjet-webs map` first; it lists anything that does not match. `mj-mjet-webs jobs` shows which jobs are proven.
- Mailjet offers a REST API and an MCP server for automation. This app uses neither: it works through the console pages. Driving the console by program may go against its terms. You accept that risk at `setup --yes`. The app makes no new accounts, sends no bulk mail and refuses mass actions. Use it only for people who agreed to get your mail.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
