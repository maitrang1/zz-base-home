# How to use wo

Replace `wo` below with `E:\zz-base-home\wo-work-mode\zig-out\bin\wo-work-mode.exe`.

## Check that this device is healthy
1. Run: `wo doct`
2. Read each line: `okay` fine · `drif` drifted · `bloc` could not run.
3. Fix every `drif` line, then run it again until the exit code is 0.
Use `wo doct --prof ci` for the short check used by CI (hooks, Zig version and CPU level). Use `--prof box` on the OCI box.
A fresh PC shows `drif` for Tailnet Lock, OS patches and ESU until you have done them: that is on purpose.

## See when each job last ran
Run: `wo-work-mode stat`

## Save your unsaved work
1. Name your private remotes once in `aa-conf-main.json` (`wipz_remo_list`).
2. Practice run (changes nothing): `wo wipz`
3. Real run: `wo wipz --live`
It copies your work to one private backup branch per device (`refs/wipz/<device>/head`) and scans it for secrets first. Files over 10 MB are left out and reported. If a secret is found, nothing is pushed: the copy goes to restic only and the command exits 1.

## Back up state files and databases
1. List the files once: `mo-modu/mo-core/bk-back-modu/bk-stat-list.txt` (paths under your home). Name your databases in `aa-conf-main.json` (`bkup_dbzz_list`).
2. Set `RESTIC_REPOSITORY` and `RESTIC_PASSWORD_FILE` in the environment of the job (never in a file of this repo).
3. Practice run: `wo bkup stat` and `wo bkup nigh`
4. Real run: `wo bkup stat --live` (every 5 minutes) and `wo bkup nigh --live` (every night)
`stat` skips every `*.db` file on purpose: databases are copied safely by `nigh` (and by Litestream). Windows needs an admin shell for the shadow copy. Nightly copies stay in `.wo-work-mode/nigh`; move old ones away by hand.

## Keep your docs in step across devices
1. Create the private repo once on your git host, named like the main repo plus `-docs`, and add the same remote names the main repo has (`origin`, `mirr`).
2. Practice run: `wo docs init`, then `wo docs sync`
3. Real run: `wo docs init --live` on each device (it restores the docs on a new device), then `wo docs sync --live` (every 4 minutes; only changed files are scanned, so it is cheap)
Edits to different lines of a doc are merged. If both devices changed the same lines, the newer edit wins and there is only ONE version on every device; the losing text is saved once in `zz-dele-auto/_docs-<stamp>/` (and stays in the docs repo history). A doc deleted (or renamed) on one device is deleted on the others too; if the other device edited it meanwhile, the delete wins and the edited copy is saved in `zz-dele-auto/_docs-<stamp>/`. A leak stops the sync before anything is committed. More than 50 docs (or half of them) gone at once stops the sync: check, then `wo docs sync --live --bigz`.

## Get an alarm when the hub dies
1. Make a free check at an outside monitor (for example Healthchecks.io): period 15 minutes, grace 15 minutes, with an email alert.
2. Put its https ping address, alone on one line, in a file under your home (outside the repo) and name that file in `beat_urlz_file`.
3. Practice run: `wo beat`. Real run: `wo beat --live` (every 15 minutes). Turn the job home-beat on.
It pings when the stamps in `beat_chek_list` are fresh, and pings `/fail` when they are stale. If the hub stops, the pings stop and the monitor alerts you.


## Keep all devices on one version of the code
1. Commit or review anything you do not want published (the job commits every changed file that is not git-ignored and idle for 2 minutes).
2. Practice run: `wo-work-mode sync` (shows how many files it would commit and how many are held).
3. Real run once by hand: `wo-work-mode sync --live` on each device. Check both repos.
4. The hub step `code-sync` (inside the chain `puls-15mi`, every 15 minutes) then keeps going by itself.
A clash on the same lines is settled by the newer edit; the older text is in `zz-dele-auto/_code-<time>/` and in git history. The run then exits 3 and lists the files, so you can look. Red result: a leak, a failed merge, too many files, or a busy git (a file over the size limit is only kept out and reported). Nothing is lost; fix it by hand. A file you are editing right now is never overwritten: its update waits for the next cycle. Per-device files (secrets, `aa-conf-main.env`) are never synced.

## Watch the CI from here
1. Practice run (read-only): `wo ci stat`, `wo ci rele`, `wo ci deps`. Slow ones: `wo ci test`, `wo ci leak`, `wo ci lock`, `wo ci repr`.
2. The hub runs them in two chains. `puls-15mi` every 15 minutes: docs sync, code sync, `ci stat`, `ci rele`, then the heartbeat. `cicd-dail` at 08:00 and 14:00: `ci test`, `ci leak`, `ci lock`, then the daily `doct` health check. Red = exit 1 in the job log. `repr` (two builds, same bytes) and `deps` (stale Dependabot PRs) are manual only.
3. A Verified release says `run wo rels sign TAG --live`; after you sign it says `Verified and signed`.

## Test that a restore works
1. Practice run: `wo dril`
2. Real run: `wo dril --live`
It restores your latest backup into a new folder in the wo data folder, checks every database in it and times it. Over 15 minutes counts as a failure. Old drill folders stay; move them away by hand.

## Switch the agents off
1. Practice run: `wo-work-mode kill`
2. Real run: `wo-work-mode kill --live`
It runs every step listed in `kill_step_list` and never stops at the first failure.

## Sync your secrets across devices
First, once: create an empty private repo named `zz-base-encr` on GitHub and on GitLab.
1. Run `wo secr init --live`. On the first device it makes this device's key and stops with a human step.
2. Do that step: `age -p -o <vault>/id.age <secret folder>/as-apps/os-syst/wo-work-mode/vaul-id.txt`. Type a long passphrase and keep it on paper.
3. Run `wo secr init --live` again: it commits and pushes the key files.
4. See what would change: `wo secr sync`. Then do it: `wo secr sync --live` (add `--bigz` the first time if you have more than 50 files).
On each other device: pull the code, build, run `wo secr init --live`, then the step it prints: `age -d -o <secret folder>/as-apps/os-syst/wo-work-mode/vaul-id.txt <vault>/id.age` (your paper passphrase), then `wo secr init --live` and `wo secr sync --live`.
Rules: one version of every file. The newer edit wins; the older copy goes to the repo trash, `zz-dele-auto/_secr/`. A file you delete or rename on one device is deleted or renamed on the others too (their copy goes to `zz-dele-auto/`, never really deleted). If another device edited it meanwhile, the delete still wins and that edit is saved in `zz-dele-auto/`. A file that never synced before is never treated as deleted. `wo secr pull` takes the vault's copy on a clash, `wo secr push` keeps yours. `wo secr stat` shows what changed. Sync only matching files: `--only PATTERN`.
`wo secr lend` is not ready yet. It says so and exits with 4.

## Sync your app data across devices
Needs the vault key on the device (see above).
1. First device: `wo part init --live`, then `wo part sync` (preview) and `wo part sync --live`.
2. Every other device: `wo part init --live`, then `wo part pull --live`. Pull first: it takes the cloud copy and keeps yours in `zz-dele-auto/_part/`.
3. Happy? Turn on the hourly job `puls-part` in the hub.
It syncs databases and text files of the folders in `part_incl_list` only. Browser logins, queues, logs and backups stay on each device. There is no merging: if two devices change the same database between syncs, the newer one wins and the other copy goes to the trash. A database an app has open is updated on a later run. `wo part stat` shows where you stand.

## Shrink the data repo (its history grows with every sync)
When `wo part sync` warns "data repo is N MB (over part_repo_maxz)":
1. Stop the hub step `part-sync` on every device (job `puls-15mi` off), so nothing syncs mid-way.
2. Device 1: `wo part sync --live`, then `wo part squa` (preview), then `wo part squa --live`. All your history becomes one commit and both remotes are overwritten with it.
3. Every other device: `wo part squa --live`. It takes the squashed history and drops the old one. Until then its `part sync` stops with "remote ... has a rewritten history": that is the brake, not a fault.
4. Turn `puls-15mi` back on.
`squa` refuses unless this device and both remotes are in step and the repo has no uncommitted change. The old history stays on GitHub and GitLab until they clean it up themselves; to free that space at once, recreate the remote repo and run `wo part init --live` again.

## Get machine-readable output
Add `--json` to any command: `wo doct --json`

## Use another settings file
`wo-work-mode --conf C:\path\to\file.json doct`

## Problems
| Message | Fix |
|---|---|
| `usage: wo-work-mode [--conf FILE] ...` (exit 2) | Check the command name and flags. `--force` only works with `--live`. |
| `tool absent: gitleaks` (or restic, sqlite3, gh) | Install that tool, then run again. |
| `wipz_remo_list is empty` | Add your private remotes to `aa-conf-main.json`. |
| `LEAK found: git push skipped` | A secret is in your work. Remove it, then run again. The copy is in restic (label `wipz-held`). |
| `ci stat`: `no GitLab compute minutes left` (exit 4) | GitLab's free minutes are used up, so its pipeline never started. Wait for the reset or add minutes. GitHub is the source of truth. |
| `wo: config unreadable` | The `--conf` path is wrong or the file is not valid JSON. |
| `no upstream` | Set an upstream branch for your repo. |
| `cannot fetch origin: create the private repo zz-base-encr first` | Create the private vault repo on GitHub and GitLab, then run `wo secr init --live` again. |
| `no vault identity on this device` | Run `wo secr init --live` and do the human step it prints. |
| `over 50 files on one side` | Look at the dry-run, then add `--bigz`. |
| `delete(s) of ... over 50 files or 50%` · `secr is empty but the vault has` · `tracked file(s) gone` | Many files vanished at once (missing drive, wrong folder, mass delete). If you meant it, run the same command with `--bigz`; if not, put the files back first. |
| `LEAK in the vault repo` | A plain secret got into `~/.zz-base-encr`. Move it out; only `.age` files belong there. |

## Verify a release yourself

A release says **Verified** only after two separate builders (GitHub and GitLab) produced identical bytes.

1. From the release page download `sha256.txt`, `sha256.txt.sig` and the archive for your system.
2. Unpack the archive and compare the file's hash with its line in `sha256.txt`:
`sha256sum wo` (macOS: `shasum -a 256 wo`). The line for your system is `./linux-x86_64/wo`, `./macos-aarch64/wo`, and so on.
3. Check the owner's signature on the hash list, using the public key file `mo-modu/mo-core/bs-boot-modu/si-rele-keyz.txt` from this repo:
`ssh-keygen -Y verify -f si-rele-keyz.txt -I zz-base-home-release -n zz-base-home-release -s sha256.txt.sig < sha256.txt`
You should see `Good "zz-base-home-release" signature`.
4. Optional: rebuild it yourself with `zig build dist` (see the build notes) and compare again. The build is reproducible.

For the owner: after a release is marked Verified, run `wo rels sign vX.Y.Z --live` from the repo folder on a trusted device, in cmd or PowerShell (not Git Bash, whose ssh-keygen cannot reach the Windows agent). The key must be loaded in ssh-agent. It signs `sha256.txt` with the key in ssh-agent and uploads the `.sig`.
