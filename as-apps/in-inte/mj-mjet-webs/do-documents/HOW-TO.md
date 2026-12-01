# How to use mj-mjet-webs

Commands below use `C:\zz\mj-mjet-webs.exe`. Use your own path.

## First run
1. Make your Mailjet account in your normal browser. The app does not create accounts and does not accept the terms or the email check for you.
2. Run: `C:\zz\mj-mjet-webs.exe login`
3. A Chrome window opens on Mailjet. Sign in there, then the 2-step code if you use one. Do not use `--head`: it hides the window. If the site shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\mj-mjet-webs.exe setup`, read the risk note, then run `C:\zz\mj-mjet-webs.exe setup --yes`.
6. Put the title of one campaign you own in `aa-conf-main.json` as `mjet_main_name`. The checks below use it.

## Check the site still matches
1. Run: `C:\zz\mj-mjet-webs.exe map`
2. Run: `C:\zz\mj-mjet-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\mj-mjet-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real console. Run `C:\zz\mj-mjet-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\mj-mjet-webs.exe verify camp-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Your campaigns | `mj-mjet-webs run camp-list --live` |
| One campaign | `mj-mjet-webs run camp-view --title news --live` |
| Opens and clicks | `mj-mjet-webs run camp-stat --title news --live` |
| Contact lists | `mj-mjet-webs run list-list --live` |
| One contact | `mj-mjet-webs run contact-find --to ann@example.com --live` |
| Templates | `mj-mjet-webs run tmpl-list --live` |
| Account statistics | `mj-mjet-webs run stat-view --live` |
| Message activity | `mj-mjet-webs run msg-list --live` |
| Senders, domains | `mj-mjet-webs run sender-list --live` · `domain-list` |
| Webhooks, users | `mj-mjet-webs run hook-list --live` · `user-list` |
| Plan, usage, billing | `mj-mjet-webs run plan-view --live` · `usage-view` · `bill-view` |
| API key names | `mj-mjet-webs run key-list --live` |

## Make a draft campaign
1. Preview: `C:\zz\mj-mjet-webs.exe run camp-create --title news`
2. Do it: add `--live`. It only makes a draft. It never sends.
3. Look at it: `C:\zz\mj-mjet-webs.exe run camp-view --title news --live`
4. Copy: `run camp-clone --title news --live` · rename: `run camp-rename --title news --text news-two --live`
5. Mail a test to yourself: `run camp-test --title news --live --force`

## Lists and contacts
Only add people who agreed to get your mail. One contact per command.
1. New list: `run list-create --title Friends --live`
2. Add one contact: `run contact-add --to ann@example.com --title Friends --live --force`
3. Unsubscribe one contact: `run contact-unsub --to ann@example.com --live --force`
4. New property: `run prop-add --title city --live`

## Senders, domains, webhooks, users
1. Add a sender you own: `run sender-add --to me@mydomain.com --live --force` (Mailjet emails you a link: you click it)
2. Add a domain you own: `run domain-add --title mydomain.com --live --force` (you set the DNS records at your host)
3. Re-check DNS: `run domain-check --title mydomain.com --live`
4. Add a webhook you own: `run hook-add --url https://mysite.com/hook --opt Bounce --live --force`
5. Invite a person: `run user-invite --to ann@example.com --live --force`

## Settings
1. Quota alert email: `run noti-quota-on --live` · `noti-quota-off --live`
2. Time zone: `run tz-set --opt Europe/Paris --live`

## Do a risky act
Add contact, unsubscribe, test mail, add sender, domain, webhook, invite: add `--force`.
1. Preview: `C:\zz\mj-mjet-webs.exe run camp-test --title news`
2. Do it: `C:\zz\mj-mjet-webs.exe run camp-test --title news --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `camp-send` | Check the list and the mail, click Send |
| `camp-schedule` | Pick the time, click the last button |
| `camp-drop`, `tmpl-drop`, `list-drop`, `contact-drop` | Check the name, click the delete button |
| `sender-drop`, `domain-drop`, `hook-drop` | Check the name, click the delete button |
| `contact-import` | Choose the file, confirm every consent step |
| `key-create`, `key-reset` | Name the key or confirm the reset, copy the secret yourself |
| `upgrade-open` | Pick a plan and pay |
| `acct-drop` | Type your password, click the last button |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Save each login under its own name: `printf 'name\nPASS\n' | mj-mjet-webs secret --acct other`, then `mj-mjet-webs secret list`. Add `--acct other` to any command.

## Run a routine
1. List: `C:\zz\mj-mjet-webs.exe jobs`
2. Plan: `C:\zz\mj-mjet-webs.exe plan daily-check`
3. Approve: `C:\zz\mj-mjet-webs.exe approve all`
4. Run: `C:\zz\mj-mjet-webs.exe flow run daily-check --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\mj-mjet-webs.exe alive --live` looks at Mailjet and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the Mailjet account by hand (terms and email check are yours).
2. `login`, then `setup --yes`.
3. Fill `mjet_main_name`.
4. Run `map` and `snap` on the real console. Send the files in `<data>/acct/main/stat/` back for real-page checks.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Try the risky jobs one by one on a scratch list or campaign, with addresses you own.
7. Turn on the hub jobs `mj-watc` and `mj-doct` (chain `mj-aday`) when you want them.

## Other tools
| Task | Command |
|---|---|
| Status | `mj-mjet-webs status` |
| Pause everything | `mj-mjet-webs pause` (then `mj-mjet-webs resume`) |
| Support folder | `mj-mjet-webs report` |
| Backup | `mj-mjet-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no login on file | Only for the optional form-fill jobs: run `mj-mjet-webs secret`. |
| no consent on file | Run `mj-mjet-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `mj-mjet-webs map`, then `gaps`, then fix `labl_over`. |
| bad usage | The names must match the screen; run `mj-mjet-webs help`. |
| stopped by Mailjet (check page, captcha, 2-step, suspended) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
