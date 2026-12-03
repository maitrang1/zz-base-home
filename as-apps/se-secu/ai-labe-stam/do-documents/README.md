# ai-labe-stam

Adds a clear "sent by a bot / made by AI" line to your outgoing messages, posts and ad text.

## What it does
You give it a text and a channel. It puts the right label in front of the text (or at the end, if you choose) and prints the result. Each channel can have its own wording, language and length limit. Stamping the same text twice never doubles the label. If the labeled text would be too long for the channel, it stops and tells you. It never cuts your text or drops the label.

## Requirements
Windows, Linux or macOS. No install, no internet.

## Quick start
1. Stamp a message:
```
E:\zz-base-home\as-apps\se-secu\ai-labe-stam\zig-out\bin\ai-labe-stam.exe stam --chan zalo_oa --kind mesg --text "Xin chao"
```
Output:
```
Nội dung được gửi tự động bởi chatbot.

Xin chao
```
2. Check a text:
```
E:\zz-base-home\as-apps\se-secu\ai-labe-stam\zig-out\bin\ai-labe-stam.exe chek --chan zalo_oa --kind mesg --text "Hello"
```
Output: `no label` (exit code 3).

## Key behavior
- The bot label is always added. `--ai` adds the longer wording for AI-written text.
- Without `--live` nothing is saved. With `--live` it adds one line to a log (time, channel, a fingerprint of the text; never the text).
- Unknown channel, wrong kind or a text over the limit: it stops with exit code 4 and prints nothing.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
