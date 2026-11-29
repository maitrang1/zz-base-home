// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: CI/CD, releases, wiki, snippets, data
// Flo: one row per GitLab action > steps name a label key (ut-loca-pak2) and an argument slot; --group (or proj_name_main) is the project path
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cf = t.cf; const cl = t.cl; const ty = t.ty; const ex = t.ex; const ek = t.ek; const sl = t.sl; const en = t.en;
pub const ROWS = [_]Job{
.{ .name = "pipe-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_pipe", .need = &.{.proj}, .hint = "list pipelines", .steps = &.{ g(), ek("pipe_page") } },
.{ .name = "pipe-run", .kind = .prod, .risk = .x, .host = .app, .path = "p_pnwp", .need = &.{ .proj, .opt }, .hint = "start a pipeline (--opt branch or tag); uses CI minutes", .steps = &.{ g(), ty("pipe_bran", .opt), cm("pipe_subm"), ek("pipe_done") } },
.{ .name = "pipe-retry", .kind = .prod, .risk = .x, .host = .app, .path = "p_pipe", .need = &.{ .proj, .title }, .hint = "retry a pipeline (--title its number); uses CI minutes", .steps = &.{ g(), cl(.title), cm("pipe_retr"), ek("retr_done") } },
.{ .name = "pipe-cancel", .kind = .prod, .risk = .x, .host = .app, .path = "p_pipe", .need = &.{ .proj, .title }, .hint = "cancel a running pipeline (--title its number)", .steps = &.{ g(), cl(.title), c("pipe_canc"), cf("canc_conf"), ek("canc_done") } },
.{ .name = "job-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_jobs", .need = &.{.proj}, .hint = "list CI jobs", .steps = &.{ g(), ek("jobs_page") } },
.{ .name = "var-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_vari", .need = &.{.proj}, .hint = "list CI/CD variables (names only)", .steps = &.{ g(), ek("vari_page") } },
.{ .name = "var-add", .kind = .prod, .risk = .x, .host = .app, .path = "p_vari", .need = &.{ .proj, .title }, .hint = "HAND: opens Add variable and types the key (--title); YOU type the value and save (values never go on a command line)", .steps = &.{ g(), c("vari_addz"), ty("vari_keyz", .title) } },
.{ .name = "sched-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_sche", .need = &.{.proj}, .hint = "list pipeline schedules", .steps = &.{ g(), ek("sche_page") } },
.{ .name = "sched-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_snew", .need = &.{ .proj, .desc, .opt }, .hint = "create a schedule (--desc name, --opt cron like 0 3 * * *); runs use CI minutes", .steps = &.{ g(), ty("desc_boxz", .desc), ty("sche_cron", .opt), cm("sche_subm"), ek("sche_done") } },
.{ .name = "sched-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_sche", .need = &.{ .proj, .title }, .hint = "delete a schedule (--title its name)", .steps = &.{ g(), cl(.title), c("sche_delz"), cf("dele_conf"), ek("dele_done") } },
.{ .name = "runner-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_vari", .need = &.{.proj}, .hint = "read the runners a project can use", .steps = &.{ g(), ek("runn_page") } },
.{ .name = "env-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_envi", .need = &.{.proj}, .hint = "list environments", .steps = &.{ g(), ek("envi_page") } },
.{ .name = "pkg-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_pack", .need = &.{.proj}, .hint = "list packages", .steps = &.{ g(), ek("pack_page") } },
.{ .name = "registry-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_cont", .need = &.{.proj}, .hint = "list container images", .steps = &.{ g(), ek("cont_page") } },
.{ .name = "release-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_rele", .need = &.{.proj}, .hint = "list releases", .steps = &.{ g(), ek("rele_page") } },
.{ .name = "release-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_rnew", .need = &.{ .proj, .opt, .title }, .hint = "publish a release (--opt tag, --title name, --desc notes); visible to everyone who sees the project", .steps = &.{ g(), sl("rele_tagz", .opt), ty("rele_titl", .title), ty("rele_note", .desc), cm("rele_subm"), ek("rele_done") } },
.{ .name = "wiki-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_wiki", .need = &.{.proj}, .hint = "list wiki pages", .steps = &.{ g(), ek("wiki_page") } },
.{ .name = "wiki-create", .kind = .prod, .risk = .w, .host = .app, .path = "p_wnew", .need = &.{ .proj, .title, .text }, .hint = "create a wiki page (--title, --text content)", .steps = &.{ g(), ty("titl_boxz", .title), ty("wiki_body", .text), cm("wiki_subm"), ek("wiki_done") } },
.{ .name = "snippet-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_snip", .need = &.{}, .hint = "list your snippets", .steps = &.{ g(), ek("snip_page") } },
.{ .name = "snippet-create", .kind = .prod, .risk = .w, .host = .app, .path = "p_snpn", .need = &.{ .title, .text }, .hint = "create a snippet (--title, --text content, --opt visibility)", .steps = &.{ g(), ty("titl_boxz", .title), ty("file_body", .text), sl("proj_visi", .opt), cm("snip_subm"), ek("snip_done") } },
.{ .name = "todo-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_todo", .need = &.{}, .hint = "read your to-do list", .steps = &.{ g(), ek("todo_page") } },
.{ .name = "todo-clear", .kind = .prod, .risk = .w, .host = .app, .path = "p_todo", .need = &.{}, .hint = "mark every to-do as done", .steps = &.{ g(), cm("todo_allz"), ek("todo_done") } },
.{ .name = "my-issues", .kind = .prod, .risk = .w, .host = .app, .path = "p_myis", .need = &.{}, .hint = "read issues assigned to you", .steps = &.{ g(), ek("issu_page") } },
.{ .name = "my-mrs", .kind = .prod, .risk = .w, .host = .app, .path = "p_mymr", .need = &.{}, .hint = "read merge requests assigned to you", .steps = &.{ g(), ek("mrzz_page") } },
.{ .name = "search-run", .kind = .data, .risk = .w, .host = .app, .path = "p_srch", .need = &.{.text}, .hint = "search GitLab (--text words)", .steps = &.{ g(), ty("srch_boxz", .text), en(), ek("srch_done") } },
.{ .name = "explore-view", .kind = .data, .risk = .w, .host = .app, .path = "p_expl", .need = &.{}, .hint = "browse public projects", .steps = &.{ g(), ek("expl_page") } },
.{ .name = "activity-view", .kind = .data, .risk = .w, .host = .app, .path = "p_acti", .need = &.{.proj}, .hint = "read project activity", .steps = &.{ g(), ek("acti_page") } },
.{ .name = "analytics-view", .kind = .data, .risk = .w, .host = .app, .path = "p_grap", .need = &.{.proj}, .hint = "read contributor and repository analytics", .steps = &.{ g(), ek("grap_page") } },
.{ .name = "usage-view", .kind = .data, .risk = .w, .host = .app, .path = "p_usag", .need = &.{.proj}, .hint = "read usage quotas: CI minutes and storage (--group the group path)", .steps = &.{ g(), ek("usag_page") } },
.{ .name = "audit-view", .kind = .data, .risk = .w, .host = .app, .path = "p_audi", .need = &.{.proj}, .hint = "read group audit events (paid plans)", .steps = &.{ g(), ek("audi_page") } },
.{ .name = "export-project", .kind = .data, .risk = .w, .host = .app, .path = "p_pset", .need = &.{.proj}, .hint = "start a full project export; GitLab emails the download link", .steps = &.{ g(), cm("expo_proj"), ek("expo_done") } },
.{ .name = "export-issues", .kind = .data, .risk = .w, .host = .app, .path = "p_issu", .need = &.{.proj}, .hint = "start a CSV export of issues; GitLab emails it", .steps = &.{ g(), cm("expo_csvz"), ek("expo_csvd") } },
.{ .name = "repo-download", .kind = .data, .risk = .w, .host = .app, .path = "p_proj", .need = &.{.proj}, .hint = "download the source as a zip", .steps = &.{ g(), c("code_menu"), cm("code_zipz"), ek("code_done") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
