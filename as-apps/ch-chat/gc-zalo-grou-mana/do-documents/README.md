# gc-zalo-grou-mana
Run your shop's Zalo groups from one book: who should be in, what to post and when, and the group rules, all at a human pace.

## What it does
You keep one row per Zalo group (customers, dealers, workers, repeat buyers), a list of who should be in, out or deputy, and posts with a date. `push` works out what is due now and hands each job to the right tool: posts and rules go through `sn-send-ledg` (the one send path, with its guards and caps), member changes and pins go to `za-zalo-webs` (the Zalo Web agent). It waits for open hours, keeps posts spaced out, and caps member changes per Zalo account per day. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. For real runs: `sn-send-ledg` with a `zalo_grou` channel, and `za-zalo-webs` signed in to your Zalo account (see [HOW-TO](HOW-TO.md)). No internet needed for the book itself.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\ch-chat\gc-zalo-grou-mana
zig build
```
2. Check it runs:
```
E:\zz-base-home\as-apps\ch-chat\gc-zalo-grou-mana\zig-out\bin\gc-zalo-grou-mana.exe stat
```
3. Add a group (the name exactly as Zalo shows it):
```
E:\zz-base-home\as-apps\ch-chat\gc-zalo-grou-mana\zig-out\bin\gc-zalo-grou-mana.exe grup --gid tho-hn --name "Thợ điện HN" --audi work --rule "1. Be kind" --live
```
Output:
```
grup | tho-hn | Thợ điện HN | work | acct main | rules v1 (sent v0, pinned v0) | actv | new | recorded
```
4. Add a member and a post:
```
E:\zz-base-home\as-apps\ch-chat\gc-zalo-grou-mana\zig-out\bin\gc-zalo-grou-mana.exe memb --gid tho-hn --who "0901234567" --want in --live
E:\zz-base-home\as-apps\ch-chat\gc-zalo-grou-mana\zig-out\bin\gc-zalo-grou-mana.exe post --gid tho-hn --pid p1 --text "Sale 20% hôm nay" --live
```
5. See what is due (practice run, starts no tool):
```
E:\zz-base-home\as-apps\ch-chat\gc-zalo-grou-mana\zig-out\bin\gc-zalo-grou-mana.exe push
```
Output:
```
push | rule | tho-hn | Thợ điện HN | v1 | via sn-send-ledg | would run
push | post | tho-hn | Thợ điện HN | p1 | via sn-send-ledg | would run
push | addm | tho-hn | Thợ điện HN | *******567 | via za-zalo-webs | would run
```

## Key behavior
- It never sends or opens Zalo itself. Posts always pass the send path's guards, caps and keys; the same post never goes out twice.
- Nothing runs outside open hours (8:00-21:00 Vietnam time by default). At most 2 posts per group per day, 2 hours apart, and 20 member changes per Zalo account per day.
- Add only people who agreed to join. Never add bought or scraped numbers.
- Phone numbers print masked (`*******567`). The outbox never carries post text.
- `purg` blanks old names of members who left and the text of finished posts after 90 days.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
