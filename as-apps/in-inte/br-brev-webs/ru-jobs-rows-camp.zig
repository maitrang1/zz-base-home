// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: campaigns, templates, automations, SMS, WhatsApp, chat, CRM
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ck = t.ck; const ek = t.ek;
pub const ROWS = [_]Job{
.{ .name = "camp-list", .kind = .data, .risk = .w, .host = .app, .path = "p_camp", .need = &.{}, .hint = "list your email campaigns", .steps = &.{ g(), ek("camp_head") } },
.{ .name = "camp-view", .kind = .data, .risk = .w, .host = .app, .path = "p_camp", .need = &.{.title}, .hint = "open one campaign: status, list, subject (--title campaign name)", .steps = &.{ g(), cl(.title), ek("camp_dtal") } },
.{ .name = "camp-stat", .kind = .data, .risk = .w, .host = .app, .path = "p_camp", .need = &.{.title}, .hint = "show the report of a sent campaign: opens, clicks, bounces (--title campaign name)", .steps = &.{ g(), cl(.title), c("camp_stab"), ek("camp_sthd") } },
.{ .name = "camp-draft", .kind = .prod, .risk = .w, .host = .app, .path = "p_camp", .need = &.{ .title, .text }, .hint = "make a draft campaign; it is never sent (--title name, --text subject line)", .steps = &.{ g(), c("camp_newz"), ty("camp_name", .title), ty("camp_subj", .text), cm("camp_save"), ek("camp_done") } },
.{ .name = "camp-rename", .kind = .prod, .risk = .w, .host = .app, .path = "p_camp", .need = &.{ .title, .text }, .hint = "rename a campaign (--title old name, --text new name)", .steps = &.{ g(), cl(.title), c("camp_edit"), ck("camp_name"), ty("camp_name", .text), cm("camp_save"), ek("camp_done") } },
.{ .name = "camp-clone", .kind = .prod, .risk = .w, .host = .app, .path = "p_camp", .need = &.{.title}, .hint = "copy a campaign into a new draft (--title campaign name)", .steps = &.{ g(), cl(.title), cm("camp_clon"), ek("camp_done") } },
.{ .name = "camp-send", .kind = .prod, .risk = .x, .host = .app, .path = "p_camp", .hand = true, .need = &.{.title}, .hint = "HAND: opens the schedule and send dialog of a campaign (--title); you check the list and click send", .steps = &.{ g(), cl(.title), c("camp_send"), ek("camp_sdia") } },
.{ .name = "camp-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_camp", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a campaign (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("camp_dele"), ek("dele_dial") } },
.{ .name = "tmpl-list", .kind = .data, .risk = .w, .host = .app, .path = "p_tpls", .need = &.{}, .hint = "list your email templates", .steps = &.{ g(), ek("tmpl_head") } },
.{ .name = "tmpl-view", .kind = .data, .risk = .w, .host = .app, .path = "p_tpls", .need = &.{.title}, .hint = "open one email template (--title template name)", .steps = &.{ g(), cl(.title), ek("tmpl_dtal") } },
.{ .name = "auto-list", .kind = .data, .risk = .w, .host = .app, .path = "p_auto", .need = &.{}, .hint = "list your automation workflows", .steps = &.{ g(), ek("auto_head") } },
.{ .name = "auto-view", .kind = .data, .risk = .w, .host = .app, .path = "p_auto", .need = &.{.title}, .hint = "open one workflow and its steps (--title workflow name)", .steps = &.{ g(), cl(.title), ek("auto_dtal") } },
.{ .name = "auto-on", .kind = .prod, .risk = .x, .host = .app, .path = "p_auto", .need = &.{.title}, .hint = "turn a workflow on: it starts mailing contacts by itself (--title workflow name)", .steps = &.{ g(), cl(.title), cm("auto_actv"), ek("auto_done") } },
.{ .name = "auto-off", .kind = .prod, .risk = .w, .host = .app, .path = "p_auto", .need = &.{.title}, .hint = "turn a workflow off: it stops mailing (--title workflow name)", .steps = &.{ g(), cl(.title), cm("auto_deac"), ek("auto_done") } },
.{ .name = "auto-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_auto", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a workflow (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("auto_dele"), ek("dele_dial") } },
.{ .name = "sms-list", .kind = .data, .risk = .w, .host = .app, .path = "p_smsc", .need = &.{}, .hint = "list your SMS campaigns", .steps = &.{ g(), ek("smsc_head") } },
.{ .name = "wapp-list", .kind = .data, .risk = .w, .host = .app, .path = "p_wapp", .need = &.{}, .hint = "list your WhatsApp campaigns", .steps = &.{ g(), ek("wapp_head") } },
.{ .name = "chat-open", .kind = .data, .risk = .w, .host = .app, .path = "p_chat", .need = &.{}, .hint = "open the conversations inbox (read only)", .steps = &.{ g(), ek("chat_head") } },
.{ .name = "crmz-open", .kind = .data, .risk = .w, .host = .app, .path = "p_crmz", .need = &.{}, .hint = "open the CRM board (read only)", .steps = &.{ g(), ek("crmz_head") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
