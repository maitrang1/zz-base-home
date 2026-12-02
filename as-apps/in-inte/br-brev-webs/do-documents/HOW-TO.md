# How to use br-brev-webs

Commands below use `C:\zz\br-brev-webs.exe`. Use your own path.

## First run
1. Make your Brevo account in your normal browser. The app does not create accounts and does not accept the terms, the email check or the account validation for you.
2. Run: `C:\zz\br-brev-webs.exe login`
3. A Chrome window opens on Brevo. Sign in there, then the 2-step code if you use one. Do not use `--head`: it hides the window. If the site shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\br-brev-webs.exe setup`, read the risk note, then run `C:\zz\br-brev-webs.exe setup --yes`.
6. Put one campaign you own in `aa-conf-main.json` as `brev_main_name` (the name shown in the console). The checks below use it.

## Check the site still matches
1. Run: `C:\zz\br-brev-webs.exe map`
2. Run: `C:\zz\br-brev-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\br-brev-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real console. Run `C:\zz\br-brev-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\br-brev-webs.exe verify camp-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Your campaigns | `br-brev-webs run camp-list --live` |
| One campaign | `br-brev-webs run camp-view --title my-news --live` |
| Campaign report | `br-brev-webs run camp-stat --title my-news --live` |
| Contacts | `br-brev-webs run cont-list --live` · find one: `run cont-find --to name@example.com --live` |
| Lists, segments | `br-brev-webs run list-list --live` · `segm-list` |
| Automations | `br-brev-webs run auto-list --live` |
| Mail log | `br-brev-webs run trx-log --live` · one address: `run trx-find --to name@example.com --live` |
| Senders, domains | `br-brev-webs run sndr-list --live` · `doma-list` |
| Plan and invoices | `br-brev-webs run plan-view --live` · `invo-list` |
| Your API key names | `br-brev-webs run key-list --live` |

## Contacts and lists
1. Add one contact who agreed to hear from you: `run cont-add --to name@example.com --live`
2. Add one into a list: `run cont-list-add --to name@example.com --opt Newsletter --live`
3. Blocklist: `run cont-block --to name@example.com --live` · take off (needs OK): `run cont-unblock --to name@example.com --live --force`
4. New list: `run list-create --title Friends --live` · rename: `run list-rename --title Friends --text Family --live`
The app adds one address per run and never reads a file.

## Campaigns and automations
1. Draft (never sent): `run camp-draft --title my-news --text "Hello subject" --live`
2. Rename: `run camp-rename --title my-news --text my-news-2 --live` · copy: `run camp-clone --title my-news --live`
3. Switch a workflow on (mails by itself, needs OK): `run auto-on --title welcome --live --force` · off: `run auto-off --title welcome --live`

## Senders, domains, webhooks, team
Needs OK (`--live --force`): `run sndr-add --title "My Shop" --to me@example.com` · `run doma-add --url example.com` · `run hook-add --url https://example.com/hook` · `run team-invite --to friend@example.com`. Use only addresses and domains you own.

## Settings
1. Email when a campaign is sent: `run noti-camp-on --live` · `noti-camp-off --live`
2. Time zone: `run tz-set --opt Europe/Berlin --live`

## Do a risky act
Switch on a workflow, unblock, add a sender, domain, webhook or user: add `--force`.
1. Preview: `C:\zz\br-brev-webs.exe run auto-on --title welcome`
2. Do it: `C:\zz\br-brev-webs.exe run auto-on --title welcome --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `camp-send` | Check the list, the subject and the time, then click send or schedule |
| `camp-drop`, `list-drop`, `auto-drop`, `cont-drop` | Check the name, click the delete button |
| `sndr-drop`, `doma-drop`, `hook-drop`, `team-drop` | Check the name, click the delete button |
| `cont-import` | Pick the file, map the columns, confirm your contacts agreed |
| `acct-drop` | Confirm and click the last button |
| `key-create`, `key-drop` | Name the key, click create or delete, copy the key yourself |
| `plan-upgrade` | Pick a plan, enter the card and pay |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Save each login under its own name: `printf 'name\nPASS\n' | br-brev-webs secret --acct other`, then `br-brev-webs secret list`. Add `--acct other` to any command.

## Run a routine
1. List: `C:\zz\br-brev-webs.exe jobs`
2. Plan: `C:\zz\br-brev-webs.exe plan daily-check`
3. Approve: `C:\zz\br-brev-webs.exe approve all`
4. Run: `C:\zz\br-brev-webs.exe flow run daily-check --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\br-brev-webs.exe alive --live` looks at Brevo and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the Brevo account by hand (terms, email check and account validation are yours).
2. `login`, then `setup --yes`.
3. Fill `brev_main_name`.
4. Run `map` and `snap` on the real console. Send the files in `<data>/acct/main/stat/` back for real-page checks. If the login page is at `/` and not `/login`, set `path_over` `p_logi` to `/`.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Try the risky jobs one by one on a scratch list, campaign or workflow that reaches only you.
7. Turn on the hub jobs `br-watc` and `br-doct` (chain `br-aday`) when you want them.

## Other tools
| Task | Command |
|---|---|
| Status | `br-brev-webs status` |
| Pause everything | `br-brev-webs pause` (then `br-brev-webs resume`) |
| Support folder | `br-brev-webs report` |
| Backup | `br-brev-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no login on file | Only for the optional form-fill jobs: run `br-brev-webs secret`. |
| no consent on file | Run `br-brev-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `br-brev-webs map`, then `gaps`, then fix `labl_over`. |
| bad usage | The names must match the screen; run `br-brev-webs help`. |
| stopped by Brevo (check page, captcha, 2-step, account validation) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
