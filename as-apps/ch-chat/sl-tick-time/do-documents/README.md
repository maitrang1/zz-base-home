# sl-tick-time
Time how long each chat waits for a reply, and get warned before you miss your own target.

## What it does
You tell it when a customer writes (`in`) and when you reply (`out`) or close the chat with no reply needed (`done`), per channel (Messenger, Zalo, website, mail). It only counts your open hours — a message at 9pm does not start ticking until you open. When a wait nears, passes, or doubles your target reply time, it writes an alert. It never sends anything and never stores the message text, only who wrote, when, and which chat. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\ch-chat\sl-tick-time
zig build
```
2. Check it runs:
```
E:\zz-base-home\as-apps\ch-chat\sl-tick-time\zig-out\bin\sl-tick-time.exe stat
```
Output (empty folder):
```
sl-tick-time 0.1.0 | read-only | events 0 | chats 0 | waiting 0 | alerts 0 | data E:\.zz-base-home-tena\as-apps\ch-chat\sl-tick-time
```
3. Record a customer message:
```
E:\zz-base-home\as-apps\ch-chat\sl-tick-time\zig-out\bin\sl-tick-time.exe even --chan msgr --cid chat-77 --kind in --evid evt-1 --live
```
Output:
```
in | msgr | chat chat-77 | who - | 2026-12-03 09:00 | evid evt-1 | recorded | waiting since 2026-12-03 09:00
```
4. See who is still waiting:
```
E:\zz-base-home\as-apps\ch-chat\sl-tick-time\zig-out\bin\sl-tick-time.exe wait
```
Exit code 3 means at least one chat is past its target. Record the reply to clear it:
```
E:\zz-base-home\as-apps\ch-chat\sl-tick-time\zig-out\bin\sl-tick-time.exe even --chan msgr --cid chat-77 --kind out --evid evt-2 --live
```

## Key behavior
- It never sends. It never stores the message text.
- The same event id gives the same result and writes nothing new.
- The wait clock runs only in your open hours (time zone, hours, weekdays) — see [CONFIG](CONFIG.md).
- `scan` writes each alert level (warn, breach, escalate) once per wait; another app reads them with `outb`.
- `repo` shows how often you actually answered on time.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
