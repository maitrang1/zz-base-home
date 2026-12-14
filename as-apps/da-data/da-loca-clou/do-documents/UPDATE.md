# Updates

## 2026-12-14
Fixed: a very slow call that timed out could crash the run.
Fixed: a retried upload could leave two copies of one file in the cloud.
Fixed: a mistyped `--conf` path is refused instead of silently running with the default settings.
Changed: a run that stops at the batch limit now reports `ok`.

## 2026-12-05
Changed: vault files have new names. `key.bin` → `cr-keyz-main.bin`, `tok-<service>.json` → `au-toke-<service>.json`, `clie-<service>-id.txt` → `id-clie-<service>-iden.txt`, `clie-<service>.txt` → `sk-clie-<service>-secr.txt`. Rename your old files once; nothing else changes.

## 2026-12-02
Added: first version. `key`, `auth`, `sync` (dry-run by default), `export`, `status`, `check`. Google Drive, OneDrive and Dropbox. Files are locked with your own key before they leave your PC.
