// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: boards, work items, pipelines, artifacts, wiki, search
// Flo: one row per Azure DevOps action > --opt is an id (or the work item type), the config holds org + project
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cf = t.cf; const ty = t.ty; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "wi-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_wlst", .need = &.{}, .hint = "list recently updated work items", .steps = &.{ g(), ek("wlst_head") } },
.{ .name = "wi-create", .kind = .prod, .risk = .w, .host = .app, .path = "p_wnew", .need = &.{ .opt, .desc }, .hint = "create a work item (--opt type: Task, Bug, Epic ..., --desc title, --text description)", .steps = &.{ g(), ty("wrki_titl", .desc), ty("wrki_body", .text), cm("wrki_save"), ek("wrki_done") } },
.{ .name = "wi-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_wedt", .need = &.{.opt}, .hint = "open one work item (--opt number)", .steps = &.{ g(), ek("wrki_head") } },
.{ .name = "wi-comment", .kind = .prod, .risk = .w, .host = .app, .path = "p_wedt", .need = &.{ .opt, .text }, .hint = "comment on a work item (--opt number, --text words)", .steps = &.{ g(), ty("wrki_cmtb", .text), cm("wrki_cmts"), ek("wrki_cdon") } },
.{ .name = "wi-state", .kind = .prod, .risk = .w, .host = .app, .path = "p_wedt", .need = &.{ .opt, .desc }, .hint = "change the state of a work item (--opt number, --desc exact state, e.g. Active or Done)", .steps = &.{ g(), sl("wrki_stat", .desc), cm("wrki_save"), ek("wrki_done") } },
.{ .name = "board-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_brd", .need = &.{}, .hint = "open the boards", .steps = &.{ g(), ek("brds_head") } },
.{ .name = "backlog-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_bklg", .need = &.{}, .hint = "open the backlogs", .steps = &.{ g(), ek("bklg_head") } },
.{ .name = "sprint-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_sprt", .need = &.{}, .hint = "open the sprints", .steps = &.{ g(), ek("sprt_head") } },
.{ .name = "query-view", .kind = .data, .risk = .w, .host = .app, .path = "p_qury", .need = &.{}, .hint = "open the work item queries", .steps = &.{ g(), ek("qury_head") } },
.{ .name = "pipe-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_pipe", .need = &.{}, .hint = "list the pipelines", .steps = &.{ g(), ek("pipe_head") } },
.{ .name = "pipe-run", .kind = .prod, .risk = .x, .host = .app, .path = "p_pdef", .need = &.{.opt}, .hint = "run a pipeline now (--opt pipeline number); builds and releases may deploy", .steps = &.{ g(), c("pipe_run1"), cm("pipe_run2"), ek("pipe_rdon") } },
.{ .name = "pipe-new", .kind = .prod, .risk = .x, .host = .app, .path = "p_pipe", .hand = true, .need = &.{}, .hint = "HAND: opens the new-pipeline wizard; you pick the repo and the file", .steps = &.{ g(), c("pipe_newz"), ek("pipe_wiza") } },
.{ .name = "run-view", .kind = .data, .risk = .w, .host = .app, .path = "p_prun", .need = &.{.opt}, .hint = "open one pipeline run (--opt run number)", .steps = &.{ g(), ek("runn_head") } },
.{ .name = "run-cancel", .kind = .prod, .risk = .x, .host = .app, .path = "p_prun", .need = &.{.opt}, .hint = "cancel a pipeline run (--opt run number)", .steps = &.{ g(), c("runn_canc"), cf("runn_cnfm"), ek("runn_cdon") } },
.{ .name = "env-list", .kind = .data, .risk = .w, .host = .app, .path = "p_envs", .need = &.{}, .hint = "list the environments", .steps = &.{ g(), ek("envs_head") } },
.{ .name = "lib-view", .kind = .data, .risk = .w, .host = .app, .path = "p_libr", .need = &.{}, .hint = "open the library (variable groups, secure files)", .steps = &.{ g(), ek("libr_head") } },
.{ .name = "rel-list", .kind = .data, .risk = .w, .host = .app, .path = "p_rels", .need = &.{}, .hint = "list the classic releases", .steps = &.{ g(), ek("rels_head") } },
.{ .name = "art-view", .kind = .data, .risk = .w, .host = .app, .path = "p_arti", .need = &.{}, .hint = "list the artifact feeds", .steps = &.{ g(), ek("arti_head") } },
.{ .name = "test-view", .kind = .data, .risk = .w, .host = .app, .path = "p_test", .need = &.{}, .hint = "open the test plans", .steps = &.{ g(), ek("test_head") } },
.{ .name = "wiki-view", .kind = .data, .risk = .w, .host = .app, .path = "p_wiki", .need = &.{}, .hint = "open the project wiki", .steps = &.{ g(), ek("wiki_head") } },
.{ .name = "dash-view", .kind = .data, .risk = .w, .host = .app, .path = "p_dash", .need = &.{}, .hint = "open the dashboards", .steps = &.{ g(), ek("dash_head") } },
.{ .name = "search-run", .kind = .data, .risk = .w, .host = .app, .path = "p_srch", .need = &.{.text}, .hint = "search code, work items and wiki (--text words)", .steps = &.{ g(), ek("srch_head") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
