# UPDATE

## 2026-12-13
Fixed: `list --find` now ignores upper and lower case in Vietnamese and other accented names, and finds a phone typed with a leading 0.

## 2026-12-11
Added: `list --find <text>` searches names, emails and phones.
Added: partner screen (list, add, edit, diary, backlog, import) on the all-apps page of auto-task.

## 2026-12-06
Added: `view` and every `--json` partner object now show the partner's `fold` (`aNNN/bNNN/cNNN`), the shard folder other apps use for the partner's data tree.

## 2026-12-05
Added: a work diary and a backlog for every partner: `diar add|list` and `back add|list`. Entries are only added (never changed or removed), there is no limit on how many, and a text that starts with `-` goes after `--`. They live in the partner's private file.
Changed: private partner files now sit in numbered folders: `a000/b000/c000/<id>.db` under the data folder. A `c` folder holds up to 1000 files, a `b` folder up to 1000 `c` folders, an `a` folder up to 1000 `b` folders. When one is full the next is made (`c001`, then `b001/c000`, then `a001/b000/c000`). The setting `fold_size_maxz` (1 to 1000) is that limit for every level, so a smaller value also means less room in total (the value to the 4th power). When every level is full, the command stops with exit 4.
Changed: `fold_size_maxz` accepts 1 to 1000 (it was 1 to 100000).
Changed: the old random folder names (like `b6mk`) and the `part-0000/` root are gone. An existing install needs a one-time hand move: rename `part-0000` to `a000`, move the old random folder into `a000/b000/c000`, and set the `fold` of each partner row to `a000/b000/c000`.
Added: the extra-data keys `task_next` `task_done` (one item: the last task done) `pers_note` `shor_dema` `long_dema` `buyi_stag` `date_next`.
Added: the setting `logz_byte_maxz` (longest single diary or backlog entry, default 65536 bytes).
Changed: a revive (`anew` on a deleted email) carries the diary and the backlog over to the new private file; the old file still moves to the repo trash with them in it.
Changed: private partner files are now version 2 (new tables `diar` and `back`). An older file upgrades itself the first time it is opened. Nothing to do by hand.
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
