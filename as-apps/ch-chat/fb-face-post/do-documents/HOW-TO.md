# How to use fb-face-post

## Do the first live run
1. Set up and log in fb-face-webs (its HOW-TO, "First run").
2. Preview a profile post, then add `--live` and check it on Facebook.

## Post to your profile
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe prof --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --text E:\post.txt --media E:\a.jpg,E:\b.jpg --live
```

## Post to groups
1. Save your list as `grou-list.json` in this folder:
```
E:\.zz-base-part\pn-part-data\a000\b000\c000\pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze\APPs-zzOWN.com\ch-chat\fb-face-post\data
```
```
[
{ "url": "https://www.facebook.com/groups/123", "name": "Exact group name", "tags": ["car"], "regi": "north" }
]
```
2. Preview, then add `--live`:
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe grou --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --text E:\post.txt --media E:\a.jpg --tag car
```
3. Run the same command again later: only the groups not yet posted are sent.

## Post on a page you manage
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe page --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --text E:\post.txt --media E:\a.jpg --url https://www.facebook.com/yourpage
```

## List on Marketplace
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe mpla --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --text E:\desc.txt --media E:\a.jpg --title "Toyota Vios 2019" --price 385000000 --tag car
```
`--tag` also ticks those groups in the listing. The location comes from your settings.

## See what happened
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe list --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze
```

## Fix an unsure post
1. Look on Facebook: is the post there?
2. Use the key from the list (here `KEY`), with `sent` or `fail`:
```
E:\zz-base-home\as-apps\ch-chat\fb-face-post\zig-out\bin\fb-face-post.exe settle KEY --part pa_mny9fjkr19baz8b20x20zfdc0b1gyzgze --stat sent --live
```
3. If the note shows a `fb-face-webs unlock` command and the post is not there, run that too.

## Errors
| Message | Fix |
|---|---|
| a post is unsure | "Fix an unsure post", above |
| fb-face-webs did not start | Build fb-face-webs, or fix `fbzz_exez_*`; then run again |
| fb-face-webs is blocked | Run `fb-face-webs status`; wait, log in, or give consent |
| had posted it earlier | Same text and file names as before: rename the file or change the text |
| no group to use | Add groups to `grou-list.json` or check `--tag` |
| other region | That group's `regi` differs from yours; it is skipped on purpose |
