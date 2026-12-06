# UPDATE

## 2026-12-07 (0.2.0)
Added: `sync` copies the new messages of the Zalo store (`st-mess-rawz.db`) into `te-text-clea.db`, cleaned. Each message once; an edit replaces the text; a recall blanks it. A practice run until you add `--live`. The Zalo store is only read, never written.
Added: `sync --cars` fills `te-text-clea-cars.db` with the car messages only (thread list and words in the settings, `cars_thre`, `cars_words`, optional `cars_teen_file` for car short forms).
Added: `freq` lists the short forms (2-6 letters, no vowel, like "bstp") that the word list does not know, with counts. Use it to build `cars_teen_file`.
Added: `stat` shows `sync partner not set` or `sync ready`.
Added: new settings `data_loca_wind`, `data_loca_unix`, `part_iden`, `part_fold`, `sync_batch`, `freq_topz`, `cars_thre`, `cars_words`, `cars_teen_file`, `cars_priv` (private codes of one sender, hidden from `freq --cars`; they never change the stored text).
Added: a database never mixes two setups. If a step, limit, tone style, word list or car setting changes, `sync` stops with exit 4 until you move the old database aside by hand.
Added: exit 4 also for: Zalo store missing, unknown store version, store rebuilt (newest line below our place), our database unusable.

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
