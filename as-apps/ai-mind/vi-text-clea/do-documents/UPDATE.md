# UPDATE

## 2026-12-06 (audit)
Fixed: a very long text with no spaces (hundreds of KB) no longer takes minutes; it now runs in about a second.
Fixed: Roman numerals "III" and "XXX" are no longer shortened.
Fixed: `teen_skip` now ignores upper or lower case ("Ko" skips "ko").
Changed: "mk" and "đg" are no longer expanded by default, because each has two common meanings. Add them to your own word list if you want them.
Known: printing more than about 64 KB straight into a Git Bash pipe can crash on Windows. Redirect to a file or use `bulk` for big texts.

## 2026-12-06
Added: first release (0.1.0).
Added: `clea` cleans one text (from `--text`, a file or stdin): repairs broken letters, joins split letters, sets the tone-mark style, removes odd characters, stretched letters and repeated marks, expands short forms, tidies spaces.
Added: `chek` says if a text needs cleaning (exit code 3) and what would change.
Added: `bulk` cleans the `text` field of every line in an ndjson file into a new file with a new `text_clea` field. It never overwrites a file and is a practice run until you add `--live`.
Added: your own short-form list (`teen_file`), a skip list (`teen_skip`), and a switch for every step.
Added: prices like "350k", links and emails are never changed.
