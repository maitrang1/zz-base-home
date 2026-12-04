# How to use os-payo-webs

Commands below use `C:\zz\os-payo-webs.exe`. Use your own path.

## First run
1. Make your payOS account in your normal browser at my.payos.vn. The app does not create accounts and does not accept the terms or the email check for you. Verifying your organization (tax code or ID, then a small bank transfer) is yours too.
2. Run: `C:\zz\os-payo-webs.exe login`
3. A Chrome window opens on payOS. Sign in there, then any code you use. Do not use `--head`: it hides the window. If payOS shows a check page or an OTP, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile. There is no password to save.
5. Run: `C:\zz\os-payo-webs.exe setup`, read the risk note, then run `C:\zz\os-payo-webs.exe setup --yes`.

## Check the site still matches
1. Run: `C:\zz\os-payo-webs.exe map` (read-only, it opens your own dashboard pages one by one; run it rarely)
2. Run: `C:\zz\os-payo-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\os-payo-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names (Vietnamese and English) and page paths are still guesses until you run `map` on the real dashboard. Run `C:\zz\os-payo-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\os-payo-webs.exe verify channel-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Today's overview | `os-payo-webs run dash-view --live` |
| Your payment channels | `os-payo-webs run channel-list --live` · `channel-view --title my-shop` |
| The bank of a channel | `os-payo-webs run channel-bank-view --title my-shop --live` |
| The webhook address | `os-payo-webs run channel-hook-view --title my-shop --live` |
| Latest transactions | `os-payo-webs run tx-list --live` |
| One order | `os-payo-webs run tx-find --text ORD1001 --live` · `tx-view --title ORD1001` |
| Only paid orders | `os-payo-webs run tx-filter --opt Paid --live` |
| Payment links | `os-payo-webs run link-list --live` · `link-view --title my-link` |
| Payout orders and balance | `os-payo-webs run payout-list --live` · `payout-balance` |
| Linked banks | `os-payo-webs run bank-list --live` |
| Reconciliation report | `os-payo-webs run report-view --live` |
| Plan, fees, credit, invoices | `os-payo-webs run plan-view --live` · `usage-view` · `credit-view` · `invoice-list` · `billing-view` |
| Who is in your organization | `os-payo-webs run member-list --live` |
| Organizations you belong to | `os-payo-webs run org-list --live` |
Or in plain words: `os-payo-webs ask "show transactions"`.

## Do a risky act
Create a channel, set or test a webhook, make or cancel a payment link, invite or remove a person: add `--force`.
1. Preview: `C:\zz\os-payo-webs.exe run link-create --price 50000 --desc "Order 12"`
2. Do it: `C:\zz\os-payo-webs.exe run link-create --price 50000 --desc "Order 12" --live --force`
More: `run channel-create --title my-shop --opt "MB Bank" --live --force` · `run channel-hook-set --title my-shop --url https://example.com/hook --live --force` (payOS sends a sample to check it; a wrong address stops order alerts) · `run channel-hook-test --title my-shop --live --force` · `run link-cancel --title my-link --live --force` · `run member-invite --to friend@example.com --opt Viewer --live --force`.
The app never reads keys, bank logins, OTP or buyer lists, and never makes a payout.

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `channel-key-open` | Read and copy Client ID, API Key and Checksum Key yourself. The app never reads them |
| `channel-key-reset` | Read the warning (old keys stop at once), click the last button |
| `channel-drop`, `org-drop` | Check the name, click the delete button |
| `bank-link-open`, `bank-unlink` | Pick the bank, do the bank sign-in and OTP, click the last button |
| `payout-create`, `payout-topup` | Pick the receiver, type the amount or scan the QR, click the last button |
| `credit-topup`, `plan-upgrade`, `payment-open`, `bill-pay` | Choose the amount or plan, pay, click the last button |
| `org-verify-open` | Enter tax code or ID and make the small transfer |
| `report-export-open` | Pick the range, click download |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Never use this to get bonuses again.

## Run a routine
1. List: `C:\zz\os-payo-webs.exe jobs`
2. Plan: `C:\zz\os-payo-webs.exe plan daily-check`
3. Approve: `C:\zz\os-payo-webs.exe approve all`
4. Run: `C:\zz\os-payo-webs.exe flow run daily-check --live`
It pauses when it needs you and goes on by itself. Routines: `daily-check` (transactions, balance) and `money-guard` (plan, credit, invoices).

## Watch your login
`C:\zz\os-payo-webs.exe alive --live` looks at payOS and tells you if you must sign in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the payOS account and verify the organization by hand.
2. `login`, then `setup --yes`.
3. Run `map` and `snap` on the real dashboard (for example `snap /` then the pages `map` found). Never snap a key page. Send the files in `<data>/acct/main/stat/` back for real-page checks.
4. Try each read job once with `--live`, then `verify <job> live`.
5. Try `channel-create` on a throw-away channel name; then `channel-drop` (you click the last button).
6. Try the other risky jobs one by one.
7. Turn on the hub jobs `py-watc` and `py-doct` (chain `py-aday`) when you want them.

## Other tools
| Task | Command |
|---|---|
| Status | `os-payo-webs status` |
| Pause everything | `os-payo-webs pause` (then `os-payo-webs resume`) |
| Support folder | `os-payo-webs report` |
| Backup | `os-payo-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no consent on file | Run `os-payo-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `os-payo-webs map`, then `gaps`, then fix `labl_over`. |
| a save shows no proof text | payOS may refuse (bad value). Look at the window. |
| bad usage | The names must match the screen; run `os-payo-webs help`. |
| stopped by payOS (check page, captcha, OTP, 2-step) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
