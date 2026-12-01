// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: email templates, campaigns, statistics, message activity
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ck = t.ck; const ek = t.ek;
pub const ROWS = [_]Job{
.{ .name = "tmpl-list", .kind = .data, .risk = .w, .host = .app, .path = "p_tmpl", .need = &.{}, .hint = "list your email templates", .steps = &.{ g(), ek("tmpl_head") } },
.{ .name = "tmpl-view", .kind = .data, .risk = .w, .host = .app, .path = "p_tmpl", .need = &.{.title}, .hint = "open one email template (--title template)", .steps = &.{ g(), cl(.title), ek("tmpl_dtal") } },
.{ .name = "tmpl-create", .kind = .prod, .risk = .w, .host = .app, .path = "p_tmpl", .need = &.{.title}, .hint = "create an empty email template (--title name)", .steps = &.{ g(), c("tmpl_newz"), ty("tmpl_name", .title), cm("tmpl_save"), ek("tmpl_done") } },
.{ .name = "tmpl-clone", .kind = .prod, .risk = .w, .host = .app, .path = "p_tmpl", .need = &.{.title}, .hint = "copy an email template into a new one (--title template)", .steps = &.{ g(), cl(.title), cm("tmpl_clon"), ek("tmpl_done") } },
.{ .name = "tmpl-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_tmpl", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a template (--title); you click the last button", .steps = &.{ g(), cl(.title), c("tmpl_dele"), ek("dele_dial") } },
.{ .name = "camp-list", .kind = .data, .risk = .w, .host = .app, .path = "p_camp", .need = &.{}, .hint = "list your campaigns: drafts, scheduled, sent", .steps = &.{ g(), ek("camp_head") } },
.{ .name = "camp-view", .kind = .data, .risk = .w, .host = .app, .path = "p_camp", .need = &.{.title}, .hint = "open one campaign: status, list, last edit (--title campaign)", .steps = &.{ g(), cl(.title), ek("camp_dtal") } },
.{ .name = "camp-create", .kind = .prod, .risk = .w, .host = .app, .path = "p_camp", .need = &.{.title}, .hint = "create a DRAFT campaign (--title name); it never sends", .steps = &.{ g(), c("camp_newz"), ty("camp_name", .title), cm("camp_save"), ek("camp_done") } },
.{ .name = "camp-clone", .kind = .prod, .risk = .w, .host = .app, .path = "p_camp", .need = &.{.title}, .hint = "copy a campaign into a new draft (--title campaign)", .steps = &.{ g(), cl(.title), cm("camp_clon"), ek("camp_done") } },
.{ .name = "camp-rename", .kind = .prod, .risk = .w, .host = .app, .path = "p_camp", .need = &.{ .title, .text }, .hint = "rename a campaign (--title old name, --text new name)", .steps = &.{ g(), cl(.title), c("camp_edit"), ck("camp_name"), ty("camp_name", .text), cm("camp_savn"), ek("camp_done") } },
.{ .name = "camp-test", .kind = .prod, .risk = .x, .host = .app, .path = "p_camp", .need = &.{.title}, .hint = "send ONE test email of a campaign to your own address (--title campaign)", .steps = &.{ g(), cl(.title), cm("camp_test"), ek("camp_tsen") } },
.{ .name = "camp-stat", .kind = .data, .risk = .w, .host = .app, .path = "p_camp", .need = &.{.title}, .hint = "show opens, clicks and bounces of a campaign (--title campaign)", .steps = &.{ g(), cl(.title), c("stab_tabz"), ek("stab_head") } },
.{ .name = "camp-schedule", .kind = .prod, .risk = .x, .host = .app, .path = "p_camp", .hand = true, .need = &.{.title}, .hint = "HAND: opens the schedule dialog of a campaign (--title); you pick the time and click the last button", .steps = &.{ g(), cl(.title), c("camp_sche"), ek("camp_sdia") } },
.{ .name = "camp-send", .kind = .prod, .risk = .x, .host = .app, .path = "p_camp", .hand = true, .need = &.{.title}, .hint = "HAND: opens the send review of a campaign (--title); you check every contact and click Send", .steps = &.{ g(), cl(.title), c("camp_send"), ek("camp_rdia") } },
.{ .name = "camp-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_camp", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a campaign (--title); you click the last button", .steps = &.{ g(), cl(.title), c("camp_dele"), ek("dele_dial") } },
.{ .name = "stat-view", .kind = .data, .risk = .w, .host = .app, .path = "p_stat", .need = &.{}, .hint = "show account statistics: delivered, opens, clicks, bounces", .steps = &.{ g(), ek("stat_head") } },
.{ .name = "msg-list", .kind = .data, .risk = .w, .host = .app, .path = "p_msgs", .need = &.{}, .hint = "show recent message activity", .steps = &.{ g(), ek("msgs_head") } },
.{ .name = "msg-find", .kind = .data, .risk = .w, .host = .app, .path = "p_msgs", .need = &.{.text}, .hint = "search message activity (--text words or an email)", .steps = &.{ g(), ty("msgs_find", .text), c("msgs_srch"), ek("msgs_rslt") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
