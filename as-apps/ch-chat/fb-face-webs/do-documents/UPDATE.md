# Updates

## 2026-12-16 (location fallback)
Fixed: `list-cars` stopped with `a picked location suggestion` when Facebook offered no suggestion for a street + city location (for example `Cầu Giấy, Hà Nội`). After the normal tries it now retries once with the last part after the final comma (`Hà Nội`).

## 2026-12-16 (cover photo first)
Fixed: `list-cars` sent all photos to Facebook in one batch, so Facebook ordered them by upload finish and the first photo was not always the cover. It now uploads the first photo of `--photo` alone, waits 4 seconds, then sends the rest in one batch. Put the cover first in `--photo`.

## 2026-12-14 (slow publish)
Fixed: `list-cars` waited only 6 seconds after Publish, so a listing that went up could be reported as unsure. It now waits up to 90 seconds.

## 2026-12-14 (covered window)
Fixed: a run could stop with a timeout when the Chrome window was covered or minimized. Chrome now keeps working in the background.

## 2026-12-14 (UK English car form)
Fixed: `list-cars` stopped at the first field on a UK English Facebook, where the vehicle type is called "Car/van".
Fixed: `list-cars` waits for a location suggestion that names the city, picks it, and checks Facebook accepted it. If not, it retries with the arrow and Enter keys (3 tries), then stops without publishing.

## 2026-12-14 (car listings)
Added: job `list-cars` fills the Marketplace vehicle form; `--rehearse` stops before Publish and saves a screenshot. Group lists are scrolled to find a group. Tested on a fake page only.

## 2026-12-14 (posts with media anywhere)
Added: jobs `post-media` and `group-post-media` post text with photos to any page or group (`--url`). `run list` takes `--tick "Group A|Group B"` to tick groups in the listing, and picks `--loca` from the suggestions. Tested on the fake site only.
Fixed: a failure right after the Post click now prints the exact `unlock` command (quoted, with `--acct` when needed).
Changed: the visible browser window is now 800 by 1200 (`brow_wind_widt`, `brow_wind_high`), scale 0.8 as before.

## 2026-12-11 (several photos, quiet nights)
Added: `--photo` takes several files in one go, split by `|`: `--photo "C:\pics\a.jpg|C:\pics\b.jpg"`.
Changed: this install's quiet hours are now 21:00 to 08:00 (was 02:00 to 04:00), for every action that writes.

## 2026-11-29 (proof level)
Added: every job now has a proof level: mock (tested on the fake site), fixture (checked against a real page) or live (worked on the real Facebook). `fb-face-webs status` shows the totals, `fb-face-webs jobs` shows each job. A good `--live` run on facebook.com lifts a job to live by itself; the levels never go down. New command `fb-face-webs verify <job> fixture|live` notes what you proved by hand.
Tested on the fake site only: nothing counts as live until you run it on your own account.

## 2026-11-26 (login watch)
Changed: a successful `fb-face-webs read` also saves the login state as ok, so the login watch rarely needs its own page load.
Added: `fb-face-webs alive`: tells you if each account is still logged in. It reads the saved state (no network). When the last look is older than `aliv_look_hour` (8 hours) it also makes one read-only look at ONE account per run, so a 15-minute schedule never opens two accounts together. `--live` looks now. A dead login exits 3 and shows one alert per 6 hours with the exact `fb-face-webs login --acct <id>` to run. Quiet hours skip the look. `fb-face-webs login` saves ok; a run that hits a login wall saves needs-login.
Changed: the gap between accounts with `--acct all` is now 4 to 16 minutes (`acct_gap_secs` [240, 960]).

## 2026-11-26 (human pace)
Changed: waits now follow a human-like spread: mostly short, about one in five long, always inside your min and max. Each account gets its own speed that drifts slowly, and a long run gets a little slower. The mouse moves on a curved, eased path and lands a few pixels off center after a short hover. Typing has a pause between key down and up, a few overlapping keys and faster common letter pairs; long texts are pasted. Scrolling comes in flicks and sometimes goes back a little.
Changed: the quiet-hours window starts a little earlier or later each day, differently for each account.
Changed (bad config, exit 2): a fixed random seed is refused, and settings that would make waits fixed or instant are refused: typing delay under 30 ms or with too little spread, action gap under 2 s, time_scal_perc under 50, mouse steps under 8.
Not included on purpose: fake typos, deliberate overshoot, detour clicks or anything meant to fool a bot detector.

## 2026-11-26 (command-line contract)
Changed: a bad config now exits 2 (was 1). An unknown name in `aa-conf-main.json` now stops the program instead of being ignored, so a typo can no longer silently turn a setting off. Bad flags and unknown commands name themselves on stderr.
Changed: `fb-face-webs status` no longer creates the data folder or the database on a fresh install.
Added: `--dry-run` (the default); with `--live` or `--force` it exits 2. `--json` is now always one document with `ok`, `cmd`, `exit`, `dry_run`, `code`, `msg`; old fields are unchanged.
Added: string twins `flow_id` (status) and `row_id` (ledger) beside the numeric `id`; the numbers stay for now. Map, snapshot, notice files are now written whole-or-nothing.

## 2026-11-26 (small browser window)
Changed: the visible browser window now opens small at the left edge, zoomed out. Hidden runs are unchanged. New settings brow_wind_widt, brow_wind_high, brow_wind_scal, brow_wind_left.
The shipped values (500, 1008, 1.0, -7) give a 400 by 800 window on a Windows screen set to 125%. Other screens need their own numbers; 0 turns a setting off. The page is about 500 wide in this window. Not tried on a real logged-in account.

## 2026-11-25 (feed for scra)
Added: `fb-face-webs read feed` reads the pages in `feed_path_list` (groups, Marketplace searches) and, with `--live`, writes the posts as JSONL for scra (`scra cars` loads them). Read-only. New settings feed_*.

## 2026-11-24 (accounts)
Added: several accounts in one `user-acct.json`, picked with `--acct <id>` or run all with `--acct all` (one at a time, rotating order, random wait between accounts). Each account has its own browser profile, database, limits, warm-up and safety rest under `acct/<id>/`. Two accounts resting = all rest. New settings `acct_maxx_coun`, `acct_gap_secs`. Routine items can name an account.
Changed: your existing profile and data move into `acct/main/` the first time you run this version (moved, nothing deleted). `fb-face-webs secret` lists every account. `fb-face-webs status` shows the account. The file is now named `user-acct.json`.
Tested with a fake runner and the practice site only: the full `--acct all` run with real browsers has not been tried.

## 2026-11-24
Added: 125 more jobs (178 in all, see `fb-face-webs jobs`): account (login, logout, sign-up, password, two-factor, passkey, sessions, contact info, name, language, deactivate, delete, profile photo, cover, work, school, city, links, featured, life events), settings (privacy, search, tags, notifications, block, apps, ad choices), data (activity log, download your information, saved, albums, memories), money (billing, invoices, payment methods, Meta Verified, ads, boost), access (page, business and ad roles, partners, group admins, developer console, connected accounts), help and support, and more core jobs (friend lists, group and page create and edit, post tag, check-in, feeling, hide, report, pin, comment edit and delete, story, reel, event edit, Messenger extras).
Added: job classes in `fb-face-webs jobs`: A runs by itself, G needs your OK, H assist (stops for codes, card entry and the final delete, deactivate or pay click, then continues).
Added: `fb-face-webs start --live` (zero start from a login and password in a secrets file), `fb-face-webs secret`, `fb-face-webs map` (read-only map of the site), `fb-face-webs gaps` (changed buttons, new buttons, `matrix` job list).
Added: fb logs in again by itself once when the session ends; known cookie and save-login popups are closed; short error pages are retried.
Added: new limits `capz_acct_dayz`, `capz_data_dayz`, `capz_mone_dayz` (0 = money off), `capz_help_dayz`, `mone_spen_capz`.
Changed: `fb-face-webs doctor` also checks toggles. Read-only jobs and login always run; setting jobs run once a day.
This version is tested on a practice copy of Facebook only. Every new button name and menu path is a guess until you run `fb-face-webs map` on your own account.

## 2026-11-21 (later)
Added: 36 more jobs: photo, audience and poll posts, edit and delete posts, comments, reactions, shares, saves, Business Suite scheduling, friend accept, decline, follow, unfriend and block, birthday wishes, notifications, Messenger reply, files and requests, buyer replies, group admin (approve, decline, remove), page switch and hide, Marketplace wizard (category, condition, location), edit, available, relist, delete and share to groups, sale scan, events, stories, reels and profile bio. See `fb-face-webs jobs`.
Added: attended routines: `fb-face-webs plan`, `fb-face-webs approve`, `fb-face-webs flow run`. A routine runs by itself, stops only when it needs you, waits while you finish a Facebook check, then continues. A second check within 24 hours, or a Facebook warning, stops it and rests 24 hours.
Added: `fb-face-webs setup` (first run and risk consent), `fb-face-webs doctor` (checks the buttons), `fb-face-webs snap` (safe copy of a page for testing), `fb-face-webs read`, `fb-face-webs report`, `fb-face-webs backup`, `fb-face-webs export`, `fb-face-webs purge`.
Added: Vietnamese messages (default) and English, alerts in `alerts.txt` and a desktop popup, one lock so two runs never share the browser, readable text is kept out of logs, AI replies are limited to 20 a day.
Changed: a button is matched by its exact name first, so "Post" no longer clicks "Delete post". Words like "slow down" only stop fb when they appear in a Facebook dialog. Known popups ("Not now", "Close") are closed automatically; an unknown dialog makes fb wait for you.
Fixed: marking an item sold now updates the ledger even when you typed the title in other letters.
This version is tested on a practice copy of Facebook only.

## 2026-11-21
Added: first version. Post, group and page posts, comment replies, direct messages, friend requests, group join, Marketplace list, renew and sold with a ledger, plain-words commands, optional AI replies, status, log, pause and unlock.
Added: human pace (random delays, mouse curves, typing), daily limits, warm-up for new accounts, quiet hours.
Added: automatic stop on checkpoint, captcha, 2FA, warning, block and logout pages (English and Vietnamese).
Changed: fb now keeps its browser profile and notes only in one folder: `E:\.zz-base-part\as-apps\ch-chat\fb-face-webs` on Windows, `~/.zz-base-part/as-apps/ch-chat/fb-face-webs` on Linux and macOS (settings `data_loca_wind`, `data_loca_unix`). The old `prof_dirz_path` and `stat_dirz_path` settings are gone.
Fixed: nothing yet.
