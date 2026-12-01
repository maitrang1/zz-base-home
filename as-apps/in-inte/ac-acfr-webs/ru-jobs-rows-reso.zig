// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: distributions, invalidations, pricing plan
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek;
pub const ROWS = [_]Job{
.{ .name = "dist-list", .kind = .data, .risk = .w, .host = .app, .path = "p_dist", .need = &.{}, .hint = "list your CloudFront distributions", .steps = &.{ g(), ek("dist_head") } },
.{ .name = "dist-view", .kind = .data, .risk = .w, .host = .app, .path = "p_dist", .need = &.{.title}, .hint = "open one distribution: domain name, state, settings (--title distribution)", .steps = &.{ g(), cl(.title), ek("dist_dtal") } },
.{ .name = "dist-origins", .kind = .data, .risk = .w, .host = .app, .path = "p_dist", .need = &.{.title}, .hint = "show the origins of a distribution (--title distribution)", .steps = &.{ g(), cl(.title), c("dist_orgn"), ek("orgn_head") } },
.{ .name = "dist-behav", .kind = .data, .risk = .w, .host = .app, .path = "p_dist", .need = &.{.title}, .hint = "show the behaviors (path patterns, cache policy) of a distribution (--title distribution)", .steps = &.{ g(), cl(.title), c("dist_behv"), ek("behv_head") } },
.{ .name = "dist-errors", .kind = .data, .risk = .w, .host = .app, .path = "p_dist", .need = &.{.title}, .hint = "show the custom error pages of a distribution (--title distribution)", .steps = &.{ g(), cl(.title), c("dist_errs"), ek("erpg_head") } },
.{ .name = "dist-logs", .kind = .data, .risk = .w, .host = .app, .path = "p_dist", .need = &.{.title}, .hint = "show the logging settings of a distribution (--title distribution)", .steps = &.{ g(), cl(.title), c("dist_logs"), ek("logg_head") } },
.{ .name = "dist-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_dist", .hand = true, .need = &.{.title}, .hint = "HAND: opens the create distribution wizard and types the name (--title); you pick the origin and settings and click create", .steps = &.{ g(), c("dist_newz"), ty("dist_name", .title), ek("dist_wzrd") } },
.{ .name = "dist-enable", .kind = .prod, .risk = .x, .host = .app, .path = "p_dist", .need = &.{.title}, .hint = "turn a disabled distribution on: it serves your site again (--title distribution)", .steps = &.{ g(), cl(.title), cm("dist_enab"), ek("dist_enad") } },
.{ .name = "dist-disable", .kind = .prod, .risk = .x, .host = .app, .path = "p_dist", .need = &.{.title}, .hint = "turn a distribution off: visitors stop getting your content (--title distribution)", .steps = &.{ g(), cl(.title), cm("dist_disa"), ek("dist_disd") } },
.{ .name = "dist-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_dist", .once = true, .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a distribution (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("dist_dele"), ek("dele_dial") } },
.{ .name = "inva-list", .kind = .data, .risk = .w, .host = .app, .path = "p_dist", .need = &.{.title}, .hint = "list the cache invalidations of a distribution (--title distribution)", .steps = &.{ g(), cl(.title), c("inva_tabs"), ek("inva_head") } },
.{ .name = "inva-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_dist", .need = &.{ .title, .text }, .hint = "clear cached files: opens Create invalidation and sends the paths (--title distribution, --text paths like /img/*); paths past the monthly free count cost money", .steps = &.{ g(), cl(.title), c("inva_tabs"), c("inva_newz"), ty("inva_path", .text), cm("inva_send"), ek("inva_done") } },
.{ .name = "plan-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_cfpl", .need = &.{}, .hint = "show the CloudFront flat-rate pricing plan of your account", .steps = &.{ g(), ek("cfpl_head") } },
.{ .name = "plan-change", .kind = .mone, .risk = .x, .host = .app, .path = "p_cfpl", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the change plan page; you pick the plan and click the last button", .steps = &.{ g(), c("cfpl_chng"), ek("cfpl_dial") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
