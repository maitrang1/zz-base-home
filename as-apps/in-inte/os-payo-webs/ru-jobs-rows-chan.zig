// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: payment channels, webhook, API keys (hand), bank accounts
// Flo: one row per dashboard action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cn = t.cn; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "channel-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list your payment channels: name, bank, status", .steps = &.{ g(), cn("navi_chan"), ek("chan_newz") } },
.{ .name = "channel-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "open one payment channel (--title channel name); never reads a key", .steps = &.{ g(), cn("navi_chan"), cl(.title), ek("chan_dtal") } },
.{ .name = "channel-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "create a payment channel (--title name, optional --opt bank name); the bank link itself is yours", .steps = &.{ g(), cn("navi_chan"), c("chan_newz"), ty("chan_name", .title), sl("chan_bank", .opt), cm("chan_make"), ek("chan_done") } },
.{ .name = "channel-bank-view", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "show the bank account a channel is linked to (--title channel)", .steps = &.{ g(), cn("navi_chan"), cl(.title), c("cbnk_tabz"), ek("cbnk_head") } },
.{ .name = "channel-hook-view", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "show the webhook address of a channel (--title channel)", .steps = &.{ g(), cn("navi_chan"), cl(.title), c("hook_tabz"), ek("hook_head") } },
.{ .name = "channel-hook-set", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{ .title, .url }, .hint = "set the webhook address of a channel (--title channel, --url https address); payOS sends a sample to check it; a wrong address stops order alerts", .steps = &.{ g(), cn("navi_chan"), cl(.title), c("hook_tabz"), ty("hook_boxz", .url), cm("hook_save"), ek("hook_done") } },
.{ .name = "channel-hook-test", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "send a sample webhook to your own address (--title channel)", .steps = &.{ g(), cn("navi_chan"), cl(.title), c("hook_tabz"), cm("hook_test"), ek("hook_sent") } },
.{ .name = "channel-key-open", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the key tab of a channel (--title); Client ID, API Key and Checksum Key show there; you read and copy them yourself", .steps = &.{ g(), cn("navi_chan"), cl(.title), c("keyz_tabz"), ek("keyz_dial") } },
.{ .name = "channel-key-reset", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the make-new-keys dialog of a channel (--title); old keys stop at once; you click the last button", .steps = &.{ g(), cn("navi_chan"), cl(.title), c("keyz_rese"), ek("dele_dial") } },
.{ .name = "channel-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a channel (--title); you click the last delete button", .steps = &.{ g(), cn("navi_chan"), cl(.title), c("chan_dele"), ek("dele_dial") } },
.{ .name = "bank-list", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list the bank accounts linked to the organization (account numbers are never stored)", .steps = &.{ g(), cn("navi_bank"), ek("bank_head") } },
.{ .name = "bank-view", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "open one linked bank account (--title bank name)", .steps = &.{ g(), cn("navi_bank"), cl(.title), ek("bank_dtal") } },
.{ .name = "bank-link-open", .kind = .data, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the link-bank-account box; the bank sign-in and OTP are yours", .steps = &.{ g(), cn("navi_bank"), c("bank_link"), ek("bank_dial") } },
.{ .name = "bank-unlink", .kind = .data, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the unlink dialog of a bank account (--title); channels using it stop; you click the last button", .steps = &.{ g(), cn("navi_bank"), cl(.title), c("bank_unli"), ek("dele_dial") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
