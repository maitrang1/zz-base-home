# br-brev-webs: Brevo helper

`br-brev-webs` does the clicking in the Brevo console for you, at a human pace, in your own browser. You make your Brevo account and log in by hand once. Then it can show your contacts, lists, campaigns, automations and mail logs, draft a campaign, add one contact, and open the dialogs you finish yourself.

## What it does
- Works in its own Chrome window with its own saved login. You do the login and the 2-step code yourself.
- Contacts: find, open, add one, add to a list, blocklist. Lists, segments, forms, attributes: list, open, create and rename a list.
- Campaigns: list, open, report, make a draft (never sent), rename, copy. Templates, automations (switch on or off), SMS, WhatsApp, chat and CRM lists.
- Transactional mail: log, search by address, templates, settings. Senders and domains: list, add. Statistics.
- Settings: API key names (never the keys), webhooks, team, notification email, time zone, plan, billing and invoice views, help center and docs.
- Risky acts wait for your OK. Sending a campaign, every delete, contact import, API keys, closing the account and paying for a plan stop before the last click: you finish them.
- Talks plain English: `br-brev-webs ask "show campaigns"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A Brevo account that you made yourself.

## Quick start
1. Log in by hand, once. A Chrome window opens on Brevo. Sign in there (you do the sign-in and any 2-step code yourself):
`C:\zz\br-brev-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\br-brev-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\br-brev-webs.exe run camp-list`
4. Do it for real:
`C:\zz\br-brev-webs.exe run camp-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, 2-step, email code, account validation).
- It never bypasses a captcha, 2-step or check page, and never types a password, API key or secret.
- It never sends a campaign. It adds contacts one at a time, only people who agreed to hear from you.
- It has not been checked against the live console yet: every button name and page path is a guess. Run `br-brev-webs map` first; it lists anything that does not match. `br-brev-webs jobs` shows which jobs are proven.
- Brevo offers a REST API and an MCP server for automation. This app does not use them: it works through the console pages. Driving the console by program may go against its terms. You accept that risk at `setup --yes`. The app makes no new accounts and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
