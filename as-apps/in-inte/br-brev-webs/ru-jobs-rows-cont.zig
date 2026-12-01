// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: contacts, lists, segments, forms, attributes
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ck = t.ck; const ek = t.ek; const sl = t.sl; const en = t.en;
pub const ROWS = [_]Job{
.{ .name = "cont-list", .kind = .data, .risk = .w, .host = .app, .path = "p_cont", .need = &.{}, .hint = "list your contacts", .steps = &.{ g(), ek("cont_head") } },
.{ .name = "cont-find", .kind = .data, .risk = .w, .host = .app, .path = "p_cont", .need = &.{.to}, .hint = "search your contacts by email (--to email)", .steps = &.{ g(), ty("cont_srch", .to), en(), ek("cont_head") } },
.{ .name = "cont-view", .kind = .data, .risk = .w, .host = .app, .path = "p_cont", .need = &.{.to}, .hint = "open one contact: attributes, lists, activity (--to email)", .steps = &.{ g(), ty("cont_srch", .to), en(), cl(.to), ek("cont_dtal") } },
.{ .name = "cont-add", .kind = .prod, .risk = .w, .host = .app, .path = "p_cont", .need = &.{.to}, .hint = "add one contact who agreed to hear from you (--to email)", .steps = &.{ g(), c("cont_newz"), ty("cont_emai", .to), cm("cont_save"), ek("cont_done") } },
.{ .name = "cont-list-add", .kind = .prod, .risk = .w, .host = .app, .path = "p_cont", .need = &.{ .to, .opt }, .hint = "add one contact into a list (--to email, --opt list name)", .steps = &.{ g(), c("cont_newz"), ty("cont_emai", .to), sl("cont_lsel", .opt), cm("cont_save"), ek("cont_done") } },
.{ .name = "cont-block", .kind = .prod, .risk = .w, .host = .app, .path = "p_cont", .need = &.{.to}, .hint = "put one contact on the blocklist so no mail goes to them (--to email)", .steps = &.{ g(), ty("cont_srch", .to), en(), cl(.to), cm("cont_blok"), ek("cont_bdon") } },
.{ .name = "cont-unblock", .kind = .prod, .risk = .x, .host = .app, .path = "p_cont", .need = &.{.to}, .hint = "take one contact off the blocklist; only if they agreed again (--to email)", .steps = &.{ g(), ty("cont_srch", .to), en(), cl(.to), cm("cont_unbl"), ek("cont_udon") } },
.{ .name = "cont-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_cont", .hand = true, .need = &.{.to}, .hint = "HAND: opens the delete dialog of a contact (--to email); you click the last delete button", .steps = &.{ g(), ty("cont_srch", .to), en(), cl(.to), c("cont_dele"), ek("dele_dial") } },
.{ .name = "cont-import", .kind = .prod, .risk = .x, .host = .app, .path = "p_cont", .hand = true, .need = &.{}, .hint = "HAND: opens the import box; you pick the file, map the columns and confirm consent yourself", .steps = &.{ g(), c("cont_impo"), ek("cont_idia") } },
.{ .name = "cont-export", .kind = .data, .risk = .w, .host = .app, .path = "p_cont", .need = &.{}, .hint = "open the export box (the file is made and saved by you)", .steps = &.{ g(), c("cont_expo"), ek("cont_edia") } },
.{ .name = "list-list", .kind = .data, .risk = .w, .host = .app, .path = "p_list", .need = &.{}, .hint = "list your contact lists", .steps = &.{ g(), ek("list_head") } },
.{ .name = "list-view", .kind = .data, .risk = .w, .host = .app, .path = "p_list", .need = &.{.title}, .hint = "open one list (--title list name)", .steps = &.{ g(), cl(.title), ek("list_dtal") } },
.{ .name = "list-create", .kind = .prod, .risk = .w, .host = .app, .path = "p_list", .need = &.{.title}, .hint = "create an empty list (--title name)", .steps = &.{ g(), c("list_newz"), ty("list_name", .title), cm("list_save"), ek("list_done") } },
.{ .name = "list-rename", .kind = .prod, .risk = .w, .host = .app, .path = "p_list", .need = &.{ .title, .text }, .hint = "rename a list (--title old name, --text new name)", .steps = &.{ g(), cl(.title), c("list_edit"), ck("list_name"), ty("list_name", .text), cm("list_save"), ek("list_done") } },
.{ .name = "list-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_list", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a list (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("list_dele"), ek("dele_dial") } },
.{ .name = "segm-list", .kind = .data, .risk = .w, .host = .app, .path = "p_segm", .need = &.{}, .hint = "list your segments", .steps = &.{ g(), ek("segm_head") } },
.{ .name = "segm-view", .kind = .data, .risk = .w, .host = .app, .path = "p_segm", .need = &.{.title}, .hint = "open one segment and its conditions (--title segment name)", .steps = &.{ g(), cl(.title), ek("segm_dtal") } },
.{ .name = "form-list", .kind = .data, .risk = .w, .host = .app, .path = "p_form", .need = &.{}, .hint = "list your sign-up forms", .steps = &.{ g(), ek("form_head") } },
.{ .name = "attr-list", .kind = .data, .risk = .w, .host = .app, .path = "p_attr", .need = &.{}, .hint = "list your contact attributes", .steps = &.{ g(), ek("attr_head") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
