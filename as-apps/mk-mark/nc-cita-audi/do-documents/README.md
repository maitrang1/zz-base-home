# nc-cita-audi
Check that your business shows the same name, address and phone on every directory listing you track (Yelp, Foody, Trang Vang, ...). Read-only: it never touches the listings, only tells you what's wrong.

## What it does
- Reads your citations file: the businesses you own and the directory pages that list them.
- Checks each listing page against what your file says the business should be.
- Scores each business and lists exactly what to fix, and where.
- Every run is a practice run until you add `--live`.

## What you need
- Windows, Linux or macOS.
- Either: saved copies of the listing pages (default, no network), or permission to make your own polite web requests to check the live pages.

## Quick start (saved pages, no network)
1. Put your businesses and citations in `cites.json` (HOW-TO).
2. Save each listing page as `pages/<business key>-<site key>.html`.
3. Check them:
```
E:\zz-base-home\as-apps\mk-mark\nc-cita-audi\zig-out\bin\nc-cita-audi.exe audit
```
Output:
```
ok | q3 | yelp | name same 100% | addr near 92% | phon same
diff | q3 | foody | name same 100% | addr diff 41% | phon diff
checked 2 | ok 1 | diff 1 | miss 0 | fail 0 | blok 0 | skip 0 | fetch file | dry-run | history +0
```
4. Keep a record of the check:
```
E:\zz-base-home\as-apps\mk-mark\nc-cita-audi\zig-out\bin\nc-cita-audi.exe audit --live
```
5. See the fix list:
```
E:\zz-base-home\as-apps\mk-mark\nc-cita-audi\zig-out\bin\nc-cita-audi.exe repo
```

## Where things go
Your data folder is `E:\.zz-base-home-tena\as-apps\mk-mark\nc-cita-audi` (Linux and macOS: `~/.zz-base-home-tena/as-apps/mk-mark/nc-cita-audi`). It holds `cites.json`, the `pages` folder and `audit.ndj`.

## Next
- [HOW-TO.md](HOW-TO.md) every step, including the live web mode
- [CONFIG.md](CONFIG.md) every setting
- [UPDATE.md](UPDATE.md) version history
