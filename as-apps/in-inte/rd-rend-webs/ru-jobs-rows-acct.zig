// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, projects, access, money, settings, help
// Flo: one row per dashboard action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cf = t.cf; const cl = t.cl; const ty = t.ty; const ex = t.ex; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "signup", .kind = .acct, .risk = .w, .host = .app, .path = "p_regi", .auth = true, .once = true, .need = &.{}, .hint = "OPTIONAL: open the sign-up page; terms, email check and card stay yours", .steps = &.{ g(), cm("regi_star"), ek("regi_next") } },
.{ .name = "login", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "OPTIONAL: fill email and password from your saved login; prefer rd-rend-webs login by hand (GitHub, GitLab, Google sign-in and 2-step stay yours)", .steps = &.{ g(), ty("emai_boxz", .user), ty("pass_boxz", .pass), cm("logi_butt"), ek("cons_home") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .auth = true, .need = &.{}, .hint = "sign out of the dashboard", .steps = &.{ g(), c("user_menu"), cm("logo_butt"), ek("logi_page") } },
.{ .name = "reset-pass", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "start the password recovery for your saved login (you finish it by email)", .steps = &.{ g(), ty("emai_boxz", .user), cm("forg_link"), ek("rese_sent") } },
.{ .name = "project-list", .kind = .acct, .risk = .w, .host = .app, .path = "p_proj", .need = &.{}, .hint = "list your projects", .steps = &.{ g(), ek("proj_head") } },
.{ .name = "ws-pick", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "switch the dashboard to one workspace (--title workspace name)", .steps = &.{ g(), c("wsps_menu"), cl(.title), ex(.title) } },
.{ .name = "project-create", .kind = .acct, .risk = .w, .host = .app, .path = "p_proj", .need = &.{.title}, .hint = "create a project to group services (--title name); it costs nothing", .steps = &.{ g(), c("proj_newz"), ty("proj_name", .title), cm("proj_crea"), ek("proj_done") } },
.{ .name = "project-drop", .kind = .acct, .risk = .x, .host = .app, .path = "p_proj", .once = true, .hand = true, .need = &.{.title}, .hint = "HAND: types the project name (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("proj_dele"), ty("proj_conf", .title), ek("proj_dial") } },
.{ .name = "member-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_memb", .need = &.{}, .hint = "list who is in the workspace", .steps = &.{ g(), ek("memb_head") } },
.{ .name = "member-invite", .kind = .acce, .risk = .x, .host = .app, .path = "p_memb", .need = &.{ .to, .opt }, .hint = "invite a person by email (--to email, --opt role name)", .steps = &.{ g(), c("memb_invi"), ty("memb_mail", .to), sl("memb_role", .opt), cm("memb_send"), ek("memb_done") } },
.{ .name = "member-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_memb", .need = &.{.to}, .hint = "remove a person from the workspace (--to email)", .steps = &.{ g(), cl(.to), c("memb_dele"), cf("dele_conf"), ek("dele_done") } },
.{ .name = "key-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_keyz", .need = &.{}, .hint = "list your API key names (never the keys)", .steps = &.{ g(), ek("keyz_head") } },
.{ .name = "key-create", .kind = .acce, .risk = .x, .host = .app, .path = "p_keyz", .hand = true, .need = &.{}, .hint = "HAND: opens the new API key box; you name it, click create and copy the key yourself", .steps = &.{ g(), c("keyz_newz"), ek("keyz_dial") } },
.{ .name = "key-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_keyz", .hand = true, .need = &.{.title}, .hint = "HAND: opens the revoke dialog of an API key (--title key name); you click the last button", .steps = &.{ g(), cl(.title), c("keyz_dele"), ek("dele_dial") } },
.{ .name = "billing-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_bill", .need = &.{}, .hint = "show the billing overview and plan", .steps = &.{ g(), ek("bill_head") } },
.{ .name = "usage-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_usag", .need = &.{}, .hint = "show this month's usage and bandwidth", .steps = &.{ g(), ek("usag_head") } },
.{ .name = "invoice-list", .kind = .mone, .risk = .w, .host = .app, .path = "p_invo", .need = &.{}, .hint = "list invoices and payment history", .steps = &.{ g(), ek("invo_head") } },
.{ .name = "invoice-get", .kind = .mone, .risk = .w, .host = .app, .path = "p_invo", .need = &.{}, .hint = "download the latest invoice", .steps = &.{ g(), cm("invo_down") } },
.{ .name = "plan-upgrade", .kind = .mone, .risk = .x, .host = .app, .path = "p_upgr", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the upgrade page; you pick the plan, enter the card and click the last button", .steps = &.{ g(), c("upgr_butt"), ek("upgr_dial") } },
.{ .name = "payment-open", .kind = .mone, .risk = .x, .host = .app, .path = "p_bill", .hand = true, .need = &.{}, .hint = "HAND: opens the card form; you type the card", .steps = &.{ g(), c("paym_edit"), ek("paym_dial") } },
.{ .name = "bill-pay", .kind = .mone, .risk = .x, .host = .app, .path = "p_invo", .hand = true, .need = &.{}, .hint = "HAND: opens the pay-now dialog; you click the last pay button", .steps = &.{ g(), c("payz_nowz"), ek("payz_dial") } },
.{ .name = "prefs-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_wset", .need = &.{}, .hint = "show the workspace settings", .steps = &.{ g(), ek("pref_head") } },
.{ .name = "acct-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_acct", .need = &.{}, .hint = "show your account settings", .steps = &.{ g(), ek("acct_head") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the Render docs", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .docs, .path = "p_dsrc", .need = &.{.text}, .hint = "search the Render docs (--text words)", .steps = &.{ g(), ek("dsrc_head") } },
.{ .name = "support-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_supp", .need = &.{}, .hint = "open the support page (tickets need a paid plan)", .steps = &.{ g(), ek("supp_head") } },
.{ .name = "changelog-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_chan", .need = &.{}, .hint = "open the Render changelog", .steps = &.{ g(), ek("chan_head") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any dashboard page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
