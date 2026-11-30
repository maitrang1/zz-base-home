// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: cron jobs, history, folders, status pages
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cf = t.cf; const cl = t.cl; const ty = t.ty; const ck = t.ck; const ek = t.ek; const sl = t.sl; const tg = t.tg;
pub const ROWS = [_]Job{
.{ .name = "job-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_jobs", .need = &.{}, .hint = "list your cron jobs", .steps = &.{ g(), ek("jobs_head") } },
.{ .name = "job-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_jobs", .need = &.{.title}, .hint = "open one cron job: address, schedule, last result (--title job)", .steps = &.{ g(), cl(.title), ek("jobz_dtal") } },
.{ .name = "job-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_jobs", .need = &.{ .title, .url }, .hint = "create a cron job that calls an address on a schedule (--title name, --url address, --opt schedule preset); you own the target", .steps = &.{ g(), c("jobz_newz"), ty("jobz_titl", .title), ty("jobz_urlz", .url), sl("jobz_sche", .opt), cm("jobz_save"), ek("jobz_done") } },
.{ .name = "job-run", .kind = .prod, .risk = .x, .host = .app, .path = "p_jobs", .need = &.{.title}, .hint = "run a cron job once now; it calls your address (--title job)", .steps = &.{ g(), cl(.title), cm("jobz_runn"), ek("jobz_rund") } },
.{ .name = "job-enable", .kind = .prod, .risk = .x, .host = .app, .path = "p_jobs", .need = &.{.title}, .hint = "turn a cron job on: it starts calling its address on schedule (--title job)", .steps = &.{ g(), cl(.title), c("jobz_edit"), tg("jobz_enab", "on"), cm("jobz_save"), ek("jobz_done") } },
.{ .name = "job-disable", .kind = .prod, .risk = .w, .host = .app, .path = "p_jobs", .need = &.{.title}, .hint = "turn a cron job off: it stops calling (--title job)", .steps = &.{ g(), cl(.title), c("jobz_edit"), tg("jobz_enab", "off"), cm("jobz_save"), ek("jobz_done") } },
.{ .name = "job-edit-url", .kind = .prod, .risk = .x, .host = .app, .path = "p_jobs", .need = &.{ .title, .url }, .hint = "change the address a cron job calls (--title job, --url new address)", .steps = &.{ g(), cl(.title), c("jobz_edit"), ck("jobz_urlz"), ty("jobz_urlz", .url), cm("jobz_save"), ek("jobz_done") } },
.{ .name = "job-edit-time", .kind = .prod, .risk = .x, .host = .app, .path = "p_jobs", .need = &.{ .title, .opt }, .hint = "change how often a cron job runs (--title job, --opt schedule preset)", .steps = &.{ g(), cl(.title), c("jobz_edit"), sl("jobz_sche", .opt), cm("jobz_save"), ek("jobz_done") } },
.{ .name = "job-rename", .kind = .prod, .risk = .w, .host = .app, .path = "p_jobs", .need = &.{ .title, .text }, .hint = "rename a cron job (--title old name, --text new name)", .steps = &.{ g(), cl(.title), c("jobz_edit"), ck("jobz_titl"), ty("jobz_titl", .text), cm("jobz_save"), ek("jobz_done") } },
.{ .name = "job-clone", .kind = .prod, .risk = .x, .host = .app, .path = "p_jobs", .need = &.{.title}, .hint = "copy a cron job into a new one (--title job)", .steps = &.{ g(), cl(.title), cm("jobz_clon"), ek("jobz_done") } },
.{ .name = "job-folder", .kind = .prod, .risk = .w, .host = .app, .path = "p_jobs", .need = &.{ .title, .opt }, .hint = "move a cron job into a folder (--title job, --opt folder)", .steps = &.{ g(), cl(.title), c("jobz_edit"), sl("jobz_fold", .opt), cm("jobz_save"), ek("jobz_done") } },
.{ .name = "job-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_jobs", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a cron job (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("jobz_dele"), ek("dele_dial") } },
.{ .name = "job-history", .kind = .data, .risk = .w, .host = .app, .path = "p_jobs", .need = &.{.title}, .hint = "show the run history of a cron job: time, status, duration (--title job)", .steps = &.{ g(), cl(.title), c("hist_tabz"), ek("hist_head") } },
.{ .name = "job-next", .kind = .data, .risk = .w, .host = .app, .path = "p_jobs", .need = &.{.title}, .hint = "show the next run times of a cron job (--title job)", .steps = &.{ g(), cl(.title), c("next_tabz"), ek("next_head") } },
.{ .name = "folder-list", .kind = .data, .risk = .w, .host = .app, .path = "p_jobs", .need = &.{}, .hint = "list your folders", .steps = &.{ g(), ek("fold_head") } },
.{ .name = "folder-create", .kind = .prod, .risk = .w, .host = .app, .path = "p_jobs", .need = &.{.title}, .hint = "create a folder to group cron jobs (--title name)", .steps = &.{ g(), c("fold_newz"), ty("fold_name", .title), cm("fold_save"), ek("fold_done") } },
.{ .name = "folder-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_jobs", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a folder (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("fold_dele"), ek("dele_dial") } },
.{ .name = "stat-list", .kind = .data, .risk = .w, .host = .app, .path = "p_stat", .need = &.{}, .hint = "list your status pages", .steps = &.{ g(), ek("stat_head") } },
.{ .name = "stat-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_stat", .need = &.{.title}, .hint = "create a public status page (--title name); it shows your job health to anyone with the link", .steps = &.{ g(), c("stat_newz"), ty("stat_name", .title), cm("stat_save"), ek("stat_done") } },
.{ .name = "stat-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_stat", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a status page (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("stat_dele"), ek("dele_dial") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
