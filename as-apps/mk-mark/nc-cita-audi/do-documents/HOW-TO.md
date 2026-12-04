# HOW-TO
Hand steps for you: list your businesses and citations, save pages, check them, read the fix list. Live web fetching is a separate, optional step.

## Write your citations file
1. Create `cites.json` in your data folder (`E:\.zz-base-home-tena\as-apps\mk-mark\nc-cita-audi`):
```
{"verz":1,"nap_list":[{"loca":"q3","name":"Pho Hoa Pasteur","addr":"260C Pasteur, Phuong 8, Quan 3, TP. Ho Chi Minh","phon":"028 3829 7943","webs":"https://phohoa.example"}],"cite_list":[{"loca":"q3","site":"yelp","urlz":"https://www.yelp.example/biz/pho-hoa"},{"loca":"q3","site":"foody","urlz":"https://www.foody.vn/ho-chi-minh/pho-hoa"}]}
```
2. `loca` is your own short key for the business. `name`, `addr`, `phon` are what the listing should say. `webs` is optional, must be `https://`.
3. Each row in `cite_list` is one directory page: `loca` must match a business above, `site` is your own short key for the directory, `urlz` is the full link to that page on the directory.
4. Check the file:
```
E:\zz-base-home\as-apps\mk-mark\nc-cita-audi\zig-out\bin\nc-cita-audi.exe cites
```
A broken row prints `bad | what | why` and the exit code is 3.

## Saved-page mode (default, no network)
1. Save each listing page's HTML as `pages/<loca>-<site>.html` in your data folder, for example `pages/q3-yelp.html`. Right-click the page in your browser and "Save as... Webpage, HTML only", or copy the page source.
2. Run:
```
E:\zz-base-home\as-apps\mk-mark\nc-cita-audi\zig-out\bin\nc-cita-audi.exe audit
```
3. Keep a record once you're happy with the check:
```
E:\zz-base-home\as-apps\mk-mark\nc-cita-audi\zig-out\bin\nc-cita-audi.exe audit --live
```
4. A page you haven't saved yet shows `skip | no saved page <name>`; that's fine, save it later.

## Live web mode (optional, your own polite requests)
1. Set `fetc_pick_main` to `http` in `aa-conf-main.json`.
2. The app fetches `robots.txt` once per site and honors it; it sends the `user_agen_text` you set so the site can identify the request; it waits a random few seconds between requests to the same site (`pace_medi_mill` and friends).
3. If a site returns a block, rate-limit, or a captcha/challenge page, the app stops asking that site for the rest of the run. That's expected, not a bug - some sites don't allow automated checks.
4. Run a practice check first, then `--live` once you trust the result.

## Site-specific extraction rules (optional)
Most pages are picked up from JSON-LD, microdata, or the page title and `tel:` links automatically. If a site needs help, add a rule in `aa-conf-main.json`:
```
"site_list": [{"site":"foody","host":"www.foody.vn","rule_list":[{"fiel":"phon","befo":"<span class=\"hotline\">","aftr":"</span>"}]}]
```
`fiel` is `name`, `addr` or `phon`. `befo` is the text right before the value; `aftr` is the text right after (leave out to stop at the next tag).

## See the score and the fix list
```
E:\zz-base-home\as-apps\mk-mark\nc-cita-audi\zig-out\bin\nc-cita-audi.exe repo
```
Output:
```
score | q3 | 50% | ok 1 of 2 | blok 0 | fail 0
fix | q3 | foody | diff | name same: "Pho Hoa - Pasteur" | addr diff: "260C Pasteur, Quan 3" | phon diff: "028 3829 0000" | https://www.foody.vn/ho-chi-minh/pho-hoa | checked 2026-12-04 10:00
businesses 1 | citations 2 | to fix 1
```
Go to the listed link and fix the phone or address by hand on the directory's own dashboard - this app never edits a listing.

## See past checks
```
E:\zz-base-home\as-apps\mk-mark\nc-cita-audi\zig-out\bin\nc-cita-audi.exe hist --limit 10
```
