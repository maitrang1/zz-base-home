// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Apply every category rule to every product; compare a fresh result with the saved one
// Flo: pm products > per category: group = the product's group chats by name, spec:<field> = its sheet value, else a product field > one row per value
// I/O: Dirs + niche rules > Memb rows (arena owned); a needed source that is missing is an error
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const src = @import("st-srcz-read.zig"); const rule = @import("ru-part-rule.zig"); const st = @import("st-part-sqli.zig");
pub const Built = struct { prod: []const src.Prod, rows: []const st.Memb };
pub const Diff = struct { miss: []const st.Memb, stale: []const st.Memb };
const Env = struct { allo: std.mem.Allocator, iozz: std.Io, dirz: dirs.Dirs };
// every group name per product; chats that are not groups give nothing
fn groupMap(env: Env) !std.StringHashMapUnmanaged(std.ArrayList([]const u8)) { var name: std.StringHashMapUnmanaged([]const u8) = .empty; for (try src.groupList(env.allo, env.iozz, env.dirz.zadb)) |one| try name.put(env.allo, one.keyz, rule.clean(one.valu)); var outp: std.StringHashMapUnmanaged(std.ArrayList([]const u8)) = .empty; for (try src.postList(env.allo, env.iozz, env.dirz.pmdb)) |post| { const grup = name.get(post.chat) orelse continue; const got = try outp.getOrPut(env.allo, post.priv); if (!got.found_existing) got.value_ptr.* = .empty; for (got.value_ptr.items) |have| { if (std.mem.eql(u8, have, grup)) break; } else try got.value_ptr.append(env.allo, grup); } return outp; }
fn cateAdd(env: Env, outp: *std.ArrayList(st.Memb), prods: []const src.Prod, name: []const u8, cate: cfgz.Cate) !void {
if (std.mem.eql(u8, cate.from, "group")) { const grups = try groupMap(env); for (prods) |one| { const got = grups.get(one.priv); const valz: []const []const u8 = if (got) |lst| lst.items else &.{rule.UNKN}; for (valz) |valu| try outp.append(env.allo, .{ .priv = one.priv, .publ = one.publ, .cate = name, .valu = valu }); } return; }
var shet: std.StringHashMapUnmanaged([]const u8) = .empty; const spec = cfgz.specName(cate.from); if (spec) |field| { for (try src.sheetList(env.allo, env.iozz, env.dirz.ptdb, field)) |pair| try shet.put(env.allo, pair.keyz, pair.valu); }
for (prods) |one| { const valu = if (spec != null) rule.clean(shet.get(one.spec) orelse "") else try rule.fieldOf(env.allo, one, cate); try outp.append(env.allo, .{ .priv = one.priv, .publ = one.publ, .cate = name, .valu = valu }); } }
pub fn build(allo: std.mem.Allocator, iozz: std.Io, dirz: dirs.Dirs, nich: cfgz.Nich) !Built { const env: Env = .{ .allo = allo, .iozz = iozz, .dirz = dirz }; const prods = try src.prodList(allo, iozz, dirz.pmdb); var outp: std.ArrayList(st.Memb) = .empty; var iter = nich.cate_list.map.iterator(); while (iter.next()) |item| try cateAdd(env, &outp, prods, item.key_ptr.*, item.value_ptr.*); return .{ .prod = prods, .rows = outp.items }; }
fn keyOf(allo: std.mem.Allocator, one: st.Memb) ![]const u8 { return std.fmt.allocPrint(allo, "{s}\x1f{s}\x1f{s}\x1f{s}", .{ one.priv, one.publ, one.cate, one.valu }); }
fn absent(allo: std.mem.Allocator, have: []const st.Memb, want: []const st.Memb) ![]const st.Memb { var seen: std.StringHashMapUnmanaged(void) = .empty; for (have) |one| try seen.put(allo, try keyOf(allo, one), {}); var outp: std.ArrayList(st.Memb) = .empty; for (want) |one| { if (!seen.contains(try keyOf(allo, one))) try outp.append(allo, one); } return outp.items; }
// miss = should be saved and is not; stale = saved and no longer true
pub fn diff(allo: std.mem.Allocator, saved: []const st.Memb, fresh: []const st.Memb) !Diff { return .{ .miss = try absent(allo, saved, fresh), .stale = try absent(allo, fresh, saved) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
