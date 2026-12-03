# HOW-TO
Hand steps for you: set up folders, write offers, connect Google (only for live Google posts). Everything else is automatic.

## Set up your place
1. Make the data folder and open `aa-conf-main.json` in the app folder.
2. Fill `loca_list` with your place. `keyz` is your own short name; `acct` and `loca` come from Google (`accounts/123`, `locations/456`):
```
"loca_list": [{ "keyz": "main", "acct": "accounts/123", "loca": "locations/456" }]
```

## Write your offers
1. Create `offers.json` in the data folder (`E:\.zz-base-home-tena\as-apps\mk-mark\bp-busi-prof`):
```
{"verz":1,"offe_list":[{"idzz":"tet-2027","loca":"main","kind":"OFFER","titl":"Tet sale","text":"Ten percent off all week.","star":"2027-01-10","endz":"2027-02-05","acti":"ORDER","urlz":"https://example.com/order","code":"TET10"}]}
```
2. `kind` is STANDARD (news), OFFER (needs titl, star, endz) or EVENT. `idzz` is the offer's name for good: never reuse it for different text.
3. Check the file:
```
E:\zz-base-home\as-apps\mk-mark\bp-busi-prof\zig-out\bin\bp-busi-prof.exe offers
```
Output:
```
main:tet-2027 | OFFER | 2027-01-10..2027-02-05 | due
offers 1 | ok 1 | bad 0 | day 2027-01-12
```
A broken row prints `bad | row N | id | what to fix` and exit 3.

## Practice a post
```
E:\zz-base-home\as-apps\mk-mark\bp-busi-prof\zig-out\bin\bp-busi-prof.exe post
```
Output:
```
dry | main:hello | would post
post dry-run | due 1 | would 1 | sent 0 | blocked 0 | done 0 | failed 0 | unsure 0
```
Nothing is saved.

## Post for real, to files (no Google needed)
1. Keep `vend_pick_main` as `outb`.
2. Run:
```
E:\zz-base-home\as-apps\mk-mark\bp-busi-prof\zig-out\bin\bp-busi-prof.exe post --live
```
Output:
```
sent | main:hello | outb/main-hello.json
post live | due 1 | would 0 | sent 1 | blocked 0 | done 0 | failed 0 | unsure 0
```
3. Open the file in the `outb` folder and paste the text into your profile by hand.

## Connect Google (one time)
1. Ask Google for Business Profile API access for your Google Cloud project. Wait for the yes.
2. In Google Cloud make an OAuth client (type: Web) and note the client id and secret.
3. In the Google OAuth Playground, use your own client, ask for scope `https://www.googleapis.com/auth/business.manage`, sign in with the profile owner, and copy the refresh token.
4. Make the secrets folder and a file `oauth.json` in it (`%USERPROFILE%\.zz-base-home-secr\as-apps\mk-mark\bp-busi-prof`):
```
{"client_id":"...","client_secret":"...","refresh_token":"..."}
```
5. Set `vend_pick_main` to `gbpz` in `aa-conf-main.json`.
6. Run `status`. It must say `signin yes`.
7. Do one practice post, then one `post --live`. Check the post on your profile.

## See what was posted
```
E:\zz-base-home\as-apps\mk-mark\bp-busi-prof\zig-out\bin\bp-busi-prof.exe ledg
```
Output:
```
sent | main:hello | 2026-12-03 12:47 | outb/main-hello.json
ledger 1 posts | shown 1
```

## Fix a post with no clear answer
When Google does not answer clearly, the post is marked `unsu` and is not sent again. Look at your profile, then tell the app what happened:
```
E:\zz-base-home\as-apps\mk-mark\bp-busi-prof\zig-out\bin\bp-busi-prof.exe sett main:tet-2027 --as sent --live
```
Use `--as fail` if the post is not on your profile. Without `--live` it only shows what it would do.

## What is proven
Proven on a test copy of Google and on files: posting once, the guards, unsure handling, settle. Not yet tried on your real profile.

## Errors
| message | fix |
|---|---|
| offers file not found | create offers.json in the data folder |
| offers file has problems | run `offers`, fix each row it lists |
| another run is active | wait; a stale lock from a dead run clears itself |
| sign-in file missing | follow Connect Google, or use `outb` |
| Google denied the call | API access not approved yet, or not the profile owner |
| Google rate limit | wait, run again later |
| no answer in time | check your profile, then `sett` |
