// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, organization, access, money, help
// Flo: one row per Azure DevOps action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cf = t.cf; const ty = t.ty; const cka = t.cka; const ex = t.ex; const ek = t.ek; const sl = t.sl; const tg = t.tg; const en = t.en;
pub const ROWS = [_]Job{
.{ .name = "login", .kind = .acct, .risk = .w, .host = .www, .path = "p_logi", .auth = true, .need = &.{}, .hint = "OPTIONAL: fill the Microsoft sign-in from your saved login; prefer ad-azur-webs login by hand (2FA and passkeys stay yours)", .steps = &.{ g(), ty("user_boxz", .user), cm("logi_next"), ty("pass_boxz", .pass), cm("logi_subm"), cm("logi_stay"), ek("cons_home") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_logo", .auth = true, .need = &.{}, .hint = "sign out of Azure DevOps", .steps = &.{ g(), cm("logo_butt"), ek("logi_page") } },
.{ .name = "profile-view", .kind = .acct, .risk = .w, .host = .acct, .path = "p_prof", .need = &.{}, .hint = "show your profile page", .steps = &.{ g(), ek("prof_head") } },
.{ .name = "org-list", .kind = .acct, .risk = .w, .host = .acct, .path = "p_orgs", .need = &.{}, .hint = "list your Azure DevOps organizations", .steps = &.{ g(), ek("orgs_head") } },
.{ .name = "org-create", .kind = .acct, .risk = .x, .host = .acct, .path = "p_orgs", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the new-organization form; you pick the name, region and finish the check", .steps = &.{ g(), c("orgs_newz"), ek("orgs_dial") } },
.{ .name = "pref-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_pref", .need = &.{}, .hint = "show your preferences (theme, language, time zone)", .steps = &.{ g(), ek("pref_head") } },
.{ .name = "theme-set", .kind = .sett, .risk = .w, .host = .app, .path = "p_pref", .need = &.{.opt}, .hint = "pick a theme (--opt exact theme name, e.g. Dark)", .steps = &.{ g(), sl("pref_them", .opt), cm("pref_save"), ek("pref_done") } },
.{ .name = "unot-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_unot", .need = &.{}, .hint = "show your personal notification settings", .steps = &.{ g(), ek("unot_head") } },
.{ .name = "unot-mute", .kind = .sett, .risk = .w, .host = .app, .path = "p_unot", .need = &.{}, .hint = "turn your personal email notifications off", .steps = &.{ g(), tg("unot_togz", "off") } },
.{ .name = "org-settings", .kind = .sett, .risk = .w, .host = .app, .path = "p_oset", .need = &.{}, .hint = "show the organization overview settings", .steps = &.{ g(), ek("oset_head") } },
.{ .name = "org-rename", .kind = .sett, .risk = .x, .host = .app, .path = "p_oset", .need = &.{.desc}, .hint = "rename the organization (--desc new name); every link to it changes", .steps = &.{ g(), cka("oset_name", .desc), ty("oset_name", .desc), cm("oset_save"), ek("oset_done") } },
.{ .name = "org-delete", .kind = .sett, .risk = .x, .host = .app, .path = "p_oset", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the delete-organization dialog; you type the name and click the last button", .steps = &.{ g(), c("oset_dele"), ek("oset_dial") } },
.{ .name = "policy-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_plcy", .need = &.{}, .hint = "show the organization policies", .steps = &.{ g(), ek("plcy_head") } },
.{ .name = "audit-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_audt", .need = &.{}, .hint = "show the audit log", .steps = &.{ g(), ek("audt_head") } },
.{ .name = "ext-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_extn", .need = &.{}, .hint = "list installed extensions", .steps = &.{ g(), ek("extn_head") } },
.{ .name = "perm-view", .kind = .acce, .risk = .w, .host = .app, .path = "p_perm", .need = &.{}, .hint = "show the organization permission groups", .steps = &.{ g(), ek("perm_head") } },
.{ .name = "user-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_usrs", .need = &.{}, .hint = "list the people in the organization", .steps = &.{ g(), ek("usrs_head") } },
.{ .name = "user-invite", .kind = .acce, .risk = .x, .host = .app, .path = "p_usrs", .need = &.{.to}, .hint = "add a person to the organization (--to email)", .steps = &.{ g(), c("usrs_addz"), ty("usrs_emai", .to), cm("usrs_send"), ek("usrs_done") } },
.{ .name = "user-remove", .kind = .acce, .risk = .x, .host = .app, .path = "p_usrs", .need = &.{.to}, .hint = "remove a person from the organization (--to email)", .steps = &.{ g(), ty("usrs_srch", .to), c("usrs_menu"), c("usrs_remo"), cf("usrs_conf"), ek("usrs_rdon") } },
.{ .name = "pat-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_pats", .need = &.{}, .hint = "list your personal access tokens (names only)", .steps = &.{ g(), ek("toks_head") } },
.{ .name = "pat-create", .kind = .acce, .risk = .x, .host = .app, .path = "p_pats", .need = &.{.title}, .hint = "make a personal access token (--title name); you copy the value yourself, the app never reads or logs it", .steps = &.{ g(), c("toks_newz"), ty("toks_name", .title), cm("toks_genz"), ek("toks_done") } },
.{ .name = "pat-revoke", .kind = .acce, .risk = .x, .host = .app, .path = "p_pats", .need = &.{}, .hint = "revoke the first personal access token in the list", .steps = &.{ g(), c("toks_dele"), cf("dele_conf"), ek("dele_done") } },
.{ .name = "key-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_keys", .need = &.{}, .hint = "list your SSH public keys", .steps = &.{ g(), ek("keys_head") } },
.{ .name = "key-add", .kind = .acce, .risk = .w, .host = .app, .path = "p_keys", .need = &.{ .title, .text }, .hint = "add an SSH public key (--title name, --text public key line)", .steps = &.{ g(), c("keys_addz"), ty("keys_titl", .title), ty("keys_body", .text), cm("keys_save"), ek("keys_done") } },
.{ .name = "key-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_keys", .need = &.{}, .hint = "delete the first SSH key in the list", .steps = &.{ g(), c("keys_dele"), cf("dele_conf"), ek("dele_done") } },
.{ .name = "auth-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_auth", .need = &.{}, .hint = "list apps and services you authorized", .steps = &.{ g(), ek("auth_head") } },
.{ .name = "auth-revoke", .kind = .acce, .risk = .x, .host = .app, .path = "p_auth", .need = &.{}, .hint = "revoke the first authorization in the list", .steps = &.{ g(), c("auth_revo"), cf("auth_conf"), ek("auth_done") } },
.{ .name = "bill-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_bill", .need = &.{}, .hint = "show billing, users and paid parts", .steps = &.{ g(), ek("bill_head") } },
.{ .name = "para-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_para", .need = &.{}, .hint = "show parallel jobs and free minutes", .steps = &.{ g(), ek("para_head") } },
.{ .name = "plan-buy", .kind = .mone, .risk = .x, .host = .app, .path = "p_bill", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens billing setup; you pick the Azure subscription, enter the card and pay", .steps = &.{ g(), c("bill_setu"), ek("bill_dial") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the Azure DevOps docs", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{.text}, .hint = "search the docs (--text words)", .steps = &.{ g(), ty("docs_srch", .text), en(), ex(.text) } },
.{ .name = "support-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_supp", .need = &.{ .title, .text }, .hint = "report a problem to the developer community (--title subject, --text details)", .steps = &.{ g(), ty("supp_subj", .title), ty("supp_body", .text), cm("supp_send"), ek("supp_done") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any Azure DevOps page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
