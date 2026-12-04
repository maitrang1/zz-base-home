# UPDATE

## 2026-12-04
Added: first release (0.1.0).
Added: `chek` checks a creator's caption for an ad disclosure near the top and the campaign's terms (required tags, mentions, codes, banned names, platform, dates), and says pass or fail with every reason.
Added: "not sponsored" phrases and "ko / không / not" words right before a disclosure fail the post.
Added: Vietnamese with or without accents, any case, whole words only; @mentions match exactly.
Added: `--labl` for the platform's own paid-partnership label.
Added: an optional ledger line per check (`--live`) with a fingerprint of the caption, never the caption; a repeat pass of the same post is counted once.
Added: `camp`, `hist` and `stat` to see campaigns, past checks and setup.
