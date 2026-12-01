// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, settings, plan and billing, help
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl; const tg = t.tg;
pub const ROWS = [_]Job{
.{ .name = "signup", .kind = .acct, .risk = .w, .host = .app, .path = "p_regi", .auth = true, .once = true, .need = &.{}, .hint = "OPTIONAL: open the sign-up page; terms and the email check stay yours", .steps = &.{ g(), cm("regi_star"), ek("regi_next") } },
.{ .name = "login", .kind = .acct, .risk = .w, .host = .app, .path = "p_logi", .auth = true, .need = &.{}, .hint = "OPTIONAL: fill email and password from your saved login; prefer mj-mjet-webs login by hand (2-step stays yours)", .steps = &.{ g(), ty("emai_boxz", .user), ty("pass_boxz", .pass), cm("logi_butt"), ek("cons_home") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .auth = true, .need = &.{}, .hint = "sign out of Mailjet", .steps = &.{ g(), c("user_menu"), cm("logo_butt"), ek("logi_page") } },
.{ .name = "reset-pass", .kind = .acct, .risk = .w, .host = .app, .path = "p_logi", .auth = true, .need = &.{}, .hint = "start the password recovery for your saved login (you finish it by email)", .steps = &.{ g(), ty("emai_boxz", .user), cm("forg_link"), ek("rese_sent") } },
.{ .name = "acct-drop", .kind = .acct, .risk = .x, .host = .app, .path = "p_acct", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the close-account box; you confirm and click the last button", .steps = &.{ g(), c("acct_dele"), ek("acct_dial") } },
.{ .name = "prefs-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_pref", .need = &.{}, .hint = "show your account preferences", .steps = &.{ g(), ek("pref_head") } },
.{ .name = "acct-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_acct", .need = &.{}, .hint = "show your account page", .steps = &.{ g(), ek("acct_head") } },
.{ .name = "noti-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_noti", .need = &.{}, .hint = "show the notification settings (quota alerts)", .steps = &.{ g(), ek("noti_head") } },
.{ .name = "noti-quota-on", .kind = .sett, .risk = .w, .host = .app, .path = "p_noti", .need = &.{}, .hint = "turn on the email alert when you near your sending quota", .steps = &.{ g(), tg("noti_quot", "on"), cm("noti_save"), ek("noti_done") } },
.{ .name = "noti-quota-off", .kind = .sett, .risk = .w, .host = .app, .path = "p_noti", .need = &.{}, .hint = "turn off the email alert when you near your sending quota", .steps = &.{ g(), tg("noti_quot", "off"), cm("noti_save"), ek("noti_done") } },
.{ .name = "tz-set", .kind = .sett, .risk = .w, .host = .app, .path = "p_pref", .need = &.{.opt}, .hint = "set your time zone, which campaign schedules use (--opt zone name)", .steps = &.{ g(), sl("pref_tzon", .opt), cm("pref_save"), ek("pref_done") } },
.{ .name = "plan-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_plan", .need = &.{}, .hint = "show your plan and its sending limits", .steps = &.{ g(), ek("plan_head") } },
.{ .name = "bill-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_bill", .need = &.{}, .hint = "show billing and invoices (read only)", .steps = &.{ g(), ek("bill_head") } },
.{ .name = "usage-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_usag", .need = &.{}, .hint = "show how many emails you sent this month", .steps = &.{ g(), ek("usag_head") } },
.{ .name = "upgrade-open", .kind = .mone, .risk = .x, .host = .app, .path = "p_plan", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the plan upgrade box; you pick a plan and pay by hand", .steps = &.{ g(), c("upgr_butt"), ek("upgr_dial") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the Mailjet help center", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .docs, .path = "p_dsrc", .need = &.{.text}, .hint = "search the help center (--text words)", .steps = &.{ g(), ek("dsrc_head") } },
.{ .name = "api-docs-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_apid", .need = &.{}, .hint = "open the REST API docs (read only; this app never calls the API)", .steps = &.{ g(), ek("apid_head") } },
.{ .name = "faq-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_faq", .need = &.{}, .hint = "open the account help section (limits, validation, support)", .steps = &.{ g(), ek("faqz_head") } },
.{ .name = "price-open", .kind = .help, .risk = .w, .host = .www, .path = "p_pric", .need = &.{}, .hint = "open the plans and pricing page", .steps = &.{ g(), ek("pric_head") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any Mailjet page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
