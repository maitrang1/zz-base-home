# UPDATE

## 2026-12-04
Added: first release (0.1.0).
Added: `impo` adds or updates creators from a CSV or JSONL file; a repeat row merges, empty fields keep the stored value.
Added: `inbx` reads `kf-kocz-find`, `sd-kocz-ship` and `cd-kocz-issu`'s outbox files and applies each event once, moving status forward and filling results. A file already read in full is skipped on a repeat run.
Added: `deal` saves one deal per creator and campaign; a new or changed open deal bumps the creator one step toward `actv`.
Added: `move` sets a creator's status by hand, any status except out of `bloc`, which is final.
Added: `list`, `view` and `dues` show creators with results, one creator's full card, and deals ending soon.
Added: `outb` writes status-changed and deal-saved events to one file in the outbox folder.
Added: `stat` for counts, `--json` on every command, and a practice run unless `--live`.
