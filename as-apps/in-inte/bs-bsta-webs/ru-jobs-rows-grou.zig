// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: status pages, on-call, escalation, telemetry views
// Flo: one row per dashboard action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cn = t.cn; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "status-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list your status pages", .steps = &.{ g(), cn("navi_stas"), ek("stat_newz") } },
.{ .name = "status-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "open one status page (--title name)", .steps = &.{ g(), cn("navi_stas"), cl(.title), ek("stat_dtal") } },
.{ .name = "status-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "create a status page (--title name); it may be public once you publish it", .steps = &.{ g(), cn("navi_stas"), c("stat_newz"), ty("stat_name", .title), cm("stat_make"), ek("stat_done") } },
.{ .name = "status-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a status page (--title); you click the last delete button", .steps = &.{ g(), cn("navi_stas"), cl(.title), c("stat_dele"), ek("dele_dial") } },
.{ .name = "status-comp-add", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{ .title, .opt }, .hint = "add a resource to a status page (--title page, --opt resource name); visitors see it", .steps = &.{ g(), cn("navi_stas"), cl(.title), c("scmp_addz"), sl("scmp_pick", .opt), cm("scmp_conf"), ek("scmp_done") } },
.{ .name = "status-comp-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{ .title, .opt }, .hint = "remove a resource from a status page (--title page, --opt resource name)", .steps = &.{ g(), cn("navi_stas"), cl(.title), cl(.opt), c("scmp_drop"), cm("scmp_rcon"), ek("scmp_gone") } },
.{ .name = "status-report", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the new status report box of a page (--title); you write it and click send, subscribers are told", .steps = &.{ g(), cn("navi_stas"), cl(.title), c("srep_newz"), ek("srep_dial") } },
.{ .name = "oncall-view", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show who is on call now and next", .steps = &.{ g(), cn("navi_onca"), ek("onca_head") } },
.{ .name = "escalation-list", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list your escalation policies", .steps = &.{ g(), cn("navi_escs"), ek("escp_newz") } },
.{ .name = "escalation-view", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "open one escalation policy (--title name)", .steps = &.{ g(), cn("navi_escs"), cl(.title), ek("escp_dtal") } },
.{ .name = "source-list", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list your telemetry sources (names only, never log lines)", .steps = &.{ g(), cn("navi_srcs"), ek("srcs_newz") } },
.{ .name = "source-view", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "open one telemetry source (--title name); the app never reads log lines or source tokens", .steps = &.{ g(), cn("navi_srcs"), cl(.title), ek("srcs_dtal") } },
.{ .name = "dash-list", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list your telemetry dashboards", .steps = &.{ g(), cn("navi_dash"), ek("dash_head") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
