# UPDATE
Newest first.

## 2026-12-14
Fixed: a very slow call that timed out could crash the run.

## 0.1.0 (2026-12-04)
First release.
- Checks directory listings against one citations file: name, address, phone.
- Two fetch modes: saved HTML pages (default, offline) or your own polite web request (robots.txt, honest agent, paced, stops on refusal).
- Finds the listing's name/address/phone from per-site rules, JSON-LD, microdata, or page title and tel: links.
- Compares with accent folding, short-form expansion (Vietnamese admin units) and word overlap; phone compared by digits.
- Scores each business and lists exactly what to fix, with the link and when it was last checked.
- Read-only: never edits a listing. Practice run by default; `--live` records the check.
