# How to use cj-cjob-webs

Commands below use `C:\zz\cj-cjob-webs.exe`. Use your own path.

## First run
1. Make your cron-job.org account in your normal browser. The app does not create accounts and does not accept the terms or the email check for you.
2. Run: `C:\zz\cj-cjob-webs.exe login`
3. A Chrome window opens on cron-job.org. Sign in there, then the 2-step code if you use one. Do not use `--head`: it hides the window. If the site shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\cj-cjob-webs.exe setup`, read the risk note, then run `C:\zz\cj-cjob-webs.exe setup --yes`.
6. Put one cron job you own in `aa-conf-main.json` as `cjob_main_name` (the title shown in the console). The checks below use it.

## Check the site still matches
1. Run: `C:\zz\cj-cjob-webs.exe map`
2. Run: `C:\zz\cj-cjob-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\cj-cjob-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real console. Run `C:\zz\cj-cjob-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\cj-cjob-webs.exe verify job-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Your cron jobs | `cj-cjob-webs run job-list --live` |
| One cron job | `cj-cjob-webs run job-view --title my-job --live` |
| Run history | `cj-cjob-webs run job-history --title my-job --live` |
| Next run times | `cj-cjob-webs run job-next --title my-job --live` |
| Folders, status pages | `cj-cjob-webs run folder-list --live` · `stat-list` |
| Notification settings | `cj-cjob-webs run noti-view --live` |
| Your API key names | `cj-cjob-webs run key-list --live` |

## Create a cron job
1. Preview: `C:\zz\cj-cjob-webs.exe run job-create --title ping --url https://example.com/ping --opt "Every 5 minutes"`
2. Do it: add `--live --force`. Call only addresses you own.
3. Look at it: `C:\zz\cj-cjob-webs.exe run job-view --title ping --live`

## Change a cron job
1. Run it once now: `run job-run --title ping --live --force`
2. Switch on: `run job-enable --title ping --live --force` · off: `run job-disable --title ping --live`
3. New address: `run job-edit-url --title ping --url https://example.com/new --live --force`
4. New schedule: `run job-edit-time --title ping --opt "Every hour" --live --force`
5. Rename: `run job-rename --title ping --text ping-two --live`
6. Copy: `run job-clone --title ping --live --force` · move to a folder: `run job-folder --title ping --opt Work --live`

## Folders, status pages, settings
1. New folder: `run folder-create --title Work --live`
2. New status page (public): `run stat-create --title status --live --force`
3. Failure emails: `run noti-fail-on --live` · `noti-fail-off --live`
4. Time zone: `run tz-set --opt Europe/Berlin --live`

## Do a risky act
Create, run now, switch on, change address or schedule, copy, status page: add `--force`.
1. Preview: `C:\zz\cj-cjob-webs.exe run job-run --title ping`
2. Do it: `C:\zz\cj-cjob-webs.exe run job-run --title ping --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `job-drop` | Check the title, click the delete button |
| `folder-drop`, `stat-drop` | Check the name, click the delete button |
| `acct-drop` | Type your password, click the last button |
| `key-create`, `key-drop` | Name the key, click create or revoke, copy the key yourself |
| `sustain-open` | Pick an amount and pay (optional) |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Save each login under its own name: `printf 'name\nPASS\n' | cj-cjob-webs secret --acct other`, then `cj-cjob-webs secret list`. Add `--acct other` to any command.

## Run a routine
1. List: `C:\zz\cj-cjob-webs.exe jobs`
2. Plan: `C:\zz\cj-cjob-webs.exe plan daily-check`
3. Approve: `C:\zz\cj-cjob-webs.exe approve all`
4. Run: `C:\zz\cj-cjob-webs.exe flow run daily-check --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\cj-cjob-webs.exe alive --live` looks at cron-job.org and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the cron-job.org account by hand (terms and email check are yours).
2. `login`, then `setup --yes`.
3. Fill `cjob_main_name`.
4. Run `map` and `snap` on the real console. Send the files in `<data>/acct/main/stat/` back for real-page checks.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Try the risky jobs one by one on a scratch cron job that calls an address you own.
7. Turn on the hub jobs `cj-watc` and `cj-doct` (chain `cj-aday`) when you want them.

## Other tools
| Task | Command |
|---|---|
| Status | `cj-cjob-webs status` |
| Pause everything | `cj-cjob-webs pause` (then `cj-cjob-webs resume`) |
| Support folder | `cj-cjob-webs report` |
| Backup | `cj-cjob-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no login on file | Only for the optional form-fill jobs: run `cj-cjob-webs secret`. |
| no consent on file | Run `cj-cjob-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `cj-cjob-webs map`, then `gaps`, then fix `labl_over`. |
| bad usage | The names must match the screen; run `cj-cjob-webs help`. |
| stopped by cron-job.org (check page, captcha, 2-step) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
