# How to use cf-cfla-webs

Commands below use `C:\zz\cf-cfla-webs.exe`. Use your own path. A "site" is a domain on your Cloudflare account, like `example.com`.

## First run
1. Make your Cloudflare account in your normal browser (email, Google or Apple sign-in) and add your domain there. The app does not create accounts and does not accept the terms, email check or card for you.
2. Run: `C:\zz\cf-cfla-webs.exe login`
3. A Chrome window opens on Cloudflare. Sign in there: your way of sign-in, then the 2-step code if you use one. Do not use `--head`: it hides the window. If Cloudflare shows a check page, finish it by hand; the app never works around it (see Errors).
4. The terminal prints `logged in` and ends. The login stays in the app's own profile.
5. Run: `C:\zz\cf-cfla-webs.exe setup`, read the risk note, then run `C:\zz\cf-cfla-webs.exe setup --yes`.
6. Put one site you own in `aa-conf-main.json` as `svce_main_name` (the domain as shown on the dashboard). The checks below use it.

## Check the site still matches
1. Run: `C:\zz\cf-cfla-webs.exe map`
2. Run: `C:\zz\cf-cfla-webs.exe gaps`
3. Lines starting with `DRIFT` are buttons it could not find. Fix them in `aa-conf-main.json` under `labl_over` or `path_over`. Lines starting with `NEW` are buttons on the site that no job uses yet.
4. Run: `C:\zz\cf-cfla-webs.exe doctor` for a quick pass or fail per job.

## What is proven
Every job starts at level `mock`: it works on a fake copy of the site. All names and page paths are still guesses until you run `map` on the real dashboard. Run `C:\zz\cf-cfla-webs.exe jobs` to see the level of each job. After a job worked on the real site, a real run raises it to `live` by itself. After you checked it by hand: `C:\zz\cf-cfla-webs.exe verify site-list live`. `status` shows the totals.

## Read your stuff
| Want | Command |
|---|---|
| Your sites | `cf-cfla-webs run site-list --live` |
| One site, its name servers | `cf-cfla-webs run site-view --title example.com --live` · `ns-view` |
| DNS records, DNSSEC | `cf-cfla-webs run dns-list --title example.com --live` · `dnssec-view` |
| SSL mode, certificates | `cf-cfla-webs run ssl-view --title example.com --live` · `cert-list` |
| Cache settings | `cf-cfla-webs run cache-view --title example.com --live` |
| Firewall rules, security events | `cf-cfla-webs run waf-view --title example.com --live` · `event-view` |
| Rules, traffic | `cf-cfla-webs run rule-view --title example.com --live` · `stat-view` |
| Registered domains, notifications | `cf-cfla-webs run registrar-view --live` · `notif-view` |
| Usage and bills | `cf-cfla-webs run usage-view --live` · `billing-view` · `invoice-list` |
| Plans and prices | `cf-cfla-webs run pricing-open --live` |
| Who is in the account | `cf-cfla-webs run member-list --live` |
| Your API token names | `cf-cfla-webs run tokn-list --live` |

## Change a setting
Free plan covers all of these. Every one needs `--force` because it changes how your site answers visitors.
1. Preview: `C:\zz\cf-cfla-webs.exe run ssl-mode --title example.com --opt "Full (strict)"`
2. Do it: add `--live --force`. Modes: `Off`, `Flexible`, `Full`, `Full (strict)`. A wrong mode can break the site: Full (strict) needs a valid certificate on your server.
3. Always Use HTTPS: `run https-on --title example.com --live --force` · `https-off`
4. Development Mode (skips the cache for 3 hours): `run devmode-on --title example.com --live --force` · `devmode-off`
5. Empty the cache: `run cache-purge-all --title example.com --live --force`. One address only: `run cache-purge-url --title example.com --opt "https://example.com/app.css" --live --force`
6. Change the account name: `run account-rename --title "My Team" --live`
7. People: `run member-invite --to friend@example.com --opt Administrator --live --force` · `member-drop --to friend@example.com`.

## Jobs you finish yourself
These stop before the last click. The window stays open on the page: you do the last step.
| Job | You do |
|---|---|
| `site-add` (`--title example.com`) | Pick the plan, click continue, change your name servers at the registrar |
| `site-drop` | Read the warning, click remove. The site leaves Cloudflare |
| `dns-add` (`--title site --opt name`) | Pick the type, fill the value, choose proxy on or off, save |
| `dns-edit`, `dns-drop` (`--title site --opt record name`) | Change it and save, or check the record and click delete |
| `waf-rule-add` | Write the rule yourself and save. A rule can block real visitors |
| `tokn-create`, `tokn-drop` | Name the token, pick its rights, click create or delete, copy the keys yourself |
| `domain-buy`, `payment-open`, `bill-pay` | Search the name, enter the card, click the last button |

## Several accounts
The app is set up for one account (`acct_maxx_coun` is 1). Only raise it for accounts you own. Never use this to get free quota again. Save each login under its own name: `printf 'name\nPASS\n' | cf-cfla-webs secret --acct other`, then `cf-cfla-webs secret list`. Add `--acct other` to any command.

## Run a routine
1. List: `C:\zz\cf-cfla-webs.exe jobs`
2. Plan: `C:\zz\cf-cfla-webs.exe plan cost-guard`
3. Approve: `C:\zz\cf-cfla-webs.exe approve all`
4. Run: `C:\zz\cf-cfla-webs.exe flow run cost-guard --live`
It pauses when it needs you and goes on by itself. `daily-check` reads your sites, your DNS and your SSL mode.

## Watch your login
`C:\zz\cf-cfla-webs.exe alive --live` looks at Cloudflare and tells you if you must log in again. Without `--live` it shows the last answer.

## Hand-tasks for you (in this order)
1. Make the Cloudflare account by hand (terms, email check, card are yours) and add a domain.
2. `login`, then `setup --yes`.
3. Fill `svce_main_name` with a site you own.
4. Run `map` and `snap` on the real dashboard. Send the files in `<data>/acct/main/stat/` back for real-page checks.
5. Try each read job once with `--live`, then `verify <job> live`.
6. Try `cache-purge-all`, `https-on` and `ssl-mode` on a test site, then the other risky jobs one by one.
7. Turn on the hub jobs `gw-watc` and `gw-doct` (chain `gw-aday`) when you want them.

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
| ssl mode shows no proof text | Cloudflare may refuse the change (plan, no certificate). Look at the window. |
| cache purge shows no proof text | The purge box may have another button name. Look at the window, then fix `purg_conf` in `labl_over`. |
| bad usage | The names must match the screen; run `cf-cfla-webs help`. |
| stopped by Cloudflare (check page, captcha, 2-step) | Finish it in the window, then run again. |
| stopped for safety | Wait 24 hours. |
| daily limit reached | Wait, or raise the `capz_*` value. |
