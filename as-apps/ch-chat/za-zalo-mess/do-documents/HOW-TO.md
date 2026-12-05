# How to use za-zalo-mess

Every command below is one line. Replace nothing; copy and run it.
Short name used here: `zl` = `E:\zz-base-home\as-apps\ch-chat\za-zalo-mess\zig-out\bin\za-zalo-mess.exe`

## Set your partner and accounts
Open `aa-conf-main.json` and fill `part_iden` (the partner id from `pn-part-dire`) and `part_fold` (the `fold` shown by `pn-part-dire view <email>`). Every command except `help` stops with `partner not set` until both are filled.
`acct_list` lists your Zalo accounts, one 4-character alias each (default `["a001"]`). With more than one account, add `--acct <alias>` to `login`, `probe`, `shape` and `migr`. `watch`, `backfill` and `seal` go through all accounts in turn (`watch` then needs `--max-checks N`).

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
It runs until you stop it. To stop it from another window:
```
zl stop
```
The hub chain `data-flow` runs `zalo-mess`, then `loca-driv` (copies the new `ndjs` files to your Drive, read-only share). Turn it off in the hub to stop both.

## Pull in old messages
```
zl backfill
```
It reads old messages from Zalo's local data, 20 chats at a time, slowly. Run it again until it reports `0 conv(s)`. Use `--days 30` to take only the last 30 days.

To read the whole history again (fills names and links of messages stored earlier), add `--force`. It reads up to `fill_page_maxz` of the newest messages per chat, so raise that setting (up to 5000) for a big chat. Then run `zl names --live` and `zl seal --force`.

## Write the message files now
```
zl seal --force
```
Normally `watch` does this for you. The files land in `ndjs/yyyy/mm/` in your partner folder (see CONFIG.md). Each line carries the account and the media links (links only, nothing is downloaded).

## See the counts
```
zl status
```
Add `--json` for a machine-readable answer.

## Move your old data in
```
zl migr
```
Dry-run: it counts what would move from the old folder (`<data root>\as-apps\ch-chat\zl-zalo-mess`, or pass `--from <folder>`). To do it for real:
```
zl migr --live --acct a001
```
It copies the old message rows into `data/st-mess-rawz.db`, moves the Chrome profile to `prof/<acct>/` and the old files to `ndjs/yyyy/mm/`. Nothing is deleted: the old `mess.db` stays where it was. Run it only while `watch` is stopped.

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

## When something goes wrong
| Message | What to do |
|---|---|
| partner not set | fill `part_iden` and `part_fold` in `aa-conf-main.json` |
| risk not accepted | run `zl setup --yes` |
| login needed | run `zl login` and scan the QR |
| halted | open Zalo yourself, clear the lock or captcha, run again |
| data layer not found | Zalo changed its page. Run `zl probe` and send the missing names to the maintainer |
| already running | another `watch` is running. Wait, or run `zl stop` |
| browser start timeout | close Chrome windows that use the reader profile, then run again |
| bad config | fix the key named in the message, or remove `aa-conf-main.json` for defaults |
