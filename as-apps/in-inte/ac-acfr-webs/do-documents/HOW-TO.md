# How to use ac-acfr-webs

Commands below use `C:\zz\ac-acfr-webs.exe`. Use your own path.

## First run
1. Make your AWS account in your normal browser. The app does not create accounts and does not accept the terms, email check, phone check or card for you.
2. Run: `C:\zz\ac-acfr-webs.exe login`
3. A Chrome window opens on the AWS sign-in page. Sign in there: root user or IAM user, then the MFA code. Do not use `--head`: it hides the window. If AWS shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\ac-acfr-webs.exe setup`, read the risk note, then run `C:\zz\ac-acfr-webs.exe setup --yes`.
6. Put one name you own in `aa-conf-main.json` as `svce_main_name` (a distribution name as shown in the console). The checks below use it.
7. Pick your region once (CloudFront is global; certificates and logs use a region): `C:\zz\ac-acfr-webs.exe run region-pick --opt us-east-1 --live`. The console remembers it.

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
| Distributions | `ac-acfr-webs run dist-list --live` · `dist-view --title my-site` · `dist-origins` · `dist-behav` · `dist-errors` · `dist-logs` (each with `--title`) |
| Cache clears | `ac-acfr-webs run inva-list --title my-site --live` |
| Origin access | `ac-acfr-webs run oac-list --live` |
| Policies | `cach-list` · `oreq-list` · `resp-list` · `cdpo-list` |
| Functions and keys | `func-list` · `func-view --title my-func` · `kvst-list` · `pubk-list` · `keyg-list` · `vpco-list` |
| Reports | `mont-view` · `repo-cach` · `repo-popu` · `repo-usag` · `repo-view` |
| Linked services | `cert-list` · `waf-list` · `log-list` · `metric-view` |
| Plan, free tier, bills, cost | `ac-acfr-webs run plan-view --live` · `usage-view` · `billing-view` · `cost-view` · `budget-list` · `invoice-list` |
| Who has access | `ac-acfr-webs run user-list --live` · `role-list` · `key-list` |

## Turn a distribution on or off
This changes who is served and what you pay, so it needs `--force`.
1. Preview: `C:\zz\ac-acfr-webs.exe run dist-disable --title my-site`
2. Do it: `C:\zz\ac-acfr-webs.exe run dist-disable --title my-site --live --force`
3. Back on: `run dist-enable --title my-site --live --force`

## Clear cached files
Paths past your free monthly count cost money, so this needs `--force`.
1. Preview: `C:\zz\ac-acfr-webs.exe run inva-create --title my-site --text "/img/*"`
2. Do it: `C:\zz\ac-acfr-webs.exe run inva-create --title my-site --text "/img/*" --live --force`

## Make an origin access setting
It is free and changes nothing until you attach it to an origin: `run oac-create --title my-oac --live`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `dist-create` | Pick origin, behaviors, certificate, click create |
| `dist-drop`, `oac-drop` | Check the name, click the delete button |
| `plan-change` | Pick the flat-rate plan, click the last button |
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
6. Try the risky jobs one by one on a scratch distribution.
7. Ask for hub jobs (login watch and doctor) after your first live run: none are set up yet.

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
