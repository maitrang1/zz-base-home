# Updates
## 2026-12-16 · 0.2.0
- Added: the local llama.cpp vision server is the first AI to ask, the Claude Code app the second (`smar.chai_orde`). The photos go to the server as base64 pictures, 4 per call (`smar.llam_shot`); no answer or an unusable answer means Claude gets the same photos.
- Added: settings `smar.chai_orde`, `smar.llam_url`, `smar.llam_secs`, `smar.llam_shot`. Old verdicts stay: the settings fingerprint does not depend on which AI answered.
- Changed: with llama first, `--max N` counts calls of 4 photos, so a run judges fewer photos than before. Set `"chai_orde": ["clau"]` to go back to Claude only.
- Note: a verdict from llama is trusted as is; there is no second check by Claude.
## 2026-12-16 · 0.1.1
- Fixed: `look` exits 1 only when every AI call of the run gave no answer. One silent call among answered ones no longer turns the hub step red; those photos stay pending and are tried on the next run.
## 2026-12-16 · 0.1.0
- Added: AI looks at each car's photos and saves a verdict per photo (`ok`, `doc`, `hold`), a brand and model guess, and the three best cover photos.
- Added: commands `stat`, `look`, `list`, `show`, `chek`.
- Added: any doubt about a photo means `doc`; a guess never replaces the seller's brand or model.
