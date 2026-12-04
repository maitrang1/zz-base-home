# HOW-TO
Hand steps for you: set up your place, add photos, connect Google (only for live Google uploads). Everything else is automatic.

## Set up your place
1. Open `aa-conf-main.json` in the app folder.
2. Fill `loca_list` with your place. `keyz` is your own short name; `acct` and `loca` come from Google (`accounts/123`, `locations/456`):
```
"loca_list": [{ "keyz": "main", "acct": "accounts/123", "loca": "locations/456" }]
```

## Add photos
1. Put your photos in the `photos` folder inside the data folder (`E:\.zz-base-home-tena\as-apps\mk-mark\ph-prof-phot\photos`). Sub-folders are fine. Use your own real photos only.
2. Create `photos.json` in the data folder:
```
{"verz":1,"phot_list":[
{"idzz":"front-2027","loca":"main","file":"front.jpg","cate":"COVER","desc":"Mặt tiền quán","rank":1},
{"idzz":"pho-bo","loca":"main","file":"food/pho-bo.jpg","cate":"FOOD_AND_DRINK","desc":"Phở bò tái","rank":2},
{"idzz":"tet-tables","loca":"main","file":"tet/tables.png","cate":"INTERIOR","star":"2027-01-20"}
]}
```
3. `idzz` is the photo's name for good: never reuse it for a different photo. `cate` is one of COVER, PROFILE, LOGO, EXTERIOR, INTERIOR, PRODUCT, AT_WORK, FOOD_AND_DRINK, MENU, COMMON_AREA, ROOMS, TEAMS, ADDITIONAL (default). `rank` sets the order (lower first, default 100). `star` holds a photo until that day.
4. Check the file and every photo:
```
E:\zz-base-home\as-apps\mk-mark\ph-prof-phot\zig-out\bin\ph-prof-phot.exe photos
```
Output:
```
main:front-2027 | COVER | rank 1 | front.jpg | from - | due
main:pho-bo | FOOD_AND_DRINK | rank 2 | food/pho-bo.jpg | from - | due
main:tet-tables | INTERIOR | rank 100 | tet/tables.png | from 2027-01-20 | wait
photos 3 | ok 3 | bad 0 | day 2027-01-12
```
A broken row or photo prints `bad | row N | id | what to fix` and exit 3.

## Practice an upload
```
E:\zz-base-home\as-apps\mk-mark\ph-prof-phot\zig-out\bin\ph-prof-phot.exe upload
```
Output:
```
dry | main:front-2027 | would upload
dry | main:pho-bo | would upload
upload dry-run | due 2 | would 2 | sent 0 | held 0 | blocked 0 | done 0 | failed 0 | unsure 0
```
Nothing is saved and nothing is sent.

## Upload for real, to files (no Google needed)
1. Keep `vend_pick_main` as `outb`.
2. Run:
```
E:\zz-base-home\as-apps\mk-mark\ph-prof-phot\zig-out\bin\ph-prof-phot.exe upload --live
```
Output:
```
sent | main:front-2027 | outb/main-front-2027.jpg
sent | main:pho-bo | outb/main-pho-bo.jpg
upload live | due 2 | would 0 | sent 2 | held 0 | blocked 0 | done 0 | failed 0 | unsure 0
```
3. Open the `outb` folder. Each photo has a `.json` note with its kind and caption. Upload it on your profile by hand.
4. Over the day cap, the rest show `held | ... | capd` and go out on a later day. That is normal.

## Is my profile fresh?
```
E:\zz-base-home\as-apps\mk-mark\ph-prof-phot\zig-out\bin\ph-prof-phot.exe fresh
```
Output:
```
fresh | main | ok | from ledger | photos 2 | newest 2027-01-12 | age 0d | cover yes | queue 1
fresh 1 locations | stale 0 | limit 30 days
```
`stale` (exit 3) means no photo in `fres_dayz_maxz` days: `run upload` if photos are queued, `add photos` if not. In Google mode it reads what Google really shows.

## Connect Google (one time)
1. Ask Google for Business Profile API access for your Google Cloud project. Wait for the yes.
2. In Google Cloud make an OAuth client (type: Web) and note the client id and secret.
3. In the Google OAuth Playground, use your own client, ask for scope `https://www.googleapis.com/auth/business.manage`, sign in with the profile owner, and copy the refresh token.
4. Make the secrets folder and a file `oauth.json` in it (`%USERPROFILE%\.zz-base-home-secr\as-apps\mk-mark\ph-prof-phot`):
```
{"client_id":"...","client_secret":"...","refresh_token":"..."}
```
5. Set `vend_pick_main` to `gbpz` in `aa-conf-main.json`.
6. Run `status`. It must say `signin yes`.
7. Run `fresh` (read-only): it lists the photos Google has now.
8. Put one photo in `photos.json`, do one practice upload, then `upload --live --only <idzz>`. Check the photo on your profile.

## See what was uploaded
```
E:\zz-base-home\as-apps\mk-mark\ph-prof-phot\zig-out\bin\ph-prof-phot.exe ledg
```
Output:
```
sent | main:front-2027 | 2027-01-12 09:30 | outb/main-front-2027.jpg
ledger 1 uploads | shown 1
```

## Fix an upload with no clear answer
When Google does not answer clearly, the upload is marked `unsu` and is not sent again. Look at your profile, then tell the app what happened:
```
E:\zz-base-home\as-apps\mk-mark\ph-prof-phot\zig-out\bin\ph-prof-phot.exe sett main:front-2027 --as sent --live
```
Use `--as fail` if the photo is not on your profile. Without `--live` it only shows what it would do.

## What is proven
Proven on a test copy of Google and on files: photo checks, upload once, caps, unsure handling, settle, fresh from Google's list. Not yet tried on your real profile.

## Errors
| message | fix |
|---|---|
| photos file not found | create photos.json in the data folder |
| photos file has problems | run `photos`, fix each row it lists |
| photo is under dims_pixe_minz pixels | use a bigger photo (720 x 720 is best) |
| photo is smaller than size_byte_minz / bigger than size_byte_maxz | Google takes 10 KB to 5 MB |
| photo, category or caption changed after upload | give it a new `idzz` |
| another run is active | wait; a stale lock from a dead run clears itself |
| sign-in file missing | follow Connect Google, or use `outb` |
| Google denied the call | API access not approved yet, or not the profile owner |
| Google rate limit | wait, run again later |
| no answer in time | check your profile, then `sett` |
