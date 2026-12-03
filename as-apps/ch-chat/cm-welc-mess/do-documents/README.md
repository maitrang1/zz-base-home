# cm-welc-mess
Pick the right welcome message and quick-reply buttons when someone clicks your "message us" ad or website button.

## What it does
You save a welcome text and up to a few buttons for each ad or site button (its "source tag"), per channel (Messenger, Zalo, website) and language. When a click comes in, cm-welc-mess picks the best match, fills in the person's name, and writes it down once. If a source has no text of its own, it uses your `*` default and counts the fallback, so you can see which ads still need their own text. It never sends anything: it only chooses. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\ch-chat\cm-welc-mess
zig build
```
2. Check it runs:
```
E:\zz-base-home\as-apps\ch-chat\cm-welc-mess\zig-out\bin\cm-welc-mess.exe stat
```
Output (empty folder):
```
cm-welc-mess 0.1.0 | read-only | templates 0 | active 0 paused 0 | served 0 | fallbacks 0 | data E:\.zz-base-home-tena\as-apps\ch-chat\cm-welc-mess
```
3. Save your default welcome (the `*` source):
```
E:\zz-base-home\as-apps\ch-chat\cm-welc-mess\zig-out\bin\cm-welc-mess.exe upse --tag * --chan msgr --lang vi --body "Xin chào {name}! Mình giúp được gì?" --repl "Xem giá|price" --repl "Địa chỉ" --live
```
Output:
```
new * | msgr | vi | active | v1 | live
```
4. Ask for a welcome, as if someone clicked ad `ad-spring`:
```
E:\zz-base-home\as-apps\ch-chat\cm-welc-mess\zig-out\bin\cm-welc-mess.exe pick --tag ad-spring --chan msgr --evid evt-1 --name Lan
```
Output (practice run, nothing saved):
```
ad-spring | msgr | vi | template 1 level 2 | dry-run
Xin chào Lan! Mình giúp được gì?
1. Xem giá (price)
2. Địa chỉ (cmwm:ad-spring:2)
```
Add `--live` to save it.

## Key behavior
- It never sends. Another app reads what it saved with `outb`.
- The same event id gives the same welcome and saves nothing new.
- The same chat is not welcomed twice within 24 hours (change `quie_hour`).
- Every welcome is marked as a bot message, so the sender can add the bot label.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
