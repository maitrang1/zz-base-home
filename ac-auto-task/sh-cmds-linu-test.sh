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
scr="$tmpz/as-apps/ws-webs/sc-scra-webs/zig-out/bin/sc-scra-webs"; run scra-raws; chk "scra-raws runs scra run" grep -q -x "mise exec -- $scr run --seed-file $HOME/.zz-base-part/as-apps/ws-webs/sc-scra-webs/seeds.txt --follow 800 --live" "$logz"
run scra-cars; chk "scra-cars runs scra cars" grep -q -x "mise exec -- $scr cars --live" "$logz"
run scra-inge; chk "scra-inge runs scra ingest" grep -q -x "mise exec -- $scr ingest --live" "$logz"
run scra-cont; chk "scra-cont runs scra cont" grep -q -x "mise exec -- $scr cont --live" "$logz"
run scra-sync; chk "scra-sync runs scra sync" grep -q -x "mise exec -- $scr sync --live" "$logz"
fbx="$tmpz/as-apps/ch-chat/fb-face-webs/zig-out/bin/fb-face-webs"; zax="$tmpz/as-apps/ch-chat/za-zalo-webs/zig-out/bin/za-zalo-webs"
run face-watc; chk "face-watc runs fb alive" grep -q -x "mise exec -- $fbx alive --acct all" "$logz"
run zalo-watc; chk "zalo-watc runs za alive" grep -q -x "mise exec -- $zax alive --acct all" "$logz"
zlx="$tmpz/as-apps/ch-chat/za-zalo-mess/zig-out/bin/za-zalo-mess"; dax="$tmpz/as-apps/da-data/da-loca-clou/zig-out/bin/da-loca-clou"
run zalo-mess; chk "zalo-mess runs zl watch" grep -q -x "mise exec -- $zlx watch --max-checks 1" "$logz"
vcx="$tmpz/as-apps/ai-mind/vi-text-clea/zig-out/bin/vi-text-clea"; run text-cars; chk "text-cars runs vi sync cars live" grep -q -x "mise exec -- $vcx sync --nich cars --live" "$logz"
chk "text-cars skips the all-text sync" test "$(grep -c -x "mise exec -- $vcx sync --live" "$logz")" = 0; chk "text-cars then runs vi revi live" grep -q -x "mise exec -- $vcx revi --nich cars --live" "$logz"
FAKE_RC=5 run text-cars; chk "text-cars exits with the first failure" test $? -eq 5; chk "text-cars still runs revi after a failure" grep -q -x "mise exec -- $vcx revi --nich cars --live" "$logz"
FAKE_RC=2 run text-cars; chk "text-cars: a sync exit 2 still fails" test $? -eq 2
pbx="$tmpz/as-apps/op-oper/pb-prod-bund/zig-out/bin/pb-prod-bund"; run bund-cars; chk "bund-cars runs pb bund cars live" grep -q -x "mise exec -- $pbx bund --nich cars --live" "$logz"
mbx="$tmpz/as-apps/op-oper/mb-medi-bund/zig-out/bin/mb-medi-bund"; chk "bund-cars then runs mb link cars live" grep -q -x "mise exec -- $mbx link --nich cars --live" "$logz"; chk "bund-cars then runs mb copy cars live" grep -q -x "mise exec -- $mbx copy --nich cars --live" "$logz"; chk "bund-cars then runs mb dele cars live" grep -q -x "mise exec -- $mbx dele --nich cars --live" "$logz"
FAKE_RC=4 run bund-cars; chk "bund-cars exits with the first failure" test $? -eq 4; chk "bund-cars still runs mb copy after a failure" grep -q -x "mise exec -- $mbx copy --nich cars --live" "$logz"; chk "bund-cars still runs mb dele after a failure" grep -q -x "mise exec -- $mbx dele --nich cars --live" "$logz"; ddx="$tmpz/as-apps/op-oper/dd-dupe-find/zig-out/bin/dd-dupe-find"; chk "bund-cars still runs dd hash after a failure" grep -q -x "mise exec -- $ddx hash --nich cars --live" "$logz"; chk "bund-cars still runs dd find after a failure" grep -q -x "mise exec -- $ddx find --nich cars --live" "$logz"
ptx="$tmpz/as-apps/op-oper/pt-prod-temp/zig-out/bin/pt-prod-temp"; run spec-cars; chk "spec-cars runs pt spec sync cars live" grep -q -x "mise exec -- $ptx spec sync --nich cars --live" "$logz"; chk "spec-cars then runs pt spec find cars live" grep -q -x "mise exec -- $ptx spec find --nich cars --live" "$logz"
FAKE_RC=5 run spec-cars; chk "spec-cars exits with the first failure" test $? -eq 5; chk "spec-cars still runs pt spec find after a failure" grep -q -x "mise exec -- $ptx spec find --nich cars --live" "$logz"
pmx="$tmpz/as-apps/op-oper/pm-prod-mast/zig-out/bin/pm-prod-mast"; run prod-cars; chk "prod-cars runs pm impo cars live" grep -q -x "mise exec -- $pmx impo --nich cars --live" "$logz"; chk "prod-cars then runs pm quot cars live" grep -q -x "mise exec -- $pmx quot --nich cars --live" "$logz"
FAKE_RC=5 run prod-cars; chk "prod-cars exits with the first failure" test $? -eq 5; chk "prod-cars still runs pm quot after a failure" grep -q -x "mise exec -- $pmx quot --nich cars --live" "$logz"
ppx="$tmpz/as-apps/op-oper/pp-prod-part/zig-out/bin/pp-prod-part"; ppa="runz --nich cars --part pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa --fold a000/b000/c000 --live"; run prod-part; chk "prod-part runs pp runz cars live" grep -q -x "mise exec -- $ppx runz --nich cars --live" "$logz"; chk "prod-part then runs the second partner" grep -q -x "mise exec -- $ppx $ppa" "$logz"
FAKE_RC=5 run prod-part; chk "prod-part exits with the first failure" test $? -eq 5; chk "prod-part still runs the second partner after a failure" grep -q -x "mise exec -- $ppx $ppa" "$logz"
scx="$tmpz/as-apps/dc-docs/pd-prod-desc/zig-out/bin/pd-prod-desc"; run desc-cars; chk "desc-cars runs pd draf cars live" grep -q -x "mise exec -- $scx draf --nich cars --live" "$logz"
pqx="$tmpz/as-apps/mk-mark/pq-prod-queu/zig-out/bin/pq-prod-queu"; run queu-cars; chk "queu-cars runs pq runz cars live" grep -q -x "mise exec -- $pqx runz --nich cars --live" "$logz"
run loca-clou; chk "loca-clou runs da sync live" grep -q -x "mise exec -- $dax sync --live" "$logz"
drx="$tmpz/as-apps/da-data/da-loca-driv/zig-out/bin/da-loca-driv"; run loca-driv; chk "loca-driv runs driv sync live" grep -q -x "mise exec -- $drx sync --live" "$logz"
slx="$tmpz/as-apps/ch-chat/sl-tick-time/zig-out/bin/sl-tick-time"; run tick-scan; chk "tick-scan runs sl scan live" grep -q -x "mise exec -- $slx scan --live" "$logz"
for trip in "heal-boar|mn-moni/hb-apps-stat|runz --live" "aler-dedu|mn-moni/ax-aler-dedu|runz --live" "chat-dige|ch-chat/gp-chat-dige|dige --live" "cust-view|sa-sale/cm-cust-view|bild --live" "data-back|da-data/db-data-back|runz --live" "reti-poli|da-data/rv-reti-poli|runz --live" "repo-week|mn-moni/wr-repo-week|make --live" "post-cars|mk-mark/pp-post-send|runz --nich cars" "rank-cars|mk-mark/pr-prod-rank|runz --nich cars --live" "seoz-cars|mk-mark/yt-vide-seoz|runz --nich cars --live" "bund-chek|op-oper/pb-prod-bund|chek --nich cars"; do IFS="|" read -r sid sapp sarg <<< "$trip"; sexe="$tmpz/as-apps/$sapp/zig-out/bin/${sapp##*/}"; run "$sid"; chk "$sid runs ${sapp##*/} $sarg" grep -q -x "mise exec -- $sexe $sarg" "$logz"; done
run face-scra; chk "face-scra runs fb read feed" grep -q -x "mise exec -- $fbx read feed --live --acct all" "$logz"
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
