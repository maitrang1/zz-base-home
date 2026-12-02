// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: status pages, maintenance windows, alert integrations
// Flo: one row per dashboard action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cn = t.cn; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "statuspage-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list your public status pages", .steps = &.{ g(), cn("navi_stat"), ek("stat_newz") } },
.{ .name = "statuspage-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "open one status page (--title page name)", .steps = &.{ g(), cn("navi_stat"), cl(.title), ek("stat_dtal") } },
.{ .name = "statuspage-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "create a status page (--title name); it can be public, so review it before you share the link", .steps = &.{ g(), cn("navi_stat"), c("stat_newz"), ty("stat_name", .title), cm("stat_make"), ek("stat_done") } },
.{ .name = "statuspage-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a status page (--title); you click the last delete button", .steps = &.{ g(), cn("navi_stat"), cl(.title), c("stat_dele"), ek("dele_dial") } },
.{ .name = "maint-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list planned maintenance windows (paid plans)", .steps = &.{ g(), cn("navi_main"), ek("main_head") } },
.{ .name = "maint-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{ .title, .date, .time }, .hint = "plan a maintenance window: alerts pause while it runs (--title name, --date YYYY-MM-DD, --time HH:MM, optional --opt minutes)", .steps = &.{ g(), cn("navi_main"), c("main_newz"), ty("main_name", .title), ty("main_date", .date), ty("main_time", .time), sl("main_dura", .opt), cm("main_make"), ek("main_done") } },
.{ .name = "maint-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a maintenance window (--title); you click the last delete button", .steps = &.{ g(), cn("navi_main"), cl(.title), c("main_dele"), ek("dele_dial") } },
.{ .name = "integ-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list your alert integrations: email, webhook, chat apps", .steps = &.{ g(), cn("navi_inte"), ek("inte_head") } },
.{ .name = "integ-email-add", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .need = &.{.to}, .hint = "add an email address that gets alerts (--to email); the address owner confirms it by link", .steps = &.{ g(), cn("navi_inte"), c("inte_newz"), c("type_mail"), ty("inte_mbox", .to), cm("inte_make"), ek("inte_done") } },
.{ .name = "integ-hook-add", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .need = &.{ .title, .url }, .hint = "add a webhook that receives alerts (--title name, --url address); alert text leaves UptimeRobot, so use your own endpoint", .steps = &.{ g(), cn("navi_inte"), c("inte_newz"), c("type_hook"), ty("inte_name", .title), ty("inte_urlz", .url), cm("inte_make"), ek("inte_done") } },
.{ .name = "integ-test", .kind = .acce, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "send one test alert through an integration (--title name)", .steps = &.{ g(), cn("navi_inte"), cl(.title), cm("inte_test"), ek("inte_tdon") } },
.{ .name = "integ-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of an integration (--title); you click the last delete button", .steps = &.{ g(), cn("navi_inte"), cl(.title), c("inte_dele"), ek("dele_dial") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
