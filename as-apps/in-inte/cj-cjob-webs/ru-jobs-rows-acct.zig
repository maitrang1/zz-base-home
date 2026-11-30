// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, API keys, settings, money, help
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cf = t.cf; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl; const tg = t.tg;
pub const ROWS = [_]Job{
.{ .name = "signup", .kind = .acct, .risk = .w, .host = .app, .path = "p_regi", .auth = true, .once = true, .need = &.{}, .hint = "OPTIONAL: open the sign-up page; terms and the email check stay yours", .steps = &.{ g(), cm("regi_star"), ek("regi_next") } },
.{ .name = "login", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "OPTIONAL: fill email and password from your saved login; prefer cj-cjob-webs login by hand (2-step stays yours)", .steps = &.{ g(), ty("emai_boxz", .user), ty("pass_boxz", .pass), cm("logi_butt"), ek("cons_home") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .auth = true, .need = &.{}, .hint = "sign out of the console", .steps = &.{ g(), c("user_menu"), cm("logo_butt"), ek("logi_page") } },
.{ .name = "reset-pass", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "start the password recovery for your saved login (you finish it by email)", .steps = &.{ g(), ty("emai_boxz", .user), cm("forg_link"), ek("rese_sent") } },
.{ .name = "acct-drop", .kind = .acct, .risk = .x, .host = .app, .path = "p_acct", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the delete-account box; you type your password and click the last button", .steps = &.{ g(), c("acct_dele"), ek("acct_dial") } },
.{ .name = "key-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_keyz", .need = &.{}, .hint = "list your API key names (never the keys)", .steps = &.{ g(), ek("keyz_head") } },
.{ .name = "key-create", .kind = .acce, .risk = .x, .host = .app, .path = "p_keyz", .hand = true, .need = &.{}, .hint = "HAND: opens the new API key box; you name it, click create and copy the key yourself", .steps = &.{ g(), c("keyz_newz"), ek("keyz_dial") } },
.{ .name = "key-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_keyz", .hand = true, .need = &.{.title}, .hint = "HAND: opens the revoke dialog of an API key (--title key name); you click the last button", .steps = &.{ g(), cl(.title), c("keyz_dele"), ek("dele_dial") } },
.{ .name = "prefs-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_pref", .need = &.{}, .hint = "show your console settings", .steps = &.{ g(), ek("pref_head") } },
.{ .name = "acct-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_acct", .need = &.{}, .hint = "show your account page", .steps = &.{ g(), ek("acct_head") } },
.{ .name = "noti-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_noti", .need = &.{}, .hint = "show the notification settings (failure, recovery, expiry)", .steps = &.{ g(), ek("noti_head") } },
.{ .name = "noti-fail-on", .kind = .sett, .risk = .w, .host = .app, .path = "p_noti", .need = &.{}, .hint = "turn on the email when a cron job fails or recovers", .steps = &.{ g(), tg("noti_fail", "on"), cm("noti_save"), ek("noti_done") } },
.{ .name = "noti-fail-off", .kind = .sett, .risk = .w, .host = .app, .path = "p_noti", .need = &.{}, .hint = "turn off the email when a cron job fails or recovers", .steps = &.{ g(), tg("noti_fail", "off"), cm("noti_save"), ek("noti_done") } },
.{ .name = "tz-set", .kind = .sett, .risk = .w, .host = .app, .path = "p_pref", .need = &.{.opt}, .hint = "set your time zone, which all schedules use (--opt zone name)", .steps = &.{ g(), sl("pref_tzon", .opt), cm("pref_save"), ek("pref_done") } },
.{ .name = "sustain-open", .kind = .mone, .risk = .x, .host = .supp, .path = "p_memb", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the sustaining-member page (optional donation, higher API limit); you pay by hand", .steps = &.{ g(), c("mmbr_butt"), ek("mmbr_dial") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the cron-job.org docs", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .docs, .path = "p_dsrc", .need = &.{.text}, .hint = "search the docs (--text words)", .steps = &.{ g(), ek("dsrc_head") } },
.{ .name = "api-docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_apid", .need = &.{}, .hint = "open the REST API docs (read only; this app never calls the API)", .steps = &.{ g(), ek("apid_head") } },
.{ .name = "faq-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_faq", .need = &.{}, .hint = "open the FAQ (limits, IP list, support)", .steps = &.{ g(), ek("faqz_head") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any console page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
