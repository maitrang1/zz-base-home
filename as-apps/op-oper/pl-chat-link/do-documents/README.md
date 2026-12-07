# pl-chat-link
Track each chat order's pay link from ask to paid, with the message to send at every step.

## What it does
A customer on Zalo, Messenger or your site chat wants to pay. You record the ask (order ref, chat, amount), make a payOS pay link, record it here, and the app gives you the message with the link to send. When payOS reports the money, you record it and get the thank-you message. If the amount is wrong, the order is flagged for you, never marked paid. Cancelled or expired links get their own message, and the customer can ask again. Every write is a practice run until you add `--live`.

## Requirements
Windows, Linux or macOS, 64-bit. Zig 0.17.0 to build it. No internet needed. A payOS account to make the links (by hand or with `os-payo-webs`).

## Quick start
1. Build it:
```
cd E:\zz-base-home\as-apps\op-oper\pl-chat-link
zig build
```
2. Check it runs:
```
E:\zz-base-home\as-apps\op-oper\pl-chat-link\zig-out\bin\pl-chat-link.exe stat
```
Output (empty folder):
```
pl-chat-link 0.1.0 | read-only | events 0 | orders 0 | want 0 | link 0 | paid 0 | canc 0 | expd 0 | mismatch 0 | received 0 | notify 0 | data E:\.zz-base-part\as-apps\op-oper\pl-chat-link
```
3. A Zalo customer asks to pay 150,000đ for order SO-1029:
```
E:\zz-base-home\as-apps\op-oper\pl-chat-link\zig-out\bin\pl-chat-link.exe even --evid z-501 --kind ask --ord SO-1029 --chan zalo --cid 7781 --amnt 150000 --desc SO1029 --live
```
Output:
```
ask | order SO-1029 | now want | evid z-501 | recorded
```
4. You made the payOS link (order code 1029001). Record it and get the message to send:
```
E:\zz-base-home\as-apps\op-oper\pl-chat-link\zig-out\bin\pl-chat-link.exe even --evid k-1 --kind link --ord SO-1029 --url https://pay.payos.vn/web/3f9a2c --code 1029001 --live
```
Output:
```
link | order SO-1029 | now link | evid k-1 | recorded | text: Link thanh toán đơn SO-1029 (150.000đ): https://pay.payos.vn/web/3f9a2c
```
5. payOS reports the money:
```
E:\zz-base-home\as-apps\op-oper\pl-chat-link\zig-out\bin\pl-chat-link.exe even --evid wh-88 --kind paid --code 1029001 --amnt 150000 --live
```
Output:
```
paid | order SO-1029 | now paid | evid wh-88 | recorded | text: Đã nhận 150.000đ cho đơn SO-1029. Cảm ơn bạn!
```

## Key behavior
- Wrong steps are refused: no link before an ask, no payment before a link, no cancel after payment.
- A different amount is flagged as `misz` (exit code 3), never as paid.
- Each payOS order code is used once, ever.
- Safe to repeat: the same event id with the same data changes nothing.
- It never calls payOS and never messages anyone: other apps read the messages from `outb`.

## Next
- Every task step by step: `HOW-TO.md`
- Every setting: `CONFIG.md`
- What changed: `UPDATE.md`
