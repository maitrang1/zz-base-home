# How to use fb

Replace `fb` below with the full path: `E:\zz-base-home\as-apps\ch-chat\fb-face-webs\zig-out\bin\fb-face-webs.exe`

Every command shows a preview by default. Add `--live` to do it for real. See every job with `fb-face-webs jobs`.

## First run
1. `fb-face-webs setup`: opens the browser, you log in by hand, it checks the buttons and shows a demo preview.
2. Read the risk note, then `fb-face-webs setup --yes`.
3. `fb-face-webs doctor`: checks the buttons fb needs. If a line says MISSING, see "Fix a button name" below.

## Start from zero (only a login and a password)
1. Create the secrets file `user-acct.json` in `~/.zz-base-secr/as-apps/ch-chat/fb-face-webs/` (Windows: your user folder). Only the fields you need, for example `{"login":"you@mail.com","pass":"your password"}`. Other fields: `newp` (new password), `firs` and `last` (name), `mail`, `birt` (birthday, YYYY-MM-DD).
2. `fb-face-webs secret` shows which fields are filled (never the values).
3. `fb-face-webs setup --yes` once (risk note), then `fb-face-webs start --live`: it logs in, checks the buttons and maps the site's pages. If Facebook asks for a code or approval, you do that in the browser window; fb waits and continues.
4. `fb-face-webs gaps`: shows buttons that changed and new buttons no job knows. `fb-face-webs gaps matrix` lists every job by area.
fb never types your password on the command line and never prints it. A wrong password stops fb (no retry loop).

## List a car
`list-cars` fills the Marketplace vehicle form. `--rehearse` (with `--live`) stops before Publish and saves a screenshot in your data folder. `fb-face-post mpla --cars` calls this for you and checks every value first.
```
fb-face-webs run list-cars --year 2019 --make Toyota --model Vios --km 45000 --body Sedan --cond Good --fuel Gasoline --trans "Automatic transmission" --price 385000000 --desc "Text" --photo E:\a.jpg --loca "Hà Nội" --live --rehearse
```
The values must be the form's English words, so set Facebook to English.

## Several accounts
Put every account in `user-acct.json`: `{"main":"shop1","accs":[{"id":"shop1","login":"a@mail.com","pass":"..."},{"id":"shop2","login":"b@mail.com","pass":"...","lang":"en","scal":50}]}` (`scal` = percent of the daily limits, optional). The old one-account file still works.
- One account: add `--acct shop2` to any command, for example `fb-face-webs start --live --acct shop2`.
- All accounts: `--acct all`, for example `fb-face-webs flow run morning --live --acct all`. fb runs them one at a time, in a different order each day, and waits 5 to 20 minutes between accounts.
- Each account has its own browser window profile, limits, warm-up and safety rest, in `acct/<id>/` inside your data folder. Never log two accounts into one window.
- If one account gets a Facebook warning, only that account rests. If two do, every account rests.
- Limit: 5 accounts (`acct_maxx_coun`, at most 20). Use only accounts you own. Facebook allows one personal account per person: use Pages for extra presence.
- In a routine, an item can name an account: `{"job":"renewall","acct":"shop2"}`.

## Account, settings, data, money, access, help
Every job shows in `fb-face-webs jobs`: **A** runs by itself, **G** is guarded (needs your OK: `--force` or `fb-face-webs approve`), **H** assist: fb prepares the page, then stops for the step only you can do (codes, card entry, the final delete or pay click) and continues after.
```
fb-face-webs run acct-pass-change --live --force
fb-face-webs run acct-2fa-setup --live --force
fb-face-webs run sett-audience-default --opt Friends --live
fb-face-webs run data-download-request --live
fb-face-webs run data-download-get --live
fb-face-webs run mone-billing --live
fb-face-webs run acce-role-add --to "Ann Lee" --opt Editor --live --force
fb-face-webs run help-search --text "recover account" --live
```
- Deactivate and delete (`acct-deactivate`, `acct-delete`) open the exact page and wait: you press the last button yourself.
- Money jobs are off until you set `capz_mone_dayz` and a budget limit `mone_spen_capz` in your settings. Ads, boosts and payments always stop for you before the final click.
- Sign-up (`acct-signup`) is only for your own new account, one try per run; you enter the code Facebook sends.

## Run a routine by itself (recommended)
A routine is a list of jobs in your settings (`flow_list`). The example `morning` replies to comments and messages and renews your listings.
1. See what it will do: `fb-face-webs plan morning`
2. Approve the risky items once: `fb-face-webs approve all` (or `fb-face-webs approve 1,3`). Refuse with `fb-face-webs deny 2`.
3. Run it: `fb-face-webs flow run morning --live`
It runs by itself and stops only when it needs you, for example a Facebook security check. You get a message (in `alerts.txt` and a desktop popup). Finish the check in the browser window. fb waits, then continues the same step by itself and works at half speed for 24 hours.
If Facebook warns or limits the account, fb stops the whole routine and rests 24 hours. `fb-face-webs resume` ends the rest early (not recommended).
Items you did not approve are skipped, not stuck. Look at the result with `fb-face-webs flow show`.

## Log in again
```
fb-face-webs login
```

## Posts
```
fb-face-webs run post --text "Hello everyone" --live
fb-face-webs run post-photo --text "New bike" --photo C:\pics\bike.jpg --live
fb-face-webs run post-poll --text "Which color?" --title Red --desc Blue --live
fb-face-webs run post-edit --url /posts/123 --text "New text" --live
fb-face-webs run post-comment --url /posts/123 --text "Nice!" --live
fb-face-webs run post-react --url /posts/123 --live
fb-face-webs run post-share --url /posts/123 --live
```
Delete a post (needs your OK): `fb-face-webs run post-delete --url /posts/123 --live --force`

## Friends, groups, pages
```
fb-face-webs run friend-accept --live
fb-face-webs run friend-follow --url /people/123 --live
fb-face-webs run join --url /groups/123/ --live
fb-face-webs run page --url /pages/123/ --text "News" --live
```
Unfriend, block, decline, leave a group, remove a post: add `--force`.

## Messages
```
fb-face-webs read inbox
fb-face-webs run msgr-reply --live
fb-face-webs run market-reply --live
fb-face-webs run dm --to 100012345 --text "Hi" --live
```
A person you never wrote to needs your OK (`--force`). Buyers on Marketplace get the texts in `inqu_temp_list`.

## Marketplace
```
fb-face-webs run list --title "Red bike" --price 2000000 --desc "Like new" --group "Bike Club HN" --live
fb-face-webs run list --title "Red bike" --price 2000000 --catg Bikes --cond Used --loca Hanoi --live
fb-face-webs run list --title "Red bike" --price 2000000 --photo "C:\pics\a.jpg|C:\pics\b.jpg" --live
fb-face-webs run renewall --live
fb-face-webs run sold --title "Red bike" --live
fb-face-webs run mark-share --title "Red bike" --group "Bike Club HN, Home Goods" --live
fb-face-webs ledger
```
Mark items sold from group posts: `fb-face-webs run sale-scan --url /groups/123/` shows them; add `--live --force` to mark them.

## Events, stories, profile
```
fb-face-webs run event-create --title "Bike meetup" --date 2026-12-05 --desc "Bring bikes" --live
fb-face-webs run story-create --photo C:\pics\day.jpg --live
fb-face-webs run profile-bio --text "New bio" --live
```

## Use plain words
```
fb-face-webs ask "reply to my comments" --live
fb-face-webs ask "renew my listings" --live
fb-face-webs ask "mark Red bike sold" --live
```

## Map the site
`fb-face-webs map` visits a short list of Facebook pages (settings, Accounts Center, activity log and more), slowly, and saves the names of their buttons and boxes in your data folder (`stat/map/<date>/`). It never clicks or types. `fb-face-webs gaps` then compares that map with the jobs.

## What is proven
`fb-face-webs status` ends with one line: how many jobs are only tested on the fake site (mock), checked against a real page (fixture) or worked on the real Facebook (live). `fb-face-webs jobs` shows the level of each job. A job becomes live by itself after a good `--live` run on facebook.com (or a good `--read` run of a look-only job); it never goes down. To note what you proved by hand: `fb-face-webs verify <job> fixture` or `fb-face-webs verify <job> live`. Each account has its own levels.

## Check things
```
fb-face-webs status
fb-face-webs log
fb-face-webs read noti
fb-face-webs pause
fb-face-webs resume
```
If a job says "an earlier try may have gone through": check Facebook, then `fb-face-webs unlock "<key shown>"`.

## Fix a button name
Facebook shows different words in different languages. `fb-face-webs doctor` lists what is MISSING. Add the real word in your settings under `labl_over`, for example:
`"labl_over": { "noti_mark": ["Mark all as read"] }`
Then run `fb-face-webs doctor` again.

## Feed for scra (read-only)
`fb-face-webs read feed` opens each page in `feed_path_list` (a group you joined, a Marketplace search), reads the posts at human pace and never clicks or types. Without `--live` it only counts. With `--live` it writes one `fb-<time>.jsonl` file into scra's `social-in` folder; `scra cars --live` loads it (same cloud copy, purge and privacy as every other source).
1. Put the paths in `feed_path_list`, for example `"/groups/123456789/"`.
2. `fb-face-webs read feed` shows how many posts it found. Add `--live` to write the file.
3. Selectors are checked on the fake site only. Run it once by hand on a spare account and look at the count.

## Your data
- `fb-face-webs report`: makes a support folder with no cookies and no private text.
- `fb-face-webs backup`: copies your data. `fb-face-webs export`: your ledger and log as files. `fb-face-webs purge`: deletes logs older than 30 days.

## Errors
| Message | Fix |
|---|---|
| stopped by Facebook | Open Facebook yourself, clear the check, run `fb-face-webs login` |
| stopped for safety | Do nothing for 24 hours |
| not logged in | Run `fb-face-webs login` |
| no consent on file | Run `fb-face-webs setup`, then `fb-face-webs setup --yes` |
| already running | Another fb-face-webs run uses the browser: wait |
| daily limit reached | Wait, or raise the `capz_*` value slowly |
| quiet hours | Run later, or change `quie_hour_rang` |
| needs your approval | `fb-face-webs plan`, then `fb-face-webs approve all`, or add `--live --force` |
| button or box not found | `fb-face-webs doctor`, then fix `labl_over` |
| no browser | Install Chrome, or set `brow_exec_path` |
