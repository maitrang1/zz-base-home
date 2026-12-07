# How to use pl-chat-link
Every command below starts with the full program path. Writes are practice runs until you add `--live`.

## Record an ask
1. Use the shop's order ref (`--ord`), like `SO-1029`. Letters, digits and `. _ : -` only.
2. Pick the chat: `--chan` `zalo`, `msgr` (Messenger) or `site`, and `--cid` the chat or customer id there.
3. Give the amount in whole VND (`--amnt 150000`) and, if you like, a short description without accents (`--desc SO1029`, up to 25 characters, the text payOS shows on the transfer).
4. Give an event id (`--evid`): the chat message id, so a resend counts once.
```
E:\zz-base-home\as-apps\op-oper\pl-chat-link\zig-out\bin\pl-chat-link.exe even --evid z-501 --kind ask --ord SO-1029 --chan zalo --cid 7781 --amnt 150000 --desc SO1029
```
Output:
```
ask | order SO-1029 | now want | evid z-501 | dry-run
```
5. Run it again with `--live` to save it. Add `--at` with the time in milliseconds if it happened earlier.

## Record the pay link
1. Make the link in payOS (or with `os-payo-webs` job `link-create` with `--price 150000 --desc SO1029`). Note the checkout link and its order code.
2. Record it. Add `--expi` with the expiry time in milliseconds if the link has one:
```
E:\zz-base-home\as-apps\op-oper\pl-chat-link\zig-out\bin\pl-chat-link.exe even --evid k-1 --kind link --ord SO-1029 --url https://pay.payos.vn/web/3f9a2c --code 1029001 --live
```
Output:
```
link | order SO-1029 | now link | evid k-1 | recorded | text: Link thanh toán đơn SO-1029 (150.000đ): https://pay.payos.vn/web/3f9a2c
```
3. Send the text after `text:` to the customer (or let your sender read it from `outb`).

## Record a payment
Use the order ref (`--ord`) or the payOS order code (`--code`), and the amount received:
```
E:\zz-base-home\as-apps\op-oper\pl-chat-link\zig-out\bin\pl-chat-link.exe even --evid wh-88 --kind paid --code 1029001 --amnt 150000 --live
```
Output:
```
paid | order SO-1029 | now paid | evid wh-88 | recorded | text: Đã nhận 150.000đ cho đơn SO-1029. Cảm ơn bạn!
```
If the amount is not the asked amount, the order becomes `misz`, the program ends with exit code 3 and there is no thank-you text: check it with the customer.

## Cancel or expire a link
```
E:\zz-base-home\as-apps\op-oper\pl-chat-link\zig-out\bin\pl-chat-link.exe even --evid c-1 --kind canc --ord SO-1029 --live
```
Use `--kind expd` when payOS says the link expired. Each gives a message for the customer. To pay later, record a new ask for the same order: it starts round 2 and needs a new link with a new order code. Cancel the link in payOS too (`os-payo-webs` job `link-cancel`).

## Record many events from a file
1. Put one event per line in a `.jsonl` file:
```
{"evid":"a-1","kind":"ask","ord":"SO-1030","chan":"msgr","cid":"p55","amnt":89000,"at":1796000000000}
{"evid":"a-2","kind":"canc","ord":"SO-1030","at":1796000060000}
```
2. Try it:
```
E:\zz-base-home\as-apps\op-oper\pl-chat-link\zig-out\bin\pl-chat-link.exe load --file E:\path\to\events.jsonl
```
Output:
```
load | E:\path\to\events.jsonl | lines 2 | done 2 | mismatch 0 | repeat 0 | dry-run
```
3. Save it: add `--live`. One bad line or event stops the whole file and names it; nothing is saved.

## See your orders
List, newest change first. Filter with `--stat` (want, link, paid, misz, canc, expd) or `--chan`:
```
E:\zz-base-home\as-apps\op-oper\pl-chat-link\zig-out\bin\pl-chat-link.exe list --stat link
```
One order in full, with every event. Use `--ord` or `--code`:
```
E:\zz-base-home\as-apps\op-oper\pl-chat-link\zig-out\bin\pl-chat-link.exe show --ord SO-1029
```
Output:
```
SO-1029 | paid | zalo:7781 | amount 150000 | paid 150000 | desc SO1029 | code 1029001 | expires 0 | round 1 | https://pay.payos.vn/web/3f9a2c
  ask > want | amount 150000 | code 0 | evid z-501 | at 1796606946245
  link > link | amount 0 | code 1029001 | evid k-1 | at 1796606946491
  paid > paid | amount 150000 | code 1029001 | evid wh-88 | at 1796606946605
```

## Let other apps send the messages
```
E:\zz-base-home\as-apps\op-oper\pl-chat-link\zig-out\bin\pl-chat-link.exe outb --after 0
```
Each line is one change, with the chat, the chat id and the text to send. Keep the last `seqz` and pass it as `--after` next time.

## Errors
| Message | Fix |
|---|---|
| wrong order state | Check the order with `show`. A link needs an ask first; a payment needs a link. |
| bad link | Use the payOS checkout link (https on a host in `link_host_list`). |
| bad description | Short text without accents, up to 25 characters. |
| order code in use | Each payOS order code goes on one link only. Use the new link's code. |
| order not found | Check the ref or code with `list`. |
| event id reused | The same id came with other data. Use a new id. |
| another run is active | Wait for the other run to end. |
