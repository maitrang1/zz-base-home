# How to use gc-ggcr-webs

Commands below use `C:\zz\gc-ggcr-webs.exe`. Use your own path.

## First run
1. Make your Google account and a Google Cloud project in your normal browser. The app does not create accounts and does not accept the terms, card or phone check for you.
2. Run: `C:\zz\gc-ggcr-webs.exe login`
3. A Chrome window opens on Google. Sign in there: password, then the 2-step code or passkey. Do not use `--head`: it hides the window. If Google says "This browser or app may not be secure", the app stops: it never works around that block (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\gc-ggcr-webs.exe setup`, read the risk note, then run `C:\zz\gc-ggcr-webs.exe setup --yes`.
6. Put your project ID in `aa-conf-main.json` as `proj_main_name` (for example `my-project-123`) and one Cloud Run service you own as `svce_main_name`. The checks below use them.

## Check the site still matches
1. Run: `C:\zz\gc-ggcr-webs.exe map`
2. Run: `C:\zz\gc-ggcr-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\gc-ggcr-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. Run `C:\zz\gc-ggcr-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\gc-ggcr-webs.exe verify svc-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Your services | `gc-ggcr-webs run svc-list --live` |
| One service | `gc-ggcr-webs run svc-view --title my-svc --live` |
| Logs, charts, revisions | `gc-ggcr-webs run svc-logs --title my-svc --live` · `svc-metrics` · `svc-revs` |
| Your jobs and their runs | `gc-ggcr-webs run job-list --live` · `job-execs --title my-job` |
| Cost report | `gc-ggcr-webs run usage-view --live` |
| Free credits, invoices | `gc-ggcr-webs run credits-view --live` · `invoice-list` |
| Quotas | `gc-ggcr-webs run quota-find --text "cloud run" --live` |
| Who has access | `gc-ggcr-webs run iam-list --live` |

## Deploy a service
1. Preview: `C:\zz\gc-ggcr-webs.exe run svc-deploy --title hello --text us-docker.pkg.dev/cloudrun/container/hello --opt us-central1`
2. Do it: add `--live --force`. The service stays private: nobody outside can call it.
3. Look at it: `C:\zz\gc-ggcr-webs.exe run svc-view --title hello --live`
4. New image later: `C:\zz\gc-ggcr-webs.exe run svc-revise --title hello --text <new image URL> --live --force`
5. Cap the cost: `C:\zz\gc-ggcr-webs.exe run svc-scale --title hello --price 3 --live --force` (most instances).
6. Open it to the whole internet (risky): `C:\zz\gc-ggcr-webs.exe run svc-public --title hello --live --force`. Close it again: `svc-private --live`.

## Jobs and domains
1. Create a job: `run job-create --title nightly --text <image URL> --live --force` (it does not run yet).
2. Run it once (can cost money): `run job-run --title nightly --live --force`, see the runs with `job-execs`.
3. Map a domain you own: `run domain-map --title hello --opt app.example.com --live --force`. You set the DNS records yourself.

## Budgets
1. Make a budget: `C:\zz\gc-ggcr-webs.exe run budget-create --title guard --price 5 --live`
2. Add an alert level: `run budget-alert --title guard --price 80 --live`

## Do a risky act
Deploy, new revision, traffic, max instances, public access, roles, domains, job run, budget delete: add `--force`.
1. Preview: `C:\zz\gc-ggcr-webs.exe run svc-traffic --title hello`
2. Do it: `C:\zz\gc-ggcr-webs.exe run svc-traffic --title hello --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `svc-drop` | Check the name, click the delete button |
| `job-drop` | Check the name, click the delete button |
| `sa-drop` | Check the account, click delete |
| `project-drop` | Check the project ID, click shut down |
| `plan-upgrade`, `payment-open`, `bill-pay` | Enter the card, click activate or pay |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Never use this to get free credits again. Save each login under its own name: `printf 'name\nPASS\n' | gc-ggcr-webs secret --acct other`, then `gc-ggcr-webs secret list`. Add `--acct other` to any command.

## Run a routine
1. List: `C:\zz\gc-ggcr-webs.exe jobs`
2. Plan: `C:\zz\gc-ggcr-webs.exe plan cost-guard`
3. Approve: `C:\zz\gc-ggcr-webs.exe approve all`
4. Run: `C:\zz\gc-ggcr-webs.exe flow run cost-guard --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\gc-ggcr-webs.exe alive --live` looks at Google Cloud and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the Google account and the project by hand (terms, country, card, phone check are yours).
2. `login`, then `setup --yes`.
3. Fill `proj_main_name` and `svce_main_name`.
4. Run `map` and `snap` on the real console. Send the files in `<data>/acct/main/stat/` back for real-page checks.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Try the risky jobs one by one on a scratch project.
7. Turn on the hub jobs `gc-watc` and `gc-doct` (chain `gc-aday`) when you want them.

## Other tools
| Task | Command |
|---|---|
| Status | `gc-ggcr-webs status` |
| Pause everything | `gc-ggcr-webs pause` (then `gc-ggcr-webs resume`) |
| Support folder | `gc-ggcr-webs report` |
| Backup | `gc-ggcr-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no login on file | Only for the optional form-fill jobs: run `gc-ggcr-webs secret`. |
| no consent on file | Run `gc-ggcr-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `gc-ggcr-webs map`, then `gaps`, then fix `labl_over`. |
| bad usage | The names must match the screen; the project ID has only letters, digits, dots, dashes; run `gc-ggcr-webs help`. |
| stopped by Google: "not secure" | Log in by hand in the app's window (`login`). If Google still refuses, stop: do not try tricks. |
| stopped by Google (captcha, 2-step) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
