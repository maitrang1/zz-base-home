#!/usr/bin/env bash
# =====================================================================
# Des: Runs tests/fake-wrangler.mjs with node, so the config can name one program path for the fake wrangler
# Flo: exec node fake-wrangler.mjs "$@"
# Cre: 2026-10-26                          - | Mod: 2026-10-26
# Who: zzOWN.com - Own Fast. Work Faster.  - | Ema: zzown.com@gmail.com
# Inp: wrangler-like arguments
# Out: whatever the fake prints, its exit code
# Run: not run directly - wrangler_path in the e2e config
# Exe: n/a
# =====================================================================
exec node "$(dirname "$0")/fake-wrangler.mjs" "$@"
# ========================___THIS_IS_THE_END___========================
# ===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
