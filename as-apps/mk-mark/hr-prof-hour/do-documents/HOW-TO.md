# HOW-TO
Hand steps for you: set up your place, write your hours, practice, then change the profile. Connecting Google is only for live changes to Google.

## Set up your place
1. Open `aa-conf-main.json` in the app folder `E:\zz-base-home\as-apps\mk-mark\hr-prof-hour`.
2. Fill `loca_list`. `keyz` is your own short name. `loca` is the Google location, `locations/` and digits:
```
"loca_list": [{ "keyz": "main", "loca": "locations/123456789" }]
```

## Write your hours
1. Create `hours.json` in your data folder (`E:\.zz-base-home-tena\as-apps\mk-mark\hr-prof-hour`):
```
{"verz":1,"prof_list":[{"loca":"main","week":{"mon":"08:00-21:00","tue":"08:00-21:00","wed":"08:00-21:00","thu":"08:00-21:00","fri":"08:00-21:00","sat":"09:00-17:00","sun":"closed"},"spec_list":[{"star":"2027-02-05","endz":"2027-02-12","slot":"closed","note":"Tet"}],"attr_list":[{"name":"has_wheelchair_accessible_entrance","valu":true}]}]}
```
2. `week` needs all seven days. A day is `closed` or time slots like `08:00-12:00,13:00-21:00`. Use `24:00` to end a day at midnight. For a night shift, split at midnight (Monday `22:00-24:00`, Tuesday `00:00-02:00`).
3. `spec_list` is for special days. `slot` is `closed` or one time slot like `09:00-12:00`. Past days are ignored. Leave `spec_list` out if you do not want it managed.
4. `attr_list` is for attributes. `valu` is `true`, `false`, one word, or a list of words. Only the attributes you list are touched.
5. Leave out `week`, `spec_list` or `attr_list` to leave that part alone on Google.
6. Check the file:
```
E:\zz-base-home\as-apps\mk-mark\hr-prof-hour\zig-out\bin\hr-prof-hour.exe hours
```
Output:
```
main | week managed (open 6 of 7 days) | special 1 (upcoming 1) | attributes 1
locations 1 | ok 1 | bad 0 | day 2026-12-20
```
A broken row prints `bad | row N | place | what to fix` and the exit code is 3.

## Practice a sync
```
E:\zz-base-home\as-apps\mk-mark\hr-prof-hour\zig-out\bin\hr-prof-hour.exe sync
```
Output:
```
dry | main:regu | would write
dry | main:spec | would write
dry | main:attr | would write
sync dry-run | locations 1 | would 3 | sent 0 | in sync 0 | blocked 0 | failed 0 | unsure 0
```
Nothing is saved. With Google connected, this run reads your profile and lists only the parts that differ. A part already equal shows `done | main:regu | already in sync`.

## Save the changes as files (no Google needed)
1. Keep `vend_pick_main` as `outb`.
2. Run:
```
E:\zz-base-home\as-apps\mk-mark\hr-prof-hour\zig-out\bin\hr-prof-hour.exe sync --live
```
Output:
```
sent | main:regu | outb/main-regu.json
sent | main:spec | outb/main-spec.json
sent | main:attr | outb/main-attr.json
sync live | locations 1 | would 0 | sent 3 | in sync 0 | blocked 0 | failed 0 | unsure 0
```
3. Open the files in the `outb` folder and copy the hours into your profile by hand. The same hours again say `done | already written to the outbox`.

## Connect Google (one time)
1. Ask Google for Business Profile API access for your Google Cloud project. Wait for the yes.
2. In Google Cloud make an OAuth client (type: Web). Note the client id and secret.
3. In the Google OAuth Playground use your own client, ask for scope `https://www.googleapis.com/auth/business.manage`, sign in as the profile owner and copy the refresh token.
4. Find your location number: in the Playground send `GET https://mybusinessaccountmanagement.googleapis.com/v1/accounts`, then `GET https://mybusinessbusinessinformation.googleapis.com/v1/accounts/<account number>/locations?readMask=name,title`. The `name` is `locations/` and digits.
5. Find attribute names for your business type: send `GET https://mybusinessbusinessinformation.googleapis.com/v1/attributes?parent=locations/<number>&showAll=true`. Each `name` looks like `attributes/has_wifi`. Use the part after `attributes/` in `attr_list`.
6. Make the secrets folder and a file `oauth.json` in it (`%USERPROFILE%\.zz-base-home-secr\as-apps\mk-mark\hr-prof-hour`):
```
{"client_id":"...","client_secret":"...","refresh_token":"..."}
```
7. Set `vend_pick_main` to `gbpz` in `aa-conf-main.json`.
8. Run a practice sync, then the real one with `--live`. Start with one location: add `--only main`.

## See what was changed
```
E:\zz-base-home\as-apps\mk-mark\hr-prof-hour\zig-out\bin\hr-prof-hour.exe ledg
```
Output:
```
sent | main:regu | 2026-12-03 16:24 | outb/main-regu.json
ledger 1 changes | shown 1
```

## Fix a change with no clear answer
When Google does not answer in time, the line shows `unsu`. Nothing is sent again until you settle it.
1. Open your profile and look at the hours.
2. Tell the tool what you saw, `sent` if the change is there or `fail` if not:
```
E:\zz-base-home\as-apps\mk-mark\hr-prof-hour\zig-out\bin\hr-prof-hour.exe sett main:regu --as fail --live
```
3. Run `sync` again. In Google mode it re-checks the profile and writes only what still differs.

## If something stops
| You see | It means | Do this |
|---|---|---|
| exit 2 | wrong command, flag or setting | read the first line, fix it |
| exit 3 | a row in the hours file is wrong | run `hours`, fix each row |
| exit 4, `capd` or `capw` | day or week limit reached | wait, or raise `writ_dayz_maxz` or `writ_wekz_maxz` |
| exit 4, `allc` | all seven days are closed | give at least one open day, or close the business on Google yourself |
| exit 4, `unsu` | an earlier change has no clear answer | settle it (see above) |
| exit 4, another run | a run is still going | wait for it |
| exit 4, sign-in file missing | no `oauth.json` | connect Google (see above) |
| exit 1, `auth` | Google refused the sign-in or has no access | check API approval and the owner account |
| exit 1, `rate` | Google says slow down | try again later |
