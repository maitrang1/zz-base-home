# How to use da-loca-driv

Short name used here: `drv` = `E:\zz-base-home\as-apps\da-data\da-loca-driv\zig-out\bin\da-loca-driv.exe` (Linux and macOS: `~/zz-base-home/as-apps/da-data/da-loca-driv/zig-out/bin/da-loca-driv`).
Vault folder (your private keys): `%USERPROFILE%\.zz-base-secr\as-apps\da-data\da-loca-driv\` (Linux and macOS: `~/.zz-base-secr/as-apps/da-data/da-loca-driv/`).

## 1. Make the Google app (once)
1. Open Google Cloud console → make a new project.
2. APIs & Services → Library: turn on **Google Drive API** and **Google Sheets API**.
3. OAuth consent screen: type External. Add only the scope `.../auth/drive.file`. Publish it to "In production" (in "Testing", the login stops working after 7 days).
4. Credentials → Create OAuth client ID → type **Desktop app**.

## 2. Save the client id
Put the client id alone in `id-clie-gdri-iden.txt` in the vault folder. If Google also shows a client secret, put it alone in `sk-clie-gdri-secr.txt` in the same folder.
Check:
```
drv check
```
Output includes `done: Google client id is set`.

## 3. Sign in
```
drv auth
```
Your browser opens. Sign in and allow access. Output: `ok: signed in, login saved`.

## 4. Pick your folders
Open `aa-conf-main.json` beside the exe. In `srcs_list`, one entry per folder:
- `namz`: the folder name in Drive (inside the top folder `gdri_fold_namz`).
- `dirz_wind` / `dirz_unix`: the folder on this computer.
- `shar_mode`: `priv` (only you), `link` (anyone with the link can view) or `mail` (only the emails in `mail_list`).
- `shar_root` (optional): the folder that gets the sharing, when you want one share for several sources. It is the start of `namz`, for example `namz` `p1/APPs/shop/cars` with `shar_root` `p1/APPs`. Sources with one `shar_root` need the same `shar_mode` and `mail_list`. No source may sit under a shared folder without the same `shar_root`. Everything inside the shared folder is shared too, including files added later. Google refuses to share a folder that already holds more than 5 levels of folders, so set `shar_root` before the first sync of a new tree. If you move `shar_root` later, the old folder's share is removed once the new one works.
- `conv_mode`: `auto` (tables → Sheets, office files → Google files) or `none` (all as they are).
- `colz_text`: column names that always stay text, like `zip`.

**Send database views instead of files:** add `view_list` to a folder entry (see `CONFIG.md`). Only the columns you list leave the computer. Run `drv check`: each view shows `reads` or `skipped`. The link is `drv link <namz>/<name>.ndj`.

## 5. Send
Preview, then send for real:
```
drv plan
drv sync --live
```
Output ends like `live: 3 new · 0 updated · 0 moved · 0 replaced · 0 filed away · 0 held · 0 same · 0 busy · 0 failed`.
If it says `held`, many files vanished at once. Check your folder, then run `drv sync --live --yes`.
A run stops after 200 files or 2 GB (`stopped: batch`); run it again to send the rest.

## 6. Share
Sharing follows `shar_mode` on every `sync --live`. To apply it without sending files:
```
drv share
drv share --live
```
Get the link to send people:
```
drv link shop
drv link shop/stock/cars.csv
```

## 7. See where things stand
```
drv status
drv check
```

## Check the 3 unknowns (first live run)
Use a test folder with one CSV, one `.docx` and one `.md`.
1. Run `drv sync --live`. The CSV must open as a Sheet. If it failed with `access denied`, the Sheets API refused the narrow access: tell the developer.
2. Change the `.docx`, run again, and check its link still opens the new text. If the link changed, Google refused the update and made a new copy.
3. Check the `.md` opened as a Google Doc.

## Run it every day
In the hub, turn on the job `loca-driv` after your first good live run.

## When something goes wrong
| Message | What to do |
|---|---|
| `no client id` | Do steps 1-2. |
| `not signed in` | Run `drv auth`. |
| `nothing synced yet` | Run `drv sync --live` first. |
| `already running` | Wait for the other run to finish. |
| `stopped: quota` or `Drive is full` | Free space in your Drive, then run again. |
| `login rejected` or `sign-in refused` | Run `drv auth` again. |
| `many files gone, removals held` | Check the folder, then `drv sync --live --yes`. |
| `view not sent, old Sheet kept` | Check the database file, view and column names in `view_list`. |
| `view has no rows, old Sheet kept` | Fix the view, or remove it from `view_list`. |
| `folder source covers a view database` | Move the database out of that folder, or drop that source. |
| `source folder missing` | Plug the drive in or fix `dirz_wind` / `dirz_unix`. |
| `table sent as a plain file` | The CSV is not clean UTF-8 or too big for a Sheet. Save it as UTF-8 CSV. |
| `config file not found` | Fix the path after `--conf`. |
| `sharing not updated` with `TooDeep` | The folder holds more than 5 levels of folders. Share a folder lower down (`shar_root`), or tell the developer. Files still upload. |
