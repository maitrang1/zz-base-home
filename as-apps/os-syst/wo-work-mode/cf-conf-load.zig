// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Load aa-conf-main.json into typed settings with built-in defaults
// Flo: pick path (flag > beside the exe > two folders above it > ./ > ./as-apps/os-syst/wo-work-mode/) > read > parse JSON > fill missing keys with defaults
// I/O: optional path > Conf struct; an explicit bad path is an error, a missing default file is not
// ===================================================================
const std = @import("std");
const CF = .{ .maxz = 1024 * 1024, .name = "aa-conf-main.json", .nest = "as-apps/os-syst/wo-work-mode/aa-conf-main.json" };
pub const Conf = struct {
apps_data_loca: []const u8 = "as-apps/os-syst/wo-work-mode",
tena_loca_wind: []const u8 = "E:\\.zz-base-part",
tena_loca_unix: []const u8 = ".zz-base-part",
secr_home_loca: []const u8 = ".zz-base-secr",
trsh_loca_wind: []const u8 = "E:\\zz-base-home\\zz-dele-auto",
trsh_loca_unix: []const u8 = "zz-base-home/zz-dele-auto",
hook_path_main: []const u8 = "ci-flow-sync",
zigz_vers_pinz: []const u8 = "0.17.0",
wipz_ager_maxz: i64 = 1800,
sync_ager_maxz: i64 = 1800,
bkup_ager_maxz: i64 = 1800,
dril_ager_maxz: i64 = 3024000,
dril_rtoz_maxz: i64 = 900,
tail_days_minz: i64 = 14,
tail_vers_minz: []const u8 = "1.102.1",
clau_vers_minz: []const u8 = "2.1.302",
patc_days_maxz: i64 = 45,
cpuz_okay_list: []const []const u8 = &.{ "x86_64", "x86_64_v2", "generic", "apple_m1" },
devi_name_main: []const u8 = "",
prof_main: []const u8 = "t0",
chek_t0_list: []const []const u8 = &.{ "hook", "head", "tool", "cpuz", "sync", "tail", "tsfl", "lock", "patc", "esus" },
chek_box_list: []const []const u8 = &.{ "hook", "head", "tool", "cpuz", "sync", "bkup", "bknt", "dril", "tail", "tsfl", "lock", "patc", "clfl" },
chek_ci_list: []const []const u8 = &.{ "hook", "tool", "cpuz" },
doct_acpt_list: []const []const u8 = &.{},
wipz_remo_list: []const []const u8 = &.{},
wipz_file_maxz: u64 = 10485760,
wipz_rest_tagz: []const u8 = "wipz-held",
dril_mirr_dirz: []const u8 = "",
bkup_list_file: []const u8 = "mo-modu/mo-core/bk-back-modu/bk-stat-list.txt",
bkup_dbzz_list: []const []const u8 = &.{},
bkup_docs_list: []const []const u8 = &.{ "do-", "aa-todo-", "ag-agen", "sk-skil-", "rn-rena-hist", "CLAUDE.md", "AGENTS.md" },
bkup_tagz_stat: []const u8 = "stat",
bkup_tagz_nigh: []const u8 = "nigh",
docs_gitd_name: []const u8 = ".zz-base-docs.git",
docs_remo_list: []const []const u8 = &.{ "origin", "mirr" },
rels_keyz_file: []const u8 = ".ssh/id_ed25519_sign.pub",
beat_urlz_file: []const u8 = "",
beat_chek_list: []const []const u8 = &.{"docs"},
beat_ager_maxz: i64 = 3600,
sync_bran_main: []const u8 = "main",
sync_remo_list: []const []const u8 = &.{ "origin", "mirr" },
sync_deny_list: []const []const u8 = &.{},
sync_quie_secz: i64 = 120,
sync_file_cntz: usize = 200,
sync_file_maxz: u64 = 10485760,
sync_tryz_maxz: u32 = 3,
sync_dele_file: usize = 50,
sync_dele_pcnt: usize = 50,
ci_bran_main: []const u8 = "main",
ci_gitl_proj: []const u8 = "dinhthimaitrang1%2Fzz-base-home",
ci_mirr_grac: i64 = 900,
ci_deps_ager: i64 = 604800,
ci_test_list: []const []const u8 = &.{ "as-apps/os-syst/wo-work-mode/build.zig", "ac-auto-task/build.zig" },
bknt_ager_maxz: i64 = 100800,
vaul_gitd_name: []const u8 = ".zz-base-encr",
vaul_remo_list: []const []const u8 = &.{ "origin", "mirr" },
vaul_bran_main: []const u8 = "main",
vaul_bund_name: []const u8 = "bund-secr.tar.age",
vaul_idzz_name: []const u8 = "id.age",
vaul_reci_name: []const u8 = "recipients.txt",
vaul_idzz_loca: []const u8 = "as-apps/os-syst/wo-work-mode/vaul-id.txt",
vaul_base_loca: []const u8 = "base",
vaul_excl_list: []const []const u8 = &.{ "base/", "tree-base/", "zz-dele-auto/", "vaul-id*", "**/logs/", "*.log", "*.db-wal", "*.db-shm", "*.db-journal", "*.part" },
vaul_reti_list: []const []const u8 = &.{},
vaul_tiez_secz: i64 = 120,
vaul_bigz_file: usize = 50,
vaul_dele_pcnt: usize = 50,
vaul_move_minz: u64 = 1,
vaul_file_maxz: u64 = 10485760,
vaul_repo_maxz: u64 = 524288000,
vaul_tryz_maxz: u32 = 3,
part_gitd_name: []const u8 = ".zz-base-part-encr",
part_remo_list: []const []const u8 = &.{ "origin", "mirr" },
part_bran_main: []const u8 = "main",
part_incl_list: []const []const u8 = &.{ "pn-part-data/", "as-apps/da-data/pn-part-dire/", "as-apps/op-oper/pt-prod-temp/", "as-apps/ws-webs/sc-scra-webs/", "as-apps/ch-chat/zl-zalo-mess/", "as-apps/ai-mind/vi-text-clea/" },
part_extn_list: []const []const u8 = &.{ ".db", ".txt", ".json", ".jsonl", ".ndj", ".ndjson", ".csv" },
part_excl_list: []const []const u8 = &.{ "**/zig-cache*/", "**/zz-dele-auto/", "**/prof/", "**/*-prof/", "**/back/", "**/logs/", "**/social-in/", "**/trash/", "lock.txt", "*-bak-*" },
part_tiez_secz: i64 = 120,
part_bigz_file: usize = 1000,
part_dele_file: usize = 50,
part_dele_pcnt: usize = 30,
part_file_maxz: u64 = 10485760,
part_repo_maxz: u64 = 1073741824,
part_tryz_maxz: u32 = 3,
kill_step_list: []const []const []const u8 =&.{ &.{ "gh", "variable", "set", "AGEN_ENAB", "--body", "false" }, &.{ "sudo", "-n", "-u", "agen", "claude", "auth", "logout" } },
};
pub fn confParse(allo: std.mem.Allocator, data: []const u8) !Conf { return std.json.parseFromSliceLeaky(Conf, allo, data, .{ .ignore_unknown_fields = true, .allocate = .alloc_always }); }
pub fn confLoad(allo: std.mem.Allocator, iozz: std.Io, path: ?[]const u8) !Conf {
if (path) |explicit| {
const data = try std.Io.Dir.cwd().readFileAlloc(iozz, explicit, allo, .limited(CF.maxz));
return confParse(allo, data);
}
if (exeConf(allo, iozz)) |data| return confParse(allo, data);
const cand = [_][]const u8{ CF.name, CF.nest };
for (cand) |item| {
const data = std.Io.Dir.cwd().readFileAlloc(iozz, item, allo, .limited(CF.maxz)) catch continue;
return confParse(allo, data);
}
return .{};
}
// the installed copy (~/.zz-base-bins) has no config beside it: it looks in the repo app folder instead
fn homeDirz(allo: std.mem.Allocator, dirz: []const u8) []const u8 { if (!std.mem.eql(u8, std.fs.path.basename(dirz), ".zz-base-bins")) return dirz; const home = std.fs.path.dirname(dirz) orelse return dirz; const repo = if (@import("builtin").os.tag == .windows) "E:/zz-base-home" else std.fs.path.join(allo, &.{ home, "zz-base-home" }) catch return dirz; return std.fs.path.join(allo, &.{ repo, "as-apps/os-syst/wo-work-mode" }) catch dirz; }
fn exeConf(allo: std.mem.Allocator, iozz: std.Io) ?[]u8 {
const dirz = std.process.executableDirPathAlloc(iozz, allo) catch return null;
return exeConfIn(allo, iozz, homeDirz(allo, dirz));
}
pub fn exeConfIn(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8) ?[]u8 {
const rels = [_][]const u8{ CF.name, "../../" ++ CF.name };
for (rels) |rel| {
const path = std.fs.path.join(allo, &.{ dirz, rel }) catch continue;
return std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch continue;
}
return null;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
