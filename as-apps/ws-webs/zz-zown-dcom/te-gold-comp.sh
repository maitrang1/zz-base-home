#!/usr/bin/env bash
# ===================================================================
# Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
# Des: Golden compare: old Node deploy folder vs this exe's out folder
# Flo: list files in both > non-post files must match byte for byte > post pages must match after whitespace normalizing
# I/O: two folders (args) > one line per difference, exit 0 equal or 1 different
# Run: bash ~/zz-base-home/as-apps/ws-webs/zz-zown-dcom/te-gold-comp.sh <old-deploy> <new-out>
# ===================================================================
set -u; old="${1:?old deploy dir}"; new="${2:?new out dir}"; bad=0
norm() { perl -0pe "s/&#39;/'/g; s/>\s+</></g; s/\s+<\/p>/<\/p>/g; s/\s+\$//" "$1"; }
cd "$old" && find . -type f | sort > /tmp/te-gold-old.$$; cd "$new" && find . -type f | sort > /tmp/te-gold-new.$$
diff -q /tmp/te-gold-old.$$ /tmp/te-gold-new.$$ >/dev/null || { echo "file lists differ"; diff /tmp/te-gold-old.$$ /tmp/te-gold-new.$$ | head; bad=1; }
while read -r f; do [ -f "$old/$f" ] && [ -f "$new/$f" ] || continue
case "$f" in ./blogs/*/index.html|./*/blogs/*/index.html) [ "$(norm "$old/$f")" = "$(norm "$new/$f")" ] || { echo "post differs: $f"; bad=1; } ;; *) cmp -s "$old/$f" "$new/$f" || { echo "differs: $f"; bad=1; } ;; esac
done < /tmp/te-gold-old.$$
rm -f /tmp/te-gold-old.$$ /tmp/te-gold-new.$$; [ $bad -eq 0 ] && echo "golden: equal"; exit $bad
# =======================___THIS_IS_THE_END___=======================
# ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
