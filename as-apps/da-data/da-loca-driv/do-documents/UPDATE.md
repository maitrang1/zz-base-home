# What changed

## 2026-12-06
Changed: the shipped config now syncs one partner source: the `za-zalo-mess` `ndjs/` files as plain files (`conv_mode none`, never Sheets) into `pn-part-data/<a000/b000/c000>/<pa_id>/APPs-zzOWN.com/ch-chat/za-zalo-mess/ndjs/`, shared read-only by email at the `ch-chat` folder. The top Drive folder is `pn-part-data`.
Added: when Google refuses a call, the log line now carries the first 240 characters of its reason (it showed only "Denied").
Known: with the `drive.file` scope Google refuses a share on `…/APPs-zzOWN.com` and above (403 "write access to all of the children"), so sharing is set one level lower, at `…/ch-chat`.

## 2026-12-05
Added: `shar_root` for a source. Several folders can now share through one parent folder in Drive, so a person gets one share for all of them.
Changed: a source name can be up to 200 characters (was 80).
Changed: vault files have new names. `tok-gdri.json` → `au-toke-gdri.json`, `clie-gdri-id.txt` → `id-clie-gdri-iden.txt`, `clie-gdri.txt` → `sk-clie-gdri-secr.txt`. Rename your old files once; nothing else changes.

## 2026-12-04
Added: first version. Copies your folders to Google Drive one way, keeps links on change and rename, makes tables into Google Sheets and office files into Google files.
Added: sharing per folder (private, anyone with the link, or named emails).
Added: big files resume after a cut connection; deleted files move to `zz-dele-auto` in Drive.
