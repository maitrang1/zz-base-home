// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: transactions, payment links, payouts, reports
// Flo: one row per dashboard action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cn = t.cn; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "tx-list", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list the latest transactions: order code, amount, status", .steps = &.{ g(), cn("navi_tran"), ek("tran_head") } },
.{ .name = "tx-find", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{.text}, .hint = "search transactions (--text order code or words)", .steps = &.{ g(), cn("navi_tran"), ty("tran_srch", .text), c("tran_find"), ek("tran_head") } },
.{ .name = "tx-filter", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{.opt}, .hint = "filter transactions by status (--opt status name as shown, like Paid)", .steps = &.{ g(), cn("navi_tran"), sl("tran_stat", .opt), c("tran_find"), ek("tran_head") } },
.{ .name = "tx-view", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "open one transaction (--title order code)", .steps = &.{ g(), cn("navi_tran"), cl(.title), ek("tran_dtal") } },
.{ .name = "link-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list payment links: name, amount, status", .steps = &.{ g(), cn("navi_link"), ek("link_newz") } },
.{ .name = "link-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "open one payment link (--title link name or order code)", .steps = &.{ g(), cn("navi_link"), cl(.title), ek("link_dtal") } },
.{ .name = "link-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{ .price, .desc }, .hint = "create a payment link (--price amount in VND, --desc what it is for, optional --opt channel name); anyone with the link can pay", .steps = &.{ g(), cn("navi_link"), c("link_newz"), ty("link_amou", .price), ty("link_desc", .desc), sl("link_chan", .opt), cm("link_make"), ek("link_done") } },
.{ .name = "link-cancel", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "cancel an unpaid payment link (--title link name or order code); a paid one cannot be cancelled", .steps = &.{ g(), cn("navi_link"), cl(.title), c("link_canc"), cm("dele_conf"), ek("link_gone") } },
.{ .name = "payout-list", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list payout orders sent from the payout account", .steps = &.{ g(), cn("navi_payo"), ek("payo_head") } },
.{ .name = "payout-view", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "open one payout order (--title order code)", .steps = &.{ g(), cn("navi_payo"), cl(.title), ek("payo_dtal") } },
.{ .name = "payout-balance", .kind = .mone, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the balance of the payout account", .steps = &.{ g(), cn("navi_payo"), ek("payo_bala") } },
.{ .name = "payout-create", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the new payout box; you pick the receiver, type the amount and click the last button (money leaves your account)", .steps = &.{ g(), cn("navi_payo"), c("payo_newz"), ek("payo_dial") } },
.{ .name = "payout-topup", .kind = .mone, .risk = .x, .host = .app, .path = "p_home", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the top-up box of the payout account; you pay by bank QR yourself", .steps = &.{ g(), cn("navi_payo"), c("payo_topu"), ek("payo_tdia") } },
.{ .name = "report-view", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the reconciliation report page", .steps = &.{ g(), cn("navi_repo"), ek("repo_head") } },
.{ .name = "report-export-open", .kind = .data, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{}, .hint = "HAND: opens the export box of the report; you pick the range and click download yourself", .steps = &.{ g(), cn("navi_repo"), c("repo_expo"), ek("repo_dial") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
