// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, access, money, settings, help
// Flo: one row per dashboard action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cf = t.cf; const cl = t.cl; const ty = t.ty; const ex = t.ex; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "signup", .kind = .acct, .risk = .w, .host = .app, .path = "p_regi", .auth = true, .once = true, .need = &.{}, .hint = "OPTIONAL: open the sign-up page; terms, email check and card stay yours", .steps = &.{ g(), cm("regi_star"), ek("regi_next") } },
.{ .name = "login", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "OPTIONAL: fill email and password from your saved login; prefer cf-cfla-webs login by hand (Google or Apple sign-in, 2-step and the human check stay yours)", .steps = &.{ g(), ty("emai_boxz", .user), ty("pass_boxz", .pass), cm("logi_butt"), ek("cons_home") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .auth = true, .need = &.{}, .hint = "sign out of the dashboard", .steps = &.{ g(), c("user_menu"), cm("logo_butt"), ek("logi_page") } },
.{ .name = "reset-pass", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "start the password recovery for your saved login (you finish it by email)", .steps = &.{ g(), ty("emai_boxz", .user), cm("forg_link"), ek("rese_sent") } },
.{ .name = "account-list", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list the Cloudflare accounts you can open", .steps = &.{ g(), ek("acnt_head") } },
.{ .name = "account-pick", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "switch the dashboard to one account (--title account name)", .steps = &.{ g(), c("acnt_menu"), cl(.title), ex(.title) } },
.{ .name = "account-rename", .kind = .acct, .risk = .w, .host = .app, .path = "p_wset", .need = &.{.title}, .hint = "change the display name of the account (--title new name); you can change it back", .steps = &.{ g(), c("name_edit"), ty("name_boxz", .title), cm("name_save"), ek("name_done") } },
.{ .name = "member-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_memb", .need = &.{}, .hint = "list who is in the account", .steps = &.{ g(), ek("memb_head") } },
.{ .name = "member-invite", .kind = .acce, .risk = .x, .host = .app, .path = "p_memb", .need = &.{ .to, .opt }, .hint = "invite a person by email (--to email, --opt role name)", .steps = &.{ g(), c("memb_invi"), ty("memb_mail", .to), sl("memb_role", .opt), cm("memb_send"), ek("memb_done") } },
.{ .name = "member-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_memb", .need = &.{.to}, .hint = "remove a person from the account (--to email)", .steps = &.{ g(), cl(.to), c("memb_dele"), cf("dele_conf"), ek("dele_done") } },
.{ .name = "tokn-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_tokn", .need = &.{}, .hint = "list your API token names (never the secret values)", .steps = &.{ g(), ek("toke_head") } },
.{ .name = "tokn-create", .kind = .acce, .risk = .x, .host = .app, .path = "p_tokn", .hand = true, .need = &.{}, .hint = "HAND: opens the new API token box; you name it, pick the rights, click create and copy the keys yourself", .steps = &.{ g(), c("toke_newz"), ek("toke_dial") } },
.{ .name = "tokn-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_tokn", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of an API token (--title token name); you click the last button", .steps = &.{ g(), cl(.title), c("toke_dele"), ek("dele_dial") } },
.{ .name = "billing-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_bill", .need = &.{}, .hint = "show the billing overview and subscriptions", .steps = &.{ g(), ek("bill_head") } },
.{ .name = "usage-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_usag", .need = &.{}, .hint = "show this month's billable usage (plans and add-ons)", .steps = &.{ g(), ek("usag_head") } },
.{ .name = "invoice-list", .kind = .mone, .risk = .w, .host = .app, .path = "p_invo", .need = &.{}, .hint = "list invoices and payment history", .steps = &.{ g(), ek("invo_head") } },
.{ .name = "invoice-get", .kind = .mone, .risk = .w, .host = .app, .path = "p_invo", .need = &.{}, .hint = "download the latest invoice", .steps = &.{ g(), cm("invo_down") } },
.{ .name = "domain-buy", .kind = .mone, .risk = .x, .host = .app, .path = "p_regz", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the domain registration page; you search the name, enter the card and click the last button", .steps = &.{ g(), ek("regz_head") } },
.{ .name = "payment-open", .kind = .mone, .risk = .x, .host = .app, .path = "p_paym", .hand = true, .need = &.{}, .hint = "HAND: opens the card form; you type the card", .steps = &.{ g(), c("paym_edit"), ek("paym_dial") } },
.{ .name = "bill-pay", .kind = .mone, .risk = .x, .host = .app, .path = "p_invo", .hand = true, .need = &.{}, .hint = "HAND: opens the pay-now dialog; you click the last pay button", .steps = &.{ g(), c("payz_nowz"), ek("payz_dial") } },
.{ .name = "registrar-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_regd", .need = &.{}, .hint = "list the domains you registered with Cloudflare", .steps = &.{ g(), ek("regd_head") } },
.{ .name = "notif-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_noti", .need = &.{}, .hint = "show the account notification rules", .steps = &.{ g(), ek("noti_head") } },
.{ .name = "prefs-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_wset", .need = &.{}, .hint = "show the account configurations", .steps = &.{ g(), ek("pref_head") } },
.{ .name = "acct-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_acct", .need = &.{}, .hint = "show your profile", .steps = &.{ g(), ek("acct_head") } },
.{ .name = "audit-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_audi", .need = &.{}, .hint = "show the account audit log", .steps = &.{ g(), ek("audi_head") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the Cloudflare DNS docs", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .docs, .path = "p_dsrc", .need = &.{.text}, .hint = "search the Cloudflare docs (--text words)", .steps = &.{ g(), ek("dsrc_head") } },
.{ .name = "pricing-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_pric", .need = &.{}, .hint = "open the Cloudflare plans and pricing page", .steps = &.{ g(), ek("pric_head") } },
.{ .name = "support-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_supp", .need = &.{}, .hint = "open the support resources page", .steps = &.{ g(), ek("supp_head") } },
.{ .name = "changelog-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_chan", .need = &.{}, .hint = "open the Cloudflare changelog", .steps = &.{ g(), ek("chan_head") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any dashboard page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
