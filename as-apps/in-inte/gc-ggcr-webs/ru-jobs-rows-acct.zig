// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, projects, access, money, settings, help
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cf = t.cf; const cl = t.cl; const ty = t.ty; const ex = t.ex; const ek = t.ek; const sl = t.sl; const en = t.en;
pub const ROWS = [_]Job{
.{ .name = "signup", .kind = .acct, .risk = .w, .host = .app, .path = "p_free", .auth = true, .once = true, .need = &.{}, .hint = "OPTIONAL: open the free-trial page; terms, country, card and phone check stay yours", .steps = &.{ g(), cm("free_star"), ek("free_next") } },
.{ .name = "login", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "OPTIONAL: fill email and password from your saved login; prefer gc-ggcr-webs login by hand (2-step stays yours)", .steps = &.{ g(), ty("emai_boxz", .user), c("next_butt"), ty("pass_boxz", .pass), cm("next_butt"), ek("cons_home") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .auth = true, .need = &.{}, .hint = "sign out of the console", .steps = &.{ g(), c("user_menu"), cm("logo_butt"), ek("logi_page") } },
.{ .name = "reset-pass", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "start the password recovery for your saved login (you finish it)", .steps = &.{ g(), ty("emai_boxz", .user), c("next_butt"), cm("forg_link"), ek("rese_sent") } },
.{ .name = "project-list", .kind = .acct, .risk = .w, .host = .app, .path = "p_proj", .need = &.{}, .hint = "list your projects", .steps = &.{ g(), ek("proj_head") } },
.{ .name = "project-pick", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "switch the console to one project (--title project name)", .steps = &.{ g(), c("proj_pick"), cl(.title), ex(.title) } },
.{ .name = "project-create", .kind = .acct, .risk = .w, .host = .app, .path = "p_pnew", .need = &.{.title}, .hint = "create a project (--title name); a billing account is needed only for paid services", .steps = &.{ g(), ty("proj_name", .title), cm("proj_crea"), ek("proj_done") } },
.{ .name = "project-drop", .kind = .acct, .risk = .x, .host = .app, .path = "p_proj", .once = true, .hand = true, .need = &.{.title}, .hint = "HAND: types the project ID (--title); you click the last shut-down button", .steps = &.{ g(), cl(.title), c("proj_dele"), ty("proj_conf", .title), ek("proj_dial") } },
.{ .name = "iam-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_iamz", .need = &.{}, .hint = "list who can access the project", .steps = &.{ g(), ek("iamz_head") } },
.{ .name = "iam-grant", .kind = .acce, .risk = .x, .host = .app, .path = "p_iamz", .need = &.{ .to, .opt }, .hint = "give a person or account a role (--to email, --opt role name)", .steps = &.{ g(), c("iamz_addz"), ty("iamz_memb", .to), sl("iamz_role", .opt), cm("iamz_save"), ek("iamz_done") } },
.{ .name = "iam-revoke", .kind = .acce, .risk = .x, .host = .app, .path = "p_iamz", .need = &.{.to}, .hint = "remove a person's access (--to email)", .steps = &.{ g(), cl(.to), c("iamz_dele"), cf("dele_conf"), ek("dele_done") } },
.{ .name = "sa-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_sacc", .need = &.{}, .hint = "list the service accounts", .steps = &.{ g(), ek("sacc_head") } },
.{ .name = "sa-create", .kind = .acce, .risk = .w, .host = .app, .path = "p_sacc", .need = &.{.title}, .hint = "create a service account (--title name); no key is made", .steps = &.{ g(), c("sacc_newz"), ty("sacc_name", .title), cm("sacc_crea"), ek("sacc_done") } },
.{ .name = "sa-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_sacc", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a service account (--title name); you click the last button", .steps = &.{ g(), cl(.title), c("sacc_dele"), ek("dele_dial") } },
.{ .name = "svc-public", .kind = .acce, .risk = .x, .host = .app, .path = "p_runs", .need = &.{.title}, .hint = "open a service to the whole internet (--title service); anyone can call it", .steps = &.{ g(), cl(.title), c("secu_tabz"), c("auth_publ"), cm("secu_save"), ek("secu_done") } },
.{ .name = "svc-private", .kind = .acce, .risk = .w, .host = .app, .path = "p_runs", .need = &.{.title}, .hint = "make a service need a login again (--title service)", .steps = &.{ g(), cl(.title), c("secu_tabz"), c("auth_priv"), cm("secu_save"), ek("secu_done") } },
.{ .name = "billing-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_bill", .need = &.{}, .hint = "show the billing overview", .steps = &.{ g(), ek("bill_head") } },
.{ .name = "credits-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_cred", .need = &.{}, .hint = "show free-trial credits and when they end", .steps = &.{ g(), ek("cred_head") } },
.{ .name = "invoice-list", .kind = .mone, .risk = .w, .host = .app, .path = "p_invo", .need = &.{}, .hint = "list invoices and payment history", .steps = &.{ g(), ek("invo_head") } },
.{ .name = "invoice-get", .kind = .mone, .risk = .w, .host = .app, .path = "p_invo", .need = &.{}, .hint = "download the latest invoice", .steps = &.{ g(), cm("invo_down") } },
.{ .name = "plan-upgrade", .kind = .mone, .risk = .x, .host = .app, .path = "p_upgr", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the full-account page; you enter the card and click activate", .steps = &.{ g(), c("upgr_butt"), ek("upgr_dial") } },
.{ .name = "payment-open", .kind = .mone, .risk = .x, .host = .app, .path = "p_paym", .hand = true, .need = &.{}, .hint = "HAND: opens the card form; you type the card", .steps = &.{ g(), c("paym_edit"), ek("paym_dial") } },
.{ .name = "bill-pay", .kind = .mone, .risk = .x, .host = .app, .path = "p_invo", .hand = true, .need = &.{}, .hint = "HAND: opens the pay-now dialog; you click the last pay button", .steps = &.{ g(), c("payz_nowz"), ek("payz_dial") } },
.{ .name = "api-list", .kind = .sett, .risk = .w, .host = .app, .path = "p_apis", .need = &.{}, .hint = "list the enabled APIs", .steps = &.{ g(), ek("apis_head") } },
.{ .name = "api-enable", .kind = .sett, .risk = .w, .host = .app, .path = "p_apil", .need = &.{.title}, .hint = "turn on one API (--title exact name, e.g. Cloud Run Admin API)", .steps = &.{ g(), ty("apil_srch", .title), en(), cl(.title), cm("apil_enab"), ek("apil_done") } },
.{ .name = "budget-list", .kind = .sett, .risk = .w, .host = .app, .path = "p_budg", .need = &.{}, .hint = "list the budgets", .steps = &.{ g(), ek("budg_head") } },
.{ .name = "budget-create", .kind = .sett, .risk = .w, .host = .app, .path = "p_budg", .need = &.{ .title, .price }, .hint = "create a monthly budget (--title name, --price amount)", .steps = &.{ g(), c("budg_newz"), ty("budg_name", .title), ty("budg_amnt", .price), cm("budg_save"), ek("budg_done") } },
.{ .name = "budget-alert", .kind = .sett, .risk = .w, .host = .app, .path = "p_budg", .need = &.{ .title, .price }, .hint = "add an alert level to a budget (--title budget, --price percent)", .steps = &.{ g(), cl(.title), c("budg_edit"), c("alrt_newz"), ty("alrt_thre", .price), cm("alrt_save"), ek("alrt_done") } },
.{ .name = "budget-drop", .kind = .sett, .risk = .x, .host = .app, .path = "p_budg", .need = &.{.title}, .hint = "delete a budget (--title name)", .steps = &.{ g(), cl(.title), c("budg_dele"), cf("dele_conf"), ek("dele_done") } },
.{ .name = "prefs-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_pref", .need = &.{}, .hint = "show the project settings", .steps = &.{ g(), ek("pref_head") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the Cloud Run docs", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .supp, .path = "p_dsrc", .need = &.{.text}, .hint = "search the Google Cloud docs (--text words)", .steps = &.{ g(), ek("dsrc_head") } },
.{ .name = "support-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_supp", .need = &.{}, .hint = "open the support page (cases need a support plan)", .steps = &.{ g(), ek("supp_head") } },
.{ .name = "feedback-send", .kind = .help, .risk = .w, .host = .app, .path = "p_home", .need = &.{.text}, .hint = "send feedback to Google Cloud (--text)", .steps = &.{ g(), c("help_menu"), c("feed_open"), ty("feed_body", .text), cm("feed_send"), ek("feed_done") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any console page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
