# What changed

## 2026-12-12 (history and short paths)

Fixed
- A path with the start left out (`.../dc-docs/old`) is now changed too.
- Change logs (`UPDATE.md`) are no longer rewritten: their old names are listed as `hist` so you can check them.

## 2026-12-12

Fixed
- Renaming an app now also changes a database name written as `old-{s}.db` in code, and paths that start with a placeholder such as `<partner folder>/`. Both were skipped before without a warning.

## 2026-12-10

Fixed
- Renaming an app now also renames its partner data folder and the database files named after it (`old.db`, `old-cars.db` and their `-wal` and `-shm` files), and changes those names in your notes and code. Undo puts them back.

## 2026-12-07

Added
- Renaming a repo folder also renames the same folder in your data, secrets and encrypted folders, in the same run. Undo puts them back. `plan` lists them as `mirr` lines.
- A folder's program names (`old.exe`, `old.pdb`, and `bin/old` on Linux and macOS) are changed with it.
- Links to a skill (`~/.claude/skills/old/...`) are changed when you rename the skill folder. Set others in `link_dirz_list`.
- A path that holds the repo folders under another root (`zz-tena/as-apps/os-syst/old`) is now changed too.
- `rr` now also finds a name on its own (`ta-task-writ.txt`), part of a path (`do-docs-deve/ta-task-writ.txt`), and a file name without its ending (`ta-task-writ`), in notes, code and comments. Before, only full paths were found.
- `--alls` searches the whole machine, plus the Windows registry or your crontab.
- `stat` shows the scope.

Changed
- The program is now `rr-name-upda` (was `rn-name-upda`). Its data folder moved with it, so past runs can still be undone.
- By default `rr` searches only the repo (`repo_loca_wind` / `repo_loca_unix`). Before, an empty `scan_root_list` meant the whole machine.
- `zig-out` and `00_modules` folders are skipped.
- A name that is not clear (another file has the same name, or a plain word with no folder before it) is listed as `comp` and left alone.

Fixed
- A link that points to a sibling by its bare name (`latest` pointing to `old`) now follows the rename. Before, it was listed and left broken.
- Renaming only the case of a name on Windows no longer counts text that already has the new case as left over.

## 2026-11-23

Added
- `rr-name-upda plan` shows every place that mentions the old path and what would change.
- `rr-name-upda runz` renames and fixes the mentions in one run. Without `--live` it only previews.
- `rr-name-upda undo` puts any past run back exactly as it was.
- `rr-name-upda stat` shows your skip switches and the last run.
- Finds plain text, UTF-16 text, binary files, links, Windows registry values and your crontab.
- Twelve risk groups, each with its own switch. Risky places are listed and left alone until you allow them.
- A failed run puts everything back by itself.

Changed
- Paths written with `\\` or as `file:///` are changed by default.

Fixed
- `rr` now finds `aa-conf-main.json` no matter which folder you run it from. Before, it only looked in the current folder.
- Paths with `\` in `skip_path_list` and `scan_skip_list` now work on Windows.
- A run cut short by a crash or power loss can be undone: the run log and the saved copies are written to disk before any file changes, and a half-written last log line is ignored.
- Saved copies and the run log are private to you on Linux and macOS.
