// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Job rows: groups, locations, group tokens, transfer
// Flo: one row per dashboard action > steps name a label key (ut-loca-pack) and an argument slot
// I/O: none (constants) > []Job (joined in ru-jobs-tabl)
// ===================================================================
const t = @import("ru-jobs-type.zig"); const Job = t.Job; const g = t.g; const c = t.c; const cn = t.cn; const cm = t.cm; const cl = t.cl; const ty = t.ty; const ek = t.ek; const sl = t.sl;
pub const ROWS = [_]Job{
.{ .name = "group-list", .kind = .prod, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "list your groups: name, locations, version", .steps = &.{ g(), cn("navi_grps"), ek("grpz_newz") } },
.{ .name = "group-view", .kind = .prod, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "open one group (--title group name)", .steps = &.{ g(), cn("navi_grps"), cl(.title), ek("grpz_dtal") } },
.{ .name = "group-create", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "create a group (--title name, optional --opt location code like ams or iad); its databases live there", .steps = &.{ g(), cn("navi_grps"), c("grpz_newz"), ty("grpz_name", .title), sl("grpz_loca", .opt), cm("grpz_make"), ek("grpz_done") } },
.{ .name = "group-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the delete dialog of a group and ALL its databases (--title); you click the last delete button", .steps = &.{ g(), cn("navi_grps"), cl(.title), c("grpz_dele"), ek("dele_dial") } },
.{ .name = "location-list", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{}, .hint = "show the locations you can pick (opens the new-group box, sends nothing)", .steps = &.{ g(), cn("navi_grps"), c("grpz_newz"), ek("grpz_loca") } },
.{ .name = "group-places", .kind = .data, .risk = .w, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "show the locations of a group (--title group)", .steps = &.{ g(), cn("navi_grps"), cl(.title), ek("gloc_head") } },
.{ .name = "group-loc-add", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{ .title, .opt }, .hint = "add a location (replica) to a group (--title group, --opt location code); more locations can cost more", .steps = &.{ g(), cn("navi_grps"), cl(.title), c("gloc_addz"), sl("grpz_loca", .opt), cm("gloc_conf"), ek("gloc_done") } },
.{ .name = "group-loc-drop", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{ .title, .opt }, .hint = "remove a location from a group (--title group, --opt location code)", .steps = &.{ g(), cn("navi_grps"), cl(.title), cl(.opt), c("gloc_drop"), cm("gloc_rcon"), ek("gloc_gone") } },
.{ .name = "group-update", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .need = &.{.title}, .hint = "update a group to the latest Turso version (--title group); cannot be undone", .steps = &.{ g(), cn("navi_grps"), cl(.title), c("grpz_updt"), cm("grpz_ucon"), ek("grpz_udon") } },
.{ .name = "group-token-make", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the new group token box (--title group); you click create and copy the token yourself (it shows once)", .steps = &.{ g(), cn("navi_grps"), cl(.title), c("gptk_make"), ek("gptk_dial") } },
.{ .name = "group-token-reset", .kind = .acce, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the invalidate-all-tokens dialog of a group (--title); every app using old tokens stops; you click the last button", .steps = &.{ g(), cn("navi_grps"), cl(.title), c("gptk_rese"), ek("dele_dial") } },
.{ .name = "group-transfer", .kind = .prod, .risk = .x, .host = .app, .path = "p_home", .hand = true, .need = &.{.title}, .hint = "HAND: opens the transfer box of a group to another organization (--title); you pick the target and click the last button", .steps = &.{ g(), cn("navi_grps"), cl(.title), c("grpz_tran"), ek("grpz_tdia") } },
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
