# How to use gc-zalo-grou-mana
Every command below starts with `E:\zz-base-home\as-apps\ch-chat\gc-zalo-grou-mana\zig-out\bin\gc-zalo-grou-mana.exe`. Shortened here to `gc-zalo-grou-mana`. Writes are a practice run until you add `--live`. Add `--json` to any command for one machine-readable answer.

## Set up once
1. Sign in to Zalo in `za-zalo-webs` (its own guide). Note the account id (`main` by default).
2. In Zalo on your phone, set each group to "only leaders and deputies may post" if you want that. Zalo Web cannot change it.
3. Add a `zalo_grou` channel to `sn-send-ledg`'s `aa-conf-main.json` (`chan_list`), so posts can reach groups:
```
{"chan_name":"zalo_grou","kind_list":["post"],"cap_dayz":10,"gard_list":[["lw-clai-chec","chek","--text","{text}"]],"send_argv":["gc-zalo-grou-mana","relay","--gid","{cont}","--text","{text}","--live"]}
```
`lw-clai-chec` blocks banned ad claims (add `--conf <its aa-conf-main.json>` to use your own lists). Don't add `ai-labe-stam` here: it has no `zalo_grou` channel and would block every post. Use the full path to `gc-zalo-grou-mana.exe` if it is not on your PATH. In the same file set `"cmdz_secs_maxz":300`: a post through Zalo Web takes longer than the default 30 seconds, and a timeout leaves the send "unsure" until you settle it by hand.
4. Check it: `sn-send-ledg chan` lists `zalo_grou`.

## Add or change a group
```
gc-zalo-grou-mana grup --gid tho-hn --name "Thợ điện HN" --audi work --acct main --rule "1. Be kind" --live
gc-zalo-grou-mana grup --gid tho-hn --stat paus --live
```
- `--gid`: your short id (letters, digits, `.` `_` `:` `@` `+` `-`).
- `--name`: the group name exactly as Zalo shows it. Rename the group in Zalo? Change it here too.
- `--audi`: `cust` customers, `deal` dealers, `work` workers, `repe` repeat buyers, `othr`.
- `--rule`: new rules text. Each new text is a new version: `push` posts it, then pins it.
- `--stat paus`: `push` skips the group. `actv` turns it back on.

## Say who should be in
```
gc-zalo-grou-mana memb --gid tho-hn --who "0901234567" --want in --live
gc-zalo-grou-mana memb --gid tho-hn --who "Anh Tuấn" --want depu --live
gc-zalo-grou-mana memb --gid tho-hn --who "Mai" --want out --have in --live
```
- `--who`: the name or phone Zalo search finds.
- `--want`: `in`, `out` or `depu` (deputy).
- `--have`: what you know is true now: `unkn` (default), `in`, `out`, `depu`. `push` fixes the gap: add, remove or make deputy. Zalo Web cannot remove a deputy role, so `want in` + `have depu` does nothing.

## Put posts on the calendar
```
gc-zalo-grou-mana post --gid tho-hn --pid p-2026-12-05 --text "Hàng mới về" --when 1796500000000 --live
```
- `--when`: UTC milliseconds; leave it out for now. The post goes out at or after that time, inside open hours.
- A post id goes out once. The same id with other text is refused: drop it and use a new id.
- Text may not start with `--`.

## Add many from a file
One JSON object per line:
```
{"type":"memb","gid":"tho-hn","who":"Lan","want":"in"}
{"type":"post","gid":"tho-hn","pid":"p2","text":"Hàng mới về","when":1796500000000}
```
```
gc-zalo-grou-mana load --file list.jsonl --live
```
All or nothing: one bad line, an unknown group or a clashing post id, and nothing is written. The message names the line.

## Push what is due
```
gc-zalo-grou-mana push
gc-zalo-grou-mana push --live
gc-zalo-grou-mana push --gid tho-hn --limit 3 --live
```
Order: new rules post, rules pin, due posts (soonest first), member changes. Up to `--limit` acts (default 5).
Output:
```
push | rule | tho-hn | Thợ điện HN | v1 | via sn-send-ledg | done
push | post | tho-hn | Thợ điện HN | p1 | via sn-send-ledg | done
push | addm | tho-hn | Thợ điện HN | *******567 | via za-zalo-webs | done
```
- `done`: the tool said it worked.
- `blocked`: the tool said no for now (guard, cap, login). No try is counted; next run tries again.
- `failed`: counts a try. After 3 failed tries a post turns `fail`.
- `skipped`: you changed that row while the tool ran. Your change wins.
- Held acts (closed hours, caps, gaps) wait for a later run. They are not errors.

## Check the book
```
gc-zalo-grou-mana show --gid tho-hn
gc-zalo-grou-mana list --kind grup
gc-zalo-grou-mana list --kind todo
gc-zalo-grou-mana list --kind sent --gid tho-hn
```
`--kind`: `grup`, `memb`, `todo` (member gaps), `wait` (default), `sent`, `fail`, `drop`.
Output (`show`):
```
grup | tho-hn | Thợ điện HN | work | acct main | rules v1 (sent v1, pinned v1) | actv
members | in 1 | out 0 | deputies 0 | unknown 0 | todo 0 | posts waiting 0
rules |
1. Be kind
```

## Fix things
```
gc-zalo-grou-mana mark --pid p1 --kind drop --live
gc-zalo-grou-mana mark --pid p1 --kind redo --live
gc-zalo-grou-mana mark --gid tho-hn --who "Mai" --kind redo --live
```
`drop` stops a waiting post. `redo` puts a failed post back to wait, or clears a member's failed tries.

## Hand the changes to another app
```
gc-zalo-grou-mana outb --after 0 --limit 100
```
```
{"seqz":2,"kind":"post","gid":"tho-hn","ref":"p1","stat":"sent","at_ms":1796443451395}
{"seqz":3,"kind":"addm","gid":"tho-hn","ref":"*******567","stat":"in","at_ms":1796443451448}
```
Next time use `--after <last seqz>`.

## Clear old personal data
```
gc-zalo-grou-mana purg
gc-zalo-grou-mana purg --days 90 --live
```
Blanks the names of members who are out and the text of sent, failed or dropped posts older than `--days`. The rows stay.

## Errors
| Message | Fix |
|---|---|
| bad usage | Run `gc-zalo-grou-mana help` |
| bad group id / bad post id | Letters, digits, `.` `_` `:` `@` `+` `-`, up to 48 chars |
| bad group name | A new group needs `--name`, one line, not starting with `-` |
| bad member | `--who` one line, not starting with `-` |
| bad post text / bad rules text | Plain text under the size limit, not starting with `--` |
| no such group | Add it with `grup` first |
| post id reused | Drop the old post and use a new id |
| wrong state | `drop` needs a waiting post; `redo` a failed post or a member with tries |
| a tool blocked an action | Run `sn-send-ledg pend` or `za-zalo-webs` status, fix the cause, push later |
| an action failed | Run the tool by hand to see why |
| another run is active | Wait for the other run to end |
| database file clash | `grou.db` is not ours; move it aside |
