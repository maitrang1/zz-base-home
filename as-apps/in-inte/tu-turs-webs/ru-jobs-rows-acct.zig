// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, organizations, access, money, settings, help
// Flo: one row per dashboard action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl; const tg = t.tg;
pub const ROWS = [_]Job{
.{ .name = "login", .kind = .acct, .risk = .w, .host = .app, .path = "p_logi", .auth = true, .need = &.{}, .hint = "open the sign-in page only; you pick GitHub, Google or email and finish every code yourself (prefer: tu-turs-webs login)", .steps = &.{ g(), ek("logi_page") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .auth = true, .need = &.{}, .hint = "sign out of the dashboard", .steps = &.{ g(), c("user_menu"), cm("logo_butt"), ek("logi_page") } },
.{ .name = "profile-view", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show your personal profile page", .steps = &.{ g(), c("user_menu"), c("prof_butt"), ek("prof_head") } },
.{ .name = "org-list", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list the organizations you belong to", .steps = &.{ g(), c("orgz_menu"), ek("orgz_head") } },
.{ .name = "org-switch", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "switch to another organization (--title organization name)", .steps = &.{ g(), c("orgz_menu"), cl(.title), ek("orgz_done") } },
.{ .name = "org-create", .kind = .acct, .risk = .x, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "create one more organization (--title name); one per need, never in bulk", .steps = &.{ g(), c("orgz_menu"), c("orgz_newz"), ty("orgz_name", .title), cm("orgz_make"), ek("orgz_made") } },
.{ .name = "member-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list the people in your organization", .steps = &.{ g(), c("navi_memb"), ek("memb_invi") } },
.{ .name = "member-invite", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .need = &.{ .to, .opt }, .hint = "invite a person by email (--to email, --opt role: Admin, Member, Viewer)", .steps = &.{ g(), c("navi_memb"), c("memb_invi"), ty("memb_mail", .to), sl("memb_role", .opt), cm("memb_send"), ek("memb_done") } },
.{ .name = "member-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .need = &.{.to}, .hint = "remove a person from the organization (--to email)", .steps = &.{ g(), c("navi_memb"), cl(.to), c("memb_dele"), cm("dele_conf"), ek("dele_done") } },
.{ .name = "token-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list your platform API token names (never the tokens)", .steps = &.{ g(), c("navi_toks"), ek("tokn_newz") } },
.{ .name = "token-create", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the new API token box; you name it, click create and copy the token yourself (it shows once)", .steps = &.{ g(), c("navi_toks"), c("tokn_newz"), ek("tokn_dial") } },
.{ .name = "token-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the revoke dialog of an API token (--title token name); you click the last button", .steps = &.{ g(), c("navi_toks"), cl(.title), c("tokn_dele"), ek("dele_dial") } },
.{ .name = "billing-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the billing page: plan, overages, invoices", .steps = &.{ g(), c("navi_bill"), ek("bill_head") } },
.{ .name = "plan-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show your current plan and its included limits", .steps = &.{ g(), c("navi_bill"), ek("plan_head") } },
.{ .name = "usage-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show this month usage: rows read, rows written, storage", .steps = &.{ g(), c("navi_usag"), ek("usag_head") } },
.{ .name = "invoice-list", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list invoices and payment history", .steps = &.{ g(), c("navi_bill"), ek("invo_head") } },
.{ .name = "invoice-get", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "download the latest invoice", .steps = &.{ g(), c("navi_bill"), cm("invo_down") } },
.{ .name = "overage-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show whether overages (pay per use past the plan) are on", .steps = &.{ g(), c("navi_bill"), ek("over_head") } },
.{ .name = "overage-on", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .need = &.{}, .hint = "turn overages on: usage past the plan limits is billed (paid plans only)", .steps = &.{ g(), c("navi_bill"), tg("over_togg", "on"), cm("over_save"), ek("over_done") } },
.{ .name = "overage-off", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "turn overages off: databases stop at the plan limits instead of billing more", .steps = &.{ g(), c("navi_bill"), tg("over_togg", "off"), cm("over_save"), ek("over_done") } },
.{ .name = "plan-upgrade", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the plan picker past Free; you choose, add the card and click the last button", .steps = &.{ g(), c("navi_bill"), c("upgr_butt"), ek("upgr_dial") } },
.{ .name = "payment-open", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the card form; you type the card", .steps = &.{ g(), c("navi_bill"), c("paym_edit"), ek("paym_dial") } },
.{ .name = "bill-pay", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the pay-now dialog; you click the last pay button", .steps = &.{ g(), c("navi_bill"), c("payz_nowz"), ek("payz_dial") } },
.{ .name = "org-settings", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the organization settings", .steps = &.{ g(), c("navi_sett"), ek("sett_head") } },
.{ .name = "org-rename", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "change the organization display name (--title new name); you can change it back", .steps = &.{ g(), c("navi_sett"), ty("name_boxz", .title), cm("name_save"), ek("name_done") } },
.{ .name = "org-drop", .kind = .sett, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the delete-organization dialog; you click the last delete button", .steps = &.{ g(), c("navi_sett"), c("orgz_dele"), ek("dele_dial") } },
.{ .name = "restore-on", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "turn Allow restore on: deleted databases can be brought back for 5 days (paid plans)", .steps = &.{ g(), c("navi_sett"), tg("rest_togg", "on"), cm("name_save"), ek("name_done") } },
.{ .name = "restore-off", .kind = .sett, .risk = .x, .host = .app, .path = "p_home", .need = &.{}, .hint = "turn Allow restore off: deleted databases can no longer be brought back", .steps = &.{ g(), c("navi_sett"), tg("rest_togg", "off"), cm("name_save"), ek("name_done") } },
.{ .name = "audit-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the audit log (only where your plan has it)", .steps = &.{ g(), c("navi_audi"), ek("audi_head") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the Turso docs", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .docs, .path = "p_dsrc", .need = &.{.text}, .hint = "search the Turso docs (--text words)", .steps = &.{ g(), ek("dsrc_head") } },
.{ .name = "pricing-open", .kind = .help, .risk = .w, .host = .www, .path = "p_pric", .need = &.{}, .hint = "open the public pricing page (plan limits)", .steps = &.{ g(), ek("pric_head") } },
.{ .name = "blog-open", .kind = .help, .risk = .w, .host = .www, .path = "p_blog", .need = &.{}, .hint = "open the Turso blog and release news", .steps = &.{ g(), ek("blog_head") } },
.{ .name = "contact-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_cont", .need = &.{}, .hint = "open the public contact page (you write the message yourself)", .steps = &.{ g(), ek("cont_head") } },
.{ .name = "support-open", .kind = .help, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "open the Support page in the dashboard (you write any ticket yourself)", .steps = &.{ g(), c("navi_supp"), ek("supp_head") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any dashboard page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
