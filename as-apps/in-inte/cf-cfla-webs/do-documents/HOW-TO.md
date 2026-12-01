# How to use cf-cfla-webs

Commands below use `C:\zz\cf-cfla-webs.exe`. Use your own path.

## First run
1. Make your Cloudflare account in your normal browser (email, Google or Apple sign-in). R2 asks for a card on file, even for the free tier. The app does not create accounts and does not accept the terms, email check or card for you.
2. Run: `C:\zz\cf-cfla-webs.exe login`
3. A Chrome window opens on Cloudflare. Sign in there: your way of sign-in, then the 2-step code if you use one. Do not use `--head`: it hides the window. If Cloudflare shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\cf-cfla-webs.exe setup`, read the risk note, then run `C:\zz\cf-cfla-webs.exe setup --yes`.
6. Put one throw-away bucket you own in `aa-conf-main.json` as `svce_main_name` (the name shown on the dashboard). The checks below use it.

## Check the site still matches
1. Run: `C:\zz\cf-cfla-webs.exe map`
2. Run: `C:\zz\cf-cfla-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\cf-cfla-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real dashboard. Run `C:\zz\cf-cfla-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\cf-cfla-webs.exe verify bucket-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| R2 overview and usage | `cf-cfla-webs run r2-overview --live` |
| Your buckets | `cf-cfla-webs run bucket-list --live` |
| One bucket | `cf-cfla-webs run bucket-view --title my-bucket --live` |
| Objects, storage and operations, settings | `cf-cfla-webs run bucket-objects --title my-bucket --live` · `bucket-metrics` · `bucket-settings` |
| Find objects by name start | `cf-cfla-webs run object-find --title my-bucket --text photos/ --live` |
| Domains, CORS, rules, notifications, lock | `cf-cfla-webs run domain-list --title my-bucket --live` · `cors-view` · `life-view` · `notif-view` · `lock-view` |
| Usage and bills | `cf-cfla-webs run usage-view --live` · `billing-view` · `invoice-list` |
| Free-tier limits and prices | `cf-cfla-webs run pricing-open --live` |
| Who is in the account | `cf-cfla-webs run member-list --live` |
| Your R2 API token names | `cf-cfla-webs run r2tok-list --live` |

## Make a bucket and upload a file
Free tier: 10 GB a month, 1 million write and 10 million read operations. Past that R2 charges.
1. Preview: `C:\zz\cf-cfla-webs.exe run bucket-create --title my-bucket`
2. Do it: add `--live --force`. Bucket names use lowercase letters, digits and dashes.
3. Upload one file: `C:\zz\cf-cfla-webs.exe run object-upload --title my-bucket --photo "C:\files\report.pdf" --live --force`
4. Look at it: `C:\zz\cf-cfla-webs.exe run bucket-objects --title my-bucket --live`
5. Change the account name: `run account-rename --title "My Team" --live`

## Public access and domains
A public bucket can be read by anyone with the link.
1. Turn the public r2.dev address off (it types `disallow` for you): `run pubdev-off --title my-bucket --live --force`
2. Turning it on is yours (`pubdev-on` opens the box, you type `allow`).
3. Disconnect a domain: `run domain-drop --title my-bucket --opt files.example.com --live --force`. Connecting one is yours (`domain-add`).
4. People: `run member-invite --to friend@example.com --opt Administrator --live --force` · `member-drop --to friend@example.com`.

## Do a risky act
Bucket create, upload, public access off, domain disconnect, invites: add `--force`.
1. Preview: `C:\zz\cf-cfla-webs.exe run pubdev-off --title my-bucket`
2. Do it: `C:\zz\cf-cfla-webs.exe run pubdev-off --title my-bucket --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `object-drop` (`--title bucket --opt object`) | Check the name, click delete |
| `bucket-empty`, `bucket-drop` | Check the bucket, click the last button. Deleted objects do not come back. Empty first, then delete. |
| `pubdev-on` | Read the warning, type `allow` and confirm |
| `domain-add` | Check the domain, click connect |
| `cors-edit`, `life-add` | Write the rule yourself and save. A lifecycle rule can delete objects by itself. |
| `r2tok-create`, `r2tok-drop` | Name the token, pick its rights, click create or delete, copy the keys yourself |
| `r2-activate`, `payment-open`, `bill-pay` | Enter the card, click the last button |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Never use this to get free quota again. Save each login under its own name: `printf 'name\nPASS\n' | cf-cfla-webs secret --acct other`, then `cf-cfla-webs secret list`. Add `--acct other` to any command.

## Run a routine
1. List: `C:\zz\cf-cfla-webs.exe jobs`
2. Plan: `C:\zz\cf-cfla-webs.exe plan cost-guard`
3. Approve: `C:\zz\cf-cfla-webs.exe approve all`
4. Run: `C:\zz\cf-cfla-webs.exe flow run cost-guard --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\cf-cfla-webs.exe alive --live` looks at Cloudflare and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the Cloudflare account by hand (terms, email check, card are yours) and turn on R2.
2. `login`, then `setup --yes`.
3. Make a throw-away bucket by hand and fill `svce_main_name`.
4. Run `map` and `snap` on the real dashboard. Send the files in `<data>/acct/main/stat/` back for real-page checks.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Try `bucket-create`, `object-upload` and `pubdev-off` on the throw-away bucket, then the other risky jobs one by one.
7. Turn on the hub jobs `r2-watc` and `r2-doct` (chain `r2-aday`) when you want them.

## Other tools
| Task | Command |
|---|---|
| Status | `cf-cfla-webs status` |
| Pause everything | `cf-cfla-webs pause` (then `cf-cfla-webs resume`) |
| Support folder | `cf-cfla-webs report` |
| Backup | `cf-cfla-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no login on file | Only for the optional form-fill jobs: run `cf-cfla-webs secret`. |
| no consent on file | Run `cf-cfla-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `cf-cfla-webs map`, then `gaps`, then fix `labl_over`. |
| bucket create shows no proof text | Cloudflare may refuse (name taken, bad letters, R2 not turned on). Look at the window. |
| upload shows no proof text | Check the file path and size, and look at the window. |
| bad usage | The names must match the screen; run `cf-cfla-webs help`. |
| stopped by Cloudflare (check page, captcha, 2-step) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
