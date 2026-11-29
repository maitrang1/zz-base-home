# ad-azur-webs: Azure DevOps helper

`ad-azur-webs` does the clicking on Azure DevOps (dev.azure.com) for you, at a human pace, in your own browser. You make your Microsoft account and organization by hand and log in once. Then it can open and create projects, repositories, pull requests, work items and pipeline runs, manage your tokens and SSH keys, and show your settings and billing.

## What it does
- Works in its own Chrome window with its own saved login. You do the login, the code and the card yourself.
- Projects and teams: list, create, rename, change visibility.
- Repositories and pull requests: list, create, rename, open, comment, approve, complete, abandon.
- Boards: work items (create, comment, change state), boards, backlogs, sprints, queries.
- Pipelines: list, run, view a run, cancel; environments, library, releases, artifacts, test plans, wiki, dashboards.
- Access: personal access tokens, SSH keys, authorizations, people in the organization.
- Risky acts wait for your OK. Delete (organization, project, repository), create organization, billing setup and the new-pipeline wizard stop before the last click: you finish them.
- Talks plain English: `ad-azur-webs ask "show pulls my-repo"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A Microsoft account and an Azure DevOps organization that you made yourself.

## Quick start
1. Log in by hand, once. A Chrome window opens on Azure DevOps. Sign in there (you type the password and the code or passkey yourself):
`C:\zz\ad-azur-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\ad-azur-webs.exe setup --yes`
3. Put `orgz_name_main` and `proj_name_main` in `aa-conf-main.json`.
4. See what a job would do (nothing is sent yet):
`C:\zz\ad-azur-webs.exe run wi-list`
5. Do it for real:
`C:\zz\ad-azur-webs.exe run wi-list --live`
The login stays in the app's own browser profile, so later runs need no login until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (captcha, code, MFA).
- It never bypasses a captcha or MFA, and never types a card number, token or private key.
- It has not been checked against the live Azure DevOps site yet. Run `ad-azur-webs map` first; it lists anything that does not match. `ad-azur-webs jobs` shows which jobs are proven.
- It has no sign-up job and refuses mass actions. Whether the terms allow program-driven use of the web pages is unchecked: read them first.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See `LICENSE`.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
