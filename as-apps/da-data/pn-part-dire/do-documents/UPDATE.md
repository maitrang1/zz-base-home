# UPDATE

## 2026-12-05
Added: the extra-data key `midd_name` (middle name).
Added: `anew` with the email of a deleted partner brings the same partner back (`revived`): same ID, version +1, new name, phone and data, and the old private file moves to the repo `zz-dele-auto/` folder.
Changed: `list` hides deleted partners. `list --stat deleted` shows them.
Changed: the `help` text now says so for `list` and `anew`.
Changed: `list` shows the "N partner(s)" line first.
Changed: every partner line now reads name, email, status, version, ID (it was ID first).
Changed: private partner files now sit in random 4-character folders, up to 1000 partners each (`fold_size_maxz`). The folder is saved in the partner list, so the path no longer comes from the ID. An older `data.db` upgrades itself the first time any command opens it, and its partners keep their old 2-character folders.
Changed: the old private file of a revived partner moves to the repo trash folder (`trsh_dirz_wind`, `trsh_dirz_unix`), never to a `zz-dele-auto/` inside the data folder.
Changed: the private partner files now sit under `part-0000/` in the data folder (it was `part/`). Rename that folder once on an existing install.
Changed: the partner list file is now `data.db` (it was `dire.db`). Rename the old file, plus its `-wal` and `-shm`, in your data folder before the next run.

## 2026-12-02
Added: first release (0.1.0).
Added: `anew`, `edit` and `upse` for one partner, `view`, `list` and `stat` to read.
Added: `impo` for CSV and JSONL files, in batches, with resume and a list of refused rows.
Added: a random `pa_` ID with a typo check for every partner, and a private file per partner.
Added: a history of every change that holds no names or emails in plain text.
Added: a fixed list of extra-data keys with a type for each (`fiel_list`). A key or value outside the list is refused.
Added: `expo` saves every partner to a CSV or JSONL file, and the file can be imported again.
Changed: command names are now 4 letters: `stat` `view` `list` `anew` `edit` `upse` `impo` `expo` `help`.
