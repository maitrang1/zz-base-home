# What changed

## 2026-12-06 (later)
Fixed: the partner now gets one share on the whole `APPs-zzOWN.com` folder, not just `ch-chat`. The refusal was Google's limit of 5 levels of folders under one shared folder, not a hidden item.
Changed: the app shares a root before it uploads into it, so a new tree is shared while it is shallow and everything added later comes with it. A refused share no longer stops the run: it counts one failure and the files still upload.
Added: when `shar_root` moves, the share left on the old folder is removed after the new one works (kept if the new one fails). `share` without `--live` lists these as `(old root)`.

## 2026-12-06
Changed: the shipped config now syncs one partner source: the `za-zalo-mess` `ndjs/` files as plain files (`conv_mode none`, never Sheets) into `pn-part-data/<a000/b000/c000>/<pa_id>/APPs-zzOWN.com/ch-chat/za-zalo-mess/ndjs/`, shared read-only by email at the `ch-chat` folder. The top Drive folder is `pn-part-data`.
Added: when Google refuses a call, the log line now carries the first 240 characters of its reason (it showed only "Denied").

## 2026-12-05
Added: `shar_root` for a source. Several folders can now share through one parent folder in Drive, so a person gets one share for all of them.
Changed: a source name can be up to 200 characters (was 80).
Changed: vault files have new names. `tok-gdri.json` → `au-toke-gdri.json`, `clie-gdri-id.txt` → `id-clie-gdri-iden.txt`, `clie-gdri.txt` → `sk-clie-gdri-secr.txt`. Rename your old files once; nothing else changes.

## 2026-12-04
Added: first version. Copies your folders to Google Drive one way, keeps links on change and rename, makes tables into Google Sheets and office files into Google files.
Added: sharing per folder (private, anyone with the link, or named emails).
Added: big files resume after a cut connection; deleted files move to `zz-dele-auto` in Drive.
