# How to use cm-welc-mess
Every command below starts with `E:\zz-base-home\as-apps\ch-chat\cm-welc-mess\zig-out\bin\cm-welc-mess.exe`. Shortened here to `cm-welc-mess`. Writes are a practice run until you add `--live`. Add `--json` to any command for one machine-readable answer.

## Save a welcome for one ad or button
1. Pick a tag: letters, digits, `.` `_` `-` (for example `ad-spring`). Use `*` for the default.
2. Run:
```
cm-welc-mess upse --tag ad-spring --chan msgr --lang vi --body "Chào {name}! Ưu đãi mùa xuân đang chờ bạn." --repl "Xem giá|price" --repl "Đặt lịch" --live
```
Output: `new ad-spring | msgr | vi | active | v1 | live`
3. Run it again with the same words: `same ...`, nothing changes. Change the words: `edit ...`, the version goes up.
- `{name}` in the text becomes the person's name (or `name_dflt`). No other braces.
- `--repl "Title|payload"`: the button text and what comes back when it is tapped. Leave out `|payload` and it becomes `cmwm:<source tag>:<number>`.
- Channels: `msgr` (Messenger), `zalo`, `site`. Limits per channel: [CONFIG](CONFIG.md).

## Pause or change one thing
```
cm-welc-mess upse --tag ad-spring --chan msgr --lang vi --stat paused --live
```
Only the flags you give change. A paused template is never used. Nothing is deleted.

## See what you saved
```
cm-welc-mess list
cm-welc-mess view --tag ad-spring --chan msgr --lang vi
```
`list` also takes `--chan msgr`, `--stat active`, `--limit 20`, `--skip 20`.

## Get a welcome for a click
```
cm-welc-mess pick --tag ad-spring --chan msgr --evid evt-1 --cid chat-77 --name Lan --live
```
- `--evid`: the event id from the click. Required. The same id twice gives the same welcome.
- `--cid`: the chat id. Optional. With it, one chat is welcomed once per `quie_hour`.
- `--lang vi`: the person's language. Leave out for `lang_dflt`.
- Leave out `--name` and nothing about the person is saved.
- Search order: this tag and language, this tag in `lang_dflt`, `*` in this language, `*` in `lang_dflt`.
Output:
```
ad-spring | msgr | vi | template 2 level 0 | served
Chào Lan! Ưu đãi mùa xuân đang chờ bạn.
```

## See which ads still need their own text
```
cm-welc-mess miss
```
Output: `site-hero | msgr | level 2 | 1 time(s) | last 1796277668678`. Level 0 never shows: it means the ad has its own text.

## Hand the welcomes to the sender
```
cm-welc-mess outb --after 0 --limit 100
```
One JSON line per welcome. The last one has `seqz`. Next time, use `--after <that number>`. With `--json` you get `items` and `next`.

## Check everything against today's limits
```
cm-welc-mess chek
```
Output: `checked 2 template(s), 0 finding(s)`. Exit 3 lists each text that is too long or a channel with no `*` default. Run it after you change a limit in `aa-conf-main.json`.

## Errors
| Message | Fix |
|---|---|
| bad usage | Run `cm-welc-mess help` |
| bad source tag | Use a-z 0-9 . _ - or `*`, up to `tagz_byte_maxz` |
| bad message text | Shorten it to the channel limit; use only `{name}` as a placeholder |
| bad quick reply | Fewer buttons, shorter titles, or a shorter payload |
| no template fits | Save a `*` default for that channel |
| welcome held back | The chat was welcomed lately; wait or set `quie_hour` to 0 |
| event id reused | The same `--evid` came with a different request; use a new id |
| another run is active | Wait for the other run to end |
| database file clash | `welc.db` is not ours; move it aside |
