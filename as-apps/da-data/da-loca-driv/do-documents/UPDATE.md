# What changed

## 2026-12-05
Added: `shar_root` for a source. Several folders can now share through one parent folder in Drive, so a person gets one share for all of them.
Changed: a source name can be up to 200 characters (was 80).
Changed: vault files have new names. `tok-gdri.json` → `au-toke-gdri.json`, `clie-gdri-id.txt` → `id-clie-gdri-iden.txt`, `clie-gdri.txt` → `sk-clie-gdri-secr.txt`. Rename your old files once; nothing else changes.

## 2026-12-04
Added: first version. Copies your folders to Google Drive one way, keeps links on change and rename, makes tables into Google Sheets and office files into Google files.
Added: sharing per folder (private, anyone with the link, or named emails).
Added: big files resume after a cut connection; deleted files move to `zz-dele-auto` in Drive.
