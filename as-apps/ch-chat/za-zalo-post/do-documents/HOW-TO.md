# How to use za-zalo-post
Commands below use `za-zalo-post` for `E:\zz-base-home\as-apps\ch-chat\za-zalo-post\zig-out\bin\za-zalo-post.exe`. `PA` is your partner id.

## Add your groups
1. Run `za-zalo-post status`. The last line of your partner shows a folder.
2. In that folder, create `cf-grou-list.json`. Use each group name in full, exactly as Zalo shows it. A name also matches any longer chat name that contains it, and a person can match too, so give every group a name no other chat contains:
```
{"grou_list":[{"name":"Hội xe Hà Nội","tags":["hn"]},{"name":"Test"}]}
```

## Write the post
Save the text in a `.txt` file (UTF-8). To vary the wording between groups, put `---` alone on a line between versions.

## Post to groups
The first time, list only one test group and check on your phone that it arrived there.

1. Preview:
```
za-zalo-post grou --part PA --text post.txt --medi a.jpg,b.jpg --tags hn
```
2. Send:
```
za-zalo-post grou --part PA --text post.txt --medi a.jpg,b.jpg --tags hn --live
```
A run sends to 5 groups at most. Run the same command again for the rest.

## Repeat an old post
Add `--again`. Groups that got it less than 2 hours ago are left alone.

## Stop a run
Create a file named `stop` in your partner folder. Remove it before the next run.

## Put a post in your diary
```
za-zalo-post prof --part PA --text post.txt --medi a.jpg --live
```
Then on your phone, open your cloud chat and share the message and photos to Nhật ký.

## Publish an Official Account article
1. Your OA needs a package that allows the article API, and an app at developers.zalo.me.
2. Set `zaoa_auth` (author name) for your partner in the settings file.
3. Run `za-zalo-post status` and create the token file it names:
```
{"app_id":"...","secret_key":"...","refresh_token":"..."}
```
4. Preview, then send. The first text line is the title. Images must be public `https` links; the first one is the cover.
```
za-zalo-post zaoa --part PA --text post.txt --medi https://your.site/a.jpg --live
```
For a first test, set `zaoa_stat` to `hide` in the settings file.

## Fix errors
| Message | Do this |
|---|---|
| no group list | Create `cf-grou-list.json` |
| post text refused | Reword the claim |
| not_found | Make the group name match Zalo exactly |
| blocked | Run `za-zalo-webs status` |
| article may or may not be posted | Look at your OA page; only if missing, add `--again` |
