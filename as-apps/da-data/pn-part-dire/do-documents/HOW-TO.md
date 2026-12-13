# HOW-TO
In every command below, `pn-part-dire` means the full path:
`E:\zz-base-home\as-apps\da-data\pn-part-dire\zig-out\bin\pn-part-dire.exe`

Every command that writes is a practice run until you add `--live`. Output lines are shortened with `…` where a long folder path would go.

## Check it runs
```
pn-part-dire stat
```
```
pn-part-dire 0.1.0 | read-only | partners 0 | pending 0 active 0 suspended 0 deleted 0 | data …\data
```

## Add a partner
1. Practice first (nothing is saved):
```
pn-part-dire anew --mail foo@example.com --full_name "Foo Bar"
```
```
created | Foo Bar | foo@example.com | pending | v1 | pa_jteq07vhqnjgx54621r858hnc6nqvkt35 | dry-run (add --live to apply)
```
The ID in a practice run is not kept. A real one is made when you save.
2. Save it:
```
pn-part-dire anew --mail foo@example.com --full_name "Foo Bar" --live
```
```
created | Foo Bar | foo@example.com | active | v1 | pa_sgq1pzw39zy4aes6da9fb9gn6tjqeav77 | live | file ready
```
Extra options: `--host eu1` and `--meta '{"tier":"pro"}'` (a small JSON object; the keys are fixed, see CONFIG.md).

## Add or update in one step
`upse` creates the partner if the email is new, or changes only the fields you give. Run it twice and nothing changes the second time.
```
pn-part-dire upse --mail FOO@example.com --full_name "Foo Bar" --live
```
```
same | Foo Bar | foo@example.com | active | v1 | pa_sgq1pzw39zy4aes6da9fb9gn6tjqeav77 | live
```
For `--meta`: new keys are added, same keys replaced, and `null` removes a key. Example: `--meta '{"tier":null,"note":"vip"}'`.

## Find a partner
By email or by ID:
```
pn-part-dire view foo@example.com
```
```
Foo Bar | foo@example.com | active | v1 | pa_sgq1pzw39zy4aes6da9fb9gn6tjqeav77 | fold a000/b000/c000 | meta {}
```
The `fold` is the partner's shard folder. Other apps put it in their config as `part_fold` and keep that partner's data under `pn-part-data/<fold>/<pa_id>/`. It never changes.
The number after the status (`v1`) is the version. List them all, a page at a time:
```
pn-part-dire list --limit 20 --skip 0
```
```
2 partner(s)
Foo Bar | foo@example.com | active | v1 | pa_sgq1pzw39zy4aes6da9fb9gn6tjqeav77
Ann Lee | ann@example.com | active | v1 | pa_n8r9tm47gjanv57snx88kscp0kbcx2zq7
```
The first line is the count. Deleted partners are hidden. To see them, add `--stat deleted`.
Only one status: add `--stat active` (or `pending`, `suspended`, `deleted`).
To search, add `--find ann`: it matches part of a name, email or phone. Upper or lower case does not matter in names, Vietnamese letters included. A phone can be typed whole, in part, or the local way with a leading 0 (`0919000111` finds `+84919000111`).

## Change a partner
1. Run `view` and note the version (`v1` means `--ver 1`).
2. Change it:
```
pn-part-dire edit foo@example.com --ver 1 --full_name "Foo B. Bar" --live
```
You can also use `--host`, `--meta`, `--new-mail` and `--stat active|suspended|deleted`.
3. If the partner changed since you read it, you get a refusal. Run `view` again and repeat with the new version.

## Remove a partner
Nothing is deleted. Mark the partner:
```
pn-part-dire edit foo@example.com --ver 1 --stat deleted --live
```
A deleted partner is hidden from `list`. The email stays reserved, so `upse` and `edit --new-mail` cannot take it.

## Add a deleted partner again
Run `anew` with the same email. The same partner comes back, with the same ID and history:
```
pn-part-dire anew --mail foo@example.com --full_name "Foo Bar" --live
```
```
revived | Foo Bar | foo@example.com | active | v3 | pa_sgq1pzw39zy4aes6da9fb9gn6tjqeav77 | live | file ready
```
1. The name, phone, host and extra data are replaced by what you type now. Nothing from before is kept, except the work diary and the backlog (see below).
2. The old private file of the partner is moved to the `zz-dele-auto/` folder of the repo, under `as-apps/da-data/pn-part-dire/<folder>/` (for example `a000/b000/c000`). The trash folder is the one named in `trsh_dirz_*`. A new one is made, and the diary and backlog entries are copied into it.
3. The version goes up by 1.
4. Without `--live` you only get a preview (`revived … dry-run`).
5. To bring the partner back with its old data instead: `edit … --ver N --stat active`.

## Keep a work diary and a backlog
Each partner has two lists that only grow: `diar` (work diary) and `back` (backlog). An entry is plain text with the time added for you. You cannot change or remove an entry: to fix one, add a new one. There is no limit on how many entries. One entry can be up to `logz_byte_maxz` bytes (65536 by default). Both commands work the same way. Below, use `back` in place of `diar` for the backlog.
1. Practice first (nothing is saved):
```
pn-part-dire diar add foo@example.com "Called, wants 2 cars in March"
```
```
added | Foo Bar | foo@example.com | active | v1 | pa_sgq1pzw39zy4aes6da9fb9gn6tjqeav77 | dry-run (add --live to apply)
```
2. Save it:
```
pn-part-dire diar add foo@example.com "Called, wants 2 cars in March" --live
```
```
added | Foo Bar | foo@example.com | active | v1 | pa_sgq1pzw39zy4aes6da9fb9gn6tjqeav77 | #1 | live
```
3. Read it back, newest first. `--limit` and `--skip` page through it:
```
pn-part-dire diar list foo@example.com --limit 20 --skip 0
```
```
1 of 1 entry(s)
#1 | 2026-12-05 09:30:12 | Called, wants 2 cars in March
```
The first line is the entries shown, then the total. A new line inside an entry is shown as `\n`. Times are UTC. The partner can be given by email or by ID.
4. A text that starts with `-` must come after `--`, and `--live` goes before it: `pn-part-dire diar add foo@example.com --live -- "- sent the offer"`.
5. A deleted partner can still be read, but nothing can be added to it (exit 4). Adding to a partner that has no private file yet makes the file.
6. Adding an entry does not change the partner's version.
7. The short notes live in the extra data instead (`--meta`): `task_next` (list), `task_done` (a list of at most one item, the last task done), `pers_note`, `shor_dema`, `long_dema`, `buyi_stag` and `date_next` (`YYYY-MM-DD`). Example: `pn-part-dire edit foo@example.com --ver 1 --meta '{"task_done":["Sent offer"],"date_next":"2026-12-20"}' --live`.

## Import a file
1. Make a CSV file. The first row names the columns. `mail` is required; `full_name`, `phon`, `meta` and `host` are optional.
```
mail,full_name,phon,host
ann@example.com,Ann Lee,+84901234567,eu1
bob@example.com,Bob Ray,,
```
A JSONL file works too: one JSON object per line, for example `{"mail":"ann@example.com","full_name":"Ann Lee","phon":"+84901234567"}`.
2. Practice it:
```
pn-part-dire impo E:\path\to\partners.csv
```
```
import | …\partners.csv | rows 4 | created 2 updated 0 same 0 | errors 2 | files ready 0 | dry-run (add --live to apply)
row 4: duplicate email in this file, first at row 2
row 5: bad email - not a plain ASCII address (one @, a dot in the domain, no spaces)
```
Rows with a problem are listed and skipped. The rest still go in.
3. Save it: add `--live`. The list of refused rows is saved in a file named `import-….errs.txt` in your data folder. The exit code is 3 when any row was refused.

## Stop and resume an import
Run the same command again. It carries on from the last saved batch. A finished import says:
```
already imported (done); add --again to run it again
```
`--again` runs the file once more. Partners that did not change stay as they are.

## Export all partners
Save every partner to one file. Use `.csv` or `.jsonl`; the file name decides the format. Name it `export-…` so git ignores it.
```
pn-part-dire expo E:\path\export-partners.csv
```
```
expo | E:\path\export-partners.csv | csv | rows 4 | dry-run (add --live to write)
```
1. Run it once as above. It counts and writes nothing.
2. Save the file: add `--live`.
3. Only some partners: add `--stat active` (or `pending`, `suspended`, `deleted`).
4. Also the ID, status, version and times: add `--full`. A `--full` file cannot be imported again.
5. The file is never replaced by accident. Run it again with a name that exists and you get exit 4. Add `--again` to replace it.
The file holds personal data as plain text. Keep it private.

## Get results for a script
Add `--json` to any command. You get one JSON document with `ok`, `cmd` and `exit`.

## Errors
| Message | Fix |
|---|---|
| partner already exists - anew never overwrites | Use `upse` or `edit` |
| stale version - the partner changed since you read it | Run `view`, repeat with the new `--ver` |
| edit needs --ver - an edit must say which version it read | Add `--ver N` |
| partner is deleted - a deleted partner keeps its email reserved (`upse`, `edit --new-mail`) | `anew` brings it back with fresh data, or `edit … --ver N --stat active` keeps the old data |
| export file exists - expo never overwrites a file | Pick a new file name, or add `--again` |
| bad log entry - empty, longer than logz_byte_maxz, control characters or not UTF-8 | Pass plain text of 1 to `logz_byte_maxz` bytes |
| bad partner folder name - the saved folder is not `aNNN/bNNN/cNNN` (an old random name, or a hand edit) | Restore `data.db` from a backup, or move the folder to `a000/b000/c000` and fix the `fold` of that partner |
| partner folders full - every level holds `fold_size_maxz` entries and `a999/b999/c999` is full | Raise `fold_size_maxz` (at most 1000) |
| bad meta - key keeps only the last item, got more (`task_done`) | Send a list of one item |
| bad email - not a plain ASCII address | Use a plain address like `name@example.com` |
| another run is active | Wait for it to end, then run again |
| unknown flag | Run `pn-part-dire help` |
