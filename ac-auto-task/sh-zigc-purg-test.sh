# ===================================================================
# Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
# Des: Tests for sh-zigc-purg.sh on a scratch cache, never the real one
# Flo: scratch caches with 2 MB entries > dry-run keeps all > under the cap nothing goes > live over the cap empties the folder > bad folder name refused
# I/O: none > PASS/FAIL lines, exit 0 only if all pass
# Run: bash ~/zz-base-home/ac-auto-task/sh-zigc-purg-test.sh
# ===================================================================
set -u
dirz=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); scr="$dirz/sh-zigc-purg.sh"
tmpz=$(mktemp -d); pass=0; fail=0; trap 'rm -rf "$tmpz"' EXIT
ok() { echo "PASS  $1"; pass=$((pass + 1)); }
bad() { echo "FAIL  $1"; fail=$((fail + 1)); }
loc="$tmpz/zig-cache-loc"; glo="$tmpz/zig-cache-glo"
mk() { mkdir -p "$1/o/$2"; head -c 2097152 /dev/zero > "$1/o/$2/f.bin"; }
run() { ZIGC_PROC=zig-none-xyz ZIG_LOCAL_CACHE_DIR="$loc" ZIG_GLOBAL_CACHE_DIR="$glo" bash "$scr" "$@"; }
mk "$loc" a1; mk "$loc" a2; mk "$glo" b1
out=$(run 1); rc=$?
[[ $rc -eq 0 && $out == *"would wipe"* ]] && ok "dry-run exits 0 and says would wipe" || bad "dry-run exits 0 and says would wipe"
[[ -d $loc/o/a1 && -d $glo/o/b1 ]] && ok "dry-run removes nothing" || bad "dry-run removes nothing"
out=$(run 100 --live); rc=$?
[[ $rc -eq 0 && $out == "zigc kept"* && -d $loc/o/a1 && -d $glo/o/b1 ]] && ok "under the cap nothing goes" || bad "under the cap nothing goes"
out=$(run 1 --live); rc=$?
[[ $rc -eq 0 && $out == "zigc wiped"* ]] && ok "over the cap live says wiped" || bad "over the cap live says wiped"
[[ -d $loc && -d $glo && -z $(ls -A "$loc") && -z $(ls -A "$glo") ]] && ok "over the cap every entry goes, the folders stay" || bad "over the cap every entry goes, the folders stay"
mkdir -p "$tmpz/plain/o/old"
out=$(ZIGC_PROC=zig-none-xyz ZIG_LOCAL_CACHE_DIR="$tmpz/plain" ZIG_GLOBAL_CACHE_DIR="$glo" bash "$scr" 0 --live); rc=$?
[[ $rc -eq 4 && -d $tmpz/plain/o/old ]] && ok "a folder name without zig is refused (exit 4) and untouched" || bad "a folder name without zig is refused (exit 4) and untouched"
echo "-- $pass passed, $fail failed"; [[ $fail -eq 0 ]]
