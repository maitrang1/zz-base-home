// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, access, money, settings, help
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cf = t.cf; const cl = t.cl; const ty = t.ty; const ex = t.ex; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "login", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .auth = true, .need = &.{}, .hint = "check you are signed in: opens the console home (sign in by hand first with ne-neon-webs login: GitHub, Google, email or passkey and 2-step stay yours)", .steps = &.{ g(), ek("cons_home") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .auth = true, .need = &.{}, .hint = "sign out of the console", .steps = &.{ g(), c("prof_menu"), cm("logo_butt"), ek("logi_page") } },
.{ .name = "org-list", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list the organizations you can open", .steps = &.{ g(), c("prof_menu"), ek("orgs_head") } },
.{ .name = "org-pick", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "switch the console to one organization (--title organization name)", .steps = &.{ g(), c("prof_menu"), cl(.title), ex(.title) } },
.{ .name = "org-create", .kind = .acct, .risk = .x, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "add a new organization (--title name); it starts on the free plan", .steps = &.{ g(), c("prof_menu"), c("orgs_newz"), ty("orgs_name", .title), cm("orgs_save"), ek("orgs_done") } },
.{ .name = "org-rename", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "change the display name of the organization (--title new name); you can change it back", .steps = &.{ g(), c("prof_menu"), c("orgs_mgmt"), c("orgs_edit"), ty("orgs_rnam", .title), cm("orgs_rsav"), ek("orgs_rdon") } },
.{ .name = "member-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list who is in the organization (People page)", .steps = &.{ g(), c("prof_menu"), c("orgs_mgmt"), c("memb_tabz"), ek("memb_head") } },
.{ .name = "member-invite", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .need = &.{ .to, .opt }, .hint = "invite a person by email (--to email, --opt role: Admin, Editor, Viewer or Collaborator)", .steps = &.{ g(), c("prof_menu"), c("orgs_mgmt"), c("memb_tabz"), c("memb_invi"), ty("memb_mail", .to), sl("memb_role", .opt), cm("memb_send"), ek("memb_done") } },
.{ .name = "member-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .need = &.{.to}, .hint = "remove a person from the organization (--to email)", .steps = &.{ g(), c("prof_menu"), c("orgs_mgmt"), c("memb_tabz"), cl(.to), c("memb_dele"), cf("dele_conf"), ek("dele_done") } },
.{ .name = "key-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list your API key names (never the secrets)", .steps = &.{ g(), c("prof_menu"), c("acct_menu"), c("keys_tabz"), ek("keys_head") } },
.{ .name = "key-create", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the create API key box; you name the key, click create and copy the secret yourself", .steps = &.{ g(), c("prof_menu"), c("acct_menu"), c("keys_tabz"), c("keyn_butt"), ek("keyn_dial") } },
.{ .name = "key-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the revoke dialog of an API key (--title key name); you click the last button", .steps = &.{ g(), c("prof_menu"), c("acct_menu"), c("keys_tabz"), cl(.title), c("keyd_butt"), ek("keyd_dial") } },
.{ .name = "billing-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the billing overview and plan", .steps = &.{ g(), c("prof_menu"), c("bill_menu"), ek("bill_head") } },
.{ .name = "usage-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show this month's usage (compute hours and storage against the free plan)", .steps = &.{ g(), c("prof_menu"), c("bill_menu"), ek("usag_head") } },
.{ .name = "invoice-list", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list invoices and payment history", .steps = &.{ g(), c("prof_menu"), c("bill_menu"), c("invo_tabz"), ek("invo_head") } },
.{ .name = "invoice-get", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "download the latest invoice", .steps = &.{ g(), c("prof_menu"), c("bill_menu"), c("invo_tabz"), cm("invo_down") } },
.{ .name = "plan-upgrade", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the upgrade box; you pick the plan, enter the card and click the last button", .steps = &.{ g(), c("prof_menu"), c("bill_menu"), c("upgr_butt"), ek("upgr_dial") } },
.{ .name = "payment-open", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the card form; you type the card", .steps = &.{ g(), c("prof_menu"), c("bill_menu"), c("paym_edit"), ek("paym_dial") } },
.{ .name = "bill-pay", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the pay-now dialog; you click the last pay button", .steps = &.{ g(), c("prof_menu"), c("bill_menu"), c("invo_tabz"), c("payz_nowz"), ek("payz_dial") } },
.{ .name = "prefs-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the organization settings", .steps = &.{ g(), c("prof_menu"), c("orgs_mgmt"), c("sett_tabz"), ek("pref_head") } },
.{ .name = "acct-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show your account settings and profile", .steps = &.{ g(), c("prof_menu"), c("acct_menu"), ek("acct_head") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the Neon docs", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .docs, .path = "p_dsrc", .need = &.{.text}, .hint = "search the Neon docs (--text words)", .steps = &.{ g(), ek("dsrc_head") } },
.{ .name = "pricing-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_pric", .need = &.{}, .hint = "open the pricing and free-plan page", .steps = &.{ g(), ek("pric_head") } },
.{ .name = "support-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_supp", .need = &.{}, .hint = "open the support page", .steps = &.{ g(), ek("supp_head") } },
.{ .name = "changelog-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_chan", .need = &.{}, .hint = "open the Neon changelog", .steps = &.{ g(), ek("chan_head") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any console page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
