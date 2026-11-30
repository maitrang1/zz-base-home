// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, region, access, money, settings, help
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek;
pub const ROWS = [_]Job{
.{ .name = "signup", .kind = .acct, .risk = .w, .host = .supp, .path = "p_regi", .auth = true, .once = true, .need = &.{}, .hint = "OPTIONAL: open the AWS free account page; email check, terms, phone and card stay yours", .steps = &.{ g(), cm("regi_star"), ek("regi_next") } },
.{ .name = "login", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "OPTIONAL: fill email and password from your saved login; prefer eb-ebri-webs login by hand (account id, IAM user, MFA and passkeys stay yours)", .steps = &.{ g(), ty("emai_boxz", .user), ty("pass_boxz", .pass), cm("logi_butt"), ek("cons_home") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .auth = true, .need = &.{}, .hint = "sign out of the console", .steps = &.{ g(), c("user_menu"), cm("logo_butt"), ek("logi_page") } },
.{ .name = "reset-pass", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "start the password recovery for your saved login (you finish it by email)", .steps = &.{ g(), ty("emai_boxz", .user), cm("forg_link"), ek("rese_sent") } },
.{ .name = "region-pick", .kind = .acct, .risk = .w, .host = .app, .path = "p_regn", .need = &.{.opt}, .hint = "open the console in one region (--opt region code like us-east-1)", .steps = &.{ g(), ek("cons_home") } },
.{ .name = "acct-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_acct", .need = &.{}, .hint = "show your account settings", .steps = &.{ g(), ek("acct_head") } },
.{ .name = "prefs-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_wset", .need = &.{}, .hint = "show the billing preferences", .steps = &.{ g(), ek("pref_head") } },
.{ .name = "user-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_iamu", .need = &.{}, .hint = "list the IAM users", .steps = &.{ g(), ek("iamu_head") } },
.{ .name = "role-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_iamr", .need = &.{}, .hint = "list the IAM roles (EventBridge targets use them)", .steps = &.{ g(), ek("iamr_head") } },
.{ .name = "key-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_keyz", .need = &.{}, .hint = "open the security credentials page; key secrets are never read", .steps = &.{ g(), ek("keyz_head") } },
.{ .name = "key-create", .kind = .acce, .risk = .x, .host = .app, .path = "p_keyz", .hand = true, .need = &.{}, .hint = "HAND: opens the create access key box; you confirm and copy the key yourself", .steps = &.{ g(), c("keyz_newz"), ek("keyz_dial") } },
.{ .name = "key-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_keyz", .hand = true, .once = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of an access key (--title key id); you click the last button", .steps = &.{ g(), cl(.title), c("keyz_dele"), ek("dele_dial") } },
.{ .name = "billing-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_bill", .need = &.{}, .hint = "show the bills overview", .steps = &.{ g(), ek("bill_head") } },
.{ .name = "cost-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_cost", .need = &.{}, .hint = "show the cost and usage overview", .steps = &.{ g(), ek("cost_head") } },
.{ .name = "usage-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_free", .need = &.{}, .hint = "show the free tier usage (EventBridge free limits)", .steps = &.{ g(), ek("usag_head") } },
.{ .name = "budget-list", .kind = .mone, .risk = .w, .host = .app, .path = "p_budg", .need = &.{}, .hint = "list your budgets and alerts", .steps = &.{ g(), ek("budg_head") } },
.{ .name = "invoice-list", .kind = .mone, .risk = .w, .host = .app, .path = "p_invo", .need = &.{}, .hint = "list invoices and payment history", .steps = &.{ g(), ek("invo_head") } },
.{ .name = "invoice-get", .kind = .mone, .risk = .w, .host = .app, .path = "p_invo", .need = &.{}, .hint = "download the latest invoice", .steps = &.{ g(), cm("invo_down") } },
.{ .name = "plan-upgrade", .kind = .mone, .risk = .x, .host = .app, .path = "p_upgr", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the upgrade page; you pick the plan, enter the card and click the last button", .steps = &.{ g(), c("upgr_butt"), ek("upgr_dial") } },
.{ .name = "payment-open", .kind = .mone, .risk = .x, .host = .app, .path = "p_paym", .hand = true, .need = &.{}, .hint = "HAND: opens the card form; you type the card", .steps = &.{ g(), c("paym_edit"), ek("paym_dial") } },
.{ .name = "bill-pay", .kind = .mone, .risk = .x, .host = .app, .path = "p_invo", .hand = true, .need = &.{}, .hint = "HAND: opens the pay-now dialog; you click the last pay button", .steps = &.{ g(), c("payz_nowz"), ek("payz_dial") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the EventBridge user guide", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .docs, .path = "p_dsrc", .need = &.{.text}, .hint = "search the AWS docs (--text words)", .steps = &.{ g(), ek("dsrc_head") } },
.{ .name = "support-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_supp", .need = &.{}, .hint = "open the contact AWS page (cases need a support plan)", .steps = &.{ g(), ek("supp_head") } },
.{ .name = "changelog-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_chan", .need = &.{}, .hint = "open the AWS what's new page", .steps = &.{ g(), ek("chan_head") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any console page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
