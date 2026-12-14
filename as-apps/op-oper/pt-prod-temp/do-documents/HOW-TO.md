# How to use pt-prod-temp
Every command runs `E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe`. Add `--json` to any command to get one JSON document. A niche is a 4-letter id from `nich_list` in the settings, like `cars`. Commands that write (`tmpl`, `spec load`, `spec sync`, `spec find`) only practice unless you add `--live`. Only one writing run works at a time.

## Check the settings
```
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe stat --nich cars
```
The line shows partners, whether AI is on, template rows, items (`main` or `off`), values, spec sheets, links (`fall` = linked to another trim), open misses, and whether the database template is `same as config`. A niche with no database yet shows `not built`.

## Read or save the template
```
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe tmpl --nich cars
```
There is one line per field: name, group, kind, public (`y`/`n`), who fills it, allowed values or range, and meaning. Fields are edited in `tmpl_list` in `aa-conf-main.json` (see [CONFIG.md](CONFIG.md)). After an edit, `stat` shows `config changed` and `chek` shows a `tmpl` gap. Save the new version:
```
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe tmpl --nich cars --live
```

## Load spec sheets from a file
```
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe spec load E:\path\sheets.json --nich cars
```
The file is a JSON array. Each sheet has `brand`, `model`, `trim` (may be empty), `year`, `spec` (an object, or JSON text, of field: value) and `source` (one or more `http` links). Field keys may be field names (`seat_coun`) or the old KEYs (`SEAT_COUNT`); values may be codes (`auto`) or the old words (`Automatic transmission`). A bad or unknown field is dropped and counted. A sheet with no key, no link or no good field is listed as `bad`. Add `--live` to save.

## Link products to sheets
```
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe spec sync --nich cars
```
For each partner in `part_list`, it reads that partner's dd-dupe-find groups (read-only) and takes each group's most common brand, model and year. dd-dupe-find has no trim, so it looks for the `base` sheet first, then any sheet of the same brand, model and year (`fall`; the `base` sheet also goes on the miss list, and the link moves to it once found). A link whose group is still listed but now means a car with no sheet is hidden, never deleted (`links ... gone`); a sold or gone group keeps its link. No sheet: the variant goes on the miss list. A partner with no dd-dupe-find database is counted and skipped. An open miss that no current group needs any more (for example the group was fixed upstream) is closed (`gone` in the output line); this is skipped while any partner database is missing. Add `--live` to save.

## See what is missing
```
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe spec miss --nich cars --max 20
```
One line per open miss, fewest tries first, with the last fail reason.

## Find missing sheets with AI
Off until `spec_call.enab` is `true` in the settings (exit 4 while off).
```
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe spec find --nich cars --max 3 --live
```
Without `--live` it only lists what it would ask. Each asked miss uses one call of the daily cap (`call_dayz`). An answer is kept only if it names the same brand, model and year, has 1+ `http` link, and every field and value is allowed. Otherwise the miss stays, with the reason. After `try_maxz` failed tries (3 by default) a miss is skipped, so a car the AI cannot find stops costing calls; raise `try_maxz` to try those again. If the AI tool gives no answer at all (not installed, logged out, rate limit, no network), no try is counted: the run stops and exits 1, and the call still counts toward the daily cap. A dd-dupe-find typo (like `everet`) is fixed by adding a pair to `modl_alia` (or `bran_alia`): run `spec sync --live`, then `spec find` closes the old typo miss without a call. Each found sheet is saved at once, so a stopped run keeps what it found. Run `spec sync --live` after, to link the new sheets.

## Look at one sheet or all sheets
```
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe spec show "mazda|cx5|base|2023" --nich cars
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe spec list --nich cars
```
A key is `brand|model|trim|year`. It is matched without case, spaces, `-`, `.`, `_` or `/`, so `Mazda|CX-5|base|2023` works too. `base` means no trim.

## Look at one old item
```
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe show old-00000038 --nich cars
```

## Check nothing is missing
```
E:\zz-base-home\as-apps\op-oper\pt-prod-temp\zig-out\bin\pt-prod-temp.exe chek --nich cars
```
Exit 0 means all is clean. Exit 3 lists up to 20 gaps: `base` (no database), `tmpl` (settings changed), `empt`, `fild`, `priv`, `allo` (old items), and `spfd` (sheet field not in `spec_fild`), `spal` (sheet value not allowed), `spsr` (sheet with no link), `spor` (value with no sheet), `spmp` (link to no sheet).

## Exit codes
0 ok · 1 failed · 2 usage (also an unknown niche, item, sheet or file) · 3 chek gap · 4 blocked (the database is not a pt-prod-temp one of this version, another run holds the lock, AI is off, or a dd-dupe-find database is not usable).

## Run on another partner
`--pool pa_..:aNNN/bNNN/cNNN` (repeatable) adds partners to `part_list` for this run; partners are only added, never left out.
The car chain does this for every account line in `ac-auto-task/aa-conf-accts.txt`.
