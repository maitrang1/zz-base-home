// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: projects, teams, repositories, pull requests
// Flo: one row per Azure DevOps action > --title is the repo name, --group overrides the project, the config holds org + project
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cf = t.cf; const ty = t.ty; const cka = t.cka; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "proj-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_prjs", .need = &.{}, .hint = "list the projects (needs orgz_name_main in the config)", .steps = &.{ g(), ek("prjs_head") } },
.{ .name = "proj-create", .kind = .prod, .risk = .w, .host = .app, .path = "p_prjs", .need = &.{ .title, .opt }, .hint = "create a project (--title name, --opt Private or Public, --desc description)", .steps = &.{ g(), c("prjs_newz"), ty("prjn_name", .title), ty("prjn_desc", .desc), sl("prjn_visi", .opt), cm("prjn_crea"), ek("prjn_done") } },
.{ .name = "proj-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_prjh", .need = &.{}, .hint = "open a project summary (project from the config or --group)", .steps = &.{ g(), ek("prjh_head") } },
.{ .name = "proj-settings", .kind = .sett, .risk = .w, .host = .app, .path = "p_pset", .need = &.{}, .hint = "show the project overview settings", .steps = &.{ g(), ek("pset_head") } },
.{ .name = "proj-rename", .kind = .sett, .risk = .x, .host = .app, .path = "p_pset", .need = &.{.desc}, .hint = "rename the project (--desc new name); links to it change", .steps = &.{ g(), cka("pset_name", .desc), ty("pset_name", .desc), cm("pset_save"), ek("pset_done") } },
.{ .name = "proj-visibility", .kind = .sett, .risk = .x, .host = .app, .path = "p_pset", .need = &.{.opt}, .hint = "set project visibility (--opt Private or Public); Public lets everyone read", .steps = &.{ g(), sl("pset_visi", .opt), cm("pset_save"), ek("pset_done") } },
.{ .name = "proj-delete", .kind = .sett, .risk = .x, .host = .app, .path = "p_pset", .once = true, .hand = true, .need = &.{}, .hint = "HAND: opens the delete-project dialog; you type the name and click the last button", .steps = &.{ g(), c("pset_dele"), ek("pset_dial") } },
.{ .name = "team-list", .kind = .sett, .risk = .w, .host = .app, .path = "p_team", .need = &.{}, .hint = "list the teams of the project", .steps = &.{ g(), ek("team_head") } },
.{ .name = "team-create", .kind = .sett, .risk = .w, .host = .app, .path = "p_team", .need = &.{.title}, .hint = "create a team (--title name)", .steps = &.{ g(), c("team_newz"), ty("team_name", .title), cm("team_crea"), ek("team_done") } },
.{ .name = "pperm-view", .kind = .acce, .risk = .w, .host = .app, .path = "p_ppem", .need = &.{}, .hint = "show the project permission groups", .steps = &.{ g(), ek("ppem_head") } },
.{ .name = "repo-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_rset", .need = &.{}, .hint = "list the repositories of the project", .steps = &.{ g(), ek("repo_head") } },
.{ .name = "repo-create", .kind = .prod, .risk = .w, .host = .app, .path = "p_rset", .need = &.{.title}, .hint = "create a repository (--title name)", .steps = &.{ g(), c("repo_newz"), ty("repo_name", .title), cm("repo_crea"), ek("repo_done") } },
.{ .name = "repo-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_rhom", .need = &.{.title}, .hint = "open a repository (--title repo name)", .steps = &.{ g(), ek("rhom_head") } },
.{ .name = "repo-rename", .kind = .prod, .risk = .x, .host = .app, .path = "p_rrep", .need = &.{ .title, .desc }, .hint = "rename a repository (--title repo name, --desc new name); clone links break", .steps = &.{ g(), c("rren_open"), cka("rren_name", .desc), ty("rren_name", .desc), cm("rren_save"), ek("rren_done") } },
.{ .name = "repo-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_rrep", .once = true, .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete-repository dialog; you type the name and click the last button", .steps = &.{ g(), c("rdel_open"), ek("rdel_dial") } },
.{ .name = "repo-policy", .kind = .sett, .risk = .w, .host = .app, .path = "p_rpol", .need = &.{.title}, .hint = "show a repository's branch policies (--title repo name)", .steps = &.{ g(), ek("rpol_head") } },
.{ .name = "branch-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_rbrn", .need = &.{.title}, .hint = "list the branches (--title repo name)", .steps = &.{ g(), ek("brch_head") } },
.{ .name = "commits-view", .kind = .data, .risk = .w, .host = .app, .path = "p_rcom", .need = &.{.title}, .hint = "show the commit list (--title repo name)", .steps = &.{ g(), ek("comm_head") } },
.{ .name = "tag-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_rtag", .need = &.{.title}, .hint = "list the tags (--title repo name)", .steps = &.{ g(), ek("tags_head") } },
.{ .name = "pr-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_rprs", .need = &.{.title}, .hint = "list the pull requests (--title repo name)", .steps = &.{ g(), ek("pull_head") } },
.{ .name = "pr-create", .kind = .prod, .risk = .w, .host = .app, .path = "p_rnpr", .need = &.{ .title, .opt, .desc }, .hint = "open a pull request (--title repo name, --opt source branch, --desc pull request title, --text body)", .steps = &.{ g(), ty("pull_titl", .desc), ty("pull_body", .text), cm("pull_crea"), ek("pull_done") } },
.{ .name = "pr-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_rpr", .need = &.{ .title, .opt }, .hint = "open one pull request (--title repo name, --opt number)", .steps = &.{ g(), ek("pull_view") } },
.{ .name = "pr-comment", .kind = .prod, .risk = .w, .host = .app, .path = "p_rpr", .need = &.{ .title, .opt, .text }, .hint = "comment on a pull request (--title repo name, --opt number, --text words)", .steps = &.{ g(), ty("pull_cmtb", .text), cm("pull_post"), ek("cmnt_done") } },
.{ .name = "pr-approve", .kind = .prod, .risk = .w, .host = .app, .path = "p_rpr", .need = &.{ .title, .opt }, .hint = "approve a pull request (--title repo name, --opt number)", .steps = &.{ g(), cm("pull_appr"), ek("pull_adon") } },
.{ .name = "pr-complete", .kind = .prod, .risk = .x, .host = .app, .path = "p_rpr", .need = &.{ .title, .opt }, .hint = "complete (merge) a pull request (--title repo name, --opt number)", .steps = &.{ g(), c("pull_cmp1"), cf("pull_cmp2"), ek("pull_cdon") } },
.{ .name = "pr-abandon", .kind = .prod, .risk = .x, .host = .app, .path = "p_rpr", .need = &.{ .title, .opt }, .hint = "abandon a pull request without merging (--title repo name, --opt number)", .steps = &.{ g(), c("pull_aba1"), cf("pull_aba2"), ek("pull_abdn") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
