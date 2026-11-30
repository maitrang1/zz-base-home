// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: Workers, cron triggers, domains, logs, storage lists
// Flo: one row per dashboard action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cf = t.cf; const cl = t.cl; const ty = t.ty; const ek = t.ek; const tg = t.tg;
pub const ROWS = [_]Job{
.{ .name = "worker-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_wkrs", .need = &.{}, .hint = "list your Workers and Pages apps", .steps = &.{ g(), ek("wkrs_head") } },
.{ .name = "worker-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_wkrs", .need = &.{.title}, .hint = "open one Worker: last deploy, URL, triggers (--title worker)", .steps = &.{ g(), cl(.title), ek("wkrz_dtal") } },
.{ .name = "worker-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_wkrs", .need = &.{.title}, .hint = "create a Hello World Worker on the free plan (--title name); it gets a public workers.dev address", .steps = &.{ g(), c("wkrz_newz"), c("wkrz_hell"), ty("wkrz_name", .title), cm("wkrz_depl"), ek("wkrz_done") } },
.{ .name = "worker-rollback", .kind = .prod, .risk = .x, .host = .app, .path = "p_wkrs", .need = &.{.title}, .hint = "roll a Worker back to its previous version (--title worker)", .steps = &.{ g(), cl(.title), c("depl_tabz"), c("roll_butt"), cm("roll_conf"), ek("roll_done") } },
.{ .name = "worker-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_wkrs", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a Worker (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("sett_tabz"), c("wkrz_dele"), ek("dele_dial") } },
.{ .name = "cron-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_wkrs", .need = &.{.title}, .hint = "show the cron triggers of a Worker (--title worker)", .steps = &.{ g(), cl(.title), c("sett_tabz"), ek("cron_head") } },
.{ .name = "cron-add", .kind = .prod, .risk = .x, .host = .app, .path = "p_wkrs", .need = &.{ .title, .opt }, .hint = "add a cron trigger: the Worker then runs on that schedule (--title worker, --opt cron expression like */5 * * * *)", .steps = &.{ g(), cl(.title), c("sett_tabz"), c("cron_newz"), ty("cron_expr", .opt), cm("cron_save"), ek("cron_done") } },
.{ .name = "cron-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_wkrs", .need = &.{ .title, .opt }, .hint = "remove one cron trigger (--title worker, --opt its cron expression)", .steps = &.{ g(), cl(.title), c("sett_tabz"), cl(.opt), c("cron_dele"), cf("cron_conf"), ek("dele_done") } },
.{ .name = "logs-on", .kind = .prod, .risk = .w, .host = .app, .path = "p_wkrs", .need = &.{.title}, .hint = "turn Workers Logs on, to see what a cron run did (--title worker)", .steps = &.{ g(), cl(.title), c("sett_tabz"), tg("logs_togg", "on"), cm("logs_save"), ek("logs_done") } },
.{ .name = "logs-off", .kind = .prod, .risk = .w, .host = .app, .path = "p_wkrs", .need = &.{.title}, .hint = "turn Workers Logs off (--title worker)", .steps = &.{ g(), cl(.title), c("sett_tabz"), tg("logs_togg", "off"), cm("logs_save"), ek("logs_done") } },
.{ .name = "domain-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_wkrs", .need = &.{.title}, .hint = "list the domains and routes of a Worker (--title worker)", .steps = &.{ g(), cl(.title), c("sett_tabz"), ek("domn_head") } },
.{ .name = "domain-add", .kind = .prod, .risk = .x, .host = .app, .path = "p_wkrs", .need = &.{ .title, .opt }, .hint = "add a custom domain to a Worker (--title worker, --opt domain); the domain must already be on your account", .steps = &.{ g(), cl(.title), c("sett_tabz"), c("domn_newz"), ty("domn_name", .opt), cm("domn_save"), ek("domn_done") } },
.{ .name = "domain-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_wkrs", .need = &.{ .title, .opt }, .hint = "remove a custom domain from a Worker (--title worker, --opt domain)", .steps = &.{ g(), cl(.title), c("sett_tabz"), cl(.opt), c("domn_dele"), cf("domn_conf"), ek("dele_done") } },
.{ .name = "worker-deploys", .kind = .data, .risk = .w, .host = .app, .path = "p_wkrs", .need = &.{.title}, .hint = "show the version and deploy history of a Worker (--title worker)", .steps = &.{ g(), cl(.title), c("depl_tabz"), ek("depl_head") } },
.{ .name = "worker-logs", .kind = .data, .risk = .w, .host = .app, .path = "p_wkrs", .need = &.{.title}, .hint = "show the logs of a Worker, cron runs included (--title worker)", .steps = &.{ g(), cl(.title), c("logs_tabz"), ek("logs_head") } },
.{ .name = "worker-metrics", .kind = .data, .risk = .w, .host = .app, .path = "p_wkrs", .need = &.{.title}, .hint = "show requests, errors and CPU time of a Worker (--title worker)", .steps = &.{ g(), cl(.title), c("metr_tabz"), ek("metr_head") } },
.{ .name = "worker-vars", .kind = .data, .risk = .w, .host = .app, .path = "p_wkrs", .need = &.{.title}, .hint = "open the variables section of a Worker; values are never read (--title worker)", .steps = &.{ g(), cl(.title), c("sett_tabz"), ek("vars_head") } },
.{ .name = "kv-list", .kind = .data, .risk = .w, .host = .app, .path = "p_kvlz", .need = &.{}, .hint = "list the Workers KV namespaces", .steps = &.{ g(), ek("kvlz_head") } },
.{ .name = "d1-list", .kind = .data, .risk = .w, .host = .app, .path = "p_d1sz", .need = &.{}, .hint = "list the D1 databases", .steps = &.{ g(), ek("d1sz_head") } },
.{ .name = "d1-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_d1sz", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a D1 database (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("d1sz_dele"), ek("dele_dial") } },
.{ .name = "r2-list", .kind = .data, .risk = .w, .host = .app, .path = "p_r2zz", .need = &.{}, .hint = "list the R2 buckets", .steps = &.{ g(), ek("r2zz_head") } },
.{ .name = "queue-list", .kind = .data, .risk = .w, .host = .app, .path = "p_queu", .need = &.{}, .hint = "list the Queues", .steps = &.{ g(), ek("queu_head") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
