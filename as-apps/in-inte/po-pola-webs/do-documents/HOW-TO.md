# How to use po-pola-webs

Commands below use `C:\zz\po-pola-webs.exe`. Use your own path.

## First run
1. Make your Polar account in your normal browser (GitHub, Google or email link). The app does not create accounts and does not accept the terms or email check for you. Tip: try everything on the sandbox first (`https://sandbox.polar.sh`, a separate test account with no real money): put it in `aa-conf-main.json` as `base_appz_main` and `base_urlz_main`.
2. Run: `C:\zz\po-pola-webs.exe login`
3. A Chrome window opens on Polar. Sign in there: your way of sign-in, then the 2-step code if you use one. Do not use `--head`: it hides the window. If Polar shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\po-pola-webs.exe setup`, read the risk note, then run `C:\zz\po-pola-webs.exe setup --yes`.
6. Put one product you own in `aa-conf-main.json` as `svce_main_name` (the name shown on the dashboard). The checks below use it.

## Check the site still matches
1. Run: `C:\zz\po-pola-webs.exe map`
2. Run: `C:\zz\po-pola-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\po-pola-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real dashboard. Run `C:\zz\po-pola-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\po-pola-webs.exe verify product-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Home and analytics | `po-pola-webs run home-view --live` · `analytics-view` |
| Your products | `po-pola-webs run product-list --live` |
| One product | `po-pola-webs run product-view --title my-prod --live` |
| Benefits, discounts, meters | `po-pola-webs run benefit-list --live` · `discount-list` · `meter-list` |
| Checkout links | `po-pola-webs run link-list --live` |
| Orders | `po-pola-webs run order-list --live` · `order-view --title my-order` |
| Subscriptions | `po-pola-webs run subscription-list --live` · `subscription-view --title my-sub` |
| Customers | `po-pola-webs run customer-list --live` · `customer-view --title my-customer` |
| Money | `po-pola-webs run finance-view --live` · `payout-list` · `payacct-view` |
| Who is in the organization | `po-pola-webs run member-list --live` |
| Token and webhook names | `po-pola-webs run token-list --live` · `webhook-list` |

## Make a product, benefit, discount or link
The dashboard shows its own errors; the app stops when it does not see the proof text. Check the result on the screen.
1. Preview: `C:\zz\po-pola-webs.exe run product-create --title "My ebook" --desc "A short guide" --price 9`
2. Do it: add `--live --force`.
3. Benefit note: `run benefit-create --title "Thanks note" --desc "Your thanks message" --live --force`
4. Discount: `run discount-create --title "Launch" --opt LAUNCH20 --price 20 --live --force` (20 percent off)
5. Checkout link: `run link-create --title "My ebook" --opt "Launch link" --live --force`
6. Customer: `run customer-add --to friend@example.com --title "Friend" --live --force`
7. People: `run member-invite --to friend@example.com --opt Member --live --force` · `member-drop --to friend@example.com --live --force`
8. Change the organization name: `run org-rename --title "My Team" --live`

## Do a risky act
Creates and invites: add `--force`.
1. Preview: `C:\zz\po-pola-webs.exe run discount-create --title Launch --opt LAUNCH20 --price 20`
2. Do it: `C:\zz\po-pola-webs.exe run discount-create --title Launch --opt LAUNCH20 --price 20 --live --force`

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `product-archive`, `benefit-drop`, `discount-drop`, `link-drop`, `webhook-drop` | Check the name, click the last button |
| `subscription-cancel` | Check the subscription, click the last button |
| `order-refund` | Pick the amount, click the last button: money goes back |
| `payout-open` | Check the amount, click the last button: money moves out |
| `account-setup` | Type your identity, bank and tax details yourself |
| `token-create`, `token-drop`, `webhook-create` | Name it, click the last button, copy the secret yourself |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Save each login under its own name: `printf 'name\nPASS\n' | po-pola-webs secret --acct other`, then `po-pola-webs secret list`. Add `--acct other` to any command.

## Run a routine
1. List: `C:\zz\po-pola-webs.exe jobs`
2. Plan: `C:\zz\po-pola-webs.exe plan cost-guard`
3. Approve: `C:\zz\po-pola-webs.exe approve all`
4. Run: `C:\zz\po-pola-webs.exe flow run cost-guard --live`
It pauses when it needs you and goes on by itself.

## Watch your login
`C:\zz\po-pola-webs.exe alive --live` looks at Polar and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the Polar account by hand (terms and email check are yours); a sandbox account first.
2. `login`, then `setup --yes`.
3. Fill `svce_main_name`.
4. Run `map` and `snap` on the real dashboard. Send the files in `<data>/acct/main/stat/` back for real-page checks.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Try `product-create` and `link-create` on the sandbox, then the other risky jobs one by one.
7. Enable hub jobs only when you want a schedule (none are set up yet).

## Other tools
| Task | Command |
|---|---|
| Status | `po-pola-webs status` |
| Pause everything | `po-pola-webs pause` (then `po-pola-webs resume`) |
| Support folder | `po-pola-webs report` |
| Backup | `po-pola-webs backup` |

## Errors
| Message | Fix |
|---|---|
| no login on file | Only for the optional form-fill jobs: run `po-pola-webs secret`. |
| no consent on file | Run `po-pola-webs setup --yes`. |
| needs your approval | Add `--live --force`. |
| button or box not found | Run `po-pola-webs map`, then `gaps`, then fix `labl_over`. |
| create shows no proof text | Polar may refuse (a name taken, a field missing). Look at the window. |
| bad usage | The names must match the screen; run `po-pola-webs help`. |
| stopped by Polar (check page, captcha, 2-step) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
