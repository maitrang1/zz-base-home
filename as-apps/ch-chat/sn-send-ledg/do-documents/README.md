# sn-send-ledg

The one door every outgoing message goes through.

## What it does
You give it a send job: who, which channel, what text, and a unique key. It checks the rules (guards such as "has this person agreed?" and "does the text carry the bot label?"), checks the daily cap, writes a "pending" line, calls the channel's sender once, and writes the result. Send the same key twice and the second one does nothing. If something goes wrong and nobody can tell whether the message left, the key is frozen until you check by hand.

## Requirements
Windows, Linux or macOS. The guard programs named in the config (by default `cn-cons-ledg` and `ai-labe-stam`) and a sender program per channel.

## Quick start
1. Try a send without sending (nothing is saved):
```
E:\zz-base-home\as-apps\ch-chat\sn-send-ledg\zig-out\bin\sn-send-ledg.exe send --idem order-1001 --chan email --cont u1 --purp mark --kind mesg --text "Hello"
```
2. When it looks right, add `--live`.

## Key behavior
- No sender set for a channel, or no daily cap: it refuses.
- A guard that says no, or cannot run: it refuses.
- It never sends the same key twice, and never retries on its own.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
