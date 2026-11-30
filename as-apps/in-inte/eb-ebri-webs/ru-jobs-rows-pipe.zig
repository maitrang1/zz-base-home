// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: pipes, archives, replays, destinations, schemas, monitoring
// Flo: one row per console action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "pipe-list", .kind = .data, .risk = .w, .host = .app, .path = "p_pipe", .need = &.{}, .hint = "list your EventBridge Pipes", .steps = &.{ g(), ek("pipe_head") } },
.{ .name = "pipe-view", .kind = .data, .risk = .w, .host = .app, .path = "p_pipe", .need = &.{.title}, .hint = "open one pipe: source, filter, target, state (--title pipe)", .steps = &.{ g(), cl(.title), ek("pipe_dtal") } },
.{ .name = "pipe-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_pipe", .hand = true, .need = &.{.title}, .hint = "HAND: opens the create pipe wizard and types the name (--title); you pick source and target and click create", .steps = &.{ g(), c("pipe_newz"), ty("pipe_name", .title), ek("pipe_wzrd") } },
.{ .name = "pipe-start", .kind = .prod, .risk = .x, .host = .app, .path = "p_pipe", .need = &.{.title}, .hint = "start a stopped pipe: it reads its source again (--title pipe)", .steps = &.{ g(), cl(.title), cm("pipe_star"), ek("pipe_strd") } },
.{ .name = "pipe-stop", .kind = .prod, .risk = .x, .host = .app, .path = "p_pipe", .need = &.{.title}, .hint = "stop a running pipe (--title pipe)", .steps = &.{ g(), cl(.title), cm("pipe_stop"), ek("pipe_stpd") } },
.{ .name = "pipe-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_pipe", .once = true, .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a pipe (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("pipe_dele"), ek("dele_dial") } },
.{ .name = "arch-list", .kind = .data, .risk = .w, .host = .app, .path = "p_arch", .need = &.{}, .hint = "list the event archives", .steps = &.{ g(), ek("arch_head") } },
.{ .name = "arch-view", .kind = .data, .risk = .w, .host = .app, .path = "p_arch", .need = &.{.title}, .hint = "open one archive: retention, event count (--title archive)", .steps = &.{ g(), cl(.title), ek("arch_dtal") } },
.{ .name = "arch-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_arch", .hand = true, .need = &.{ .title, .opt }, .hint = "HAND: fills name, source bus and days of a new archive (--title name, --opt bus, --price days); you click create (storage costs money)", .steps = &.{ g(), c("arch_newz"), ty("arch_name", .title), sl("arch_srce", .opt), ty("arch_days", .price), ek("arch_wzrd") } },
.{ .name = "arch-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_arch", .once = true, .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of an archive (--title); you click the last delete button", .steps = &.{ g(), cl(.title), c("arch_dele"), ek("dele_dial") } },
.{ .name = "repl-list", .kind = .data, .risk = .w, .host = .app, .path = "p_repl", .need = &.{}, .hint = "list the event replays", .steps = &.{ g(), ek("repl_head") } },
.{ .name = "repl-view", .kind = .data, .risk = .w, .host = .app, .path = "p_repl", .need = &.{.title}, .hint = "open one replay: window and state (--title replay)", .steps = &.{ g(), cl(.title), ek("repl_dtal") } },
.{ .name = "repl-start", .kind = .prod, .risk = .x, .host = .app, .path = "p_repl", .hand = true, .need = &.{ .title, .opt }, .hint = "HAND: fills name and source archive of a new replay (--title name, --opt archive); you set the window and click start (targets run again)", .steps = &.{ g(), c("repl_newz"), ty("repl_name", .title), sl("repl_arch", .opt), ek("repl_wzrd") } },
.{ .name = "repl-cancel", .kind = .prod, .risk = .x, .host = .app, .path = "p_repl", .need = &.{.title}, .hint = "cancel a running replay (--title replay)", .steps = &.{ g(), cl(.title), cm("repl_canc"), ek("repl_cand") } },
.{ .name = "apid-list", .kind = .data, .risk = .w, .host = .app, .path = "p_apid", .need = &.{}, .hint = "list the API destinations", .steps = &.{ g(), ek("apid_head") } },
.{ .name = "conn-list", .kind = .data, .risk = .w, .host = .app, .path = "p_conn", .need = &.{}, .hint = "list the connections (names only, never secrets)", .steps = &.{ g(), ek("conn_head") } },
.{ .name = "endp-list", .kind = .data, .risk = .w, .host = .app, .path = "p_endp", .need = &.{}, .hint = "list the global endpoints", .steps = &.{ g(), ek("endp_head") } },
.{ .name = "regs-list", .kind = .data, .risk = .w, .host = .app, .path = "p_regs", .need = &.{}, .hint = "list the schema registries", .steps = &.{ g(), ek("regs_head") } },
.{ .name = "part-list", .kind = .data, .risk = .w, .host = .app, .path = "p_part", .need = &.{}, .hint = "list the partner event sources", .steps = &.{ g(), ek("part_head") } },
.{ .name = "log-list", .kind = .data, .risk = .w, .host = .app, .path = "p_clgp", .need = &.{}, .hint = "list the CloudWatch log groups of your targets", .steps = &.{ g(), ek("clgp_head") } },
.{ .name = "metric-view", .kind = .data, .risk = .w, .host = .app, .path = "p_cwmt", .need = &.{}, .hint = "open the CloudWatch metrics (Events namespace)", .steps = &.{ g(), ek("cwmt_head") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
