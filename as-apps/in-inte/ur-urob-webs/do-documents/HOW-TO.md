# How to use ur-urob-webs

Commands below use `C:\zz\ur-urob-webs.exe`. Use your own path.

## First run
1. Make your UptimeRobot account in your normal browser. The app does not create accounts and does not accept the terms or the email check for you. The free plan needs no card.
2. Run: `C:\zz\ur-urob-webs.exe login`
3. A Chrome window opens on UptimeRobot. Sign in there with email, Google or Apple, then any code you use. Do not use `--head`: it hides the window. If UptimeRobot shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile. There is no password to save.
5. Run: `C:\zz\ur-urob-webs.exe setup`, read the risk note, then run `C:\zz\ur-urob-webs.exe setup --yes`.

## Check the site still matches
1. Run: `C:\zz\ur-urob-webs.exe map` (read-only, it opens your own dashboard pages one by one; run it rarely)
2. Run: `C:\zz\ur-urob-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\ur-urob-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real dashboard. Run `C:\zz\ur-urob-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\ur-urob-webs.exe verify monitor-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Your monitors | `ur-urob-webs run monitor-list --live` |
| One monitor | `ur-urob-webs run monitor-view --title my-site --live` |
| Its type, address, interval | `ur-urob-webs run monitor-info --title my-site --live` |
| Its uptime and response time | `ur-urob-webs run monitor-uptime --title my-site --live` |
| Its up and down events | `ur-urob-webs run monitor-events --title my-site --live` |
| What went down lately | `ur-urob-webs run incident-list --live` |
| Status pages | `ur-urob-webs run statuspage-list --live` · `statuspage-view --title my-page` |
| Maintenance windows | `ur-urob-webs run maint-list --live` |
| Alert contacts | `ur-urob-webs run integ-list --live` |
| Plan, usage, invoices | `ur-urob-webs run plan-view --live` · `usage-view` · `invoice-list` · `billing-view` |
| Who is on your team | `ur-urob-webs run team-list --live` |
| Your API key names | `ur-urob-webs run apikey-list --live` |

## Add and tune monitors
1. A website: `run monitor-create --title my-site --url https://example.com --live --force` (optional `--opt 5` = check every 5 minutes).
2. A word on a page: `run monitor-keyword --title my-site-word --url https://example.com --text Welcome --live --force`
3. A server: `run monitor-ping --title my-server --url 203.0.113.7 --live --force`
4. A port: `run monitor-port --title my-db-port --url 203.0.113.7 --text 5432 --live --force`
5. A cron job: `run monitor-beat --title nightly-backup --live --force`. The page shows the address your job must call.
6. Rename: `run monitor-rename --title my-site --opt shop --live`. Interval: `run monitor-interval --title shop --opt 5 --live`.
7. Pause (alerts stop): `run monitor-pause --title shop --live --force`. Start again: `run monitor-resume --title shop --live`.
Only watch sites you own or may probe. Free plans have a monitor limit: check `usage-view`.

## Alerts, status pages, maintenance
1. Add an email that gets alerts: `run integ-email-add --to ops@example.com --live --force`. The owner of that address confirms it by link.
2. Add a webhook: `run integ-hook-add --title my-hook --url https://hooks.example.com/x --live --force`. Alert text goes to that address: use your own.
3. Test it: `run integ-test --title my-hook --live`.
4. A status page: `run statuspage-create --title my-status --live --force`. Check what it shows before you share the link.
5. A maintenance window (alerts pause): `run maint-create --title deploy --date 2026-12-25 --time 03:00 --opt 60 --live --force`.
6. Change your name or time zone: `run profile-rename --title "My Name" --live` · `run timezone-set --opt Europe/London --live`.
7. Team: `run team-invite --to friend@example.com --opt Read --live --force` · `team-drop --to friend@example.com --live --force`.

## Do a risky act
Create, pause, integrations, status pages, maintenance, invites: add `--force`.
1. Preview: `C:\zz\ur-urob-webs.exe run monitor-create --title my-site --url https://example.com`
2. Do it: `C:\zz\ur-urob-webs.exe run monitor-create --title my-site --url https://example.com --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `monitor-drop`, `statuspage-drop`, `maint-drop`, `integ-drop`, `account-drop` | Check the name, click the delete button |
| `apikey-create` | Name it, click create, copy the key yourself (it shows once) |
| `apikey-drop` | Read the warning (tools using the key stop), click the last button |
| `plan-upgrade`, `payment-open`, `bill-pay` | Choose the plan, enter the card, click the last button |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Never use this to get free quota again. UptimeRobot signs in without a stored password, so `secret` is normally not needed.

## Run a routine
1. List: `C:\zz\ur-urob-webs.exe jobs`
2. Plan: `C:\zz\ur-urob-webs.exe plan daily-check`
3. Approve: `C:\zz\ur-urob-webs.exe approve all`
4. Run: `C:\zz\ur-urob-webs.exe flow run daily-check --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\ur-urob-webs.exe alive --live` looks at UptimeRobot and tells you if you must sign in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the UptimeRobot account by hand (terms and email check are yours).
2. `login`, then `setup --yes`.
3. Run `map` and `snap` on the real dashboard (for example `snap /` then the pages `map` found). Send the files in `<data>/acct/main/stat/` back for real-page checks.
4. Try each read job once with `--live`, then `verify <job> live`.
5. Check the new-monitor form on a throw-away monitor: `monitor-create` then `monitor-drop` (you click the last button).
6. Try the other risky jobs one by one.
7. Add the hub steps `ur-watc` (login watch) and `ur-doct` (page check) to a hub chain when you want them. They are ready in the hub scripts and off until you add them.

## Other tools
| Task | Command |
|---|---|
| Status | `ur-urob-webs status` |
| Pause everything | `ur-urob-webs pause` (then `ur-urob-webs resume`) |
| Support folder | `ur-urob-webs report` |
| Backup | `ur-urob-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no consent on file | Run `ur-urob-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `ur-urob-webs map`, then `gaps`, then fix `labl_over`. |
| a save shows no proof text | UptimeRobot may refuse (bad value, plan limit). Look at the window. |
| bad usage | The names must match the screen; run `ur-urob-webs help`. |
| stopped by UptimeRobot (check page, captcha, 2-step) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
