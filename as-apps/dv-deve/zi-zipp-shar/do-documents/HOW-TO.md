# How to use zi-zipp-shar

The program is `~/zz-base-home/as-apps/dv-deve/zi-zipp-shar/zig-out/bin/zi-zipp-shar`. Commands show a preview first. Add `--live` to do the work.

## Copy a folder for sharing
1. Run `zi-zipp-shar stag "<folder>"`. Nothing is written.
```
dry-run (nothing written; add --live) stage my-tool: 6 files, 37 bytes, 0 skipped, 0 findings -> <data folder>/share-zip/stage/my-tool
```
2. Read the `skip` lines (junk left out) and any `FIND` lines (secrets).
3. Run it again with `--live`.
```
staged my-tool: 6 files, 0 findings to <data folder>/share-zip/stage/my-tool; next: zi-zipp-shar pack "<data folder>/share-zip/stage/my-tool" --live
```
An older copy of the same name moves aside, it is never deleted.

## Remove a secret
1. A `FIND cfg.txt:1 secret word with a real-looking value` line gives the file and line. It never shows the value.
2. Open that file in the **staged copy** and swap the value for a fake sample of the same shape, such as `YOUR-TOKEN-HERE`.
3. Run `pack` again.

## Pack the zip
1. Run `zi-zipp-shar pack "<data folder>/share-zip/stage/my-tool"`. A preview, nothing is written.
2. Add `--live`.
```
packed my-tool: 6 files, 1027 bytes to <data folder>/share-zip/my-tool.zip; next: zi-zipp-shar list "<data folder>/share-zip/my-tool.zip"
```
3. Pick another place with `--out "/path/file.zip"`.
The zip holds one wrapper folder named like your folder.

## See what is inside
1. Run `zi-zipp-shar list "<data folder>/share-zip/my-tool.zip"`.
```
my-tool/
my-tool/00-start/
my-tool/00-start/start-win.cmd
my-tool/README.md
6 entries, 4 levels deep
```
2. Show fewer levels: add `--depth 2`. Folders end with `/`. A path deeper than the limit shows as its folder.
3. For a program to read: add `--json`.

## Count your work
Run `zi-zipp-shar stat`: `zi-zipp-shar 0.1.0: 1 zips, 0 staged, data <data folder>`. Add `--json` for a program.

## If something goes wrong
| Message | Fix |
|---|---|
| findings - the folder holds a secret-like value | Swap each `FIND` value for a fake sample in the staged copy, then pack again. |
| folder not found | Pass the path of an existing folder. |
| zip not found | Pass the path of an existing `.zip`. |
| not a valid zip | Make the zip again with `pack`. |
| too big | Leave big files out, or raise `file_maxm` or `zipp_maxm` in `aa-conf-main.json`. |
| another run is active | Wait for the other run to end. |
| bad config | Fix the key the line names, or remove `aa-conf-main.json` for defaults. |
| bad usage | Run `zi-zipp-shar help`. |
