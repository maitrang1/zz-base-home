// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: Cloud Run services, jobs, domains, build, data views
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cf = t.cf; const cl = t.cl; const ty = t.ty; const ex = t.ex; const ek = t.ek; const sl = t.sl; const en = t.en;
pub const ROWS = [_]Job{
.{ .name = "svc-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_runs", .need = &.{}, .hint = "list the Cloud Run services", .steps = &.{ g(), ek("runs_head") } },
.{ .name = "svc-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_runs", .need = &.{.title}, .hint = "open one service: URL, region, revisions (--title service)", .steps = &.{ g(), cl(.title), ek("svcz_dtal") } },
.{ .name = "svc-deploy", .kind = .prod, .risk = .x, .host = .app, .path = "p_runs", .need = &.{ .title, .text }, .hint = "deploy a container as a new service (--title name, --text image URL, --opt region); stays private", .steps = &.{ g(), c("svcz_newz"), ty("svcz_imag", .text), ty("svcz_name", .title), sl("svcz_regi", .opt), cm("svcz_crea"), ek("svcz_prov") } },
.{ .name = "svc-revise", .kind = .prod, .risk = .x, .host = .app, .path = "p_runs", .need = &.{ .title, .text }, .hint = "deploy a new revision with another image (--title service, --text image URL)", .steps = &.{ g(), cl(.title), c("svcz_edit"), ty("svcz_imag", .text), cm("svcz_depl"), ek("svcz_prov") } },
.{ .name = "svc-traffic", .kind = .prod, .risk = .x, .host = .app, .path = "p_runs", .need = &.{.title}, .hint = "send all traffic to the latest revision (--title service)", .steps = &.{ g(), cl(.title), c("revi_tabz"), c("traf_mana"), c("traf_late"), cm("traf_save"), ek("traf_done") } },
.{ .name = "svc-scale", .kind = .prod, .risk = .x, .host = .app, .path = "p_runs", .need = &.{ .title, .price }, .hint = "set the maximum instances, which caps the cost (--title service, --price number)", .steps = &.{ g(), cl(.title), c("svcz_edit"), ty("scal_maxz", .price), cm("svcz_depl"), ek("svcz_prov") } },
.{ .name = "svc-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_runs", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a service (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("svcz_dele"), ek("dele_dial") } },
.{ .name = "svc-revs", .kind = .data, .risk = .w, .host = .app, .path = "p_runs", .need = &.{.title}, .hint = "show the revisions of a service (--title service)", .steps = &.{ g(), cl(.title), c("revi_tabz"), ek("revi_head") } },
.{ .name = "svc-logs", .kind = .data, .risk = .w, .host = .app, .path = "p_runs", .need = &.{.title}, .hint = "show the logs of a service (--title service)", .steps = &.{ g(), cl(.title), c("logs_tabz"), ek("logs_head") } },
.{ .name = "svc-metrics", .kind = .data, .risk = .w, .host = .app, .path = "p_runs", .need = &.{.title}, .hint = "show requests, latency and instance charts of a service (--title service)", .steps = &.{ g(), cl(.title), c("metr_tabz"), ek("metr_head") } },
.{ .name = "job-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_runj", .need = &.{}, .hint = "list the Cloud Run jobs", .steps = &.{ g(), ek("runj_head") } },
.{ .name = "job-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_runj", .need = &.{.title}, .hint = "open one job (--title job)", .steps = &.{ g(), cl(.title), ek("jobz_dtal") } },
.{ .name = "job-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_runj", .need = &.{ .title, .text }, .hint = "create a job from a container image (--title name, --text image URL); it does not run yet", .steps = &.{ g(), c("jobz_newz"), ty("svcz_imag", .text), ty("jobz_name", .title), cm("jobz_crea"), ek("jobz_prov") } },
.{ .name = "job-run", .kind = .prod, .risk = .x, .host = .app, .path = "p_runj", .need = &.{.title}, .hint = "execute a job once now (--title job); it may cost money", .steps = &.{ g(), cl(.title), c("jobz_exec"), cf("exec_conf"), ek("exec_done") } },
.{ .name = "job-execs", .kind = .data, .risk = .w, .host = .app, .path = "p_runj", .need = &.{.title}, .hint = "show the runs of a job (--title job)", .steps = &.{ g(), cl(.title), c("exec_tabz"), ek("exec_head") } },
.{ .name = "job-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_runj", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a job (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("jobz_dele"), ek("dele_dial") } },
.{ .name = "domain-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_domn", .need = &.{}, .hint = "list the custom domain mappings", .steps = &.{ g(), ek("domn_head") } },
.{ .name = "domain-map", .kind = .prod, .risk = .x, .host = .app, .path = "p_domn", .need = &.{ .title, .opt }, .hint = "map a verified domain to a service (--title service, --opt domain); you then set the DNS records", .steps = &.{ g(), c("domn_newz"), sl("domn_svce", .title), ty("domn_name", .opt), cm("domn_save"), ek("domn_done") } },
.{ .name = "domain-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_domn", .need = &.{.title}, .hint = "delete a domain mapping (--title domain)", .steps = &.{ g(), cl(.title), c("domn_dele"), cf("dele_conf"), ek("dele_done") } },
.{ .name = "build-list", .kind = .data, .risk = .w, .host = .app, .path = "p_bild", .need = &.{}, .hint = "show the build history", .steps = &.{ g(), ek("bild_head") } },
.{ .name = "img-list", .kind = .data, .risk = .w, .host = .app, .path = "p_arty", .need = &.{}, .hint = "list the image repositories", .steps = &.{ g(), ek("arty_head") } },
.{ .name = "sched-list", .kind = .data, .risk = .w, .host = .app, .path = "p_schd", .need = &.{}, .hint = "list the scheduler jobs that call your services", .steps = &.{ g(), ek("schd_head") } },
.{ .name = "secr-list", .kind = .data, .risk = .w, .host = .app, .path = "p_secr", .need = &.{}, .hint = "list the secret names (never the values)", .steps = &.{ g(), ek("secr_head") } },
.{ .name = "usage-view", .kind = .data, .risk = .w, .host = .app, .path = "p_repo", .need = &.{}, .hint = "show cost and usage reports", .steps = &.{ g(), ek("cost_head") } },
.{ .name = "report-export", .kind = .data, .risk = .w, .host = .app, .path = "p_repo", .need = &.{}, .hint = "download the cost report as CSV", .steps = &.{ g(), cm("expo_butt"), ek("expo_done") } },
.{ .name = "quota-view", .kind = .data, .risk = .w, .host = .app, .path = "p_quot", .need = &.{}, .hint = "show quotas and system limits", .steps = &.{ g(), ek("quot_head") } },
.{ .name = "quota-find", .kind = .data, .risk = .w, .host = .app, .path = "p_quot", .need = &.{.text}, .hint = "find one quota, e.g. Cloud Run (--text words)", .steps = &.{ g(), ty("quot_srch", .text), en(), ex(.text) } },
.{ .name = "logs-view", .kind = .data, .risk = .w, .host = .app, .path = "p_logs", .need = &.{}, .hint = "open the log explorer", .steps = &.{ g(), ek("logq_head") } },
.{ .name = "audit-view", .kind = .data, .risk = .w, .host = .app, .path = "p_audi", .need = &.{}, .hint = "show the audit log settings", .steps = &.{ g(), ek("audi_head") } },
.{ .name = "metrics-view", .kind = .data, .risk = .w, .host = .app, .path = "p_moni", .need = &.{}, .hint = "open the monitoring overview", .steps = &.{ g(), ek("moni_head") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
