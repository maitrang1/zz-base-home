# ===================================================================
# Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
# Des: Auto-run dispatcher for tasks with no run line (Unix)
# Flo: read task id > load aa-conf-main.env > run its command via one case line > else exit 2
# I/O: task id (argv 1, from the scheduler) + optional aa-conf-main.env (CMDS_MISE, WO_DEVI_NAME) > command exit code, or stderr + exit 2
# Run: bash "~/zz-base-home/ac-auto-task/sh-cmds-linu.sh" <task-id>
# ===================================================================
dirz=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$dirz/.." && pwd); WOZ=$R/as-apps/os-syst/wo-work-mode/zig-out/bin/wo-work-mode; SCRA=$R/as-apps/ws-webs/sc-scra-webs/zig-out/bin/sc-scra-webs; FBZ=$R/as-apps/ch-chat/fb-face-webs/zig-out/bin/fb-face-webs; ZAZ=$R/as-apps/ch-chat/za-zalo-webs/zig-out/bin/za-zalo-webs; ZLZ=$R/as-apps/ch-chat/za-zalo-mess/zig-out/bin/za-zalo-mess; VCZ=$R/as-apps/ai-mind/vi-text-clea/zig-out/bin/vi-text-clea; PBZ=$R/as-apps/op-oper/pb-prod-bund/zig-out/bin/pb-prod-bund; PJZ=$R/as-apps/op-oper/pd-prod-data/zig-out/bin/pd-prod-data; MBZ=$R/as-apps/op-oper/mb-medi-bund/zig-out/bin/mb-medi-bund; DDZ=$R/as-apps/op-oper/dd-dupe-find/zig-out/bin/dd-dupe-find; PIZ=$R/as-apps/op-oper/pi-prod-imgs/zig-out/bin/pi-prod-imgs;PTZ=$R/as-apps/op-oper/pt-prod-temp/zig-out/bin/pt-prod-temp; PMZ=$R/as-apps/op-oper/pm-prod-mast/zig-out/bin/pm-prod-mast; PDZ=$R/as-apps/dc-docs/pd-prod-desc/zig-out/bin/pd-prod-desc; PQZ=$R/as-apps/mk-mark/pq-prod-queu/zig-out/bin/pq-prod-queu;DAZ=$R/as-apps/da-data/da-loca-clou/zig-out/bin/da-loca-clou; DRZ=$R/as-apps/da-data/da-loca-driv/zig-out/bin/da-loca-driv; SLZ=$R/as-apps/ch-chat/sl-tick-time/zig-out/bin/sl-tick-time; HBZ=$R/as-apps/mn-moni/hb-apps-stat/zig-out/bin/hb-apps-stat; AXZ=$R/as-apps/mn-moni/ax-aler-dedu/zig-out/bin/ax-aler-dedu; GPZ=$R/as-apps/ch-chat/gp-chat-dige/zig-out/bin/gp-chat-dige; CMZ=$R/as-apps/sa-sale/cm-cust-view/zig-out/bin/cm-cust-view; SQZ=$R/as-apps/da-data/db-data-back/zig-out/bin/db-data-back; RVZ=$R/as-apps/da-data/rv-reti-poli/zig-out/bin/rv-reti-poli; WRZ=$R/as-apps/mn-moni/wr-repo-week/zig-out/bin/wr-repo-week; PPZ=$R/as-apps/mk-mark/pp-post-send/zig-out/bin/pp-post-send; RFZ=$R/as-apps/mk-mark/pr-prod-rank/zig-out/bin/pr-prod-rank; YTZ=$R/as-apps/mk-mark/yt-vide-seoz/zig-out/bin/yt-vide-seoz; PPPZ=$R/as-apps/op-oper/pp-prod-part/zig-out/bin/pp-prod-part; ZPOZ=$R/as-apps/ch-chat/za-zalo-post/zig-out/bin/za-zalo-post; SEED=$HOME/.zz-base-part/as-apps/ws-webs/sc-scra-webs/seeds.txt;SSS=$R/as-apps/os-syst/ss-star-shut
GLZ=$R/as-apps/dv-deve/gl-gitl-webs/zig-out/bin/gl-gitl-webs
GHZ=$R/as-apps/dv-deve/gh-gith-webs/zig-out/bin/gh-gith-webs
GCZ=$R/as-apps/in-inte/gc-ggcr-webs/zig-out/bin/gc-ggcr-webs
ORZ=$R/as-apps/in-inte/or-orac-webs/zig-out/bin/or-orac-webs
RDZ=$R/as-apps/in-inte/rd-rend-webs/zig-out/bin/rd-rend-webs
CFZ=$R/as-apps/in-inte/cf-cron-webs/zig-out/bin/cf-cron-webs
R2Z=$R/as-apps/in-inte/cf-cfr2-webs/zig-out/bin/cf-cfr2-webs
GWZ=$R/as-apps/in-inte/cf-cfla-webs/zig-out/bin/cf-cfla-webs
CJZ=$R/as-apps/in-inte/cj-cjob-webs/zig-out/bin/cj-cjob-webs
EBZ=$R/as-apps/in-inte/eb-ebri-webs/zig-out/bin/eb-ebri-webs
BBZ=$R/as-apps/in-inte/bb-bbb2-webs/zig-out/bin/bb-bbb2-webs
TUZ=$R/as-apps/in-inte/tu-turs-webs/zig-out/bin/tu-turs-webs
URZ=$R/as-apps/in-inte/ur-urob-webs/zig-out/bin/ur-urob-webs
BSZ=$R/as-apps/in-inte/bs-bsta-webs/zig-out/bin/bs-bsta-webs
PYZ=$R/as-apps/in-inte/os-payo-webs/zig-out/bin/os-payo-webs
MJZ=$R/as-apps/in-inte/mj-mjet-webs/zig-out/bin/mj-mjet-webs
BRZ=$R/as-apps/in-inte/br-brev-webs/zig-out/bin/br-brev-webs
ADZ=$R/as-apps/dv-deve/ad-azur-webs/zig-out/bin/ad-azur-webs
if [[ -r $dirz/aa-conf-main.env ]]; then while IFS='=' read -r key val; do case $key in CMDS_MISE) [[ -n ${CMDS_MISE-} ]] || CMDS_MISE=$val ;; WO_DEVI_NAME) [[ -n ${WO_DEVI_NAME-} ]] || WO_DEVI_NAME=$val ;; esac; done < "$dirz/aa-conf-main.env"; fi
[[ -n ${CMDS_MISE-} ]] || { command -v mise >/dev/null 2>&1 && CMDS_MISE=mise || CMDS_MISE=$HOME/.local/bin/mise; }
[[ -z ${WO_DEVI_NAME-} ]] || export WO_DEVI_NAME
cd "$R" || exit 1
# car chain: one run per account line of aa-conf-accts.txt (column 2 = read chats, column 3 = car records); all run even if one fails; the exit code is the first failure
keep() { local rc=$?; [ "$rc" = "${1:-0}" ] && return 0; [ "$erc" = 0 ] && erc=$rc; return 0; }
each() { walk "$@"; exit "$erc"; }
walk() { local col=$1 step=$2 acct read cars pool rest; [ -f "$dirz/aa-conf-accts.txt" ] || { echo "sh-cmds-linu.sh: missing $dirz/aa-conf-accts.txt" >&2; exit 2; }; erc=0; while read -r acct read cars pool rest <&3; do case $acct in ''|\#*) continue;; esac; pool=${pool%$'\r'}; if { [ "$col" = read ] && [ "$read" = on ]; } || { [ "$col" = cars ] && [ "$cars" = on ]; }; then "$step"; fi; done 3< "$dirz/aa-conf-accts.txt"; }
zalo_mess() {
"$CMDS_MISE" exec -- "$ZLZ" --pool "$pool" --acct "$acct" watch --max-checks 1; keep
}
text_cars() {
"$CMDS_MISE" exec -- "$VCZ" sync --nich cars --pool "$pool" --live; keep
"$CMDS_MISE" exec -- "$VCZ" revi --nich cars --pool "$pool" --live; keep 2
}
bund_cars() {
"$CMDS_MISE" exec -- "$PBZ" bund --nich cars --pool "$pool" --live; keep
"$CMDS_MISE" exec -- "$MBZ" link --nich cars --pool "$pool" --live; keep
"$CMDS_MISE" exec -- "$MBZ" copy --nich cars --pool "$pool" --live; keep
"$CMDS_MISE" exec -- "$PIZ" look --nich cars --pool "$pool" --live --max 4; keep 4
"$CMDS_MISE" exec -- "$MBZ" dele --nich cars --pool "$pool" --live; keep
"$CMDS_MISE" exec -- "$DDZ" hash --nich cars --pool "$pool" --live; keep
"$CMDS_MISE" exec -- "$DDZ" find --nich cars --pool "$pool" --live; keep
}
# one run for all accounts (the spec DB is shared)
gather() { pools+=(--pool "$pool"); }
spec_cars() {
pools=(); walk cars gather; [ ${#pools[@]} = 0 ] && exit 0
"$CMDS_MISE" exec -- "$PTZ" spec sync --nich cars "${pools[@]}" --live; keep
"$CMDS_MISE" exec -- "$PTZ" spec find --nich cars "${pools[@]}" --live; keep 4
"$CMDS_MISE" exec -- "$PTZ" spec sync --nich cars "${pools[@]}" --live; keep
exit "$erc"
}
prod_cars() {
"$CMDS_MISE" exec -- "$PMZ" impo --nich cars --pool "$pool" --live; keep
"$CMDS_MISE" exec -- "$PMZ" quot --nich cars --pool "$pool" --live; keep 4
}
prod_part() {
if [ "$acct" = a011 ]; then "$CMDS_MISE" exec -- "$PPPZ" runz --nich cars --part pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa --fold a000/b000/c000 --pool pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa:a000/b000/c000 --live; keep; "$CMDS_MISE" exec -- "$PDZ" scrb --nich cars --pool pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa:a000/b000/c000 --from pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa:a000/b000/c000 --live; keep; return 0; fi
"$CMDS_MISE" exec -- "$PPPZ" runz --nich cars --pool "$pool" --live; keep
}
# partner a011: send the best ready car of its own cars to its cars_chat (else its own cloud chat); rank-cars and prod-data built them earlier in the chain (exit 4 = hours, caps or switched off)
a011_post() {
erc=0
"$CMDS_MISE" exec -- "$ZPOZ" cars --part pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa --pool pa_0t24ksgt7xxs17m0qmjywkwga25q5v4qa:a000/b000/c000 --live; keep 4
exit "$erc"
}
desc_cars() {
"$CMDS_MISE" exec -- "$PDZ" rewr --nich cars --pool "$pool" --live; keep
"$CMDS_MISE" exec -- "$PDZ" draf --nich cars --pool "$pool" --live; keep
}
rank_cars() {
"$CMDS_MISE" exec -- "$RFZ" runz --nich cars --pool "$pool" --live; keep
}
# pj = one database per account with everything about each car (read by other apps)
prod_data() {
"$CMDS_MISE" exec -- "$PJZ" runz --nich cars --pool "$pool" --live; keep
}
case "$1" in
wipz-sync) exec "$CMDS_MISE" exec -- "$WOZ" wipz --live ;;
docs-sync) exec "$CMDS_MISE" exec -- "$WOZ" docs sync --live ;;
secr-sync) exec "$CMDS_MISE" exec -- "$WOZ" secr sync --live ;;
part-sync) exec "$CMDS_MISE" exec -- "$WOZ" part sync --live ;;
code-sync) exec "$CMDS_MISE" exec -- "$WOZ" sync --live ;;
sync-doct) exec "$CMDS_MISE" exec -- "$WOZ" sync --live ;;
home-beat) exec "$CMDS_MISE" exec -- "$WOZ" beat --live ;;
home-bkup-stat) exec "$CMDS_MISE" exec -- "$WOZ" bkup stat --live ;;
home-bkup-nigh) exec "$CMDS_MISE" exec -- "$WOZ" bkup nigh --live ;;
home-doct) exec "$CMDS_MISE" exec -- "$WOZ" doct ;;
home-dril) exec "$CMDS_MISE" exec -- "$WOZ" dril --live ;;
zigc-purg) exec bash "$dirz/sh-zigc-purg.sh" 4096 --live ;;
cicd-stat) exec "$CMDS_MISE" exec -- "$WOZ" ci stat ;;
cicd-rele) exec "$CMDS_MISE" exec -- "$WOZ" ci rele ;;
cicd-test) exec "$CMDS_MISE" exec -- "$WOZ" ci test ;;
cicd-leak) exec "$CMDS_MISE" exec -- "$WOZ" ci leak ;;
cicd-lock) exec "$CMDS_MISE" exec -- "$WOZ" ci lock ;;
cicd-repr) exec "$CMDS_MISE" exec -- "$WOZ" ci repr ;;
cicd-deps) exec "$CMDS_MISE" exec -- "$WOZ" ci deps ;;
scra-raws) exec "$CMDS_MISE" exec -- "$SCRA" run --seed-file "$SEED" --follow 800 --live ;;
scra-cars) exec "$CMDS_MISE" exec -- "$SCRA" cars --live ;;
scra-inge) exec "$CMDS_MISE" exec -- "$SCRA" ingest --live ;;
scra-cont) exec "$CMDS_MISE" exec -- "$SCRA" cont --live ;;
scra-sync) exec "$CMDS_MISE" exec -- "$SCRA" sync --live ;;
face-watc) exec "$CMDS_MISE" exec -- "$FBZ" alive --acct all ;;
gl-watc) exec "$CMDS_MISE" exec -- "$GLZ" alive ;;
gl-doct) exec "$CMDS_MISE" exec -- "$GLZ" doctor ;;
gh-watc) exec "$CMDS_MISE" exec -- "$GHZ" alive --live ;;
gh-doct) exec "$CMDS_MISE" exec -- "$GHZ" doctor ;;
gc-watc) exec "$CMDS_MISE" exec -- "$GCZ" alive --live ;;
gc-doct) exec "$CMDS_MISE" exec -- "$GCZ" doctor ;;
rd-watc) exec "$CMDS_MISE" exec -- "$RDZ" alive --live ;;
rd-doct) exec "$CMDS_MISE" exec -- "$RDZ" doctor ;;
cf-watc) exec "$CMDS_MISE" exec -- "$CFZ" alive --live ;;
cf-doct) exec "$CMDS_MISE" exec -- "$CFZ" doctor ;;
r2-watc) exec "$CMDS_MISE" exec -- "$R2Z" alive --live ;;
r2-doct) exec "$CMDS_MISE" exec -- "$R2Z" doctor ;;
gw-watc) exec "$CMDS_MISE" exec -- "$GWZ" alive --live ;;
gw-doct) exec "$CMDS_MISE" exec -- "$GWZ" doctor ;;
cj-watc) exec "$CMDS_MISE" exec -- "$CJZ" alive --live ;;
cj-doct) exec "$CMDS_MISE" exec -- "$CJZ" doctor ;;
eb-watc) exec "$CMDS_MISE" exec -- "$EBZ" alive --live ;;
eb-doct) exec "$CMDS_MISE" exec -- "$EBZ" doctor ;;
bb-watc) exec "$CMDS_MISE" exec -- "$BBZ" alive --live ;;
bb-doct) exec "$CMDS_MISE" exec -- "$BBZ" doctor ;;
tu-watc) exec "$CMDS_MISE" exec -- "$TUZ" alive --live ;;
tu-doct) exec "$CMDS_MISE" exec -- "$TUZ" doctor ;;
ur-watc) exec "$CMDS_MISE" exec -- "$URZ" alive --live ;;
ur-doct) exec "$CMDS_MISE" exec -- "$URZ" doctor ;;
bs-watc) exec "$CMDS_MISE" exec -- "$BSZ" alive --live ;;
bs-doct) exec "$CMDS_MISE" exec -- "$BSZ" doctor ;;
py-watc) exec "$CMDS_MISE" exec -- "$PYZ" alive --live ;;
py-doct) exec "$CMDS_MISE" exec -- "$PYZ" doctor ;;
mj-watc) exec "$CMDS_MISE" exec -- "$MJZ" alive --live ;;
mj-doct) exec "$CMDS_MISE" exec -- "$MJZ" doctor ;;
br-watc) exec "$CMDS_MISE" exec -- "$BRZ" alive --live ;;
br-doct) exec "$CMDS_MISE" exec -- "$BRZ" doctor ;;
or-watc) exec "$CMDS_MISE" exec -- "$ORZ" alive --live ;;
or-doct) exec "$CMDS_MISE" exec -- "$ORZ" doctor ;;
ad-watc) exec "$CMDS_MISE" exec -- "$ADZ" alive --live ;;
ad-doct) exec "$CMDS_MISE" exec -- "$ADZ" doctor ;;
zalo-watc) exec "$CMDS_MISE" exec -- "$ZAZ" alive --acct all ;;
zalo-mess) each read zalo_mess ;;
text-cars) each cars text_cars ;;
bund-chek) exec "$CMDS_MISE" exec -- "$PBZ" chek --nich cars ;;
bund-cars) each cars bund_cars ;;
spec-cars) spec_cars ;;
prod-cars) each cars prod_cars ;;
prod-part) each cars prod_part ;;
a011-post) a011_post ;;
desc-cars) each cars desc_cars ;;
queu-cars) exec "$CMDS_MISE" exec -- "$PQZ" runz --nich cars --live ;;
loca-clou) exec "$CMDS_MISE" exec -- "$DAZ" sync --live ;;
loca-driv) exec "$CMDS_MISE" exec -- "$DRZ" sync --live ;;
tick-scan) exec "$CMDS_MISE" exec -- "$SLZ" scan --live ;;
heal-boar) exec "$CMDS_MISE" exec -- "$HBZ" runz --live ;;
aler-dedu) exec "$CMDS_MISE" exec -- "$AXZ" runz --live ;;
chat-dige) exec "$CMDS_MISE" exec -- "$GPZ" dige --live ;;
cust-view) exec "$CMDS_MISE" exec -- "$CMZ" bild --live ;;
data-back) exec "$CMDS_MISE" exec -- "$SQZ" runz --live ;;
reti-poli) exec "$CMDS_MISE" exec -- "$RVZ" runz --live ;;
repo-week) exec "$CMDS_MISE" exec -- "$WRZ" make --live ;;
post-cars) exec "$CMDS_MISE" exec -- "$PPZ" runz --nich cars ;;
rank-cars) each cars rank_cars ;;
prod-data) each cars prod_data ;;
seoz-cars) exec "$CMDS_MISE" exec -- "$YTZ" runz --nich cars --live ;;
face-scra) exec "$CMDS_MISE" exec -- "$FBZ" read feed --live --acct all ;;
zalo-scra) "$CMDS_MISE" exec -- "$ZAZ" run read --live --acct all; rc1=$?; "$CMDS_MISE" exec -- "$ZAZ" feed --live --acct all; rc2=$?; [ "$rc2" = 3 ] && rc2=0; exit $(( rc1 != 0 ? rc1 : rc2 )) ;;
skil-copy) exec bash "$R/as-apps/ai-mind/sk-skil-tool/sh-bins-inst.sh" ;;
linu-shut-nigh) exec bash "$SSS/ru-shut-guar.sh" tick ;;
*) echo "sh-cmds-linu.sh: unknown task id: $1" >&2; exit 2 ;;
esac
# =======================___THIS_IS_THE_END___=======================
# ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
