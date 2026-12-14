# What changed

## 2026-12-14
Added: a source can send database views to Google Sheets (`view_list`): only the listed columns, the database is read-only and never uploaded, the link stays the same when data changes. A broken or empty view keeps the old Sheet.
Fixed: a file changed in the last few seconds before a run was filed away in Drive as deleted, then sent again with a new link. It now stays put until the next run.
Fixed: when a replaced copy (for example a Sheet that grew too big) failed mid-upload, the old copy stayed shared in Drive for good. It is now filed away first.
Fixed: a very slow call that timed out could crash the run.

## 2026-12-06
Fixed: the partner now gets one share on the whole `APPs-zzOWN.com` folder, not just `ch-chat`. The refusal was Google's limit of 5 levels of folders under one shared folder, not a hidden item.
Changed: the app shares a root before it uploads into it, so a new tree is shared while it is shallow and everything added later comes with it. A refused share no longer stops the run: it counts one failure and the files still upload.
Changed: the shipped config now syncs one partner source: the `za-zalo-mess` `ndjs/` files as plain files (`conv_mode none`, never Sheets) into `pn-part-data/<a000/b000/c000>/<pa_id>/APPs-zzOWN.com/ch-chat/za-zalo-mess/ndjs/`, shared read-only by email at the `APPs-zzOWN.com` folder. The top Drive folder is `pn-part-data`.
Changed (later the same day): the shipped config has no source again (`srcs_list` is empty). `za-zalo-mess` no longer writes `ndjs/` files, so its source was removed and its 29 Drive copies were filed away into Drive's `zz-dele-auto`. Sharing was turned off first (`shar_mode` `priv`); Google refused to drop the old grant on `…/APPs-zzOWN.com` (5-level limit), so unshare that folder by hand in Drive if you want it gone.
Added: when `shar_root` moves, the share left on the old folder is removed after the new one works (kept if the new one fails). `share` without `--live` lists these as `(old root)`.
Added: when Google refuses a call, the log line now carries the first 240 characters of its reason (it showed only "Denied").

## 2026-12-05
Added: `shar_root` for a source. Several folders can now share through one parent folder in Drive, so a person gets one share for all of them.
Changed: a source name can be up to 200 characters (was 80).
Changed: vault files have new names. `tok-gdri.json` → `au-toke-gdri.json`, `clie-gdri-id.txt` → `id-clie-gdri-iden.txt`, `clie-gdri.txt` → `sk-clie-gdri-secr.txt`. Rename your old files once; nothing else changes.

## 2026-12-04
Added: first version. Copies your folders to Google Drive one way, keeps links on change and rename, makes tables into Google Sheets and office files into Google files.
Added: sharing per folder (private, anyone with the link, or named emails).
Added: big files resume after a cut connection; deleted files move to `zz-dele-auto` in Drive.
