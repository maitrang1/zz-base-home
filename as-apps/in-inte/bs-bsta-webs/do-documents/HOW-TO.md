# How to use bs-bsta-webs

Commands below use `C:\zz\bs-bsta-webs.exe`. Use your own path.

## First run
1. Make your Better Stack account in your normal browser (GitHub, Google or an email link). The app does not create accounts and does not accept the terms or the email check for you. The free plan needs no card.
2. Run: `C:\zz\bs-bsta-webs.exe login`
3. A Chrome window opens on Better Stack. Sign in there with GitHub, Google or email, then any code you use. Do not use `--head`: it hides the window. If Better Stack shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile. There is no password to save.
5. Run: `C:\zz\bs-bsta-webs.exe setup`, read the risk note, then run `C:\zz\bs-bsta-webs.exe setup --yes`.

## Check the site still matches
1. Run: `C:\zz\bs-bsta-webs.exe map` (read-only, it opens your own dashboard pages one by one; run it rarely)
2. Run: `C:\zz\bs-bsta-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\bs-bsta-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real dashboard. Run `C:\zz\bs-bsta-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\bs-bsta-webs.exe verify db-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Your databases | `bs-bsta-webs run db-list --live` |
| One database | `bs-bsta-webs run db-view --title my-db --live` |
| Its address, group, location | `bs-bsta-webs run db-info --title my-db --live` |
| Its usage | `bs-bsta-webs run db-usage --title my-db --live` |
| Its settings and IP rules | `bs-bsta-webs run db-config --title my-db --live` · `allow-view` |
| Deleted databases you can bring back | `bs-bsta-webs run db-deleted --live` |
| Your groups and locations | `bs-bsta-webs run group-list --live` · `group-places --title my-group` · `location-list` |
| Plan, usage, overages, invoices | `bs-bsta-webs run plan-view --live` · `usage-view` · `overage-view` · `invoice-list` · `billing-view` |
| Who is in your organization | `bs-bsta-webs run member-list --live` |
| Your API token names | `bs-bsta-webs run token-list --live` |
| Organizations you belong to | `bs-bsta-webs run org-list --live` |

## Keep the bill small
Overages are off by default. Keep them off.
1. Look: `C:\zz\bs-bsta-webs.exe run overage-view --live`
2. Turn off: `C:\zz\bs-bsta-webs.exe run overage-off --live`
3. Turn on (spend more than the plan): `run overage-on --live --force`. Preview first without `--live`.

## Databases and groups
1. Make an empty database: `run db-create --title my-new-db --live --force` (optional `--opt my-group`).
2. Copy a database: `run db-fork --title my-db --opt my-copy --live --force`
3. Stop accidental deletes: `run db-protect-on --title my-db --live` (off: `db-protect-off --live --force`).
4. Only let one IP in: `run allow-set --title my-db --opt 203.0.113.7 --live --force`. A wrong IP locks your own apps out. Clear: `run allow-clear --title my-db --live --force`.
5. Bring a deleted database back (paid plans, within 5 days): `run db-restore --title my-db --live --force`
6. A group: `run group-create --title my-group --opt ams --live --force`. Add a place: `run group-loc-add --title my-group --opt iad --live --force`. Remove: `group-loc-drop`.
7. Update a group to the latest Better Stack: `run group-update --title my-group --live --force`
8. People: `run member-invite --to friend@example.com --opt Viewer --live --force` · `member-drop --to friend@example.com --live --force`.
9. Change the organization name: `run org-rename --title "My Team" --live`
The app never reads, types or copies table rows.

## Do a risky act
Create, fork, protection off, IP rules, restore, groups, locations, invites, overages on: add `--force`.
1. Preview: `C:\zz\bs-bsta-webs.exe run db-create --title my-new-db`
2. Do it: `C:\zz\bs-bsta-webs.exe run db-create --title my-new-db --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `db-drop`, `group-drop`, `org-drop` | Check the name, click the delete button (a group delete also deletes its databases) |
| `db-token-make`, `group-token-make`, `token-create` | Set it, click create, copy the token yourself (it shows once) |
| `db-token-reset`, `group-token-reset`, `token-drop` | Read the warning (apps using old tokens stop), click the last button |
| `group-transfer` | Pick the other organization, click the last button |
| `plan-upgrade`, `payment-open`, `bill-pay` | Choose the plan, enter the card, click the last button |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Never use this to get free quota again. Better Stack signs in without a password, so `secret` is normally not needed.

## Run a routine
1. List: `C:\zz\bs-bsta-webs.exe jobs`
2. Plan: `C:\zz\bs-bsta-webs.exe plan cost-guard`
3. Approve: `C:\zz\bs-bsta-webs.exe approve all`
4. Run: `C:\zz\bs-bsta-webs.exe flow run cost-guard --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\bs-bsta-webs.exe alive --live` looks at Better Stack and tells you if you must sign in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the Better Stack account by hand (terms and email check are yours).
2. `login`, then `setup --yes`.
3. Run `map` and `snap` on the real dashboard (for example `snap /` then the pages `map` found). Send the files in `<data>/acct/main/stat/` back for real-page checks.
4. Try each read job once with `--live`, then `verify <job> live`.
5. Check the create-database dialog on a throw-away database: `db-create` then `db-drop` (you click the last button).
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
