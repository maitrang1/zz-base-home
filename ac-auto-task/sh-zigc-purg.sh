#!/usr/bin/env bash
# ===================================================================
# Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
# Des: Wipe a zig cache folder that grew past a size cap, so it cannot grow forever (Unix). Never a partial delete: zig does not recheck its manifests, a half-deleted cache breaks the next build
# Flo: skip if zig runs > read ZIG_LOCAL_CACHE_DIR + ZIG_GLOBAL_CACHE_DIR (else ~/.cache/zig) > refuse a path whose folder name has no zig > a folder over max MB loses every entry (--live) or is only counted
# I/O: [max MB (default 4096)] [--live] + env ZIG_LOCAL_CACHE_DIR, ZIG_GLOBAL_CACHE_DIR, ZIGC_PROC (process name, default zig) > one line "zigc wiped N MB" or "zigc kept N MB"; exit 0 ok or skip, 4 refused path
# Run: bash "~/zz-base-home/ac-auto-task/sh-zigc-purg.sh" 4096 --live
# ===================================================================
set -u
maxm=${1:-4096}; live=${2:-}
pgrep -x "${ZIGC_PROC:-zig}" >/dev/null 2>&1 && { echo "zigc busy skip"; exit 0; }
dirs=()
for v in "${ZIG_LOCAL_CACHE_DIR-}" "${ZIG_GLOBAL_CACHE_DIR-}"; do [[ -n $v ]] && dirs+=("$v"); done
[[ ${#dirs[@]} -gt 0 ]] || dirs=("$HOME/.cache/zig")
wiped=0; kept=0
for d in "${dirs[@]}"; do
case $(basename "$d") in *zig*) ;; *) echo "zigc refuse $d"; exit 4 ;; esac
[[ -d $d ]] || continue
mb=$(( $(du -sk "$d" 2>/dev/null | cut -f1) / 1024 ))
if [[ $mb -le $maxm ]]; then kept=$((kept + mb)); continue; fi
[[ $live == --live ]] && find "$d" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +
wiped=$((wiped + mb))
done
if [[ $wiped -gt 0 ]]; then
if [[ $live == --live ]]; then word=wiped; else word="would wipe"; fi
echo "zigc $word $wiped MB, kept $kept MB"
else
echo "zigc kept $kept MB"
fi
