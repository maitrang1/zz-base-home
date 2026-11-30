# How to use rd-rend-webs

Commands below use `C:\zz\rd-rend-webs.exe`. Use your own path.

## First run
1. Make your Render account in your normal browser (email, or GitHub, GitLab, Google sign-in). The app does not create accounts and does not accept the terms, email check or card for you.
2. Run: `C:\zz\rd-rend-webs.exe login`
3. A Chrome window opens on Render. Sign in there: your way of sign-in, then the 2-step code if you use one. Do not use `--head`: it hides the window. If Render shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\rd-rend-webs.exe setup`, read the risk note, then run `C:\zz\rd-rend-webs.exe setup --yes`.
6. Put one service you own in `aa-conf-main.json` as `svce_main_name` (the name shown on the dashboard). The checks below use it.

## Check the site still matches
1. Run: `C:\zz\rd-rend-webs.exe map`
2. Run: `C:\zz\rd-rend-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\rd-rend-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real dashboard. Run `C:\zz\rd-rend-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\rd-rend-webs.exe verify svc-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Your services | `rd-rend-webs run svc-list --live` |
| One service | `rd-rend-webs run svc-view --title my-svc --live` |
| Logs, charts, deploys, environment names | `rd-rend-webs run svc-logs --title my-svc --live` · `svc-metrics` · `svc-events` · `svc-env-list` |
| Cron jobs | `rd-rend-webs run cron-list --live` |
| Databases | `rd-rend-webs run db-list --live` · `db-view --title my-db` · `kv-list` |
| Usage and bills | `rd-rend-webs run usage-view --live` · `billing-view` · `invoice-list` |
| Who is in the workspace | `rd-rend-webs run member-list --live` |
| Your API key names | `rd-rend-webs run key-list --live` |

## Deploy a service
1. Preview: `C:\zz\rd-rend-webs.exe run svc-deploy --title hello --text https://github.com/you/your-repo --opt frankfurt`
2. Do it: add `--live --force`. It picks the Free card only. A paid plan is your click.
3. Look at it: `C:\zz\rd-rend-webs.exe run svc-view --title hello --live`
4. Deploy the latest commit again: `run svc-redeploy --title hello --live --force` · with a fresh build: `svc-rebuild` · restart only: `svc-restart`
5. Turn Git-push deploys on or off: `run svc-auto-on --title hello --live --force` · `svc-auto-off --live`
6. Pause it (stops the bill and the site): `run svc-suspend --title hello --live --force` · back: `svc-resume`
7. Set the number of instances (sets the cost): `run svc-scale --title hello --price 2 --live --force`

## Cron jobs, databases, domains
1. Run a cron job once (can cost money): `run cron-run --title nightly --live --force`
2. Add a domain you own: `run domain-add --title hello --opt app.example.com --live --force`. You set the DNS records yourself. Remove it: `run domain-drop --title hello --opt app.example.com --live --force`.
3. People: `run member-invite --to friend@example.com --opt Developer --live --force` · `member-drop --to friend@example.com`.

## Do a risky act
Deploy, redeploy, restart, suspend, resume, instances, auto-deploy on, cron run, domains, invites: add `--force`.
1. Preview: `C:\zz\rd-rend-webs.exe run svc-restart --title hello`
2. Do it: `C:\zz\rd-rend-webs.exe run svc-restart --title hello --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `svc-drop` | Check the name, click the delete button |
| `db-drop` | Check the name, click the delete button |
| `project-drop` | Check the project name, click delete |
| `key-create`, `key-drop` | Name the key, click create or revoke, copy the key yourself |
| `plan-upgrade`, `payment-open`, `bill-pay` | Pick the plan, enter the card, click the last button |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Never use this to get free hours again. Save each login under its own name: `printf 'name\nPASS\n' | rd-rend-webs secret --acct other`, then `rd-rend-webs secret list`. Add `--acct other` to any command.

## Run a routine
1. List: `C:\zz\rd-rend-webs.exe jobs`
2. Plan: `C:\zz\rd-rend-webs.exe plan cost-guard`
3. Approve: `C:\zz\rd-rend-webs.exe approve all`
4. Run: `C:\zz\rd-rend-webs.exe flow run cost-guard --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\rd-rend-webs.exe alive --live` looks at Render and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the Render account by hand (terms, email check, card are yours).
2. `login`, then `setup --yes`.
3. Fill `svce_main_name`.
4. Run `map` and `snap` on the real dashboard. Send the files in `<data>/acct/main/stat/` back for real-page checks.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Try the risky jobs one by one on a scratch service.
7. Turn on the hub jobs `rd-watc` and `rd-doct` (chain `rd-aday`) when you want them.

## Other tools
| Task | Command |
|---|---|
| Status | `rd-rend-webs status` |
| Pause everything | `rd-rend-webs pause` (then `rd-rend-webs resume`) |
| Support folder | `rd-rend-webs report` |
| Backup | `rd-rend-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no login on file | Only for the optional form-fill jobs: run `rd-rend-webs secret`. |
| no consent on file | Run `rd-rend-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `rd-rend-webs map`, then `gaps`, then fix `labl_over`. |
| bad usage | The names must match the screen; run `rd-rend-webs help`. |
| stopped by Render (check page, captcha, 2-step) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
