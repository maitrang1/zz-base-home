// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, teams, access, money, settings, help
// Flo: one row per dashboard action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cn = t.cn; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "login", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "open the sign-in page only; you sign in and finish every code yourself (prefer: bs-bsta-webs login)", .steps = &.{ g(), ek("logi_page") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .auth = true, .need = &.{}, .hint = "sign out of the dashboard", .steps = &.{ g(), c("user_menu"), cm("logo_butt"), ek("logi_page") } },
.{ .name = "profile-view", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show your personal profile page", .steps = &.{ g(), c("user_menu"), c("prof_butt"), ek("prof_head") } },
.{ .name = "notify-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show how you are alerted: email, SMS, call, push rules (read only)", .steps = &.{ g(), c("user_menu"), c("note_butt"), ek("note_head") } },
.{ .name = "team-list", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list the teams you belong to", .steps = &.{ g(), c("team_menu"), ek("team_head") } },
.{ .name = "team-switch", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "switch to another team (--title team name)", .steps = &.{ g(), c("team_menu"), cl(.title), ek("team_done") } },
.{ .name = "team-create", .kind = .acct, .risk = .x, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "create one more team (--title name); one per need, never in bulk", .steps = &.{ g(), c("team_menu"), c("team_newz"), ty("team_name", .title), cm("team_make"), ek("team_made") } },
.{ .name = "team-rename", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "change the team display name (--title new name); you can change it back", .steps = &.{ g(), cn("navi_sett"), ty("name_boxz", .title), cm("name_save"), ek("name_done") } },
.{ .name = "member-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list the people in your team", .steps = &.{ g(), cn("navi_memb"), ek("memb_invi") } },
.{ .name = "member-invite", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .need = &.{ .to, .opt }, .hint = "invite a person by email (--to email, --opt role); more seats can cost more", .steps = &.{ g(), cn("navi_memb"), c("memb_invi"), ty("memb_mail", .to), sl("memb_role", .opt), cm("memb_send"), ek("memb_done") } },
.{ .name = "member-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .need = &.{.to}, .hint = "remove a person from the team (--to email)", .steps = &.{ g(), cn("navi_memb"), cl(.to), c("memb_dele"), cm("dele_conf"), ek("dele_done") } },
.{ .name = "token-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list your API token names (never the tokens)", .steps = &.{ g(), cn("navi_toks"), ek("tokn_newz") } },
.{ .name = "token-create", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the new API token box; you name it, click create and copy the token yourself (it shows once)", .steps = &.{ g(), cn("navi_toks"), c("tokn_newz"), ek("tokn_dial") } },
.{ .name = "token-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the revoke dialog of an API token (--title token name); you click the last button", .steps = &.{ g(), cn("navi_toks"), cl(.title), c("tokn_dele"), ek("dele_dial") } },
.{ .name = "integ-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list your integrations: Slack, email, webhooks (names only, never keys)", .steps = &.{ g(), cn("navi_inte"), ek("inte_head") } },
.{ .name = "billing-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the billing page: plan and invoices", .steps = &.{ g(), cn("navi_bill"), ek("bill_head") } },
.{ .name = "plan-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show your current plan and its included limits", .steps = &.{ g(), cn("navi_bill"), ek("plan_head") } },
.{ .name = "usage-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show this month usage: monitors and heartbeats used", .steps = &.{ g(), cn("navi_usag"), ek("usag_head") } },
.{ .name = "invoice-list", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list invoices and payment history", .steps = &.{ g(), cn("navi_bill"), ek("invo_head") } },
.{ .name = "invoice-get", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "download the latest invoice", .steps = &.{ g(), cn("navi_bill"), cm("invo_down") } },
.{ .name = "plan-upgrade", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the plan picker past Free; you choose, add the card and click the last button", .steps = &.{ g(), cn("navi_bill"), c("upgr_butt"), ek("upgr_dial") } },
.{ .name = "payment-open", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the card form; you type the card", .steps = &.{ g(), cn("navi_bill"), c("paym_edit"), ek("paym_dial") } },
.{ .name = "bill-pay", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the pay-now dialog; you click the last pay button", .steps = &.{ g(), cn("navi_bill"), c("payz_nowz"), ek("payz_dial") } },
.{ .name = "team-settings", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the team settings", .steps = &.{ g(), cn("navi_sett"), ek("sett_head") } },
.{ .name = "team-drop", .kind = .sett, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the delete-team dialog; you click the last delete button", .steps = &.{ g(), cn("navi_sett"), c("team_dele"), ek("dele_dial") } },
.{ .name = "audit-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the audit log (only where your plan has it)", .steps = &.{ g(), cn("navi_audi"), ek("audi_head") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the Better Stack docs", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .docs, .path = "p_dsrc", .need = &.{.text}, .hint = "search the Better Stack docs (--text words)", .steps = &.{ g(), ek("dsrc_head") } },
.{ .name = "pricing-open", .kind = .help, .risk = .w, .host = .www, .path = "p_pric", .need = &.{}, .hint = "open the public pricing page (plan limits)", .steps = &.{ g(), ek("pric_head") } },
.{ .name = "blog-open", .kind = .help, .risk = .w, .host = .www, .path = "p_blog", .need = &.{}, .hint = "open the Better Stack community guides", .steps = &.{ g(), ek("blog_head") } },
.{ .name = "contact-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_cont", .need = &.{}, .hint = "open the public contact page (you write the message yourself)", .steps = &.{ g(), ek("cont_head") } },
.{ .name = "support-open", .kind = .help, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "open the Support page in the dashboard (you write any ticket yourself)", .steps = &.{ g(), cn("navi_supp"), ek("supp_head") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any dashboard page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
