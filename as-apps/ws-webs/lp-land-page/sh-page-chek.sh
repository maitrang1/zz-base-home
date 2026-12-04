# ===================================================================
# Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
# Des: Checks every page and file name in this kit
# Flo: list files > name rule > page header and footer > flush-left > media links > report
# I/O: this folder (read only, skips aa-real-used/) > findings on stdout, exit 0 clean, 2 usage, 3 findings
# Run: bash ~/zz-base-home/as-apps/ws-webs/lp-land-page/sh-page-chek.sh
# ===================================================================
set -u
here="$(cd "$(dirname "$0")" && pwd)"
[ "${1:-}" = "--help" ] && { echo "usage: sh-page-chek.sh [--help]"; exit 0; }
[ $# -gt 0 ] && { echo "usage: sh-page-chek.sh [--help]" >&2; exit 2; }
bad=0
say() { echo "FIND $1"; bad=$((bad+1)); }
cd "$here" || exit 2
while IFS= read -r f; do
b="$(basename "$f")"
echo "$b" | grep -Eq '^[a-z]{2}(-[a-z0-9]{4}){1,4}\.[a-z]{2,4}$' || say "name rule: $f"
done < <(find . -type f -not -name CLAUDE.md -not -path './do-documents/*' -not -path './aa-real-used/*' | sort)
while IFS= read -r d; do
b="$(basename "$d")"
echo "$b" | grep -Eq '^[a-z]{2}(-[a-z0-9]{4}){1,4}$' || say "folder name rule: $d"
done < <(find . -mindepth 1 -type d -not -path './do-documents*' -not -path './aa-real-used/*' | sort)
while IFS= read -r f; do
[ "$(head -c 8 "$f")" = "<!-- ===" ] || say "no header: $f"
tail -n 2 "$f" | head -n 1 | grep -q 'THIS_IS_THE_END' || say "no footer: $f"
grep -Eq '^[[:space:]]' "$f" && say "indented line: $f"
grep -Eq '^$' "$f" && say "blank line: $f"
grep -q $'\r' "$f" && say "CR in file: $f"
dir="$(dirname "$f")"
for ref in $(grep -Eo 'st-medi-file/[A-Za-z0-9_./-]+\.jpg' "$f" | sort -u); do
[ -f "$dir/$ref" ] || say "missing media $ref in $f"
done
done < <(find . -name '*.html' -not -path './aa-real-used/*' | sort)
echo "files $(find . -type f | wc -l) · findings $bad"
[ "$bad" -eq 0 ] && exit 0
exit 3
# =======================___THIS_IS_THE_END___=======================
# ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
