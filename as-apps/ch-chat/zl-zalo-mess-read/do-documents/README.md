# zl-zalo-mess-read

Keeps a private copy of your own Zalo messages on your PC. It reads what Zalo Web already holds in your browser, so it never opens a chat, sends a message or marks anything as seen.

## What it does
It opens its own Chrome window, you scan the Zalo QR once, and from then on it checks your chats every 20 to 60 seconds. New messages, edits and recalls go into a local database and then into sealed files in an "outbox" folder. A second tool (`da-loca-clou-sync`) sends those files to your own cloud folder, encrypted.

## Requirements
- Windows or Linux with Chrome or Edge
- Your own Zalo account and the Zalo app on your phone for the QR scan
- You accept that Zalo does not allow automation (see "Key behavior")

## Quick start
1. Accept the risk once:
```
E:\zz-base-home\as-apps\ch-chat\zl-zalo-mess-read\zig-out\bin\zl-zalo-mess-read.exe setup --yes
```
Output: `ok: risk accepted. Next: zl-zalo-mess-read login`
2. Sign in (scan the QR with your phone when the window shows it):
```
E:\zz-base-home\as-apps\ch-chat\zl-zalo-mess-read\zig-out\bin\zl-zalo-mess-read.exe login
```
3. See the counts:
```
E:\zz-base-home\as-apps\ch-chat\zl-zalo-mess-read\zig-out\bin\zl-zalo-mess-read.exe status
```
Output: `convs 0 · messages 0 · log lines 0 · unsealed 0 · segments 0 · consent yes`

## Key behavior
- Read only. It does not click, type, scroll or send.
- A chat you did not open stays unread for the sender.
- It stops and tells you when Zalo shows a lock, a captcha or "logged in elsewhere".
- Your messages stay on your PC until you run the sync tool.
- Zalo can lock accounts that use tools like this. You take that risk.

## Next
- [HOW-TO.md](HOW-TO.md) every command step by step
- [CONFIG.md](CONFIG.md) every setting
- [UPDATE.md](UPDATE.md) what changed
