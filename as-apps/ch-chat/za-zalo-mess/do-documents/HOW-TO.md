# How to use za-zalo-mess

Every command below is one line. Replace nothing; copy and run it.
Short name used here: `zl` = `E:\zz-base-home\as-apps\ch-chat\za-zalo-mess\zig-out\bin\za-zalo-mess.exe`

## Set your partner and accounts
Make one file per partner, `aa-conf-<acct>.json` (for example `aa-conf-a001.json`), with `part_iden` (the partner id from `pn-part-dire`), `part_fold` (the `fold` shown by `pn-part-dire view <email>`) and `acct_list`. `aa-conf-main.json` keeps only the app-wide settings. Add `--conf aa-conf-a001.json` to every command below except `help`; without it they stop with `partner not set`.
`acct_list` lists your Zalo accounts, one 4-character alias each (default `["a001"]`). With more than one account, add `--acct <alias>` to `login`, `probe`, `shape` and `migr`. `watch` and `backfill` go through all accounts in turn (`watch` then needs `--max-checks N`).

## Accept the risk
```
zl setup --yes
```
Output: `ok: risk accepted. Next: za-zalo-mess login`
Zalo does not allow automation. This step records that you know.

## Sign in
```
zl login
```
A Chrome window opens on Zalo (add `--acct <alias>` when you have several accounts). Scan the QR code with the Zalo app on your phone. The window stays signed in for next time.
Done when it prints `ok: logged in, data layer found`.

## Check that it can read
```
zl probe
```
Output (example when signed out): `bridge NO (missing: convs) · convs 0 · first page 0 · qr page no · halt word no`
When signed in you want `bridge ok`. It prints counts only, never message text.

## Read messages all day
```
zl watch
```
It keeps one Chrome open and checks every 3 to 5 minutes. After 12 hours it ends on its own. To stop it from another window:
```
zl stop
```
Today the hub chain `puls-04mi` runs `zalo-mess` every 4 minutes (a new Chrome each time). Turn it off in the hub to stop it.

## Keep one Chrome open all day (removed 2026-12-10, history only)
The job and its dispatcher line `zalo-keep` are gone (the chain is the live way); to try it again, the dispatcher line must be written again (see ac-auto-task, git history). Old steps: The hub job `zalo-keep` runs `zl watch` and starts it again when it ends. Chrome opens once, off to the side, and stays. Do these in order, one at a time:
1. Build the new program (if it says access denied, a check is running: wait a minute and run it again):
```
cd /d E:\zz-base-home\as-apps\ch-chat\za-zalo-mess && mise exec -- zig build
```
2. Check the message count, and note the `lines` number:
```
zl status --json
```
3. Optional, hide the window: in `aa-conf-main.json` set `"brow_wind_left": -32000`. `login`, `probe`, `shape` and `backfill` still show the window.
4. In `E:\zz-base-home\ac-auto-task\aa-auto-task-wi01.json`, in one save: remove `"zalo-mess",` from the `puls-04mi` list, and add the line `{"type":"loop","id":"zalo-keep","on":true},` (or set `"on":true` if the line exists). Never leave both on.
5. After an hour run `zl status --json` again: `lines` must go up, and Zalo must still be signed in.
To go back, undo step 4. The old way may answer "already running" for up to 16 minutes, then works.
Before a rebuild, a `login` or a `backfill`, set `zalo-keep` to `"on":false` first (and wait a minute), because it holds the program and the lock. `zl stop` does not stop it: the hub starts it again.
While it runs, do not sign in to Zalo Web or Zalo PC with the same account: Zalo allows one web session, so you would sign the reader out.

## Pull in old messages
```
zl backfill
```
It reads old messages from Zalo's local data, 20 chats at a time, slowly. Run it again until it reports `0 conv(s)`. Use `--days 30` to take only the last 30 days.

To read the whole history again (fills names and links of messages stored earlier), add `--force`. It reads up to `fill_page_maxz` of the newest messages per chat, so raise that setting (up to 5000) for a big chat. Then run `zl names --live`.

## See the counts
```
zl status
```
Add `--json` for a machine-readable answer.
It also shows how late messages reach the store: `photo lag p90` and `text lag p90` (minutes between sending and the first capture, for messages sent in the last 24 hours; 9 in 10 are faster than this) and `last capture` (minutes since the newest capture). A big photo lag with a small text lag means photos reach the store late.
`open gaps` (JSON `gap_open`) counts conversations where Zalo's page starts after our newest stored message (for example the PC was off a long time and Zalo kept only the latest messages). 0 is good. The app reads every message the page still holds, but it cannot fetch what the page dropped.
`lag p50` is the typical (middle) delay and ignores the nights the PC was off. `last good check` over 90 minutes means capture is stuck (`ok": false`). `last bad end` says why `watch` last stopped badly (for example NeedLogin or Halted).

## Move your old data in
```
zl migr
```
Dry-run: it counts what would move from the old folder (`<data root>\as-apps\ch-chat\zl-zalo-mess`, or pass `--from <folder>`). To do it for real:
```
zl migr --live --acct a001
```
It copies the old message rows into `data/st-mess-rawz.db`, and moves the Chrome profile to `prof/<acct>/`. Old `outb/` and `sent/` files are not touched. Nothing is deleted: the old `mess.db` stays where it was. Run it only while `watch` is stopped.

## Fill the missing names
```
zl names
```
Dry-run: it counts how many blank sender names it can fill (from the same person's other messages) and how many messages it would send again as an `edit` line, so every file line carries the names. To do it for real (stop `watch` first):
```
zl names --live
```
It runs once; `--force` repeats it. It never reads the page.

## See what media messages look like
```
zl shape
```
Prints the kinds of messages in your chats and the key names of photo, video and file messages. URL hosts and lengths only, never message text or full links. Use it when media links come out empty.

## Late photos: is it Zalo or us? (you run this once, at human pace)
Result so far (2026-12-09): the stored data says Zalo's page itself is late. A standing watch (`zalo-keep`) was tried and the owner went back to the chain on 2026-12-10, so the late-photo question is still open. The test below still works: set `zalo-mess` aside in `puls-04mi` while you run it.
Photos reach the store hours after they were sent, while texts come fast. This test shows whether Zalo's page already holds the photos when we read it. It only reads: no click, no typing, nothing is marked as seen. Never run it while the hub job is reading Zalo (a second Zalo tab makes Zalo ask you to click "Activate").
1. In the hub, set the job `puls-zalo` to `on:false` and wait until its last run has ended (about a minute).
2. Right after a photo burst arrives in a group (watch your phone), run:
```
zl status --json
```
Write down `media` and `lines`.
3. Run `zl shape` and note how many photo messages (`2` and `11` in `byType`) it counts.
4. Run `zl watch --max-checks 1`, then `zl status --json` again.
5. Set `puls-zalo` back to `on:true`.
How to read it:
- `media` rises by about the burst size after step 4, and `shape` counted the photos: Zalo's page had them and our checks missed them. Set `rere_hour` to 24 in `aa-conf-main.json` (see CONFIG.md).
- `media` does not rise and `shape` shows no new photos: Zalo's page itself gets the photos late. Nothing to fix here: pb-prod-bund joins late photos by itself; leave `rere_hour` at 0.

## After the PC was off (check once, then whenever `status` says gap)
1. Turn the PC off for 2 hours while your groups are busy, then turn it on.
2. Wait 2 hours. Run `zl status`.
3. Open one busy group on your phone and compare its messages from the off time with the database.
4. Something missing, or `status` says `history gap` (the warning stays 24 h): sync messages from your phone yourself in Zalo (open it with `zl login`; the app never clicks), then run `zl backfill --force`.

## When something goes wrong
| Message | What to do |
|---|---|
| partner not set | add `--conf aa-conf-<acct>.json` |
| risk not accepted | run `zl setup --yes` |
| login needed | run `zl login` and scan the QR |
| halted | open Zalo yourself, clear the lock or captcha, run again |
| data layer not found | Zalo changed its page. Run `zl probe` and send the missing names to the maintainer |
| already running | another `watch` is running. Wait, or run `zl stop`. After a hard stop it clears itself within 16 minutes |
| browser start timeout | close Chrome windows that use the reader profile, then run again |
| bad config | fix the key named in the message, or remove `aa-conf-main.json` for defaults |

## Run on another partner
`--pool pa_..:aNNN/bNNN/cNNN --acct <alias>` runs on that partner's folder and account, with no extra settings file.
The car chain does this for every account line in `ac-auto-task/aa-conf-accts.txt`.
