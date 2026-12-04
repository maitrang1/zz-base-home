# hf-huma-queu
Keep one clear ticket per chat when a bot hands it to a human.

## What it does
When a bot or rule-matcher can't help, you tell it the handoff happened (`hand`), with a reason and a short context note. A person claims it (`take`, names an owner) and resolves it (`done`) or sends it back to the bot (`back`). It keeps one ticket per chat — none, open, take, or done — and writes one outbox row per change for other apps to read. It never sends anything and never stores the message text, only ids, channel, kind, owner, reason and your own context snippet. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\ch-chat\hf-huma-queu
zig build
```
2. Check it runs:
```
E:\zz-base-home\as-apps\ch-chat\hf-huma-queu\zig-out\bin\hf-huma-queu.exe stat
```
Output (empty folder):
```
hf-huma-queu 0.1.0 | read-only | events 0 | open 0 | taken 0 | done 0 | notify 0 | data E:\.zz-base-home-tena\as-apps\ch-chat\hf-huma-queu
```
3. Hand a chat to a human:
```
E:\zz-base-home\as-apps\ch-chat\hf-huma-queu\zig-out\bin\hf-huma-queu.exe hand --chan msgr --cid c1 --kind hand --evid e1 --reason "angry, wants refund" --ctx "order:1029" --live
```
Output:
```
hand | msgr | chat c1 | owner - | evid e1 | recorded | state open
```
4. Claim it:
```
E:\zz-base-home\as-apps\ch-chat\hf-huma-queu\zig-out\bin\hf-huma-queu.exe hand --chan msgr --cid c1 --kind take --evid e2 --owner linh --live
```
Output:
```
take | msgr | chat c1 | owner linh | evid e2 | recorded | state take
```
5. See the ticket:
```
E:\zz-base-home\as-apps\ch-chat\hf-huma-queu\zig-out\bin\hf-huma-queu.exe show --chan msgr --cid c1
```
Output:
```
take | msgr | chat c1 | owner linh | reason angry, wants refund | since 1767225700000 | ctx order:1029
```

## Key behavior
- It never sends, never times replies, never stores message text.
- The same event id gives the same result and writes nothing new.
- `hand` only from none or done; `take` only from open, needs `--owner`; `done` only from take, needs `--owner`; `back` only from open or take, clears everything — see [CONFIG](CONFIG.md).
- Every transition writes one row another app reads with `outb`.
- `list`/`show` are the queue a human or dashboard reads.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
