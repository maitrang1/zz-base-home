# gh-gith-webs: GitHub helper

`gh-gith-webs` does the clicking on github.com for you, at a human pace, in your own browser. You make your account and log in by hand once. Then it can open and create repositories, issues and pull requests, publish releases, manage your keys, tokens and sessions, and show your notifications and billing.

## What it does
- Works in its own Chrome window with its own saved login. You do the login, the 2FA code and the card yourself.
- Repositories: list, create, star, fork, rename, make private or public, archive.
- Issues and pull requests: list, open, comment, close, reopen, merge.
- Releases, workflow runs, notifications, search, traffic, security alerts, your account data export.
- Keys and access: SSH keys, access tokens, signed-in devices, apps, people on a repository.
- Risky acts wait for your OK. Delete, transfer, pay and two-factor setup stop before the last click: you finish them.
- Talks plain English: `gh-gith-webs ask "show issues acme/demo"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A GitHub account that you made yourself.

## Quick start
1. Log in by hand, once. A Chrome window opens on GitHub. Sign in there (you type the password, the 2FA code or the passkey yourself):
`C:\zz\gh-gith-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\gh-gith-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\gh-gith-webs.exe run notif-view`
4. Do it for real:
`C:\zz\gh-gith-webs.exe run notif-view --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (captcha, device code, 2FA).
- It never bypasses a captcha or 2FA, and never types a card number, token or private key.
- It has not been checked against the live GitHub site yet. Run `gh-gith-webs map` first; it lists anything that does not match. `gh-gith-webs jobs` shows which jobs are proven.
- GitHub's terms say accounts must be made by a person, and ban spam and fake activity. This app has no sign-up job and refuses mass actions.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
