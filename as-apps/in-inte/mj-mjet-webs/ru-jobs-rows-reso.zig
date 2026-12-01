// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: dashboard, contact lists, contacts, properties, segments, forms
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "dash-view", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the dashboard: recent campaigns and sending numbers", .steps = &.{ g(), ek("dash_head") } },
.{ .name = "list-list", .kind = .data, .risk = .w, .host = .app, .path = "p_lsts", .need = &.{}, .hint = "list your contact lists", .steps = &.{ g(), ek("lsts_head") } },
.{ .name = "list-view", .kind = .data, .risk = .w, .host = .app, .path = "p_lsts", .need = &.{.title}, .hint = "open one contact list: subscribers and counts (--title list)", .steps = &.{ g(), cl(.title), ek("list_dtal") } },
.{ .name = "list-create", .kind = .prod, .risk = .w, .host = .app, .path = "p_lsts", .need = &.{.title}, .hint = "create an empty contact list (--title name)", .steps = &.{ g(), c("list_newz"), ty("list_name", .title), cm("list_save"), ek("list_done") } },
.{ .name = "list-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_lsts", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a contact list (--title); you click the last button", .steps = &.{ g(), cl(.title), c("list_dele"), ek("dele_dial") } },
.{ .name = "contact-list", .kind = .data, .risk = .w, .host = .app, .path = "p_cont", .need = &.{}, .hint = "show all contacts and their status", .steps = &.{ g(), ek("cont_head") } },
.{ .name = "contact-find", .kind = .data, .risk = .w, .host = .app, .path = "p_cont", .need = &.{.to}, .hint = "find one contact by email (--to email)", .steps = &.{ g(), ty("cont_find", .to), c("cont_srch"), ek("cont_rslt") } },
.{ .name = "contact-add", .kind = .prod, .risk = .x, .host = .app, .path = "p_cont", .need = &.{ .to, .title }, .hint = "add one contact who agreed to get your mail to a list (--to email, --title list); no bulk, no bought lists", .steps = &.{ g(), ty("cont_mail", .to), sl("cont_list", .title), cm("cont_save"), ek("cont_done") } },
.{ .name = "contact-unsub", .kind = .prod, .risk = .x, .host = .app, .path = "p_cont", .need = &.{.to}, .hint = "unsubscribe one contact so they get no more mail (--to email)", .steps = &.{ g(), cl(.to), cm("cont_unsu"), ek("cont_unsd") } },
.{ .name = "contact-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_cont", .hand = true, .need = &.{.to}, .hint = "HAND: opens the delete dialog of a contact (--to email); you click the last button", .steps = &.{ g(), cl(.to), c("cont_dele"), ek("dele_dial") } },
.{ .name = "contact-import", .kind = .prod, .risk = .x, .host = .app, .path = "p_cont", .hand = true, .need = &.{}, .hint = "HAND: opens the import wizard; you choose the file and confirm every consent step", .steps = &.{ g(), c("impo_butt"), ek("impo_dial") } },
.{ .name = "prop-list", .kind = .data, .risk = .w, .host = .app, .path = "p_prop", .need = &.{}, .hint = "list your contact properties (custom fields)", .steps = &.{ g(), ek("prop_head") } },
.{ .name = "prop-add", .kind = .prod, .risk = .w, .host = .app, .path = "p_prop", .need = &.{.title}, .hint = "add a contact property (--title name)", .steps = &.{ g(), c("prop_newz"), ty("prop_name", .title), cm("prop_save"), ek("prop_done") } },
.{ .name = "seg-list", .kind = .data, .risk = .w, .host = .app, .path = "p_segm", .need = &.{}, .hint = "list your segments", .steps = &.{ g(), ek("segm_head") } },
.{ .name = "seg-view", .kind = .data, .risk = .w, .host = .app, .path = "p_segm", .need = &.{.title}, .hint = "open one segment and its rules (--title segment)", .steps = &.{ g(), cl(.title), ek("segm_dtal") } },
.{ .name = "form-list", .kind = .data, .risk = .w, .host = .app, .path = "p_form", .need = &.{}, .hint = "list your subscription forms", .steps = &.{ g(), ek("form_head") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
