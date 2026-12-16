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

## Send the best car to your own chat
Needs: the pool's joined database (`pd-prod-data`, with its ready flag and each car's caption), saved photos (`mb-medi-bund`), and `cars_pool_iden` + `cars_pool_fold` on your `part_list` entry (`--pool <paID>:aNNN/bNNN/cNNN` beats them for one run).
1. Preview: `za-zalo-post cars --part <paID>` shows the car it would send.
2. Send one car you pick: `za-zalo-post cars --part <paID> --code <car> --live`
3. Automatic: `cars --live` sends the best-ranked ready car that has not gone out yet, one per run, with its caption from pd-prod-data. A car that is not ready, or is no longer for sale, waits. A car with no text is skipped and counted.
4. "pd-prod-data has no ready flag yet": rebuild pd-prod-data, then run again.
5. Off switch: a file named `stop-cars` in the partner folder. Move it away to turn it on.
6. If an album is not confirmed, automatic sending holds. Check the chat, then `--code <car> --again --live`.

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

## Message one person
For replies, and for people who asked you to get in touch. Never for cold outreach.

1. Reply to a contact (preview, then add `--live`):
```
za-zalo-post mess --part PA --to "Chi Lan" --text reply.txt
```
Use the full name. A short name can match someone else.

2. Someone who is not a contact yet: first record what they agreed to:
```
cn-cons-ledg grant --cont 0900000000 --chan zalo --purp care --src web_form --word "Please message me on Zalo" --live
```
3. Then send to their phone number (digits only):
```
za-zalo-post mess --part PA --to 0900000000 --stranger --text reply.txt --live
```
At most 10 messages a day, 8:00 to 21:00. The same text to the same person needs `--again`.

## Repeat an old post
Add `--again`. Groups that got it less than 2 hours ago are left alone.

## Stop a run
Create a file named `stop` in your partner folder. Remove it before the next run.

## Send a post to your own cloud chat
```
za-zalo-post clou --part PA --text post.txt --medi a.jpg --live
```

## Post to your profile page (Nhật ký)
This drives the Zalo app on your own Android phone through a USB cable. iPhone does not work.

Set up once:
1. Install Android platform-tools on the computer. Windows: `winget install Google.PlatformTools`. Others: [download](https://developer.android.com/tools/releases/platform-tools).
2. On the phone, turn on Developer options, then USB debugging.
3. Plug the phone in and accept the prompt on it.
4. Install [ADBKeyBoard](https://github.com/senzhk/ADBKeyBoard) on the phone. It lets the computer type Vietnamese. Your own keyboard comes back after each post; if it does not, switch it in the phone settings.
5. Run `adb devices`, then put the id it shows in `phone_iden` for your partner.

Check the screen steps (do this first, and after a Zalo update):
1. Unlock the phone and open Zalo.
2. List what is on screen. This taps nothing:
```
za-zalo-post prof --part PA --probe
```
3. Rehearse. It fills the post and stops before the post button:
```
za-zalo-post prof --part PA --text post.txt --medi a.jpg --try
```
4. If it says the screen did not match, fix that step's words in `diar_steps`. The screen it saw is saved as `prof-screen.xml` in your partner folder. The words shipped with the app have not been checked on a real phone.

Post:
```
za-zalo-post prof --part PA --text post.txt --medi a.jpg --live
```
Keep the phone unlocked and do not touch it during a run. Photos are copied to `DCIM/zzown-post` on the phone and stay there.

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
| may or may not be posted | Look at your OA page or diary; only if missing, add `--again` |
| phone not ready | Check the cable, `adb devices` and `phone_iden` |
| phone screen did not match | Run `--probe`, then fix `diar_steps` |
