# rr settings

## Program

| | |
|---|---|
| File | `E:\zz-base-home\as-apps\os-syst\rr-name-upda\zig-out\bin\rr-name-upda.exe` |
| Run | `rr-name-upda plan OLD NEW` · `rr-name-upda runz OLD NEW [--live] [--force]` · `rr-name-upda undo ID or last [--live] [--force]` · `rr-name-upda stat` |
| Flags | `--conf FILE` settings file · `--json` JSON output · `--alls` search the whole machine, not just the repo · `--live` really change things · `--force` go past a blocked or changed item |
| Output | one result line, or JSON with `--json` |
| Built with | Zig, no other parts |

## Settings

Settings live in `aa-conf-main.json` in the `rr-name-upda` folder (two folders above the program). `rr` also accepts a copy placed right next to the program. A key you leave out uses the default below. To use another file, add `--conf FILE`. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

Paths in lists may use `\` or `/`.

| Name | Does | Default | Allowed |
|---|---|---|---|
| apps_data_loca | Folder for runs, copies and the journal, inside the data root | `as-apps/os-syst/rr-name-upda` | folder path |
| tena_loca_wind | Data root on Windows | `E:\.zz-base-part` | absolute path |
| tena_loca_unix | Data root on Linux and macOS | `.zz-base-part` | path, relative to your home |
| repo_loca_wind | The repo searched by default on Windows | `E:/zz-base-home` | absolute path |
| repo_loca_unix | The repo searched by default on Linux and macOS | `zz-base-home` | path, relative to your home |
| scan_root_list | Your own folders to search (the registry or crontab too). Empty means the repo. `--alls` ignores it | `[]` | list of paths |
| mirr_root_list | Folders that copy the repo layout, besides the data folder (`tena_loca_wind` / `tena_loca_unix`). When you rename a repo path, the same path inside each of them is renamed too. A path without a drive starts in your home folder | `[".zz-base-secr", ".zz-base-encr"]` | list of paths |
| exez_exte_list | Endings that turn a folder name into its program name. `old.exe` is changed with folder `old` | `[".exe", ".pdb"]` | list of endings |
| exez_dirz_list | Program folders. On Linux and macOS a program has no ending, so `bin/old` is changed with folder `old` | `["bin", ".zz-base-bins", "linux-x86_64", "linux-aarch64", "macos-x86_64", "macos-aarch64"]` | list of folder names |
| link_dirz_list | Link folders and the repo folder they point to, as `link=repo`. `~/.claude/skills/old` is changed with `sk-skil-tool/old` | `[".claude/skills=as-apps/ai-mind/sk-skil-tool"]` | list of `link folder=repo folder` (use `/`) |
| part_loca_list | Where partner data folders sit under each data root, as `repo-folder=path`. `*` is any one folder. `<name>.db` and `<name>-<nich>.db` files in any of these folders are renamed too | `["as-apps=pn-part-data/*/*/*/*/APPs-zzOWN.com"]` | list of `folder=path` |
| scan_alls_driv | On Windows with `--alls`, search every fixed drive. If false, only the drive of the old path | `true` | true, false |
| scan_maxz | Biggest text file to read, in MB | `64` | whole number |
| scan_binz_maxz | Biggest binary file to read, in MB. 0 = never read binaries | `4` | whole number |
| scan_deep | Deepest folder level to enter | `96` | whole number |
| scan_skip_list | Folders never entered. A name matches anywhere; a path with `/` matches that place | pseudo folders, `C:/Windows`, `zz-dele-auto`, `.zig-cache`, `zig-out`, `.git/objects`, `node_modules`, `00_modules` | list |
| scan_skip_ext | File endings counted as binary and never read | media, programs, archives | list |
| skip_bina | Binary files: list only (true) or patch when the new name has the same length (false) | `true` | true, false |
| skip_arch | Archives (zip, docx, xlsx...) | `true` | true, false |
| skip_sign_hash | Lock, signature and checksum files | `true` | true, false |
| skip_othe_user | Other users' folders | `true` | true, false |
| skip_syst_owne | System folders and system registry keys | `true` | true, false |
| skip_runn_proc | Reserved. There is no check for running programs yet | `true` | true, false |
| skip_sync_remo | Cloud-synced folders and network shares | `true` | true, false |
| skip_pack_mana | Program and package folders | `true` | true, false |
| skip_comp_part | A name on its own that is not clear: another file or folder has the same name, or it is a plain word like `old` with no folder before it | `true` | true, false |
| skip_urls_exte | Reserved. There is no web address check yet | `true` | true, false |
| skip_enco_vari | Paths written with `\\` or as `file:///` | `false` | true, false |
| skip_gitz_hist | Anything inside a `.git` folder | `true` | true, false |
| skip_hist_file | Change logs (`hist_file_list`): old names there are history | `true` | true, false |
| skip_path_list | Single files to leave alone | `[]` | list of paths |
| skip_glob_list | Reserved, not used yet | `[]` | list |
| risk_syst_list | Folders that count as system | `C:/Windows`, `/etc`, `/usr`, ... | list |
| risk_pack_list | Folders that count as programs | `C:/Program Files`, `/opt`, ... | list |
| risk_sync_list | Folder names that count as cloud-synced | `OneDrive`, `Dropbox`, ... | list |
| risk_user_list | Folders that hold user homes | `C:/Users`, `/home`, `/Users` | list |
| risk_sign_list | File endings that count as signed or locked | `.lock`, `.sig`, `.sha256`, ... | list |
| hist_file_list | File names that hold history | `UPDATE.md` | list |
| risk_arch_list | File endings that count as archives | `.zip`, `.docx`, ... | list |
| loca_on | Also check the Windows registry or your crontab (with `--alls` or your own `scan_root_list` only) | `true` | true, false |
| loca_regk_list | Registry keys to check on Windows | environment, Run, Services | list |
| lock_retr | Tries again when a file is busy | `3` | whole number |
| plan_line_maxz | Most lines shown by a preview | `200` | whole number |

## Input

Two paths: the old one and the new one. Relative paths start from the folder you run `rr` in.

## Output

- A result line, and an exit code: 0 done · 1 failed and put back · 2 wrong command · 3 done, but some places were skipped or left · 4 blocked.
- `jour/<id>.jsonl`: the step list of each run.
- `snap/<id>/`: the saved copies of everything that was changed. Keep them until you are sure you do not need to undo.

## Files

| File | What |
|---|---|
| `aa-conf-main.json` | Your settings |
| `<data root>/<apps_data_loca>/jour/` | Run journals |
| `<data root>/<apps_data_loca>/snap/` | Saved copies |
