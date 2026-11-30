# gl-gitl-webs: GitLab helper

`gl-gitl-webs` does the clicking on GitLab (gitlab.com) for you, at a human pace, in your own browser. You sign in by hand once. Then it can open and edit projects, issues and merge requests, run pipelines, make tokens and keys, add members, read your plan and more.

## What it does
- Works after you sign in by hand once in its window (the captcha, the email link and the 2FA code are yours).
- Projects, groups, branches, tags, files, issues, labels, milestones, merge requests, pipelines, schedules, releases, wiki, snippets, to-dos.
- Tokens, SSH keys, members, webhooks, sessions, profile and settings.
- Reads usage, activity, analytics, audit and your plan; starts exports.
- Risky acts (merge, delete a branch, make a token, change visibility, run a pipeline) wait for your OK. The last click of the most dangerous acts (delete a project, group or account, add a card, buy a plan, cancel) is always yours.
- Talks plain English: `gl-gitl-webs ask "show issues of acme/demo"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A GitLab account, or an email to sign up with.

## Quick start
1. Log in by hand, once. A Chrome window opens on GitLab. Sign up or sign in there (you type the password, codes and captcha yourself):
`C:\zz\gl-gitl-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\gl-gitl-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\gl-gitl-webs.exe run proj-list`
4. Do it for real:
`C:\zz\gl-gitl-webs.exe run proj-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session expires.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (captcha, 2FA, email code, a final click).
- It never bypasses a captcha or 2FA, and never types or reads a card number, token value or password it was not given as a secret.
- It has not been checked against the live GitLab site yet. Run `gl-gitl-webs map` first, then `gl-gitl-webs gaps`; they list anything that does not match.
- GitLab's terms limit automated use of the website. Keep the daily limits low and read the risk note in `setup`.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE).

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
