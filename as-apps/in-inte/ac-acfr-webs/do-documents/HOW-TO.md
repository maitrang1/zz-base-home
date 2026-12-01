# How to use ac-acfr-webs

Commands below use `C:\zz\ac-acfr-webs.exe`. Use your own path.

## First run
1. Make your AWS account in your normal browser. The app does not create accounts and does not accept the terms, email check, phone check or card for you.
2. Run: `C:\zz\ac-acfr-webs.exe login`
3. A Chrome window opens on the AWS sign-in page. Sign in there: root user or IAM user, then the MFA code. Do not use `--head`: it hides the window. If AWS shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\ac-acfr-webs.exe setup`, read the risk note, then run `C:\zz\ac-acfr-webs.exe setup --yes`.
6. Put one name you own in `aa-conf-main.json` as `svce_main_name` (an event bus, rule or schedule as shown in the console). The checks below use it.
7. Pick your region once: `C:\zz\ac-acfr-webs.exe run region-pick --opt us-east-1 --live`. The console remembers it.

## Check the site still matches
1. Run: `C:\zz\ac-acfr-webs.exe map`
2. Run: `C:\zz\ac-acfr-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\ac-acfr-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real console. Run `C:\zz\ac-acfr-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself.

## Read your stuff
| Want | Command |
|---|---|
| Event buses | `ac-acfr-webs run bus-list --live` · `bus-view --title default` |
| Rules | `ac-acfr-webs run rule-list --live` · `rule-view --title my-rule` · `rule-targets` · `rule-metrics` |
| Schedules | `ac-acfr-webs run sched-list --live` · `sched-view --title my-schedule` · `sgrp-list` |
| Pipes | `ac-acfr-webs run pipe-list --live` · `pipe-view --title my-pipe` |
| Archives and replays | `ac-acfr-webs run arch-list --live` · `repl-list` · `arch-view --title my-archive` |
| Other lists | `apid-list` · `conn-list` · `endp-list` · `regs-list` · `part-list` · `log-list` · `metric-view` |
| Free tier, bills, cost | `ac-acfr-webs run usage-view --live` · `billing-view` · `cost-view` · `budget-list` · `invoice-list` |
| Who has access | `ac-acfr-webs run user-list --live` · `role-list` · `key-list` |

## Turn things on or off
These change what runs and what you pay, so they need `--force`.
1. Preview: `C:\zz\ac-acfr-webs.exe run rule-disable --title my-rule`
2. Do it: `C:\zz\ac-acfr-webs.exe run rule-disable --title my-rule --live --force`
3. Back on: `run rule-enable --title my-rule --live --force`
4. Schedules: `run sched-disable --title my-schedule --live --force` · `sched-enable`
5. Pipes: `run pipe-stop --title my-pipe --live --force` · `pipe-start`
6. Stop a replay: `run repl-cancel --title my-replay --live --force`

## Make a bus or send a test event
1. A custom event bus costs nothing: `run bus-create --title my-bus --live`
2. Send one test event (matching rules run for real): `run bus-send --opt my.app --desc order.created --text "{\"id\":1}" --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `rule-create`, `sched-create`, `pipe-create` | Pick pattern or time, target, role, click create |
| `arch-create` | Check bus and days (storage costs money), click create |
| `repl-start` | Set the time window, click start (targets run again) |
| `bus-drop`, `rule-drop`, `sched-drop`, `pipe-drop`, `arch-drop` | Check the name, click the delete button |
| `key-create`, `key-drop` | Confirm, copy the key yourself |
| `plan-upgrade`, `payment-open`, `bill-pay` | Pick the plan, enter the card, click the last button |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Save each login under its own name: `printf 'name\nPASS\n' | ac-acfr-webs secret --acct other`, then `ac-acfr-webs secret list`. Add `--acct other` to any command.

## Run a routine
1. List: `C:\zz\ac-acfr-webs.exe jobs`
2. Plan: `C:\zz\ac-acfr-webs.exe plan cost-guard`
3. Approve: `C:\zz\ac-acfr-webs.exe approve all`
4. Run: `C:\zz\ac-acfr-webs.exe flow run cost-guard --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\ac-acfr-webs.exe alive --live` looks at the console and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the AWS account by hand (terms, email, phone and card are yours).
2. `login`, then `setup --yes`.
3. Fill `svce_main_name`, pick the region.
4. Run `map` and `snap` on the real console. Send the files in `<data>/acct/main/stat/` back for real-page checks.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Try the risky jobs one by one on a scratch bus or rule.
7. Turn on the hub jobs `ac-watc` and `ac-doct` (chain `ac-aday`) when you want them.

## Other tools
| Task | Command |
|---|---|
| Status | `ac-acfr-webs status` |
| Pause everything | `ac-acfr-webs pause` (then `ac-acfr-webs resume`) |
| Support folder | `ac-acfr-webs report` |
| Backup | `ac-acfr-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no login on file | Only for the optional form-fill jobs: run `ac-acfr-webs secret`. |
| no consent on file | Run `ac-acfr-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `ac-acfr-webs map`, then `gaps`, then fix `labl_over`. |
| bad usage | The names must match the screen; run `ac-acfr-webs help`. |
| stopped by AWS (check page, captcha, MFA) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
