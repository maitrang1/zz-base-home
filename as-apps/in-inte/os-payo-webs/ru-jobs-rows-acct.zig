// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: account, organizations, members, billing, settings, help
// Flo: one row per dashboard action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cn = t.cn; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "login", .kind = .acct, .risk = .w, .host = .app, .path = "p_logi", .auth = true, .need = &.{}, .hint = "open the sign-in page only; you type the password and finish every code yourself (prefer: os-payo-webs login)", .steps = &.{ g(), ek("logi_page") } },
.{ .name = "logout", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .auth = true, .need = &.{}, .hint = "sign out of the dashboard", .steps = &.{ g(), c("user_menu"), cm("logo_butt"), ek("logi_page") } },
.{ .name = "profile-view", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show your personal account page", .steps = &.{ g(), c("user_menu"), c("prof_butt"), ek("prof_head") } },
.{ .name = "dash-view", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the overview: revenue and paid orders", .steps = &.{ g(), cn("navi_dash"), ek("dash_head") } },
.{ .name = "org-list", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list the organizations you belong to", .steps = &.{ g(), c("orgz_menu"), ek("orgz_head") } },
.{ .name = "org-switch", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "switch to another organization (--title organization name)", .steps = &.{ g(), c("orgz_menu"), cl(.title), ek("orgz_done") } },
.{ .name = "org-create", .kind = .acct, .risk = .x, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "add one more organization (--title name, up to 5); one per need, never in bulk", .steps = &.{ g(), c("orgz_menu"), c("orgz_newz"), ty("orgz_name", .title), cm("orgz_make"), ek("orgz_made") } },
.{ .name = "org-verify-view", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show whether the organization is verified", .steps = &.{ g(), cn("navi_sett"), ek("veri_head") } },
.{ .name = "org-verify-open", .kind = .acct, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the organization verification (tax code or ID, then a small bank transfer); you enter every number and transfer yourself", .steps = &.{ g(), cn("navi_sett"), c("veri_butt"), ek("veri_dial") } },
.{ .name = "member-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list the people in your organization", .steps = &.{ g(), cn("navi_memb"), ek("memb_invi") } },
.{ .name = "member-invite", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .need = &.{ .to, .opt }, .hint = "invite a person by email (--to email, --opt role name as shown in the box)", .steps = &.{ g(), cn("navi_memb"), c("memb_invi"), ty("memb_mail", .to), sl("memb_role", .opt), cm("memb_send"), ek("memb_done") } },
.{ .name = "member-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .need = &.{.to}, .hint = "remove a person from the organization (--to email)", .steps = &.{ g(), cn("navi_memb"), cl(.to), c("memb_dele"), cm("dele_conf"), ek("dele_done") } },
.{ .name = "billing-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the plan and billing page: plan, credit, invoices", .steps = &.{ g(), cn("navi_bill"), ek("bill_head") } },
.{ .name = "plan-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show your current plan and its fees", .steps = &.{ g(), cn("navi_bill"), ek("plan_head") } },
.{ .name = "usage-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show this month usage: paid orders and fees", .steps = &.{ g(), cn("navi_usag"), ek("usag_head") } },
.{ .name = "invoice-list", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list invoices and payment history", .steps = &.{ g(), cn("navi_bill"), ek("invo_head") } },
.{ .name = "invoice-get", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "download the latest invoice", .steps = &.{ g(), cn("navi_bill"), cm("invo_down") } },
.{ .name = "credit-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the prepaid credit left on the plan", .steps = &.{ g(), cn("navi_bill"), ek("cred_head") } },
.{ .name = "credit-topup", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the top-up box for plan credit; you pick the amount and pay by bank QR yourself", .steps = &.{ g(), cn("navi_bill"), c("topu_butt"), ek("topu_dial") } },
.{ .name = "plan-upgrade", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the plan picker; you choose, pay and click the last button", .steps = &.{ g(), cn("navi_bill"), c("upgr_butt"), ek("upgr_dial") } },
.{ .name = "payment-open", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the payment method box; you type the details", .steps = &.{ g(), cn("navi_bill"), c("paym_edit"), ek("paym_dial") } },
.{ .name = "bill-pay", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the pay-now dialog; you click the last pay button", .steps = &.{ g(), cn("navi_bill"), c("payz_nowz"), ek("payz_dial") } },
.{ .name = "org-settings", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the organization settings", .steps = &.{ g(), cn("navi_sett"), ek("sett_head") } },
.{ .name = "org-rename", .kind = .acct, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "change the organization display name (--title new name); you can change it back", .steps = &.{ g(), cn("navi_sett"), ty("name_boxz", .title), cm("name_save"), ek("name_done") } },
.{ .name = "org-drop", .kind = .sett, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the delete-organization dialog; you click the last delete button", .steps = &.{ g(), cn("navi_sett"), c("orgz_dele"), ek("dele_dial") } },
.{ .name = "notify-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the notification page: alerts for paid orders", .steps = &.{ g(), cn("navi_noti"), ek("noti_head") } },
.{ .name = "docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_docs", .need = &.{}, .hint = "open the payOS docs", .steps = &.{ g(), ek("docs_head") } },
.{ .name = "docs-search", .kind = .help, .risk = .w, .host = .docs, .path = "p_dsrc", .need = &.{.text}, .hint = "search the payOS docs (--text words)", .steps = &.{ g(), ek("dsrc_head") } },
.{ .name = "api-docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_apid", .need = &.{}, .hint = "open the payOS API reference (read only; this app never calls the API)", .steps = &.{ g(), ek("apid_head") } },
.{ .name = "sandbox-docs-open", .kind = .help, .risk = .w, .host = .docs, .path = "p_sand", .need = &.{}, .hint = "open the payOS test environment guide", .steps = &.{ g(), ek("sand_head") } },
.{ .name = "pricing-open", .kind = .help, .risk = .w, .host = .www, .path = "p_pric", .need = &.{}, .hint = "open the public pricing page (plan fees)", .steps = &.{ g(), ek("pric_head") } },
.{ .name = "blog-open", .kind = .help, .risk = .w, .host = .www, .path = "p_blog", .need = &.{}, .hint = "open the payOS blog and release news", .steps = &.{ g(), ek("blog_head") } },
.{ .name = "contact-open", .kind = .help, .risk = .w, .host = .supp, .path = "p_cont", .need = &.{}, .hint = "open the public contact page (you write the message yourself)", .steps = &.{ g(), ek("cont_head") } },
.{ .name = "support-open", .kind = .help, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "open the Support page in the dashboard (you write any ticket yourself)", .steps = &.{ g(), cn("navi_supp"), ek("supp_head") } },
.{ .name = "page-open", .kind = .help, .risk = .w, .host = .app, .path = "", .need = &.{.url}, .hint = "open any dashboard page by path or URL (--url)", .steps = &.{g()} },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
