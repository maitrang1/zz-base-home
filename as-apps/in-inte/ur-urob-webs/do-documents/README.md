# ur-urob-webs: UptimeRobot helper

`ur-urob-webs` does the clicking in the UptimeRobot dashboard for you, at a human pace, in your own browser. You make your UptimeRobot account and sign in by hand once. Then it can add and pause monitors, read uptime and incidents, run status pages and maintenance windows, set up alert contacts, and show your plan and invoices.

## What it does
- Works in its own Chrome window with its own saved login. You do the sign-in (email, Google or Apple), the codes and the card yourself.
- Monitors: list, open, add (website, keyword, ping, port, heartbeat), rename, change the check interval, pause, resume, uptime, events.
- Incidents: see what went down, when and for how long.
- Status pages and maintenance windows: list, open, create.
- Alert contacts: list, add an email or a webhook, send a test alert.
- Money: plan, monitor usage, invoices. Plan upgrade, card and pay stop before the last click: you finish them.
- Access: team members, API key names. Every API key create or revoke stops before the last click.
- Risky acts wait for your OK. Deletes, keys, plan upgrade, card and pay stop before the last click: you finish them.
- Talks plain English: `ur-urob-webs ask "show monitors"`.

## You need
- Windows, Linux or macOS.
- Google Chrome or Edge.
- An UptimeRobot account that you made yourself (the free plan needs no card).

## Quick start
1. Sign in by hand, once. A Chrome window opens on UptimeRobot. Sign in there (you do the sign-in and any code yourself):
`C:\zz\ur-urob-webs.exe login`
2. Turn on real runs once, after you read the risk note:
`C:\zz\ur-urob-webs.exe setup --yes`
3. See what a job would do (nothing is sent yet):
`C:\zz\ur-urob-webs.exe run monitor-list`
4. Do it for real:
`C:\zz\ur-urob-webs.exe run monitor-list --live`
The login stays in the app's own browser profile, so later runs need no sign-in until the session ends.

## Key behavior
- Default is a preview. Add `--live` to act. Add `--force` too for risky acts.
- It stops and tells you when it needs you (check page, captcha, 2-step, email code).
- It never bypasses a captcha, 2-step or check page, and never types a card number or API key.
- It has not been checked against the live dashboard yet: every button name and page path is a guess. Run `ur-urob-webs map` first; it lists anything that does not match. `ur-urob-webs jobs` shows which jobs are proven.
- The UptimeRobot terms may not allow automated use of the dashboard. People also report that the free plan is for personal, non-commercial use only: check that your use fits. You accept the risk at `setup --yes`. The app makes no new accounts and refuses mass actions.

## License
PolyForm Noncommercial 1.0.0 (see LICENSE): free for personal use, paid for commercial use.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
