#!/usr/bin/env bash
# =====================================================================
# Des: CLI contract check (08-erpl-modu/.10-documents/08-cli-contract.md section 9) against the real exe - offline, temp folders only, no keys
# Flo: build exe > usage/help/version > flags > config errors > read-only status > --json envelopes > dry-run defaults > guards (disabled, limits, lock) > closed pipe > docs
# Cre: 2026-10-26                          - | Mod: 2026-10-26
# Who: zzOWN.com - Own Fast. Work Faster.  - | Ema: zzown.com@gmail.com
# Inp: none (needs zig 0.17.0 and node on PATH)
# Out: PASS/FAIL lines + "contract: N passed, M failed"; exit 0 only when all pass
# Run: cd ~/zz-base-home/as-apps/ws-webs/ws-site-stat && bash tests/contract.sh
# Exe: n/a
# =====================================================================
set -u
APP="$(cd "$(dirname "$0")/.." && (pwd -W 2>/dev/null || pwd))"
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
unset CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID WEBSITE_CONFIG WEBSITE_ACCOUNT_ROOT
PASS=0; FAIL=0
ok()   { PASS=$((PASS+1)); echo "PASS  $1"; }
bad()  { FAIL=$((FAIL+1)); echo "FAIL  $1  ($2)"; }
want() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1" "exit $3, wanted $2"; fi; }
has()  { if grep -q -- "$3" "$2"; then ok "$1"; else bad "$1" "missing '$3' in $(head -c 200 "$2")"; fi; }
empty(){ if [ ! -s "$2" ]; then ok "$1"; else bad "$1" "not empty: $(head -c 120 "$2")"; fi; }
jget() { node -e 'const t=require("fs").readFileSync(0,"utf8");const v=JSON.parse(t);if(t.trim().split("\n").length!==1)process.exit(3);const x=v[process.argv[1]];process.stdout.write(x===undefined?"":String(x))' "$2" < "$1"; }
jis()  { local got; got=$(jget "$2" "$3") || { bad "$1" "stdout is not one JSON document: $(head -c 160 "$2")"; return; }; if [ "$got" = "$4" ]; then ok "$1"; else bad "$1" "$3=$got, wanted $4"; fi; }

( cd "$APP" && zig build -Doptimize=${OPT:-debug} --prefix zig-out/dbg >/dev/null ) || { echo "build failed"; exit 1; }
EXE="$APP/zig-out/dbg/bin/ws-site-stat"
R="$W/acct"; mkdir -p "$R"
printf '{ "account_root": "%s", "trash": { "exe": "", "repo": "", "dir": "" } }\n' "$R" > "$W/c.json"
cp "$APP/so-host-limi.json" "$W/so-host-limi.json"
X() { "$EXE" "$@" --config "$W/c.json"; }

# usage / help / version ----
"$EXE" > "$W/out" 2> "$W/err"; want "no args exits 2" 2 $?
empty "no args: stdout empty" "$W/out"
has "no args: usage on stderr" "$W/err" "<command>"
"$EXE" --help > "$W/out" 2>&1; want "--help exits 0" 0 $?
has "--help: usage on stdout" "$W/out" "<command>"
has "--help lists the exit codes" "$W/out" "exit: 0 ok"
"$EXE" build -h > "$W/out" 2>&1; want "<cmd> -h exits 0" 0 $?
"$EXE" --version > "$W/out" 2>&1; want "--version exits 0" 0 $?
has "--version names the app" "$W/out" "ws-site-stat "
"$EXE" --version --json > "$W/out" 2>&1; jis "--version --json" "$W/out" app ws-site-stat
X nope > "$W/out" 2> "$W/err"; want "unknown command exits 2" 2 $?

# status: read-only, no network, no file ----
X status > "$W/out" 2>&1; want "status exits 0 on an empty root" 0 $?
test -z "$(ls -A "$R")" && ok "status created nothing" || bad "status created nothing" "$(ls -A "$R")"
"$EXE" status --config "$W/c.json" --account-root "$W/none" > "$W/out" 2>&1; want "status exits 0 for a missing root" 0 $?
has "status reports the missing root" "$W/out" "missing"

# a real site, then status changes no file ----
X new a.example.com > /dev/null 2>&1; want "new exits 0" 0 $?
X on a.example.com > /dev/null 2>&1
X build > "$W/out" 2>&1; want "build exits 0" 0 $?
snap() { find "$R" -type f -newer "$W/c.json" -printf "%P %s %T@\n" | sort; }
before=$(snap); sleep 1
X status > /dev/null 2>&1; X status --json > "$W/out" 2>/dev/null; X list > /dev/null 2>&1; X check > /dev/null 2>&1
after=$(snap)
test "$before" = "$after" && ok "status, list, check change no file" || bad "status, list, check change no file" "files changed"
jis "status --json is one document, ok:true" "$W/out" ok true
X status --json > "$W/out" 2> "$W/err"; empty "status --json: nothing on stderr" "$W/err"

# flags ----
X status --bogus > "$W/out" 2> "$W/err"; want "unknown flag exits 2" 2 $?
has "unknown flag is named" "$W/err" "--bogus"
X build --site > "$W/out" 2> "$W/err"; want "missing value exits 2" 2 $?
has "missing value names the flag" "$W/err" "site"
X build --site --jobs 2 > "$W/out" 2> "$W/err"; want "a value flag never swallows the next value flag" 2 $?
X deploy --dry-run --live > "$W/out" 2> "$W/err"; want "--dry-run with --live exits 2" 2 $?
has "the contradiction is named" "$W/err" "contradict"
X build --live=1 > "$W/out" 2> "$W/err"; want "a switch with =value is refused" 2 $?
X deploy --prod > "$W/out" 2> "$W/err"; want "--prod without --live exits 2" 2 $?
X build --jobs 99 > "$W/out" 2> "$W/err"; want "--jobs out of range exits 2" 2 $?
X build --site=a.example.com --dry-run > "$W/out" 2>&1; want "--flag=value works" 0 $?
X translate --slug -h > "$W/out" 2>&1; want "-h as a value is not help" 0 $?

# bad config ----
printf '{ "jbos": 2 }' > "$W/typo.json"; cp "$W/so-host-limi.json" "$W/typo-dir.json" 2>/dev/null
"$EXE" status --config "$W/typo.json" > "$W/out" 2> "$W/err"; want "typo key exits 2" 2 $?
has "typo key is named" "$W/err" "jbos"
"$EXE" status --json --config "$W/typo.json" > "$W/out" 2>/dev/null; jis "config failure JSON: code config" "$W/out" code config
jis "config failure JSON: retry never" "$W/out" retry never
printf '{ "jobs": "two" }' > "$W/type.json"
"$EXE" status --config "$W/type.json" > "$W/out" 2> "$W/err"; want "wrong type exits 2" 2 $?
has "wrong type names the key" "$W/err" "jobs"
printf '{ "limits": {} }' > "$W/lim.json"
"$EXE" status --config "$W/lim.json" > "$W/out" 2> "$W/err"; want "limits in aa-conf-main.json are refused" 2 $?
has "the limits refusal points at so-host-limi.json" "$W/err" "so-host-limi.json"
"$EXE" status --config "$W/missing.json" > "$W/out" 2> "$W/err"; want "a missing config exits 2" 2 $?
NL="$(mktemp -d)"; mkdir -p "$NL/a/b/c"; printf '{}' > "$NL/a/b/c/aa-conf-main.json"
cp "$EXE" "$NL/a/b/c/ws-site-stat-copy"
( cd "$NL" && "$NL/a/b/c/ws-site-stat-copy" status --config "$NL/a/b/c/aa-conf-main.json" > "$W/out" 2> "$W/err" ); want "no so-host-limi.json anywhere exits 2" 2 $?
has "the missing limits file is named" "$W/err" "so-host-limi.json"
mv "$NL" "$W/nolim-tmp"
printf '{ "translate_providers": [ { "name": "c", "base_url": "https://x.test/v1", "key_env": "sk-live-123" } ] }' > "$W/key.json"
"$EXE" status --config "$W/key.json" > "$W/out" 2> "$W/err"; want "a key pasted into key_env is refused" 2 $?

# --json on every command ----
X list --json > "$W/out" 2> "$W/err"; jis "list --json ok" "$W/out" ok true
X on a.example.com --json > "$W/out" 2> "$W/err"; jis "wrapped success: ok:true" "$W/out" ok true
jis "wrapped success: cmd" "$W/out" cmd on
X on nope.example.com --json > "$W/out" 2> "$W/err"; jis "usage failure JSON: code usage" "$W/out" code usage
jis "usage failure JSON: exit 2" "$W/out" exit 2
X build --json --dry-run > "$W/out" 2>/dev/null; jis "build --dry-run --json: dry_run" "$W/out" dry_run true

# words a command does not take, contradicting flags, ids that are paths (audit A01 A03 A09 A16) ----
X deploy a.example.com --live > "$W/out" 2> "$W/err"; want "deploy <site> --live is refused (never deploys all)" 2 $?
has "the extra word is named" "$W/err" "a.example.com"
X build -dry-run > /dev/null 2>&1; want "a single-dash typo is refused" 2 $?
X deploy --stage --prod --live > /dev/null 2>&1; want "--stage with --prod is refused" 2 $?
X on a.example.com --json > "$W/out" 2>/dev/null; jis "a local write is not reported as a dry run" "$W/out" dry_run false
X export ../../x > /dev/null 2>&1; want "a path as a site id is refused" 2 $?

# outbound without --live is a plan ----
X deploy --json > "$W/out" 2>/dev/null; jis "deploy without --live: dry_run:true" "$W/out" dry_run true
jis "deploy without --live: exit 0" "$W/out" exit 0
X translate > "$W/out" 2>&1; want "translate without --live exits 0 (plan)" 0 $?
X domain move a.example.com --to c.example.com > "$W/out" 2>&1; want "domain move without --live exits 0 (plan)" 0 $?
test -d "$R/sites/a.example.com" && ok "the dry-run move moved nothing" || bad "the dry-run move moved nothing" "folder gone"

# guards ----
X off a.example.com > /dev/null 2>&1
X build --site a.example.com --json > "$W/out" 2>/dev/null; jis "a disabled site: code disabled" "$W/out" code disabled
jis "a disabled site: exit 3" "$W/out" exit 3
X on a.example.com > /dev/null 2>&1
mkdir -p "$W/tight"; node -e 'const f=process.argv[1];const l=JSON.parse(require("fs").readFileSync(f));l.pages.files=3;require("fs").writeFileSync(process.argv[2],JSON.stringify(l))' "$W/so-host-limi.json" "$W/tight/so-host-limi.json"
cp "$W/c.json" "$W/tight/aa-conf-main.json"
"$EXE" build --config "$W/tight/aa-conf-main.json" --json > "$W/out" 2>/dev/null; jis "over the file limit: code guard" "$W/out" code guard
jis "over the file limit: exit 3" "$W/out" exit 3
mkdir -p "$R/.cache"; sleep 300 & SLP=$!; printf '%s 1\n' "$SLP" > "$R/.cache/run.lock"
X build --json > "$W/out" 2>/dev/null; jis "a held lock: code busy" "$W/out" code busy
jis "a held lock: retry later" "$W/out" retry later
kill "$SLP" 2>/dev/null; wait "$SLP" 2>/dev/null
X build > "$W/out" 2>&1; want "a lock whose holder is gone is taken over" 0 $?

# a site list that does not load stops import before any write (audit A04) ----
X export a.example.com --out "$W/a.zip" > /dev/null 2>&1; want "export exits 0" 0 $?
cp "$R/00-config-sites.json" "$W/sites.bak"; printf '[{"id":"a.example.com","enabled":tru' > "$R/00-config-sites.json"; cp "$R/00-config-sites.json" "$W/sites.bad"
X import "$W/a.zip" --to z.example.com > /dev/null 2>&1; want "import with a broken site list exits 2" 2 $?
cmp -s "$R/00-config-sites.json" "$W/sites.bad" && ok "the broken site list was not overwritten" || bad "the broken site list was not overwritten" "file changed"
test ! -d "$R/sites/z.example.com" && ok "nothing was imported" || bad "nothing was imported" "folder made"
cp "$W/sites.bak" "$R/00-config-sites.json"

# errors reach stderr when stdout is thrown away ----
X on nope.example.com > /dev/null 2> "$W/err"; has "stderr keeps the error" "$W/err" "nope.example.com"

# closed pipe: no crash, no trace ----
X help 2> "$W/err" | head -c 1 > /dev/null; test "${PIPESTATUS[0]}" -le 1 && ok "closed pipe does not crash" || bad "closed pipe does not crash" "exit ${PIPESTATUS[0]}"
if grep -qiE "panic|error\.|\.zig:[0-9]" "$W/err"; then bad "closed pipe prints no trace" "$(head -c 200 "$W/err")"; else ok "closed pipe prints no trace"; fi

# docs: no empty doc file ----
APPU="$(cd "$(dirname "$0")/.." && pwd)"
e=$(find "$APPU/.10-docs" "$APPU/.10-documents" -name "*.md" -size 0 2>/dev/null | head -3)
[ -z "$e" ] && ok "no empty doc file" || bad "no empty doc file" "$e"

echo; echo "contract: $PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
# ========================___THIS_IS_THE_END___========================
# ===============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___===============
