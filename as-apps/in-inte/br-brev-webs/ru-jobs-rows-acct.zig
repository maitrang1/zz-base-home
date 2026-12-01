// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, API keys, team, settings, plan, help
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl; const tg = t.tg;
pub const ROWS = [_]Job{
.{ .name = "signup", .kind = .acct, .risk = .w, .host = .app, .path = "p_regi", .auth = true, .once = true, .need = &.{}, .hint = "OPTIONAL: open the sign-up page; terms and the email check stay yours", .steps = &.{ g(), cm("regi_star"), ek("regi_next") } },
.{ .name = "login", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "OPTIONAL: fill email and password from your saved login; prefer br-brev-webs login by hand (2-step stays yours)", .steps = &.{ g(), ty("emai_boxz", .user), ty("pass_boxz", .pass), cm("logi_butt"), ek("cons_home") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .auth = true, .need = &.{}, .hint = "sign out of Brevo", .steps = &.{ g(), c("user_menu"), cm("logo_butt"), ek("logi_page") } },
.{ .name = "reset-pass", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "start the password recovery for your saved login (you finish it by email)", .steps = &.{ g(), ty("emai_boxz", .user), cm("forg_link"), ek("rese_sent") } },
.{ .name = "acct-drop", .kind = .acct, .risk = .x, .host = .app, .path = "p_acct", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the close-account box; you confirm and click the last button", .steps = &.{ g(), c("acct_dele"), ek("acct_dial") } },
.{ .name = "key-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_keyz", .need = &.{}, .hint = "list your API key names (never the keys)", .steps = &.{ g(), ek("keyz_head") } },
.{ .name = "key-create", .kind = .acce, .risk = .x, .host = .app, .path = "p_keyz", .hand = true, .need = &.{}, .hint = "HAND: opens the new API key box; you name it, click create and copy the key yourself", .steps = &.{ g(), c("keyz_newz"), ek("keyz_dial") } },
.{ .name = "key-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_keyz", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of an API key (--title key name); you click the last button", .steps = &.{ g(), cl(.title), c("keyz_dele"), ek("dele_dial") } },
.{ .name = "smtp-view", .kind = .acce, .risk = .w, .host = .app, .path = "p_smtp", .need = &.{}, .hint = "open the SMTP page (server, port; the app never reads the SMTP key)", .steps = &.{ g(), ek("smtp_head") } },
.{ .name = "hook-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_hook", .need = &.{}, .hint = "list your webhooks", .steps = &.{ g(), ek("hook_head") } },
.{ .name = "hook-add", .kind = .acce, .risk = .x, .host = .app, .path = "p_hook", .need = &.{.url}, .hint = "add a webhook that Brevo calls with events (--url address you own)", .steps = &.{ g(), c("hook_newz"), ty("hook_urlz", .url), cm("hook_save"), ek("hook_done") } },
.{ .name = "hook-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_hook", .hand = true, .need = &.{.url}, .hint = "HAND: opens the delete dialog of a webhook (--url its address); you click the last button", .steps = &.{ g(), cl(.url), c("hook_dele"), ek("dele_dial") } },
.{ .name = "aips-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_aips", .need = &.{}, .hint = "list the authorized IP addresses of your API", .steps = &.{ g(), ek("aips_head") } },
.{ .name = "prefs-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_pref", .need = &.{}, .hint = "show your profile and preferences", .steps = &.{ g(), ek("pref_head") } },
.{ .name = "acct-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_acct", .need = &.{}, .hint = "show your account and company page", .steps = &.{ g(), ek("acct_head") } },
.{ .name = "tz-set", .kind = .sett, .risk = .w, .host = .app, .path = "p_pref", .need = &.{.opt}, .hint = "set your time zone, which schedules and reports use (--opt zone name)", .steps = &.{ g(), sl("pref_tzon", .opt), cm("pref_save"), ek("pref_done") } },
.{ .name = "team-list", .kind = .sett, .risk = .w, .host = .app, .path = "p_team", .need = &.{}, .hint = "list the users of your account", .steps = &.{ g(), ek("team_head") } },
.{ .name = "team-invite", .kind = .sett, .risk = .x, .host = .app, .path = "p_team", .need = &.{.to}, .hint = "invite a user by email; Brevo mails them (--to email of someone you know)", .steps = &.{ g(), c("team_newz"), ty("team_emai", .to), cm("team_save"), ek("team_done") } },
.{ .name = "team-drop", .kind = .sett, .risk = .x, .host = .app, .path = "p_team", .hand = true, .need = &.{.to}, .hint = "HAND: opens the remove dialog of a user (--to email); you click the last button", .steps = &.{ g(), cl(.to), c("team_dele"), ek("dele_dial") } },
.{ .name = "noti-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_noti", .need = &.{}, .hint = "show the notification settings", .steps = &.{ g(), ek("noti_head") } },
.{ .name = "noti-camp-on", .kind = .sett, .risk = .w, .host = .app, .path = "p_noti", .need = &.{}, .hint = "turn on the email when a campaign is sent", .steps = &.{ g(), tg("noti_camp", "on"), cm("noti_save"), ek("noti_done") } },
.{ .name = "noti-camp-off", .kind = .sett, .risk = .w, .host = .app, .path = "p_noti", .need = &.{}, .hint = "turn off the email when a campaign is sent", .steps = &.{ g(), tg("noti_camp", "off"), cm("noti_save"), ek("noti_done") } },
.{ .name = "secu-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_secu", .need = &.{}, .hint = "show the security page (2-step setup stays yours)", .steps = &.{ g(), ek("secu_head") } },
.{ .name = "logs-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_logz", .need = &.{}, .hint = "show the account activity log", .steps = &.{ g(), ek("logz_head") } },
.{ .name = "plan-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_plan", .need = &.{}, .hint = "show your plan, sending limit and credits", .steps = &.{ g(), ek("plan_head") } },
.{ .name = "bill-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_bill", .need = &.{}, .hint = "show the billing page (no card data is read)", .steps = &.{ g(), ek("bill_head") } },
.{ .name = "invo-list", .kind = .mone, .risk = .w, .host = .app, .path = "p_invo", .need = &.{}, .hint = "list your invoices", .steps = &.{ g(), ek("invo_head") } },
.{ .name = "plan-upgrade", .kind = .mone, .risk = .x, .host = .app, .path = "p_plan", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the plan choice; you pick, enter the card and pay by hand", .steps = &.{ g(), c("plan_upgr"), ek("plan_dial") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the Brevo developer docs", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .docs, .path = "p_dsrc", .need = &.{.text}, .hint = "search the developer docs (--text words)", .steps = &.{ g(), ek("dsrc_head") } },
.{ .name = "api-docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_apid", .need = &.{}, .hint = "open the API reference (read only; this app never calls the API)", .steps = &.{ g(), ek("apid_head") } },
.{ .name = "help-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_help", .need = &.{}, .hint = "open the Brevo help center", .steps = &.{ g(), ek("help_head") } },
.{ .name = "help-search", .kind = .help, .risk = .w, .host = .supp, .path = "p_hsrc", .need = &.{.text}, .hint = "search the help center (--text words)", .steps = &.{ g(), ek("hsrc_head") } },
.{ .name = "limits-view", .kind = .help, .risk = .w, .host = .supp, .path = "p_lims", .need = &.{}, .hint = "open the article about the Free plan limits (300 emails a day)", .steps = &.{ g(), ek("lims_head") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any Brevo page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
