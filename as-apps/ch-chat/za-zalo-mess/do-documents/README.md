# za-zalo-mess

Keeps a private copy of your own Zalo messages on your PC. It reads what Zalo Web already holds in your browser, so it never opens a chat, sends a message or marks anything as seen.

## What it does
It opens its own Chrome window, you scan the Zalo QR once, and from then on it checks your chats every 3 to 5 minutes. It can keep that one Chrome open all day, off to the side, and start a fresh one every 12 hours. New messages, edits and recalls go into a local database (`data/st-mess-rawz.db`). Photo, video and file messages keep their media links (links only, nothing is downloaded). Several Zalo accounts work side by side, each with its own Chrome profile. Everything sits in one folder per partner. Other apps on the same PC read the database, read-only.

## Requirements
- Windows or Linux with Chrome or Edge
- Your own Zalo account and the Zalo app on your phone for the QR scan
- You accept that Zalo does not allow automation (see "Key behavior")

## Quick start
0. Make `aa-conf-a001.json` for your partner (see CONFIG.md) and add `--conf aa-conf-a001.json` to the commands. Then:
1. Accept the risk once:
```
E:\zz-base-home\as-apps\ch-chat\za-zalo-mess\zig-out\bin\za-zalo-mess.exe setup --yes
```
Output: `ok: risk accepted. Next: za-zalo-mess login`
2. Sign in (scan the QR with your phone when the window shows it):
```
E:\zz-base-home\as-apps\ch-chat\za-zalo-mess\zig-out\bin\za-zalo-mess.exe login
```
3. See the counts:
```
E:\zz-base-home\as-apps\ch-chat\za-zalo-mess\zig-out\bin\za-zalo-mess.exe status
```
Output: `accounts 1 · convs 0 · messages 0 · media links 0 · version lines 0 · consent yes`

## Key behavior
- Read only. It does not click, type, scroll or send.
- A chat you did not open stays unread for the sender.
- It stops and tells you when Zalo shows a lock, a captcha or "logged in elsewhere".
- Your messages stay on your PC. This app never uploads anything.
- Zalo can lock accounts that use tools like this. You take that risk.

## Next
- [HOW-TO.md](HOW-TO.md) every command step by step
- [CONFIG.md](CONFIG.md) every setting
- [UPDATE.md](UPDATE.md) what changed
