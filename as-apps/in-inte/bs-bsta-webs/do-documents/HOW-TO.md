# How to use bs-bsta-webs

Commands below use `C:\zz\bs-bsta-webs.exe`. Use your own path.

## First run
1. Make your Better Stack account in your normal browser (email, Google or GitHub). The app does not create accounts and does not accept the terms or the email check for you. The free plan needs no card.
2. Run: `C:\zz\bs-bsta-webs.exe login`
3. A Chrome window opens on the Better Stack sign-in page. Sign in there, then any code you use. Do not use `--head`: it hides the window. If Better Stack shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile. There is no password to save.
5. Run: `C:\zz\bs-bsta-webs.exe setup`, read the risk note, then run `C:\zz\bs-bsta-webs.exe setup --yes`.
Only watch websites and servers you own and run. Better Stack's Terms of Use bar monitoring systems you do not own.

## Check the site still matches
1. Run: `C:\zz\bs-bsta-webs.exe map` (read-only, it opens your own dashboard pages one by one; run it rarely)
2. Run: `C:\zz\bs-bsta-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\bs-bsta-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real dashboard. Run `C:\zz\bs-bsta-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\bs-bsta-webs.exe verify monitor-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Your monitors | `bs-bsta-webs run monitor-list --live` |
| One monitor | `bs-bsta-webs run monitor-view --title my-site --live` |
| Its status and response time | `bs-bsta-webs run monitor-info --title my-site --live` |
| Its availability, response times, settings | `monitor-uptime` · `monitor-checks` · `monitor-config` (each with `--title my-site`) |
| Your heartbeats | `bs-bsta-webs run heartbeat-list --live` · `heartbeat-view --title my-job` |
| Incidents | `bs-bsta-webs run incident-list --live` · `incident-view --title name` |
| Maintenance windows | `bs-bsta-webs run maint-list --live` |
| Status pages | `bs-bsta-webs run status-list --live` · `status-view --title my-page` |
| Who is on call, escalation | `bs-bsta-webs run oncall-view --live` · `escalation-list` · `escalation-view --title name` |
| Telemetry sources and dashboards (names only) | `bs-bsta-webs run source-list --live` · `source-view --title name` · `dash-list` |
| Plan, usage, invoices | `bs-bsta-webs run plan-view --live` · `usage-view` · `invoice-list` · `billing-view` |
| Who is in your team | `bs-bsta-webs run member-list --live` |
| Your API token names | `bs-bsta-webs run token-list --live` |
| Teams you belong to | `bs-bsta-webs run team-list --live` |

## Keep the bill small
The free plan has 10 monitors and heartbeats together and 1 status page. Every extra monitor, heartbeat, status page or responder seat can cost money, so create jobs are class G.
1. Look first: `C:\zz\bs-bsta-webs.exe run usage-view --live` and `plan-view`
2. Create only what you need, one at a time, with a preview first (leave out `--live`).

## Monitors, heartbeats and incidents
1. Watch a site you own: `run monitor-create --opt https://example.com --live --force`
2. Pause a monitor (no checks, no alerts): `run monitor-pause --title my-site --live --force`. Unpause: `run monitor-resume --title my-site --live`.
3. A heartbeat for a cron job: `run heartbeat-create --title nightly-backup --opt "1 day" --live --force`. Pause: `heartbeat-pause --live --force`. Unpause: `heartbeat-resume --live`. The ping address is never read or shown by the app: copy it yourself in the browser.
4. Plan quiet time: `run maint-create --title db-upgrade --live --force`. End it early: `run maint-end --title db-upgrade --live --force`.
5. An incident: `run incident-ack --title name --live --force` (the on-call calls stop) · `run incident-resolve --title name --live --force`.
6. A status page: `run status-create --title my-page --live --force`. Add or remove a resource: `status-comp-add --title my-page --opt my-site --live --force` · `status-comp-drop`.
7. People: `run member-invite --to friend@example.com --opt Viewer --live --force` · `member-drop --to friend@example.com --live --force`.
8. Change the team name: `run team-rename --title "My Team" --live`
The app never reads log lines, source tokens, heartbeat ping addresses or API token values.

## Do a risky act
Create, pause, maintenance, acknowledge, resolve, status page resources, invites, team create: add `--force`.
1. Preview: `C:\zz\bs-bsta-webs.exe run monitor-create --opt https://example.com`
2. Do it: `C:\zz\bs-bsta-webs.exe run monitor-create --opt https://example.com --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `monitor-drop`, `heartbeat-drop`, `status-drop`, `team-drop` | Check the name, click the delete button |
| `status-report` | Write the report, click send (your subscribers get it) |
| `token-create` | Set it, click create, copy the token yourself (it shows once) |
| `token-drop` | Read the warning (tools using the token stop), click the last button |
| `plan-upgrade`, `payment-open`, `bill-pay` | Choose the plan, enter the card, click the last button |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Never use this to get free quota again. Better Stack signs in without a password in this app, so `secret` is normally not needed.

## Run a routine
1. List: `C:\zz\bs-bsta-webs.exe jobs`
2. Plan: `C:\zz\bs-bsta-webs.exe plan daily-check`
3. Approve: `C:\zz\bs-bsta-webs.exe approve all`
4. Run: `C:\zz\bs-bsta-webs.exe flow run daily-check --live`
Routines in the config: `daily-check` (monitors, heartbeats, incidents) and `cost-guard` (plan, usage, billing, invoices). It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\bs-bsta-webs.exe alive --live` looks at Better Stack and tells you if you must sign in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the Better Stack account by hand (terms and email check are yours).
2. `login`, then `setup --yes`.
3. Run `map` and `snap` on the real dashboard (for example `snap /` then the pages `map` found). Send the files in `<data>/acct/main/stat/` back for real-page checks. Tell us the real dashboard address (the app guesses `uptime.betterstack.com`).
4. Try each read job once with `--live`, then `verify <job> live`.
5. Check the create dialogs on throw-away items: `monitor-create` then pause it, `heartbeat-create` then `heartbeat-drop` (you click the last button).
6. Try the other risky jobs one by one.
7. Turn on the hub jobs `bs-watc` and `bs-doct` (chain `bs-aday`) when you want them.

## Other tools
| Task | Command |
|---|---|
| Status | `bs-bsta-webs status` |
| Pause everything | `bs-bsta-webs pause` (then `bs-bsta-webs resume`) |
| Support folder | `bs-bsta-webs report` |
| Backup | `bs-bsta-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no consent on file | Run `bs-bsta-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `bs-bsta-webs map`, then `gaps`, then fix `labl_over`. |
| a save shows no proof text | Better Stack may refuse (bad value, plan limit). Look at the window. |
| bad usage | The names must match the screen; run `bs-bsta-webs help`. |
| stopped by Better Stack (check page, captcha, 2-step) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
