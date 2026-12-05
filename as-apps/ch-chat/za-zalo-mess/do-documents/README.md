# za-zalo-mess

Keeps a private copy of your own Zalo messages on your PC. It reads what Zalo Web already holds in your browser, so it never opens a chat, sends a message or marks anything as seen.

## What it does
It opens its own Chrome window, you scan the Zalo QR once, and from then on it checks your chats every 20 to 60 seconds. New messages, edits and recalls go into a local database and then into sealed `.ndj` files in an `ndjs/yyyy/mm/` folder. Photo, video and file messages keep their media links (links only, nothing is downloaded). Several Zalo accounts work side by side, each with its own Chrome profile. Everything sits in one folder per partner. The sync tools (`da-loca-clou`, `da-loca-driv`) ship the files later.

## Requirements
- Windows or Linux with Chrome or Edge
- Your own Zalo account and the Zalo app on your phone for the QR scan
- You accept that Zalo does not allow automation (see "Key behavior")

## Quick start
0. Fill `part_iden` and `part_mail` in `aa-conf-main.json` (see CONFIG.md). Then:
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
Output: `accounts 1 · convs 0 · messages 0 · media links 0 · version lines 0 · unsealed 0 · segments 0 · consent yes`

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
