# Updates
What changed, newest first.

## 2026-12-16
Added: step `zigc-purg` ends the 15-minute chain (`puls-15mi`). When `ZIG_LOCAL_CACHE_DIR` or `ZIG_GLOBAL_CACHE_DIR` grows past 4096 MB (it grew about 13 GB a day and was never cleaned), it empties that whole folder; the next build refills it. It never deletes part of a cache: zig does not recheck its manifests, so a half-deleted cache fails the next build ("lld-link: could not open ... .lib"). It skips while a `zig` process runs, and refuses a folder whose name has no `zig-cache`. Scripts: `ps-zigc-purg.ps1` (Windows), `sh-zigc-purg.sh` (Unix); each has a scratch-cache test.

## 2026-12-15
Added: a failed chain step or hand-run step now keeps its last output lines in its log, above the exit code, so you can see why it failed.

## 2026-12-13
Fixed: Partners screen: no more "Discard what you typed?" when nothing was typed or after a save; "Last task done" takes commas; the footer count matches the All button; late follow-ups use your local date. Buttons that did nothing there (favorite, export, import, named session, sidebar +) now show only on Schedule and Terminal, and the Output copy button really copies.

## 2026-12-11
Changed: on the all-apps page, the left bar now has one icon per job, and the sidebar lists every app under Recent, Favorite (click the star) and Basehome (by repo folder). Most app screens there still show made-up data.
Added: `Products` on the new screen is real: pick a partner, see its cars with photo, price and gap to the market, open one for all photos and details, change its status with Preview then Save. See HOW-TO "Products on the new screen". Needs the updated `pm-prod-mast`.
Added: the setting `media_dirz_wind` / `media_dirz_unix` lets the page show photos from that one folder (read-only, this computer only). Restart auto-task once to get it.
Changed: `Partners` on the new screen is now one tab: the list with status buttons and a search box on the left, the picked partner (diary, edit, details) on the right. On a phone the panel covers the list; `back` returns. Needs the updated `pn-part-dire`. See HOW-TO "Partners on the new screen".
Added: the Partners screens on the new all-apps page are now real: list, add, edit, diary and backlog, import. Every save needs a Preview first, then Save. See HOW-TO "Partners on the new screen".
Changed: on the new all-apps page (`http://127.0.0.1:4000/ht-apps-main.html`), schedule, favorites, history and the terminal are now the full ones from the old page, with every button and the same data. Other apps there still show made-up data. The old page is unchanged. See HOW-TO "Try the new screen".
Added: a preview of one screen for all apps (`ht-apps-main.html`). It shows made-up data and runs nothing. Open the file with a double-click. The hub page you use today is unchanged.

## 2026-12-06
Changed: a short plus list lines up from the right (the last one is secs), so ["h","m",[8]] waits 8 seconds; before, it lined up from the left and meant 8 days.
Changed: kind can be left out (shell is the only kind), and saving from the page no longer writes "kind":"shell".

## 2026-12-03
Added: id `tick-scan` (`sl-tick-time scan --live`: raises reply-time alerts for waiting chats) in both dispatchers, and the job `puls-01mi` (every minute, `tmo` 50) in `aa-auto-task-wi01.json`. It is off (`on:false`) until the owner turns it on.

## 2026-11-26
Added: the play button on a chain-step row now runs that one step alone (`POST /step/run`). Before it sent the step id to the shell ("is not recognized"). The step goes through the normal queue, so `lock_list` and the worker cap apply, there is no retry, and the new row appears in the same tab. It is refused while its chain runs. Stop and pause work on it. See HOW-TO "Run one step of a chain by hand".
Added: id `scra-inge` (`scra ingest --live`, social only). It is the last id of `thri-aday`, so fb and za data is ingested right after each scrape. `scra-cars` (`scra cars --live`, renamed from `scra-data`) stays in `once-aday`.
Added: `thri-aday` is on (3 windows a day, `tmo` 5400, `catc` 0 so a missed slot is not made up) and runs `face-scra` (`fb read feed --live --acct all`) then `zalo-scra` (`za run read --live --acct all`, then `za feed --live --acct all`; the feed step runs even if one account failed to read, and the exit code is the first failure). New files land in the scra `social-in` folder and `once-aday` ingests them.
Changed: the job `home-sync` is now `puls-15mi` (every 15 minutes; it was 10). It also runs `fb-watc` and `za-watc` (`fb alive` and `za alive`): they read each account's saved login state, and when the last look is older than `aliv_look_hour` (8) they make one read-only look at ONE account per run. A dead login gives one alert per 6 hours with the exact login command. Task ids added to `ba-cmds-wind.bat` and `sh-cmds-linu.sh`.

## 2026-11-25
Changed: the job type chai is gone (19 types left). A job with ids is a chain; its type is the trigger that starts it: boot (no sche), cron, puls or sola, and it must match the sche. Edit old jobs: chai with no sche becomes boot, a cron line becomes cron, 6h becomes puls, sunset becomes sola. A job that still says chai is rejected with a message.

## 2026-11-21
Changed: the job key `catchup` (`none` or `once`) is now `catc`, a number 0-9: how many missed runs to make up when the PC comes back. `1` is the old `once`. Cron jobs can make up several missed slots; once and chain jobs make up at most one. An old file with `"catchup":"once"` still loads and is saved as `"catc":1`.
Changed: the data folder moved out of `~\.ac-auto-task` to the tena root: Windows `E:\.zz-base-part\ac-auto-task`, Linux/macOS `~/.zz-base-part/ac-auto-task`. The setting `apps_data_loca` is now two settings, `apps_data_loca_wind` and `apps_data_loca_unix`, and accepts a full path. To keep your history, tabs and job state, copy the old folder to the new place.

## 2026-11-20
Changed: this PC's job file is now `aa-auto-task-wi01.json` (was `aa-auto-task.json`); `aa-auto-task-li01.json` (Dev 02) is a copy of it. The startup script `ru-star-wind.vbs` starts the hub as `auto-task 4000 aa-auto-task-wi01.json`. Without a file name the hub still reads `aa-auto-task.json`.
Changed: the repo's own task ids `work-*` are now `home-*` (for example `home-sync`, `home-code`). Old log files were copied to the new names. A device that keeps its own jobs file must rename the ids there too.
Changed: the task files (`aa-auto-task.json`, `aa-auto-task-li01.json`) now use the old hub layout: one compact task per line, a blank line between tasks, a fixed key order. The content did not change.
Changed: the seven `wo-*` task ids are now `work-*` (every id word has 4 letters), for example `work-wipz`. Old log files were copied to the new names. A device that runs its own task file keeps its old history under the old name.
Added: `do-docs-deve/ta-task-writ.txt`, the rules for writing tasks.
Changed: the `work-*` jobs no longer carry long command lines with your folders. `ba-cmds-wind.bat` and `sh-cmds-linu.sh` now hold their commands (one line or case per id), find the repo from where they sit, and read the device name from the private `aa-conf-main.env`. On a Linux device that runs `wo`, set `WO_DEVI_NAME` there once, or `wo` uses the computer name.
Changed: `linu-shut-nigh` moved to the Linux task file only (Linux-only jobs go last).
Added: two checks for the scripts, `sh-cmds-linu-test.sh` and `ba-cmds-wind-test.bat`.

## 2026-11-19
Added: commands now run with a fresh environment (Windows): a program you install or a PATH or variable you change after auto-task started is seen by the next command, with no restart. Setting `envi_mode` in aa-conf-main.json: fresh (default), login (Linux/macOS login shell), inherit (old behavior). `/env` lists which variable names differ.
Fixed: a tab whose folder was deleted or moved no longer fails every command until the tab is closed. The next command says so and runs in the default folder.

## 2026-11-18
Added: web addresses in the output are clickable links (new tab), with a small copy icon before each one. Only http, https and www. are linked.
Added: stop / play (pause / resume) on every running block and on every running chain. It freezes the command with all the programs it started (a chain also holds back its next step) and resumes exactly where it stopped. Stop still works while paused.
Removed: the "fill variables" popup. A {name} in a command is now sent to the shell as you typed it. Answer questions in the input box under a running command instead.
Changed: the one shared input bar is gone. Every running command now has its own input box under its output, so many commands can run at once and each gets only its own answers, in any tab. Up and Down bring back earlier answers of that command.
Added: a pulsing dot on a block and on its tab when the command stopped at a question and waits for you.
Added: an answers box. Type one line per question, run the command, and the lines are sent one at a time, each after the next question shows up.
Fixed: an answer and its Enter were sent in two pieces, so a command with two questions could get an empty answer to the second one. They are now sent together.
Changed: the job file is now aa-auto-task.json (was so-auto-list.json). Rename your own copy if you have one.
Changed: the program is now auto-task.exe (was cmd-run.exe). The data folder and the port are unchanged.
Changed: auto labels in history and blocks are shorter and cleaner (no more b for dir /b, no more && pieces). Labels you did not edit are updated once; labels you edited stay.
Fixed: a folder change with cd now carries over to the next command in the same tab.
Fixed: commands finish about 0.15 seconds sooner (no more wait at the end of every run).
Added: an optional always-on-top mini window (Electron), in ui-elec-mini/. The web version stays the main one. See HOW-TO.md.
Added: aa-conf-main.json sets the port, workers, history size, default job time limit and data folder name. See CONFIG.md.
Changed: the data folder is now ~\.ac-auto-task (was ~\.zz-base-home-auto). To keep your history, tabs and job state, move the old folder to the new name, or set "apps_data_loca" in aa-conf-main.json to the old name.
Fixed: history no longer breaks when a command prints a line that is only ####.
Added: the two auto-run scripts, ba-cmds-wind.bat (Windows) and sh-cmds-linu.sh (Linux, macOS), next to the job file. A job with no run lands there; an id with no line exits with code 2.
Changed: the job file is now so-auto-list.json (was tk-auto-list.json). Rename your own copy if you have one. The page files were renamed and split into smaller files; nothing changes in how you use the page.

## 2026-11-17
Changed: moved into zz-base-home. Files now follow the repo naming rule, and the program keeps its data in ~\.zz-base-home-auto (separate from the original auto-task). The job file is so-auto-list.json, one name for every system.
Changed: removed the per-system launchers and the Node test scripts. Build and run with zig build.

## 0.2.0 (first release)
Added: live command runner, tabs, favorites, history, 20 trigger types for scheduled jobs.
