# How to use rp-rule-matc
Every command below starts with `E:\zz-base-home\as-apps\ch-chat\rp-rule-matc\zig-out\bin\rp-rule-matc.exe`. Shortened here to `rp-rule-matc`. Writes are a practice run until you add `--live`. Add `--json` to any command for one machine-readable answer.

## Save a rule
1. Pick a rule name: letters, digits, `.` `_` `-` (for example `price`). Pick a channel: `msgr` (Messenger), `zalo`, `site`. The same name can exist once per channel.
2. Run:
```
rp-rule-matc upse --rule price --chan msgr --kw "giá" --kw "bao nhiêu" --body "Chào {name}! Giá từ 100k, bạn cần mẫu nào?" --repl "Xem mẫu|catalog" --repl "Địa chỉ" --live
```
Output: `new price | msgr | price | prio 0 | 2 keyword(s) | active | v1 | live`
3. Run it again with the same words: `same ...`, nothing changes. Change the words: `edit ...`, the version goes up.
- `--kw`: a word or a phrase. Give it several times: any one of them fits. Capital letters and accents do not matter; a phrase must appear as whole words in a row ("giá" does not fit "giáng").
- `--not`: words that switch the rule off (for example `--not "rẻ hơn"`). `--not ""` clears them.
- `--prio`: a number from 0 up. The higher number wins when two rules fit. Default 0.
- `--intn`: a short label for what the customer wants (price, hours). The next app can route by it. Default: the rule name.
- `{name}` in the text becomes the person's name (or `name_dflt`). No other braces.
- `--repl "Title|payload"`: the button text and what comes back when it is tapped. Leave out `|payload` and it becomes `rprm:<rule>:<number>`. `--repl ""` removes all buttons.
- Limits per channel: [CONFIG](CONFIG.md).

## Pause or change one thing
```
rp-rule-matc upse --rule price --chan msgr --stat paused --live
```
Only the flags you give change. A paused rule never answers. Nothing is deleted.

## See what you saved
```
rp-rule-matc list
rp-rule-matc view --rule price --chan msgr
```
`list` also takes `--chan msgr`, `--stat active`, `--limit 20`, `--skip 20`, and shows how many times each rule answered.

## Get the answer for a customer message
```
rp-rule-matc match --chan msgr --evid evt-3 --cid chat-77 --name Lan --msg "giá bao nhiêu vậy shop" --live
```
- `--evid`: the event id of the message. Required. The same id twice gives the same answer.
- `--msg`: the customer's text. Required. Pass it as one argument, never glued into a shell string.
- `--cid`: the chat id. Optional. Only saved if you pass it; the sender needs it to know who to answer.
- Leave out `--name` and nothing about the person is saved.
Output:
```
price | msgr | intent price | keyword bao nhieu | served
Chào Lan! Giá từ 100k, bạn cần mẫu nào?
1. Xem mẫu (catalog)
2. Địa chỉ (rprm:price:2)
```
Exit 0 = an answer. Exit 3 = no rule fits (the question is saved; hand the chat to a person).

## See the questions you could not answer
```
rp-rule-matc miss
```
Output: `msgr | 1 time(s) | last 1796288977819 | ship ve ha noi may ngay sdt #`. The most asked come first. Write a rule for them with `upse`. Phone-like numbers show as `#`.

## Hand the answers to the sender
```
rp-rule-matc outb --after 0 --limit 100
```
One JSON line per answer (only answers, not misses). The line has `seqz`. Next time, use `--after <that number>`. With `--json` you get `items` and `next`.

## Check everything against today's limits
```
rp-rule-matc chek
```
Output: `checked 2 rule(s), 0 finding(s)`. Exit 3 lists each text that is too long, each rule without a usable keyword, two rules with the same keyword and the same priority, and a channel with more active rules than `scan_rows_maxz`.

## Errors
| Message | Fix |
|---|---|
| bad usage | Run `rp-rule-matc help` |
| bad rule id | Use a-z 0-9 . _ -, up to `rulz_byte_maxz` |
| bad keyword list | Each keyword needs a letter or digit; no repeats; within `kwdz_rows_maxz` and `kwdz_byte_maxz` |
| bad answer text | Shorten it to the channel limit; use only `{name}` as a placeholder |
| bad quick reply | Fewer buttons, shorter titles, or a shorter payload |
| bad priority | Use a whole number up to `prio_maxz` |
| rule not found | Check the name and channel with `list` |
| event id reused | The same `--evid` came with a different request; use a new id |
| another run is active | Wait for the other run to end |
| database file clash | `rule.db` is not ours; move it aside |
