// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: API keys, senders, domains, webhooks, users
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "key-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_keyz", .need = &.{}, .hint = "list your API key names (never the keys)", .steps = &.{ g(), ek("keyz_head") } },
.{ .name = "key-create", .kind = .acce, .risk = .x, .host = .app, .path = "p_keyz", .hand = true, .need = &.{}, .hint = "HAND: opens the new API key box; you create it and copy the secret yourself", .steps = &.{ g(), c("keyz_newz"), ek("keyz_dial") } },
.{ .name = "key-reset", .kind = .acce, .risk = .x, .host = .app, .path = "p_keyz", .hand = true, .need = &.{.title}, .hint = "HAND: opens the reset-secret dialog of an API key (--title key name); you click the last button", .steps = &.{ g(), cl(.title), c("keyz_rest"), ek("dele_dial") } },
.{ .name = "sender-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_send", .need = &.{}, .hint = "list your sender addresses and whether they are validated", .steps = &.{ g(), ek("send_head") } },
.{ .name = "sender-add", .kind = .acce, .risk = .x, .host = .app, .path = "p_send", .need = &.{.to}, .hint = "add a sender address you own (--to email); Mailjet emails it a validation link you click", .steps = &.{ g(), c("send_newz"), ty("send_mail", .to), cm("send_save"), ek("send_done") } },
.{ .name = "sender-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_send", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a sender address (--title address); you click the last button", .steps = &.{ g(), cl(.title), c("send_dele"), ek("dele_dial") } },
.{ .name = "domain-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_doms", .need = &.{}, .hint = "list your sender domains and their DNS status", .steps = &.{ g(), ek("doms_head") } },
.{ .name = "domain-add", .kind = .acce, .risk = .x, .host = .app, .path = "p_doms", .need = &.{.title}, .hint = "add a domain you own (--title domain); you set the DNS records at your host", .steps = &.{ g(), c("doms_newz"), ty("doms_name", .title), cm("doms_save"), ek("doms_done") } },
.{ .name = "domain-check", .kind = .acce, .risk = .w, .host = .app, .path = "p_doms", .need = &.{.title}, .hint = "re-check the DNS records of a domain (--title domain)", .steps = &.{ g(), cl(.title), cm("doms_chek"), ek("doms_chdn") } },
.{ .name = "domain-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_doms", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a domain (--title); you click the last button", .steps = &.{ g(), cl(.title), c("doms_dele"), ek("dele_dial") } },
.{ .name = "hook-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_hook", .need = &.{}, .hint = "list your event notification (webhook) endpoints", .steps = &.{ g(), ek("hook_head") } },
.{ .name = "hook-add", .kind = .acce, .risk = .x, .host = .app, .path = "p_hook", .need = &.{ .url, .opt }, .hint = "add a webhook endpoint you own (--url address, --opt event: Sent, Open, Click, Bounce, Spam, Unsub)", .steps = &.{ g(), c("hook_newz"), ty("hook_urlz", .url), sl("hook_evnt", .opt), cm("hook_save"), ek("hook_done") } },
.{ .name = "hook-drop", .kind = .acce, .risk = .x, .host = .app, .path = "p_hook", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a webhook endpoint (--title); you click the last button", .steps = &.{ g(), cl(.title), c("hook_dele"), ek("dele_dial") } },
.{ .name = "user-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_user", .need = &.{}, .hint = "list the people who can use your account", .steps = &.{ g(), ek("user_head") } },
.{ .name = "user-invite", .kind = .acce, .risk = .x, .host = .app, .path = "p_user", .need = &.{.to}, .hint = "invite a person to your account (--to email); they get an email", .steps = &.{ g(), c("user_newz"), ty("user_mail", .to), cm("user_save"), ek("user_done") } },
.{ .name = "sub-list", .kind = .acce, .risk = .w, .host = .app, .path = "p_subs", .need = &.{}, .hint = "list your subaccounts", .steps = &.{ g(), ek("subs_head") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
