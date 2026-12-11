# UPDATE

## 2026-12-11
Changed: "guaranteed", "cam kết", "best in" and "tốt nhất" are no longer flagged (0.1.1).

## 2026-12-04
Added: first release (0.1.0).
Added: `chek` scans ad and post text for banned claims and says clean, flagged or blocked, with each phrase found.
Added: Vietnamese with or without accents, any case, whole words only.
Added: hidden characters, fullwidth and look-alike letters are seen through; right-to-left marks are refused.
Added: two levels (`flag`, `bloc`) and a safe-phrase list, all in one config file.
Added: `rulz`, `hist` and `stat` to see the lists, past checks and setup.
Added: an optional log line per check (`--live`) with a fingerprint of the text, never the text.
