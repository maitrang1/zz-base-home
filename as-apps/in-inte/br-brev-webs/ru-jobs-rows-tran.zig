// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: transactional mail, senders, domains, IPs, statistics
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const en = t.en;
pub const ROWS = [_]Job{
.{ .name = "trx-log", .kind = .data, .risk = .w, .host = .app, .path = "p_trxl", .need = &.{}, .hint = "show the log of transactional emails: sent, delivered, bounced", .steps = &.{ g(), ek("trxl_head") } },
.{ .name = "trx-find", .kind = .data, .risk = .w, .host = .app, .path = "p_trxl", .need = &.{.to}, .hint = "find transactional emails sent to one address (--to email)", .steps = &.{ g(), ty("trxl_srch", .to), en(), ek("trxl_head") } },
.{ .name = "trx-tpl-list", .kind = .data, .risk = .w, .host = .app, .path = "p_trxt", .need = &.{}, .hint = "list your transactional templates", .steps = &.{ g(), ek("trxt_head") } },
.{ .name = "trx-tpl-view", .kind = .data, .risk = .w, .host = .app, .path = "p_trxt", .need = &.{.title}, .hint = "open one transactional template (--title template name)", .steps = &.{ g(), cl(.title), ek("trxt_dtal") } },
.{ .name = "trx-set-view", .kind = .sett, .risk = .w, .host = .app, .path = "p_trxs", .need = &.{}, .hint = "show the transactional settings (tracking, blocked domains)", .steps = &.{ g(), ek("trxs_head") } },
.{ .name = "blok-list", .kind = .data, .risk = .w, .host = .app, .path = "p_blok", .need = &.{}, .hint = "list blocked and unsubscribed contacts of transactional mail", .steps = &.{ g(), ek("blok_head") } },
.{ .name = "sndr-list", .kind = .data, .risk = .w, .host = .app, .path = "p_sndr", .need = &.{}, .hint = "list your senders", .steps = &.{ g(), ek("sndr_head") } },
.{ .name = "sndr-add", .kind = .prod, .risk = .x, .host = .app, .path = "p_sndr", .need = &.{ .title, .to }, .hint = "add a sender; Brevo mails a check link to that address (--title from name, --to email you own)", .steps = &.{ g(), c("sndr_newz"), ty("sndr_name", .title), ty("sndr_emai", .to), cm("sndr_save"), ek("sndr_done") } },
.{ .name = "sndr-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_sndr", .hand = true, .need = &.{.to}, .hint = "HAND: opens the delete dialog of a sender (--to its email); you click the last delete button", .steps = &.{ g(), cl(.to), c("sndr_dele"), ek("dele_dial") } },
.{ .name = "doma-list", .kind = .data, .risk = .w, .host = .app, .path = "p_doms", .need = &.{}, .hint = "list your sending domains", .steps = &.{ g(), ek("doma_head") } },
.{ .name = "doma-view", .kind = .data, .risk = .w, .host = .app, .path = "p_doms", .need = &.{.title}, .hint = "open one domain and its DNS records to set (--title domain)", .steps = &.{ g(), cl(.title), ek("doma_dtal") } },
.{ .name = "doma-add", .kind = .prod, .risk = .x, .host = .app, .path = "p_doms", .need = &.{.url}, .hint = "add a sending domain you own (--url domain)", .steps = &.{ g(), c("doma_newz"), ty("doma_name", .url), cm("doma_save"), ek("doma_done") } },
.{ .name = "doma-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_doms", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a domain (--title domain); you click the last delete button", .steps = &.{ g(), cl(.title), c("doma_dele"), ek("dele_dial") } },
.{ .name = "ipsz-list", .kind = .data, .risk = .w, .host = .app, .path = "p_ipsz", .need = &.{}, .hint = "list your dedicated IPs", .steps = &.{ g(), ek("ipsz_head") } },
.{ .name = "stat-over", .kind = .data, .risk = .w, .host = .app, .path = "p_stat", .need = &.{}, .hint = "show the email statistics overview", .steps = &.{ g(), ek("stat_head") } },
.{ .name = "stat-trx", .kind = .data, .risk = .w, .host = .app, .path = "p_stas", .need = &.{}, .hint = "show the transactional statistics", .steps = &.{ g(), ek("stas_head") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
