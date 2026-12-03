# rp-rule-matc
Answer common customer questions in chat with your own ready-made replies, and see the questions you have no answer for.

## What it does
You write rules: a few keywords and the reply to send (text plus up to a few buttons), per channel (Messenger, Zalo, website). When a customer message comes in, rp-rule-matc finds the best rule, fills in the person's name, and writes the answer down once. It ignores capital letters, accents and punctuation, so "GIÁ bao nhiêu?" matches the keyword "giá". If no rule fits, it saves the (cleaned) question and tells you, so you know which rule to write next. It never sends anything: it only chooses. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed.

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\ch-chat\rp-rule-matc
zig build
```
2. Check it runs:
```
E:\zz-base-home\as-apps\ch-chat\rp-rule-matc\zig-out\bin\rp-rule-matc.exe stat
```
Output (empty folder):
```
rp-rule-matc 0.1.0 | read-only | rules 0 | active 0 paused 0 | messages 0 | answered 0 missed 0 | data E:\.zz-base-home-tena\as-apps\ch-chat\rp-rule-matc
```
3. Save your first rule (any of the keywords fits):
```
E:\zz-base-home\as-apps\ch-chat\rp-rule-matc\zig-out\bin\rp-rule-matc.exe upse --rule price --chan msgr --kw "giá" --kw "bao nhiêu" --body "Chào {name}! Giá từ 100k, bạn cần mẫu nào?" --repl "Xem mẫu|catalog" --repl "Địa chỉ" --live
```
Output:
```
new price | msgr | price | prio 0 | 2 keyword(s) | active | v1 | live
```
4. Ask for the answer to a customer message:
```
E:\zz-base-home\as-apps\ch-chat\rp-rule-matc\zig-out\bin\rp-rule-matc.exe match --chan msgr --evid evt-1 --msg "Cho mình hỏi GIÁ bao nhiêu ạ?" --name Lan
```
Output (practice run, nothing saved):
```
price | msgr | intent price | keyword bao nhieu | dry-run
Chào Lan! Giá từ 100k, bạn cần mẫu nào?
1. Xem mẫu (catalog)
2. Địa chỉ (rprm:price:2)
```
Add `--live` to save it. When no rule fits, the exit code is 3.

## Key behavior
- It never sends. Another app reads what it saved with `outb`.
- The same event id gives the same answer and saves nothing new.
- Best rule: highest priority first, then the longest keyword, then the rule name.
- A question with no rule is saved in cleaned form (long digit runs hidden) and shown by `miss`.
- Every answer is marked as a bot message, so the sender can add the bot label.

## Next
[HOW-TO](HOW-TO.md) · [CONFIG](CONFIG.md) · [UPDATE](UPDATE.md)
