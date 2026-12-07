# ===================================================================
# Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
# Des: Auto-run dispatcher for tasks with no run line (Unix)
# Flo: read task id > load aa-conf-main.env > run its command via one case line > else exit 2
# I/O: task id (argv 1, from the scheduler) + optional aa-conf-main.env (CMDS_MISE, WO_DEVI_NAME) > command exit code, or stderr + exit 2
# Run: bash "~/zz-base-home/ac-auto-task/sh-cmds-linu.sh" <task-id>
# ===================================================================
dirz=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$dirz/.." && pwd); WOZ=$R/as-apps/os-syst/wo-work-mode/zig-out/bin/wo-work-mode; SCRA=$R/as-apps/ws-webs/sc-scra-webs/zig-out/bin/sc-scra-webs; FBZ=$R/as-apps/ch-chat/fb-face-webs/zig-out/bin/fb-face-webs; ZAZ=$R/as-apps/ch-chat/za-zalo-webs/zig-out/bin/za-zalo-webs; ZLZ=$R/as-apps/ch-chat/za-zalo-mess/zig-out/bin/za-zalo-mess; VCZ=$R/as-apps/ai-mind/vi-text-clea/zig-out/bin/vi-text-clea; DAZ=$R/as-apps/da-data/da-loca-clou/zig-out/bin/da-loca-clou; DRZ=$R/as-apps/da-data/da-loca-driv/zig-out/bin/da-loca-driv; SLZ=$R/as-apps/ch-chat/sl-tick-time/zig-out/bin/sl-tick-time; SEED=$HOME/.zz-base-part/as-apps/ws-webs/sc-scra/seeds.txt;SSS=$R/as-apps/os-syst/ss-star-shut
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
case "$1" in
wipz-sync) exec "$CMDS_MISE" exec -- "$WOZ" wipz --live ;;
docs-sync) exec "$CMDS_MISE" exec -- "$WOZ" docs sync --live ;;
secr-sync) exec "$CMDS_MISE" exec -- "$WOZ" secr sync --live ;;
code-sync) exec "$CMDS_MISE" exec -- "$WOZ" sync --live ;;
home-beat) exec "$CMDS_MISE" exec -- "$WOZ" beat --live ;;
home-bkup-stat) exec "$CMDS_MISE" exec -- "$WOZ" bkup stat --live ;;
home-bkup-nigh) exec "$CMDS_MISE" exec -- "$WOZ" bkup nigh --live ;;
home-doct) exec "$CMDS_MISE" exec -- "$WOZ" doct ;;
home-dril) exec "$CMDS_MISE" exec -- "$WOZ" dril --live ;;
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
zalo-mess) exec "$CMDS_MISE" exec -- "$ZLZ" watch --max-checks 1 ;;
zalo-keep) "$CMDS_MISE" exec -- "$ZLZ" watch; rc=$?; [ "$rc" != 0 ] && sleep "${ZALO_KEEP_WAIT:-900}"; exit $rc ;;
text-cars) "$CMDS_MISE" exec -- "$VCZ" sync --live; rc1=$?; "$CMDS_MISE" exec -- "$VCZ" sync --cars --live; rc2=$?; "$CMDS_MISE" exec -- "$VCZ" revi --live; rc3=$?; [ "$rc3" = 2 ] && rc3=0; exit $(( rc1 != 0 ? rc1 : rc2 != 0 ? rc2 : rc3 )) ;;
loca-clou) exec "$CMDS_MISE" exec -- "$DAZ" sync --live ;;
loca-driv) exec "$CMDS_MISE" exec -- "$DRZ" sync --live ;;
tick-scan) exec "$CMDS_MISE" exec -- "$SLZ" scan --live ;;
face-scra) exec "$CMDS_MISE" exec -- "$FBZ" read feed --live --acct all ;;
zalo-scra) "$CMDS_MISE" exec -- "$ZAZ" run read --live --acct all; rc1=$?; "$CMDS_MISE" exec -- "$ZAZ" feed --live --acct all; rc2=$?; [ "$rc2" = 3 ] && rc2=0; exit $(( rc1 != 0 ? rc1 : rc2 )) ;;
skil-copy) exec bash "$R/as-apps/ai-mind/sk-skil-tool/sh-bins-inst.sh" ;;
linu-shut-nigh) exec bash "$SSS/ru-shut-guar.sh" tick ;;
*) echo "sh-cmds-linu.sh: unknown task id: $1" >&2; exit 2 ;;
esac
# =======================___THIS_IS_THE_END___=======================
# ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
