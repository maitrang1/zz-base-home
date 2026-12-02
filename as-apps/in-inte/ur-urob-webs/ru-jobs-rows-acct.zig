// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, team, API keys, money, settings, help
// Flo: one row per dashboard action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cn = t.cn; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "login", .kind = .acct, .risk = .w, .host = .app, .path = "p_logi", .auth = true, .need = &.{}, .hint = "open the sign-in page only; you sign in with email, Google or Apple and finish every code yourself (prefer: ur-urob-webs login)", .steps = &.{ g(), ek("logi_page") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .auth = true, .need = &.{}, .hint = "sign out of the dashboard", .steps = &.{ g(), c("user_menu"), cm("logo_butt"), ek("logi_page") } },
.{ .name = "profile-view", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show your personal profile and settings page", .steps = &.{ g(), c("user_menu"), c("prof_butt"), ek("prof_head") } },
.{ .name = "setting-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show your settings: name, time zone, date format", .steps = &.{ g(), cn("navi_sett"), ek("sett_head") } },
.{ .name = "profile-rename", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "change your display name (--title new name); you can change it back", .steps = &.{ g(), cn("navi_sett"), ty("name_boxz", .title), cm("sett_save"), ek("sett_done") } },
.{ .name = "timezone-set", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{.opt}, .hint = "set the time zone for alerts and reports (--opt zone name, for example Europe/London)", .steps = &.{ g(), cn("navi_sett"), sl("zone_boxz", .opt), cm("sett_save"), ek("sett_done") } },
.{ .name = "account-drop", .kind = .sett, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the delete-account dialog; you click the last delete button", .steps = &.{ g(), cn("navi_sett"), c("acct_dele"), ek("dele_dial") } },
.{ .name = "team-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list the people on your team (paid plans)", .steps = &.{ g(), cn("navi_team"), ek("team_head") } },
.{ .name = "team-invite", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .need = &.{ .to, .opt }, .hint = "invite a person by email (--to email, --opt role: Admin, Write, Read)", .steps = &.{ g(), cn("navi_team"), c("team_invi"), ty("team_mail", .to), sl("team_role", .opt), cm("team_send"), ek("team_done") } },
.{ .name = "team-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .need = &.{.to}, .hint = "remove a person from the team (--to email)", .steps = &.{ g(), cn("navi_team"), cl(.to), c("team_dele"), cm("dele_conf"), ek("dele_done") } },
.{ .name = "apikey-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list your API key names (never the keys)", .steps = &.{ g(), cn("navi_inte"), c("apis_butt"), ek("apis_newz") } },
.{ .name = "apikey-create", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the new API key box; you name it, click create and copy the key yourself (it shows once)", .steps = &.{ g(), cn("navi_inte"), c("apis_butt"), c("apis_newz"), ek("apis_dial") } },
.{ .name = "apikey-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the revoke dialog of an API key (--title key name); you click the last button", .steps = &.{ g(), cn("navi_inte"), c("apis_butt"), cl(.title), c("apis_dele"), ek("dele_dial") } },
.{ .name = "billing-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the subscription page: plan, monitor limits, invoices", .steps = &.{ g(), cn("navi_bill"), ek("bill_head") } },
.{ .name = "plan-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show your current plan and what it includes", .steps = &.{ g(), cn("navi_bill"), ek("plan_head") } },
.{ .name = "usage-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show how many monitors you use out of your plan limit", .steps = &.{ g(), cn("navi_bill"), ek("usag_head") } },
.{ .name = "invoice-list", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list invoices and payment history", .steps = &.{ g(), cn("navi_bill"), ek("invo_head") } },
.{ .name = "invoice-get", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "download the latest invoice", .steps = &.{ g(), cn("navi_bill"), cm("invo_down") } },
.{ .name = "plan-upgrade", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the plan picker past Free; you choose, add the card and click the last button", .steps = &.{ g(), cn("navi_bill"), c("upgr_butt"), ek("upgr_dial") } },
.{ .name = "payment-open", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the card form; you type the card", .steps = &.{ g(), cn("navi_bill"), c("paym_edit"), ek("paym_dial") } },
.{ .name = "bill-pay", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the pay-now dialog; you click the last pay button", .steps = &.{ g(), cn("navi_bill"), c("payz_nowz"), ek("payz_dial") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the UptimeRobot help center", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .docs, .path = "p_dsrc", .need = &.{.text}, .hint = "search the help center (--text words)", .steps = &.{ g(), ek("dsrc_head") } },
.{ .name = "pricing-open", .kind = .help, .risk = .w, .host = .www, .path = "p_pric", .need = &.{}, .hint = "open the public pricing page (plan limits)", .steps = &.{ g(), ek("pric_head") } },
.{ .name = "blog-open", .kind = .help, .risk = .w, .host = .www, .path = "p_blog", .need = &.{}, .hint = "open the UptimeRobot blog and release news", .steps = &.{ g(), ek("blog_head") } },
.{ .name = "contact-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_cont", .need = &.{}, .hint = "open the public contact page (you write the message yourself)", .steps = &.{ g(), ek("cont_head") } },
.{ .name = "support-open", .kind = .help, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "open the Support page in the dashboard (you write any ticket yourself)", .steps = &.{ g(), cn("navi_supp"), ek("supp_head") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any dashboard page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
