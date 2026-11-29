// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, access, money, settings, help
// Flo: one row per Azure DevOps action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cf = t.cf; const cml = t.cml; const ty = t.ty; const cka = t.cka; const ex = t.ex; const ek = t.ek; const tg = t.tg; const en = t.en;
pub const ROWS = [_]Job{
.{ .name = "login", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "OPTIONAL: fill the login form from your saved login; prefer ad-azur-webs login by hand (2FA stays yours)", .steps = &.{ g(), ty("user_boxz", .user), ty("pass_boxz", .pass), cm("logi_subm"), ek("cons_home") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_logo", .auth = true, .need = &.{}, .hint = "sign out of Azure DevOps", .steps = &.{ g(), cm("logo_butt"), ek("logi_page") } },
.{ .name = "reset-pass", .kind = .acct, .risk = .w, .host = .www, .path = "p_rese", .auth = true, .need = &.{}, .hint = "send the password reset email to your saved login", .steps = &.{ g(), ty("rese_emai", .user), cm("rese_subm"), ek("rese_sent") } },
.{ .name = "profile-view", .kind = .acct, .risk = .w, .host = .app, .path = "p_prof", .need = &.{}, .hint = "show your public profile settings", .steps = &.{ g(), ek("prof_head") } },
.{ .name = "profile-edit", .kind = .acct, .risk = .w, .host = .app, .path = "p_prof", .need = &.{.title}, .hint = "change display name and bio (--title name, --desc bio)", .steps = &.{ g(), cka("prof_name", .title), ty("prof_name", .title), cka("prof_bioz", .desc), ty("prof_bioz", .desc), cm("prof_save"), ek("prof_done") } },
.{ .name = "email-list", .kind = .acct, .risk = .w, .host = .app, .path = "p_emai", .need = &.{}, .hint = "list your email addresses", .steps = &.{ g(), ek("emai_head") } },
.{ .name = "email-add", .kind = .acct, .risk = .w, .host = .app, .path = "p_emai", .need = &.{.to}, .hint = "add an email address (--to email); Azure DevOps then mails you a link", .steps = &.{ g(), ty("emai_addz", .to), cm("emai_savz"), ek("emai_done") } },
.{ .name = "username-change", .kind = .acct, .risk = .x, .host = .app, .path = "p_acct", .once = true, .need = &.{.opt}, .hint = "change your username (--opt new name); old profile links break", .steps = &.{ g(), c("user_chng"), cf("user_ackn"), ty("user_newz", .opt), cm("user_save"), ek("user_done") } },
.{ .name = "account-delete", .kind = .acct, .risk = .x, .host = .app, .path = "p_acct", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the delete-account dialog; you type the name and click the last button", .steps = &.{ g(), c("acct_dele"), ek("acct_dial") } },
.{ .name = "org-list", .kind = .acct, .risk = .w, .host = .app, .path = "p_orgs", .need = &.{}, .hint = "list your organizations", .steps = &.{ g(), ek("orgs_head") } },
.{ .name = "org-create", .kind = .acct, .risk = .x, .host = .app, .path = "p_neor", .need = &.{ .title, .to }, .hint = "create a free organization (--title name, --to contact email)", .steps = &.{ g(), ty("orgz_name", .title), ty("orgz_emai", .to), cm("orgz_next"), ek("orgz_done") } },
.{ .name = "pass-change", .kind = .sett, .risk = .x, .host = .app, .path = "p_secu", .need = &.{.opt}, .hint = "change the password (--opt new password)", .steps = &.{ g(), ty("pass_curr", .pass), ty("pass_newz", .opt), ty("pass_conf", .opt), cm("pass_save"), ek("save_done") } },
.{ .name = "twofa-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_secu", .need = &.{}, .hint = "show the two-factor settings", .steps = &.{ g(), ek("twof_head") } },
.{ .name = "twofa-open", .kind = .sett, .risk = .x, .host = .app, .path = "p_secu", .hand = true, .need = &.{}, .hint = "HAND: opens two-factor setup; you scan the code and enter it", .steps = &.{ g(), c("twof_enab"), ek("twof_dial") } },
.{ .name = "notif-settings", .kind = .sett, .risk = .w, .host = .app, .path = "p_noti", .need = &.{}, .hint = "show the notification settings", .steps = &.{ g(), ek("nset_head") } },
.{ .name = "notif-watch-off", .kind = .sett, .risk = .w, .host = .app, .path = "p_noti", .need = &.{}, .hint = "stop auto-watching repositories you can push to", .steps = &.{ g(), tg("nset_watc", "off") } },
.{ .name = "appearance-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_appe", .need = &.{}, .hint = "show the appearance settings", .steps = &.{ g(), ek("appe_head") } },
.{ .name = "theme-set", .kind = .sett, .risk = .w, .host = .app, .path = "p_appe", .need = &.{.opt}, .hint = "pick a theme (--opt exact theme name, e.g. Dark default)", .steps = &.{ g(), cml(.opt), ek("them_done") } },
.{ .name = "session-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_sess", .need = &.{}, .hint = "list the devices signed in", .steps = &.{ g(), ek("sess_head") } },
.{ .name = "session-revoke", .kind = .acce, .risk = .x, .host = .app, .path = "p_sess", .need = &.{}, .hint = "sign out the first other device in the list", .steps = &.{ g(), cm("sess_revo"), ek("sess_done") } },
.{ .name = "key-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_keys", .need = &.{}, .hint = "list your SSH keys", .steps = &.{ g(), ek("keys_head") } },
.{ .name = "key-add", .kind = .acce, .risk = .w, .host = .app, .path = "p_keys", .need = &.{ .title, .text }, .hint = "add an SSH key (--title name, --text public key line)", .steps = &.{ g(), c("keys_addz"), ty("keys_titl", .title), ty("keys_body", .text), cm("keys_save"), ek("keys_done") } },
.{ .name = "key-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_keys", .need = &.{}, .hint = "delete the first SSH key in the list", .steps = &.{ g(), c("keys_dele"), cf("dele_conf"), ek("dele_done") } },
.{ .name = "token-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_toks", .need = &.{}, .hint = "list your access tokens (names only)", .steps = &.{ g(), ek("toks_head") } },
.{ .name = "token-create", .kind = .acce, .risk = .x, .host = .app, .path = "p_toks", .need = &.{.title}, .hint = "make an access token (--title name); you copy the value yourself, the app never reads or logs it", .steps = &.{ g(), c("toks_newz"), ty("toks_name", .title), cm("toks_genz"), ek("toks_done") } },
.{ .name = "token-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_toks", .need = &.{}, .hint = "delete the first access token in the list", .steps = &.{ g(), c("toks_dele"), cf("dele_conf"), ek("dele_done") } },
.{ .name = "app-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_apps", .need = &.{}, .hint = "list apps that can use your account", .steps = &.{ g(), ek("apps_head") } },
.{ .name = "app-revoke", .kind = .acce, .risk = .x, .host = .app, .path = "p_apps", .need = &.{}, .hint = "revoke the first app in the list", .steps = &.{ g(), c("apps_revo"), cf("apps_conf"), ek("apps_done") } },
.{ .name = "bill-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_bill", .need = &.{}, .hint = "show billing and usage", .steps = &.{ g(), ek("bill_head") } },
.{ .name = "plan-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_plan", .need = &.{}, .hint = "show your plan", .steps = &.{ g(), ek("plan_head") } },
.{ .name = "plan-upgrade", .kind = .mone, .risk = .x, .host = .app, .path = "p_plan", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the upgrade page; you enter the card and click pay", .steps = &.{ g(), c("plan_upgr"), ek("plan_dial") } },
.{ .name = "payment-open", .kind = .mone, .risk = .x, .host = .app, .path = "p_pays", .hand = true, .need = &.{}, .hint = "HAND: opens the card form; you type the card", .steps = &.{ g(), c("paym_edit"), ek("paym_dial") } },
.{ .name = "invoice-list", .kind = .mone, .risk = .w, .host = .app, .path = "p_hist", .need = &.{}, .hint = "list your payment history", .steps = &.{ g(), ek("hist_head") } },
.{ .name = "data-export", .kind = .data, .risk = .w, .host = .app, .path = "p_acct", .need = &.{}, .hint = "start an export of your account data", .steps = &.{ g(), cm("expo_butt"), ek("expo_done") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the Azure DevOps docs", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{.text}, .hint = "search the docs (--text words)", .steps = &.{ g(), ty("docs_srch", .text), en(), ex(.text) } },
.{ .name = "support-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_supp", .need = &.{ .title, .text }, .hint = "send a support request (--title subject, --text details)", .steps = &.{ g(), ty("supp_subj", .title), ty("supp_body", .text), cm("supp_send"), ek("supp_done") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any Azure DevOps page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
