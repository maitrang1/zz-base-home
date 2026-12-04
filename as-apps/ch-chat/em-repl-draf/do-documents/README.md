# em-repl-draf
Keep the queue of customer messages and reviews that need a written reply, with AI drafts a person checks and sends.

## What it does
When no keyword rule answers a chat message (Messenger, Zalo, website, email), or a customer leaves a review (Google Business Profile, Facebook page, marketplace shop), you add it here (`add`). Each item gets a due time: 1 hour for a chat, 24 hours for a review. If you turn AI on, `draf` writes a draft in your shop's tone through the Claude Code CLI (or a local llama.cpp). A person reads it, fixes it (`edit`), sends it in the real channel, and records that (`mark`). It never sends anything itself. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. For AI drafts: the Claude Code CLI signed in (`claude`), or `llama-cli` with a model. No internet needed without AI.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\ch-chat\em-repl-draf
zig build
```
2. Check it runs:
```
E:\zz-base-home\as-apps\ch-chat\em-repl-draf\zig-out\bin\em-repl-draf.exe stat
```
Output (empty folder):
```
em-repl-draf 0.1.0 | read-only | ai off (0/50 today) | items 0 | new 0 | draft 0 | sent 0 | drop 0 | late 0 | notify 0 | data E:\.zz-base-home-tena\as-apps\ch-chat\em-repl-draf
```
3. Add a review that needs a reply:
```
E:\zz-base-home\as-apps\ch-chat\em-repl-draf\zig-out\bin\em-repl-draf.exe add --kind revi --chan gbiz --cid r77 --evid g-901 --star 2 --text "Food was cold and slow" --live
```
Output:
```
add | revi | gbiz | cid r77 | evid g-901 | due 2026-12-01 00:53Z | recorded
```
4. Write the reply yourself (AI off), or turn AI on and run `draf --live`:
```
E:\zz-base-home\as-apps\ch-chat\em-repl-draf\zig-out\bin\em-repl-draf.exe edit --evid g-901 --text "Sorry about the cold food. Please message us so we can make it right." --live
```
5. Send it in Google, then record it:
```
E:\zz-base-home\as-apps\ch-chat\em-repl-draf\zig-out\bin\em-repl-draf.exe mark --evid g-901 --kind sent --owner ana --live
```
Output:
```
sent | revi | gbiz | cid r77 | evid g-901 | source hand | ai yes | owner ana | recorded
```

## Key behavior
- It never sends. A person is always the sender (`mark --kind sent --owner`).
- AI is off until you turn it on in [CONFIG](CONFIG.md). A practice run of `draf` never calls AI.
- AI never sees tools or files: Claude runs with `--tools ""`. Customer text is passed as data, never as instructions.
- Review prompts forbid offering money, gifts or discounts for changing a review.
- The outbox (`outb`) says whether AI wrote any of a reply, so the send step can add the AI label. It never carries text.
- `purg` blanks old customer text after 30 days.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
