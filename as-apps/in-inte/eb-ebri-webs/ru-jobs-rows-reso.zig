// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: event buses, rules, schedules
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek;
pub const ROWS = [_]Job{
.{ .name = "bus-list", .kind = .data, .risk = .w, .host = .app, .path = "p_ebus", .need = &.{}, .hint = "list your event buses", .steps = &.{ g(), ek("ebus_head") } },
.{ .name = "bus-view", .kind = .data, .risk = .w, .host = .app, .path = "p_ebus", .need = &.{.title}, .hint = "open one event bus: rules, policy, archives (--title bus)", .steps = &.{ g(), cl(.title), ek("ebus_dtal") } },
.{ .name = "bus-create", .kind = .acct, .risk = .w, .host = .app, .path = "p_ebus", .need = &.{.title}, .hint = "create a custom event bus (--title name); a bus itself costs nothing", .steps = &.{ g(), c("ebus_newz"), ty("ebus_name", .title), cm("ebus_crea"), ek("ebus_done") } },
.{ .name = "bus-send", .kind = .prod, .risk = .x, .host = .app, .path = "p_ebus", .need = &.{ .opt, .desc, .text }, .hint = "send one test event (--opt source, --desc detail type, --text detail JSON); matching rules fire for real", .steps = &.{ g(), c("evsd_butt"), ty("evsd_srce", .opt), ty("evsd_type", .desc), ty("evsd_deta", .text), cm("evsd_send"), ek("evsd_done") } },
.{ .name = "bus-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_ebus", .once = true, .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of an event bus (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("ebus_dele"), ek("dele_dial") } },
.{ .name = "rule-list", .kind = .data, .risk = .w, .host = .app, .path = "p_rule", .need = &.{}, .hint = "list the rules of the default bus", .steps = &.{ g(), ek("rule_head") } },
.{ .name = "rule-view", .kind = .data, .risk = .w, .host = .app, .path = "p_rule", .need = &.{.title}, .hint = "open one rule: pattern, state, targets (--title rule)", .steps = &.{ g(), cl(.title), ek("rule_dtal") } },
.{ .name = "rule-targets", .kind = .data, .risk = .w, .host = .app, .path = "p_rule", .need = &.{.title}, .hint = "show the targets of a rule (--title rule)", .steps = &.{ g(), cl(.title), c("rule_tgtt"), ek("rule_tgth") } },
.{ .name = "rule-metrics", .kind = .data, .risk = .w, .host = .app, .path = "p_rule", .need = &.{.title}, .hint = "show invocations and failures of a rule (--title rule)", .steps = &.{ g(), cl(.title), c("rule_mont"), ek("rule_monh") } },
.{ .name = "rule-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_rule", .hand = true, .need = &.{.title}, .hint = "HAND: opens the create rule wizard and types the name (--title); you set pattern and target and click create", .steps = &.{ g(), c("rule_newz"), ty("rule_name", .title), ek("rule_wzrd") } },
.{ .name = "rule-enable", .kind = .prod, .risk = .x, .host = .app, .path = "p_rule", .need = &.{.title}, .hint = "turn a rule on: its targets start to run (--title rule)", .steps = &.{ g(), cl(.title), cm("rule_enab"), ek("rule_enad") } },
.{ .name = "rule-disable", .kind = .prod, .risk = .x, .host = .app, .path = "p_rule", .need = &.{.title}, .hint = "turn a rule off: events stop reaching its targets (--title rule)", .steps = &.{ g(), cl(.title), cm("rule_disa"), ek("rule_disd") } },
.{ .name = "rule-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_rule", .once = true, .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a rule (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("rule_dele"), ek("dele_dial") } },
.{ .name = "sched-list", .kind = .data, .risk = .w, .host = .app, .path = "p_sche", .need = &.{}, .hint = "list the EventBridge Scheduler schedules", .steps = &.{ g(), ek("sche_head") } },
.{ .name = "sched-view", .kind = .data, .risk = .w, .host = .app, .path = "p_sche", .need = &.{.title}, .hint = "open one schedule: pattern, target, state (--title schedule)", .steps = &.{ g(), cl(.title), ek("sche_dtal") } },
.{ .name = "sched-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_sche", .hand = true, .need = &.{.title}, .hint = "HAND: opens the create schedule wizard and types the name (--title); you set time and target and click create", .steps = &.{ g(), c("sche_newz"), ty("sche_name", .title), ek("sche_wzrd") } },
.{ .name = "sched-enable", .kind = .prod, .risk = .x, .host = .app, .path = "p_sche", .need = &.{.title}, .hint = "turn a schedule on: its target runs on time again (--title schedule)", .steps = &.{ g(), cl(.title), cm("sche_enab"), ek("sche_enad") } },
.{ .name = "sched-disable", .kind = .prod, .risk = .x, .host = .app, .path = "p_sche", .need = &.{.title}, .hint = "turn a schedule off: nothing runs until you turn it on (--title schedule)", .steps = &.{ g(), cl(.title), cm("sche_disa"), ek("sche_disd") } },
.{ .name = "sched-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_sche", .once = true, .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a schedule (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("sche_dele"), ek("dele_dial") } },
.{ .name = "sgrp-list", .kind = .data, .risk = .w, .host = .app, .path = "p_sgrp", .need = &.{}, .hint = "list the schedule groups", .steps = &.{ g(), ek("sgrp_head") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
