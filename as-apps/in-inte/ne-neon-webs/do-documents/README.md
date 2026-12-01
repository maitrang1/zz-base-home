# ne-neon-webs: Neon console helper

`ne-neon-webs` does the clicking in the Neon console for you, at a human pace, in your own browser. You make your Neon account and log in by hand once. Then it can list and create projects, branches and databases, show roles, computes, backups and monitoring, check usage and bills, and manage who is in your organization.

## What it does
- Works in its own Chrome window with its own saved login. You do the login, the 2-step code and the card yourself.
- Projects: list, open, create (default settings), see settings. Branches: list, open, create. Databases: list, create. Roles: list.
- Views: computes, tables, backup and restore, monitoring, integrations, networking, sharing. It can open the SQL Editor; it never types or runs SQL.
- Account: list and switch organizations, create, rename. Billing, usage, invoices, people, API key names, settings, docs, pricing, support, changelog.
- Risky acts wait for your OK. Delete, reset, restore, compute changes, connection strings, role passwords, API keys, plan, card and pay stop before the last click: you finish them.
- Talks plain English: `ne-neon-webs ask "show projects"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A Neon account that you made yourself.

## Quick start
1. Log in by hand, once. A Chrome window opens on Neon. Sign in there (you do the sign-in and the 2-step code yourself):
`C:\zz\ne-neon-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\ne-neon-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\ne-neon-webs.exe run project-list`
4. Do it for real:
`C:\zz\ne-neon-webs.exe run project-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, 2-step, email code).
- It never bypasses a captcha, 2-step or check page, and never types or reads a card number, password, connection string or API key.
- It has not been checked against the live console yet: every button name and page path is a guess. Run `ne-neon-webs map` first; it lists anything that does not match. `ne-neon-webs jobs` shows which jobs are proven.
- Neon's terms do not mention browser automation, and Neon may suspend an account it finds in breach of its acceptable use policy. You accept that risk at `setup --yes`. The app makes no new accounts and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
