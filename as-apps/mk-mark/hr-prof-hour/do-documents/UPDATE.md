# UPDATE
Newest first.

## 2026-12-14
Fixed: a very slow call that timed out could crash the run.

## 0.1.0 (2026-12-03)
First release.
- Keeps weekly hours, special days and attributes equal to one file.
- Practice run by default; `--live` writes.
- Compares with Google first and writes only the difference; fixes hand edits.
- Keeps special days you added by hand on Google (switch: `spec_drop_extra`).
- Refuses a week with every day closed; day and week limits on writes.
- Saves changes as files when Google is not connected.
