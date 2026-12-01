# How to use ne-neon-webs

Commands below use `C:\zz\ne-neon-webs.exe`. Use your own path.

## First run
1. Make your Neon account in your normal browser (GitHub, Google, email or passkey). The app does not create accounts and does not accept the terms, email check or card for you.
2. Run: `C:\zz\ne-neon-webs.exe login`
3. A Chrome window opens on Neon. Sign in there: your way of sign-in, then the 2-step code if you use one. Do not use `--head`: it hides the window. If Neon shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\ne-neon-webs.exe setup`, read the risk note, then run `C:\zz\ne-neon-webs.exe setup --yes`.
6. Put one project you own in `aa-conf-main.json` as `svce_main_name` (the name shown on the console). The checks below use it.

## Check the site still matches
1. Run: `C:\zz\ne-neon-webs.exe map`
2. Run: `C:\zz\ne-neon-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\ne-neon-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real console. Run `C:\zz\ne-neon-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\ne-neon-webs.exe verify project-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Your projects | `ne-neon-webs run project-list --live` |
| One project | `ne-neon-webs run project-view --title my-proj --live` |
| Its branches | `ne-neon-webs run branch-list --title my-proj --live` |
| Its databases and roles | `ne-neon-webs run database-list --title my-proj --live` · `role-list` |
| Computes, backups, monitoring | `ne-neon-webs run compute-view --title my-proj --live` · `backup-view` · `monitor-view` |
| Tables, networking, sharing | `ne-neon-webs run table-view --title my-proj --live` · `network-view` · `share-view` |
| Open the SQL Editor (you type) | `ne-neon-webs run sql-open --title my-proj --live` |
| Usage and bills | `ne-neon-webs run usage-view --live` · `billing-view` · `invoice-list` |
| Who is in the organization | `ne-neon-webs run member-list --live` |
| Your API key names | `ne-neon-webs run key-list --live` |

## Make a project, branch or database
Free plan: 100 projects, 10 branches per project. The console picks the region and Postgres version.
1. Preview: `C:\zz\ne-neon-webs.exe run project-create --title my-proj`
2. Do it: add `--live --force`.
3. Branch: `run branch-create --title my-proj --opt dev --live --force`
4. Database: `run database-create --title my-proj --opt shop --live --force`
5. People: `run member-invite --to friend@example.com --opt Editor --live --force` · `member-drop --to friend@example.com --live --force`.
6. Change the organization name: `run org-rename --title "My Team" --live`

## Do a risky act
Project, branch and database create, invites: add `--force`.
1. Preview: `C:\zz\ne-neon-webs.exe run branch-create --title my-proj --opt dev`
2. Do it: `C:\zz\ne-neon-webs.exe run branch-create --title my-proj --opt dev --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `project-drop`, `branch-drop`, `database-drop`, `role-drop` | Check the name, click the delete button |
| `branch-reset`, `branch-restore` | Check the branch and the time, click the last button |
| `role-create`, `role-reset` | Click the last button, then copy the password: it shows once |
| `compute-edit`, `ipallow-add` | Pick the values, save |
| `conn-open` | Copy the connection string yourself |
| `key-create`, `key-drop` | Name the key, click create or revoke, copy the key yourself |
| `plan-upgrade`, `payment-open`, `bill-pay` | Pick the plan, enter the card, click the last button |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Never use this to get free quota again. Save each login under its own name: `printf 'name\nPASS\n' | ne-neon-webs secret --acct other`, then `ne-neon-webs secret list`. Add `--acct other` to any command.

## Run a routine
1. List: `C:\zz\ne-neon-webs.exe jobs`
2. Plan: `C:\zz\ne-neon-webs.exe plan cost-guard`
3. Approve: `C:\zz\ne-neon-webs.exe approve all`
4. Run: `C:\zz\ne-neon-webs.exe flow run cost-guard --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\ne-neon-webs.exe alive --live` looks at Neon and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the Neon account by hand (terms, email check, card are yours).
2. `login`, then `setup --yes`.
3. Fill `svce_main_name`.
4. Run `map` and `snap` on the real console. Send the files in `<data>/acct/main/stat/` back for real-page checks.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Try `project-create` and `branch-create` on a throw-away project, then the other risky jobs one by one.

## Other tools
| Task | Command |
|---|---|
| Status | `ne-neon-webs status` |
| Pause everything | `ne-neon-webs pause` (then `ne-neon-webs resume`) |
| Support folder | `ne-neon-webs report` |
| Backup | `ne-neon-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no login on file | Only for the optional form-fill jobs: run `ne-neon-webs secret`. |
| no consent on file | Run `ne-neon-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `ne-neon-webs map`, then `gaps`, then fix `labl_over`. |
| create shows no proof text | Neon may refuse (free plan limit, name taken). Look at the window. |
| bad usage | The names must match the screen; run `ne-neon-webs help`. |
| stopped by Neon (check page, captcha, 2-step) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
