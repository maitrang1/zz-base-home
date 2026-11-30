# bb-bbb2-webs: Backblaze B2 helper

`bb-bbb2-webs` does the clicking in the Backblaze B2 web console for you, at a human pace, in your own browser. You make your Backblaze account and log in by hand once. Then it can create and tune buckets, manage folders, set spend caps, read usage and invoices, and show who is in your groups.

## What it does
- Works in its own Chrome window with its own saved login. You do the login, the 2-step code and the card yourself.
- Buckets: list, open, create a private one, make public or private, default encryption on or off, lifecycle rules (view, set, clear), info, Object Lock, CORS and snapshot views.
- Files: browse, add or delete a folder, file info, share link. It never uploads or downloads files.
- Money: daily spend caps (view, set), billing, usage reports, invoices. Add a card and pay stop before the last click: you finish them.
- Access: group members, application key names. Creating or deleting a key stops before the last click.
- Risky acts wait for your OK. Deletes, keys, billing start, card and pay stop before the last click: you finish them.
- Talks plain English: `bb-bbb2-webs ask "show buckets"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A Backblaze account that you made yourself (10 GB free, no card to sign up).

## Quick start
1. Log in by hand, once. A Chrome window opens on Backblaze. Sign in there (you do the sign-in and the 2-step code yourself):
`C:\zz\bb-bbb2-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\bb-bbb2-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\bb-bbb2-webs.exe run bucket-list`
4. Do it for real:
`C:\zz\bb-bbb2-webs.exe run bucket-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, 2-step, email code).
- It never bypasses a captcha, 2-step or check page, and never types a card number, application key secret or file content.
- It has not been checked against the live console yet: every button name and page path is a guess. Run `bb-bbb2-webs map` first; it lists anything that does not match. `bb-bbb2-webs jobs` shows which jobs are proven.
- Backblaze's Acceptable Use Policy restricts scraping and automated copying of content without consent. You accept that risk at `setup --yes`. The app makes no new accounts, copies no files and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
