# ===================================================================
# Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
# Des: Tests for sh-cmds-linu.sh with a fake mise and wo
# Flo: temp tree > each task id > unknown id > exit code > cwd > aa-conf-main.env > mise fallback
# I/O: none > PASS/FAIL lines, exit 0 only if all pass
# Run: bash ~/zz-base-home/ac-auto-task/sh-cmds-linu-test.sh
# ===================================================================
set -u
dirz=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
tmpz=$(mktemp -d); pass=0; fail=0; trap 'mv "$tmpz" "$tmpz.done" 2>/dev/null' EXIT
ok() { echo "PASS  $1"; pass=$((pass + 1)); }
bad() { echo "FAIL  $1"; fail=$((fail + 1)); }
chk() { local name=$1; shift; if "$@"; then ok "$name"; else bad "$name"; fi; }
mkdir -p "$tmpz/ac-auto-task" "$tmpz/as-apps/os-syst/wo-work-mode/zig-out/bin" "$tmpz/as-apps/os-syst/ss-star-shut" "$tmpz/home/.local/bin"
cp "$dirz/sh-cmds-linu.sh" "$tmpz/ac-auto-task/"; logz="$tmpz/calls.log"; wo="$tmpz/as-apps/os-syst/wo-work-mode/zig-out/bin/wo-work-mode"
printf '#!/usr/bin/env bash\necho "mise $*" >> "%s"\necho "dev=${WO_DEVI_NAME:-}" >> "%s"\necho "cwd=$PWD" >> "%s"\ncase "$*" in *" feed "*) exit "${FAKE_RC_FEED:-${FAKE_RC:-0}}";; esac\nexit "${FAKE_RC:-0}"\n' "$logz" "$logz" "$logz" > "$tmpz/mise"; chmod +x "$tmpz/mise"; cp "$tmpz/mise" "$tmpz/home/.local/bin/mise"
printf 'echo "guar $*" >> "%s"\n' "$logz" > "$tmpz/as-apps/os-syst/ss-star-shut/ru-shut-guar.sh"
run() { : > "$logz"; env -u WO_DEVI_NAME -u CMDS_MISE CMDS_MISE="$tmpz/mise" bash "$tmpz/ac-auto-task/sh-cmds-linu.sh" "$@"; }
echo "-- cmds-linu"
for pair in "wipz-sync|wipz --live" "docs-sync|docs sync --live" "secr-sync|secr sync --live" "part-sync|part sync --live" "home-beat|beat --live" "home-bkup-stat|bkup stat --live" "home-bkup-nigh|bkup nigh --live" "home-doct|doct" "home-dril|dril --live" "code-sync|sync --live" "cicd-stat|ci stat" "cicd-rele|ci rele" "cicd-test|ci test" "cicd-leak|ci leak" "cicd-lock|ci lock" "cicd-repr|ci repr" "cicd-deps|ci deps"; do id=${pair%%|*}; args=${pair#*|}; run "$id"; chk "$id runs wo $args" grep -q -x "mise exec -- $wo $args" "$logz"; done
cp "$dirz/sh-zigc-purg.sh" "$tmpz/ac-auto-task/"; mkdir -p "$tmpz/plain/o/old"
ZIGC_PROC=zig-none-xyz ZIG_LOCAL_CACHE_DIR="$tmpz/plain" ZIG_GLOBAL_CACHE_DIR="$tmpz/plain" run zigc-purg >/dev/null; rcz=$?; chk "zigc-purg runs the purge script and passes its exit code (4 for a folder without zig)" test "$rcz" -eq 4
scr="$tmpz/as-apps/ws-webs/sc-scra-webs/zig-out/bin/sc-scra-webs"; run scra-raws; chk "scra-raws runs scra run" grep -q -x "mise exec -- $scr run --seed-file $HOME/.zz-base-part/as-apps/ws-webs/sc-scra-webs/seeds.txt --follow 800 --live" "$logz"
run scra-cars; chk "scra-cars runs scra cars" grep -q -x "mise exec -- $scr cars --live" "$logz"
run scra-inge; chk "scra-inge runs scra ingest" grep -q -x "mise exec -- $scr ingest --live" "$logz"
run scra-cont; chk "scra-cont runs scra cont" grep -q -x "mise exec -- $scr cont --live" "$logz"
run scra-sync; chk "scra-sync runs scra sync" grep -q -x "mise exec -- $scr sync --live" "$logz"
fbx="$tmpz/as-apps/ch-chat/fb-face-webs/zig-out/bin/fb-face-webs"; zax="$tmpz/as-apps/ch-chat/za-zalo-webs/zig-out/bin/za-zalo-webs"
run face-watc; chk "face-watc runs fb alive" grep -q -x "mise exec -- $fbx alive --acct all" "$logz"
run zalo-watc; chk "zalo-watc runs za alive" grep -q -x "mise exec -- $zax alive --acct all" "$logz"
zlx="$tmpz/as-apps/ch-chat/za-zalo-mess/zig-out/bin/za-zalo-mess"; dax="$tmpz/as-apps/da-data/da-loca-clou/zig-out/bin/da-loca-clou"
ddx="$tmpz/as-apps/op-oper/dd-dupe-find/zig-out/bin/dd-dupe-find"
mbx="$tmpz/as-apps/op-oper/mb-medi-bund/zig-out/bin/mb-medi-bund"
pbx="$tmpz/as-apps/op-oper/pb-prod-bund/zig-out/bin/pb-prod-bund"
pdx="$tmpz/as-apps/dc-docs/pd-prod-desc/zig-out/bin/pd-prod-desc"
pmx="$tmpz/as-apps/op-oper/pm-prod-mast/zig-out/bin/pm-prod-mast"
ppx="$tmpz/as-apps/op-oper/pp-prod-part/zig-out/bin/pp-prod-part"
ptx="$tmpz/as-apps/op-oper/pt-prod-temp/zig-out/bin/pt-prod-temp"
vcx="$tmpz/as-apps/ai-mind/vi-text-clea/zig-out/bin/vi-text-clea"
zlx="$tmpz/as-apps/ch-chat/za-zalo-mess/zig-out/bin/za-zalo-mess"
acc="$tmpz/ac-auto-task/aa-conf-accts.txt"; printf '# fake accounts\na001 off on pa_one:a000/b000/c000\na002 on on pa_two:a000/b000/c000\r\na003 off off pa_off:a000/b000/c000\n' > "$acc"
run zalo-mess; chk "zalo-mess reads the account with read on" grep -q -x "mise exec -- $zlx --pool pa_two:a000/b000/c000 --acct a002 watch --max-checks 1" "$logz"; chk "zalo-mess skips an account with read off" test "$(grep -c -- '--acct a001' "$logz")" = 0
run text-cars
chk "text-cars: sync for account 1" grep -q -x "mise exec -- $vcx sync --nich cars --pool pa_one:a000/b000/c000 --live" "$logz"
chk "text-cars: sync for account 2" grep -q -x "mise exec -- $vcx sync --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
chk "text-cars: revi for account 1" grep -q -x "mise exec -- $vcx revi --nich cars --pool pa_one:a000/b000/c000 --live" "$logz"
chk "text-cars: revi for account 2" grep -q -x "mise exec -- $vcx revi --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
chk "text-cars skips an off account" test "$(grep -c pa_off "$logz")" = 0
FAKE_RC=5 run text-cars; chk "text-cars exits with the first failure" test $? -eq 5; chk "text-cars still runs the last account after a failure" grep -q -x "mise exec -- $vcx revi --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
run bund-cars
chk "bund-cars: bund for account 1" grep -q -x "mise exec -- $pbx bund --nich cars --pool pa_one:a000/b000/c000 --live" "$logz"
chk "bund-cars: bund for account 2" grep -q -x "mise exec -- $pbx bund --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
chk "bund-cars: link for account 1" grep -q -x "mise exec -- $mbx link --nich cars --pool pa_one:a000/b000/c000 --live" "$logz"
chk "bund-cars: link for account 2" grep -q -x "mise exec -- $mbx link --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
chk "bund-cars: copy for account 1" grep -q -x "mise exec -- $mbx copy --nich cars --pool pa_one:a000/b000/c000 --live" "$logz"
chk "bund-cars: copy for account 2" grep -q -x "mise exec -- $mbx copy --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
pix="$tmpz/as-apps/op-oper/pi-prod-imgs/zig-out/bin/pi-prod-imgs"
chk "bund-cars: look for account 1" grep -q -x "mise exec -- $pix look --nich cars --pool pa_one:a000/b000/c000 --live --max 4" "$logz"
chk "bund-cars: look for account 2" grep -q -x "mise exec -- $pix look --nich cars --pool pa_two:a000/b000/c000 --live --max 4" "$logz"
chk "bund-cars: dele for account 1" grep -q -x "mise exec -- $mbx dele --nich cars --pool pa_one:a000/b000/c000 --live" "$logz"
chk "bund-cars: dele for account 2" grep -q -x "mise exec -- $mbx dele --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
chk "bund-cars: hash for account 1" grep -q -x "mise exec -- $ddx hash --nich cars --pool pa_one:a000/b000/c000 --live" "$logz"
chk "bund-cars: hash for account 2" grep -q -x "mise exec -- $ddx hash --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
chk "bund-cars: find for account 1" grep -q -x "mise exec -- $ddx find --nich cars --pool pa_one:a000/b000/c000 --live" "$logz"
chk "bund-cars: find for account 2" grep -q -x "mise exec -- $ddx find --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
chk "bund-cars skips an off account" test "$(grep -c pa_off "$logz")" = 0
FAKE_RC=5 run bund-cars; chk "bund-cars exits with the first failure" test $? -eq 5; chk "bund-cars still runs the last account after a failure" grep -q -x "mise exec -- $ddx find --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
run spec-cars
chk "spec-cars: spec sync once for every account" grep -q -x "mise exec -- $ptx spec sync --nich cars --pool pa_one:a000/b000/c000 --pool pa_two:a000/b000/c000 --live" "$logz"
chk "spec-cars: spec find once for every account" grep -q -x "mise exec -- $ptx spec find --nich cars --pool pa_one:a000/b000/c000 --pool pa_two:a000/b000/c000 --live" "$logz"
chk "spec-cars skips an off account" test "$(grep -c pa_off "$logz")" = 0
FAKE_RC=5 run spec-cars; chk "spec-cars exits with the first failure" test $? -eq 5; chk "spec-cars still runs the last account after a failure" grep -q -x "mise exec -- $ptx spec find --nich cars --pool pa_one:a000/b000/c000 --pool pa_two:a000/b000/c000 --live" "$logz"
run prod-cars
chk "prod-cars: impo for account 1" grep -q -x "mise exec -- $pmx impo --nich cars --pool pa_one:a000/b000/c000 --live" "$logz"
chk "prod-cars: impo for account 2" grep -q -x "mise exec -- $pmx impo --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
chk "prod-cars: quot for account 1" grep -q -x "mise exec -- $pmx quot --nich cars --pool pa_one:a000/b000/c000 --live" "$logz"
chk "prod-cars: quot for account 2" grep -q -x "mise exec -- $pmx quot --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
chk "prod-cars skips an off account" test "$(grep -c pa_off "$logz")" = 0
FAKE_RC=5 run prod-cars; chk "prod-cars exits with the first failure" test $? -eq 5; chk "prod-cars still runs the last account after a failure" grep -q -x "mise exec -- $pmx quot --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
run prod-part
chk "prod-part: runz for account 1" grep -q -x "mise exec -- $ppx runz --nich cars --pool pa_one:a000/b000/c000 --live" "$logz"
chk "prod-part: runz for account 2" grep -q -x "mise exec -- $ppx runz --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
chk "prod-part skips an off account" test "$(grep -c pa_off "$logz")" = 0
FAKE_RC=5 run prod-part; chk "prod-part exits with the first failure" test $? -eq 5; chk "prod-part still runs the last account after a failure" grep -q -x "mise exec -- $ppx runz --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
run desc-cars
chk "desc-cars: draf for account 1" grep -q -x "mise exec -- $pdx draf --nich cars --pool pa_one:a000/b000/c000 --live" "$logz"
chk "desc-cars: draf for account 2" grep -q -x "mise exec -- $pdx draf --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
chk "desc-cars skips an off account" test "$(grep -c pa_off "$logz")" = 0
FAKE_RC=5 run desc-cars; chk "desc-cars exits with the first failure" test $? -eq 5; chk "desc-cars still runs the last account after a failure" grep -q -x "mise exec -- $pdx draf --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"
run prod-part; chk "prod-part no longer feeds a011" test "$(grep -c -- ' --part ' "$logz")" = 0
run a011-post; chk "a011-post exits 0 when every step works" test $? -eq 0; FAKE_RC=5 run a011-post; chk "a011-post exits with the first failure" test $? -eq 5; chk "a011-post sends from its own cars" grep -q -x "mise exec -- ${ppx%/op-oper/*}/ch-chat/za-zalo-post/zig-out/bin/za-zalo-post cars --part pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa --pool pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa:a000/b000/c000 --live" "$logz"; chk "a011-post leaves account 2 alone" test "$(grep -c pa_he3d5e5mr3bbbc02a85vdfwsaw7ddxt7p "$logz")" = 0; FAKE_RC=4 run a011-post; chk "a011-post: hours or caps is not a failure" test $? -eq 0
FAKE_RC=2 run text-cars; chk "text-cars: a sync exit 2 still fails" test $? -eq 2
FAKE_RC=4 run spec-cars; chk "spec-cars: a sync exit 4 still fails" test $? -eq 4
mv "$acc" "$acc.off"; run text-cars 2>/dev/null; chk "a missing account list is an error" test $? -eq 2; mv "$acc.off" "$acc"
pqx="$tmpz/as-apps/mk-mark/pq-prod-queu/zig-out/bin/pq-prod-queu"; run queu-cars; chk "queu-cars runs pq runz cars live" grep -q -x "mise exec -- $pqx runz --nich cars --live" "$logz"
run loca-clou; chk "loca-clou runs da sync live" grep -q -x "mise exec -- $dax sync --live" "$logz"
drx="$tmpz/as-apps/da-data/da-loca-driv/zig-out/bin/da-loca-driv"; run loca-driv; chk "loca-driv runs driv sync live" grep -q -x "mise exec -- $drx sync --live" "$logz"
slx="$tmpz/as-apps/ch-chat/sl-tick-time/zig-out/bin/sl-tick-time"; run tick-scan; chk "tick-scan runs sl scan live" grep -q -x "mise exec -- $slx scan --live" "$logz"
for trip in "heal-boar|mn-moni/hb-apps-stat|runz --live" "aler-dedu|mn-moni/ax-aler-dedu|runz --live" "chat-dige|ch-chat/gp-chat-dige|dige --live" "cust-view|sa-sale/cm-cust-view|bild --live" "data-back|da-data/db-data-back|runz --live" "reti-poli|da-data/rv-reti-poli|runz --live" "repo-week|mn-moni/wr-repo-week|make --live" "post-cars|mk-mark/pp-post-send|runz --nich cars" "seoz-cars|mk-mark/yt-vide-seoz|runz --nich cars --live" "bund-chek|op-oper/pb-prod-bund|chek --nich cars"; do IFS="|" read -r sid sapp sarg <<< "$trip"; sexe="$tmpz/as-apps/$sapp/zig-out/bin/${sapp##*/}"; run "$sid"; chk "$sid runs ${sapp##*/} $sarg" grep -q -x "mise exec -- $sexe $sarg" "$logz"; done
run face-scra; chk "face-scra runs fb read feed" grep -q -x "mise exec -- $fbx read feed --live --acct all" "$logz"
for pair in "rank-cars|$tmpz/as-apps/mk-mark/pr-prod-rank/zig-out/bin/pr-prod-rank" "prod-data|$tmpz/as-apps/op-oper/pd-prod-data/zig-out/bin/pd-prod-data"; do sid=${pair%%|*}; sexe=${pair#*|}; run "$sid"; chk "$sid: account 1" grep -q -x "mise exec -- $sexe runz --nich cars --pool pa_one:a000/b000/c000 --live" "$logz"; chk "$sid: account 2" grep -q -x "mise exec -- $sexe runz --nich cars --pool pa_two:a000/b000/c000 --live" "$logz"; chk "$sid skips an off account" test "$(grep -c pa_off "$logz")" = 0; done
run zalo-scra; chk "zalo-scra reads first" grep -q -x "mise exec -- $zax run read --live --acct all" "$logz"; chk "zalo-scra then feeds" grep -q -x "mise exec -- $zax feed --live --acct all" "$logz"
FAKE_RC=5 run zalo-scra; chk "zalo-scra exits with the read failure" test $? -eq 5
FAKE_RC_FEED=3 run zalo-scra; chk "zalo-scra: feed with nothing new (3) is ok" test $? -eq 0
FAKE_RC_FEED=1 run zalo-scra; chk "zalo-scra: a feed failure (1) still fails" test $? -eq 1
run linu-shut-nigh; chk "linu-shut-nigh runs the guard tick" grep -q -x "guar tick" "$logz"
mkdir -p "$tmpz/as-apps/ai-mind/sk-skil-tool"; printf 'echo skil >> "%s"\nexit 3\n' "$logz" > "$tmpz/as-apps/ai-mind/sk-skil-tool/sh-bins-inst.sh"; run skil-copy; rc=$?; chk "skil-copy runs the skill installer" grep -q -x "skil" "$logz"; chk "skil-copy exit code passes through" test $rc -eq 3
run wipz-sync; chk "task runs from the repo root" grep -q -x "cwd=$tmpz" "$logz"
run nope-nope 2>"$tmpz/err.txt"; rc=$?; chk "unknown id exits 2" test $rc -eq 2
chk "unknown id says so" grep -q "unknown task id: nope-nope" "$tmpz/err.txt"
run 2>/dev/null; chk "no id exits 2" test $? -eq 2
FAKE_RC=7 run home-doct; chk "exit code passes through" test $? -eq 7
printf '# private\nWO_DEVI_NAME=dev9\nCMDS_MISE=%s\n' "$tmpz/mise" > "$tmpz/ac-auto-task/aa-conf-main.env"
: > "$logz"; env -u WO_DEVI_NAME -u CMDS_MISE bash "$tmpz/ac-auto-task/sh-cmds-linu.sh" wipz-sync; chk "aa-conf-main.env sets the device name" grep -q -x "dev=dev9" "$logz"
chk "aa-conf-main.env sets the mise command" grep -q "^mise exec -- " "$logz"
: > "$logz"; env -u CMDS_MISE WO_DEVI_NAME=envwins bash "$tmpz/ac-auto-task/sh-cmds-linu.sh" wipz-sync; chk "env var beats the file" grep -q -x "dev=envwins" "$logz"
rm -f "$tmpz/ac-auto-task/aa-conf-main.env"; : > "$logz"; env -u WO_DEVI_NAME -u CMDS_MISE HOME="$tmpz/home" PATH="/usr/bin:/bin" bash "$tmpz/ac-auto-task/sh-cmds-linu.sh" wipz-sync 2>/dev/null
if PATH="/usr/bin:/bin" command -v mise >/dev/null 2>&1; then echo "SKIP  mise fallback (a real mise is on PATH)"; else chk "no mise on PATH: falls back to ~/.local/bin/mise" grep -q "^mise exec -- " "$logz"; fi
echo; echo "$pass passed, $fail failed"
test "$fail" -eq 0
# =======================___THIS_IS_THE_END___=======================
# ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
