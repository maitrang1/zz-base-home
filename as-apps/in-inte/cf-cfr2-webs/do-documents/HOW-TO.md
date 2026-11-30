# How to use cf-cfr2-webs

Commands below use `C:\zz\cf-cfr2-webs.exe`. Use your own path.

## First run
1. Make your Cloudflare account in your normal browser (email, Google or Apple sign-in). The app does not create accounts and does not accept the terms, email check or card for you.
2. Run: `C:\zz\cf-cfr2-webs.exe login`
3. A Chrome window opens on Cloudflare. Sign in there: your way of sign-in, then the 2-step code if you use one. Do not use `--head`: it hides the window. If Cloudflare shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\cf-cfr2-webs.exe setup`, read the risk note, then run `C:\zz\cf-cfr2-webs.exe setup --yes`.
6. Put one Worker you own in `aa-conf-main.json` as `svce_main_name` (the name shown on the dashboard). The checks below use it.

## Check the site still matches
1. Run: `C:\zz\cf-cfr2-webs.exe map`
2. Run: `C:\zz\cf-cfr2-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\cf-cfr2-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real dashboard. Run `C:\zz\cf-cfr2-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\cf-cfr2-webs.exe verify worker-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Your Workers | `cf-cfr2-webs run worker-list --live` |
| One Worker | `cf-cfr2-webs run worker-view --title my-worker --live` |
| Its cron triggers | `cf-cfr2-webs run cron-list --title my-worker --live` |
| Logs, charts, deploys, variables section | `cf-cfr2-webs run worker-logs --title my-worker --live` · `worker-metrics` · `worker-deploys` · `worker-vars` |
| Storage | `cf-cfr2-webs run kv-list --live` · `d1-list` · `r2-list` · `queue-list` |
| Usage and bills | `cf-cfr2-webs run usage-view --live` · `billing-view` · `invoice-list` |
| Who is in the account | `cf-cfr2-webs run member-list --live` |
| Your API token names | `cf-cfr2-webs run token-list --live` |

## Add or remove a cron trigger
A cron trigger runs your Worker on a schedule. The expression has 5 fields: minute hour day month weekday (UTC). Free accounts have 5 triggers in all.
1. Preview: `C:\zz\cf-cfr2-webs.exe run cron-add --title my-worker --opt "*/5 * * * *"`
2. Do it: add `--live --force`.
3. Look at it: `C:\zz\cf-cfr2-webs.exe run cron-list --title my-worker --live`
4. Turn logs on to see each run: `run logs-on --title my-worker --live`, then `run worker-logs --title my-worker --live`
5. Remove it: `run cron-drop --title my-worker --opt "*/5 * * * *" --live --force`
There is no "run now" job: the dashboard has no known button for it.

## Workers and domains
1. Make a Hello World Worker (public address): `run worker-create --title hello --live --force`
2. Roll back to the last version: `run worker-rollback --title hello --live --force`
3. Add a domain that is already on your account: `run domain-add --title hello --opt app.example.com --live --force`. Remove it: `run domain-drop --title hello --opt app.example.com --live --force`.
4. People: `run member-invite --to friend@example.com --opt Administrator --live --force` · `member-drop --to friend@example.com`.
5. Change the account name: `run account-rename --title "My Team" --live`

## Do a risky act
Worker create, rollback, cron add or remove, domains, invites: add `--force`.
1. Preview: `C:\zz\cf-cfr2-webs.exe run worker-rollback --title hello`
2. Do it: `C:\zz\cf-cfr2-webs.exe run worker-rollback --title hello --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `worker-drop` | Check the name, click the delete button |
| `d1-drop` | Check the name, click the delete button |
| `token-create`, `token-drop` | Name the token, pick its rights, click create or delete, copy the token yourself |
| `plan-upgrade`, `payment-open`, `bill-pay` | Pick the plan, enter the card, click the last button |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Never use this to get free quota again. Save each login under its own name: `printf 'name\nPASS\n' | cf-cfr2-webs secret --acct other`, then `cf-cfr2-webs secret list`. Add `--acct other` to any command.

## Run a routine
1. List: `C:\zz\cf-cfr2-webs.exe jobs`
2. Plan: `C:\zz\cf-cfr2-webs.exe plan cost-guard`
3. Approve: `C:\zz\cf-cfr2-webs.exe approve all`
4. Run: `C:\zz\cf-cfr2-webs.exe flow run cost-guard --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\cf-cfr2-webs.exe alive --live` looks at Cloudflare and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the Cloudflare account by hand (terms, email check, card are yours).
2. `login`, then `setup --yes`.
3. Fill `svce_main_name`.
4. Run `map` and `snap` on the real dashboard. Send the files in `<data>/acct/main/stat/` back for real-page checks.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Try `cron-add` and `cron-drop` on a throw-away Worker, then the other risky jobs one by one.
7. Turn on the hub jobs `cf-watc` and `cf-doct` (chain `cf-aday`) when you want them.

## Other tools
| Task | Command |
|---|---|
| Status | `cf-cfr2-webs status` |
| Pause everything | `cf-cfr2-webs pause` (then `cf-cfr2-webs resume`) |
| Support folder | `cf-cfr2-webs report` |
| Backup | `cf-cfr2-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no login on file | Only for the optional form-fill jobs: run `cf-cfr2-webs secret`. |
| no consent on file | Run `cf-cfr2-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `cf-cfr2-webs map`, then `gaps`, then fix `labl_over`. |
| cron add shows no proof text | Cloudflare may refuse (limit of 5 on Free, bad expression). Look at the window. |
| bad usage | The names must match the screen; run `cf-cfr2-webs help`. |
| stopped by Cloudflare (check page, captcha, 2-step) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
