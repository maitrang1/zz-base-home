# bs-bsta-webs: Better Stack helper

`bs-bsta-webs` does the clicking in the Better Stack dashboard for you, at a human pace, in your own browser. You make your Better Stack account and sign in by hand once. Then it can create and pause monitors and heartbeats, plan maintenance, acknowledge or resolve incidents, run status pages, show who is on call, and read usage and invoices.

## What it does
- Works in its own Chrome window with its own saved login. You do the sign-in, the codes and the card yourself.
- Monitors: list, open, create, pause, unpause, status, availability, response times, configuration.
- Heartbeats: list, open, create, pause, unpause.
- Maintenance and incidents: list, schedule, end, open, acknowledge, resolve.
- Status pages: list, open, create, add or remove a resource. A status report to your subscribers stops before the send button: you finish it.
- On-call and telemetry: who is on call, escalation policies, source and dashboard names (never log lines or tokens).
- Money: plan, usage, invoices. Plan upgrade, card and pay stop before the last click: you finish them.
- Access: team members, API token names. Every token create or revoke stops before the last click.
- Risky acts wait for your OK. Deletes, tokens, plan upgrade, card and pay stop before the last click: you finish them.
- Talks plain English: `bs-bsta-webs ask "show monitors"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- A Better Stack account that you made yourself (free plan, no card to sign up).
- Websites and servers that you own and run: Better Stack's Terms of Use bar monitoring systems you do not own.

## Quick start
1. Sign in by hand, once. A Chrome window opens on Better Stack. Sign in there (you do the sign-in and any code yourself):
`C:\zz\bs-bsta-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\bs-bsta-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\bs-bsta-webs.exe run monitor-list`
4. Do it for real:
`C:\zz\bs-bsta-webs.exe run monitor-list --live`
The login stays in the app's own browser profile, so later runs need no sign-in until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, 2-step, email code).
- It never bypasses a captcha, 2-step or check page, never types a card number or token, and never reads log lines, source tokens or heartbeat ping addresses.
- It has not been checked against the live dashboard yet: every button name and page path is a guess, and the dashboard address is a guess too. Run `bs-bsta-webs map` first; it lists anything that does not match. `bs-bsta-webs jobs` shows which jobs are proven.
- Better Stack's Terms of Use bar monitoring systems you do not own, actions that hurt the stability of the service, and unsolicited mass messages. They do not mention automated access, but a program-driven browser may still be limited. You accept that risk at `setup --yes`. The app makes no new accounts, copies no data and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
