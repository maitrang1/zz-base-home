# How to use bb-bbb2-webs

Commands below use `C:\zz\bb-bbb2-webs.exe`. Use your own path.

## First run
1. Make your Backblaze account in your normal browser (email and password). The app does not create accounts and does not accept the terms or the email check for you. The first 10 GB are free and no card is needed.
2. Run: `C:\zz\bb-bbb2-webs.exe login`
3. A Chrome window opens on Backblaze. Sign in there, then the 2-step code if you use one. Do not use `--head`: it hides the window. If Backblaze shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\bb-bbb2-webs.exe setup`, read the risk note, then run `C:\zz\bb-bbb2-webs.exe setup --yes`.
6. Put one bucket you own in `aa-conf-main.json` as `svce_main_name` (the name shown on the Buckets page). The checks below use it.

## Check the site still matches
1. Run: `C:\zz\bb-bbb2-webs.exe map`
2. Run: `C:\zz\bb-bbb2-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\bb-bbb2-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real console. Run `C:\zz\bb-bbb2-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\bb-bbb2-webs.exe verify bucket-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Your buckets | `bb-bbb2-webs run bucket-list --live` |
| One bucket | `bb-bbb2-webs run bucket-view --title my-bucket --live` |
| Its settings, lock, CORS, snapshots | `bb-bbb2-webs run bucket-info --title my-bucket --live` · `bucket-lock` · `bucket-cors` · `bucket-snaps` |
| Its lifecycle rules | `bb-bbb2-webs run lifecycle-view --title my-bucket --live` |
| Its files | `bb-bbb2-webs run file-list --title my-bucket --live` |
| Usage and bills | `bb-bbb2-webs run usage-view --live` · `billing-view` · `invoice-list` · `caps-view` |
| Who is in your groups | `bb-bbb2-webs run member-list --live` |
| Your application key names | `bb-bbb2-webs run key-list --live` |
| Event and replication rules | `bb-bbb2-webs run event-list --live` · `repl-list` |

## Keep the bill small
A cap stops spending for the day. Set one first.
1. Preview: `C:\zz\bb-bbb2-webs.exe run caps-set --title Storage --opt 2`
2. Do it: add `--live --force`. `--title` is `Storage`, `Download`, `Class B` or `Class C`; `--opt` is dollars a day.
3. Look at it: `C:\zz\bb-bbb2-webs.exe run caps-view --live`

## Buckets and files
1. Make a private bucket: `run bucket-create --title my-new-bucket --live --force`
2. Make it public (anyone with a file link can read): `run bucket-public --title my-new-bucket --live --force`. Back to private: `run bucket-private --title my-new-bucket --live`.
3. Encrypt new files: `run encrypt-on --title my-new-bucket --live` (off: `encrypt-off`).
4. Hide old file versions after 30 days: `run lifecycle-set --title my-new-bucket --opt 30 --live --force`. Keep everything again: `run lifecycle-clear --title my-new-bucket --live --force`.
5. A folder: `run folder-add --title my-new-bucket --opt photos --live`. Delete it with its files: `run folder-drop --title my-new-bucket --opt photos --live --force`.
6. A file: `run file-info --title my-new-bucket --opt a.txt --live` · `run file-link --title my-new-bucket --opt a.txt --live --force`.
7. People: `run member-invite --to friend@example.com --opt Billing --live --force` · `member-drop --to friend@example.com --live --force`.
8. Change your name on the account: `run account-rename --title "My Team" --live`
The app never uploads or downloads files.

## Do a risky act
Bucket create, public, lifecycle, folder delete, share link, caps, invites: add `--force`.
1. Preview: `C:\zz\bb-bbb2-webs.exe run bucket-public --title my-bucket`
2. Do it: `C:\zz\bb-bbb2-webs.exe run bucket-public --title my-bucket --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `bucket-drop` | Check the name, click the delete button |
| `file-drop` | Check the file, click the delete button |
| `key-create`, `key-drop` | Name the key, pick its rights, click create or delete, copy the key yourself (it shows once) |
| `billing-start`, `payment-open`, `bill-pay` | Enter the card, click the last button |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Never use this to get free storage again. Save each login under its own name: `printf 'name\nPASS\n' | bb-bbb2-webs secret --acct other`, then `bb-bbb2-webs secret list`. Add `--acct other` to any command.

## Run a routine
1. List: `C:\zz\bb-bbb2-webs.exe jobs`
2. Plan: `C:\zz\bb-bbb2-webs.exe plan cost-guard`
3. Approve: `C:\zz\bb-bbb2-webs.exe approve all`
4. Run: `C:\zz\bb-bbb2-webs.exe flow run cost-guard --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\bb-bbb2-webs.exe alive --live` looks at Backblaze and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the Backblaze account by hand (terms and email check are yours).
2. `login`, then `setup --yes`.
3. Fill `svce_main_name`.
4. Run `map` and `snap` on the real console. Send the files in `<data>/acct/main/stat/` back for real-page checks.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Set a cap with `caps-set`. Try `bucket-create` and `bucket-drop` on a throw-away bucket, then the other risky jobs one by one.
7. Turn on the hub jobs `bb-watc` and `bb-doct` (chain `bb-aday`) when you want them.

## Other tools
| Task | Command |
|---|---|
| Status | `bb-bbb2-webs status` |
| Pause everything | `bb-bbb2-webs pause` (then `bb-bbb2-webs resume`) |
| Support folder | `bb-bbb2-webs report` |
| Backup | `bb-bbb2-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no login on file | Only for the optional form-fill jobs: run `bb-bbb2-webs secret`. |
| no consent on file | Run `bb-bbb2-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `bb-bbb2-webs map`, then `gaps`, then fix `labl_over`. |
| lifecycle or caps show no proof text | Backblaze may refuse (bad value). Look at the window. |
| bad usage | The names must match the screen; run `bb-bbb2-webs help`. |
| stopped by Backblaze (check page, captcha, 2-step) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
