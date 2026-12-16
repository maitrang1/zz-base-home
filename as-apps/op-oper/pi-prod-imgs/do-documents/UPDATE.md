# Updates
## 2026-12-16 · 0.1.1
- Fixed: `look` exits 1 only when every AI call of the run gave no answer. One silent call among answered ones no longer turns the hub step red; those photos stay pending and are tried on the next run.
## 2026-12-16 · 0.1.0
- Added: AI looks at each car's photos and saves a verdict per photo (`ok`, `doc`, `hold`), a brand and model guess, and the three best cover photos.
- Added: commands `stat`, `look`, `list`, `show`, `chek`.
- Added: any doubt about a photo means `doc`; a guess never replaces the seller's brand or model.
