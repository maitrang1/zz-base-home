# How to use zl-zalo-mess-read

Every command below is one line. Replace nothing; copy and run it.
Short name used here: `zl` = `E:\zz-base-home\as-apps\ch-chat\zl-zalo-mess-read\zig-out\bin\zl-zalo-mess-read.exe`

## Accept the risk
```
zl setup --yes
```
Output: `ok: risk accepted. Next: zl-zalo-mess-read login`
Zalo does not allow automation. This step records that you know.

## Sign in
```
zl login
```
A Chrome window opens on Zalo. Scan the QR code with the Zalo app on your phone. The window stays signed in for next time.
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
To let the hub run it every 15 minutes, turn on the chain `zl-puls` in the hub (HOW-TO of `ac-auto-task`).

## Pull in old messages
```
zl backfill
```
It reads old messages from Zalo's local data, 20 chats at a time, slowly. Run it again until it reports `0 conv(s)`. Use `--days 30` to take only the last 30 days.

## Write the outbox files now
```
zl seal --force
```
Normally `watch` does this for you. The files land in the `outb` folder under your data folder (see CONFIG.md).

## See the counts
```
zl status
```
Add `--json` for a machine-readable answer.

## When something goes wrong
| Message | What to do |
|---|---|
| risk not accepted | run `zl setup --yes` |
| login needed | run `zl login` and scan the QR |
| halted | open Zalo yourself, clear the lock or captcha, run again |
| data layer not found | Zalo changed its page. Run `zl probe` and send the missing names to the maintainer |
| already running | another `watch` is running. Wait, or run `zl stop` |
| browser start timeout | close Chrome windows that use the reader profile, then run again |
| bad config | fix the key named in the message, or remove `aa-conf-main.json` for defaults |
