# ===================================================================
# Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
# Des: Tests sh-page-chek.sh on a scratch copy (never the real kit)
# Flo: build clean fixture > one broken case at a time > expect exit code and FIND text
# I/O: scratch dir under TMPDIR > prints PASS/FAIL per case, exit 0 all pass, 1 any fail
# Run: bash ~/zz-base-home/as-apps/ws-webs/lp-land-page/sh-page-chek-test.sh
# ===================================================================
set -u
here="$(cd "$(dirname "$0")" && pwd)"
t="$(mktemp -d)"
trap 'rm -rf "$t"' EXIT
fail=0
page() {
printf '<!-- ===================================================================\nOwn: zzOWN.com\n=================================================================== -->\n<p>x</p>\n<!-- =======================___THIS_IS_THE_END___======================= -->\n<!-- ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___============== -->\n' > "$1"
}
fresh() {
rm -rf "$t/k"
mkdir -p "$t/k/dr-draf-nich/ab-test-demo-long/st-medi-file" "$t/k/aa-real-used"
cp "$here/sh-page-chek.sh" "$t/k/"
page "$t/k/dr-draf-nich/ab-test-demo-long/ht-page-long-0001.html"
}
case_() {
out="$(cd "$t/k" && bash sh-page-chek.sh "${@:3}" 2>&1)"
rc=$?
if [ "$rc" = "$2" ] && echo "$out" | grep -q "$1"; then echo "PASS $1 rc=$rc"; else echo "FAIL $1 want rc=$2 got rc=$rc"; fail=1; fi
}
p="$t/k/dr-draf-nich/ab-test-demo-long"
fresh; case_ "findings 0" 0
fresh; page "$p/Bad_Name.html"; case_ "name rule" 3
fresh; printf '  x\n' >> "$p/ht-page-long-0001.html"; case_ "indented line" 3
fresh; printf '\n' >> "$p/ht-page-long-0001.html"; case_ "blank line" 3
fresh; sed -i '$d' "$p/ht-page-long-0001.html"; case_ "no footer" 3
fresh; sed -i '1s/.*/<p>no header<\/p>/' "$p/ht-page-long-0001.html"; case_ "no header" 3
fresh; sed -i 's/<p>x<\/p>/<img src="st-medi-file\/jp-test-0001.jpg">/' "$p/ht-page-long-0001.html"; case_ "missing media" 3
fresh; mkdir "$p/Bad_Dir"; case_ "folder name rule" 3
fresh; printf 'not a page\n' > "$t/k/aa-real-used/stossuhcmlpa-real.html"; case_ "findings 0" 0
fresh; case_ "usage" 2 x
exit "$fail"
# =======================___THIS_IS_THE_END___=======================
# ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
