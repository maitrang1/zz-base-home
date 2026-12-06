// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Keep each shared folder's grants equal to its shar_mode
// Flo: wanted grants (priv none, link anyone, mail each email) > index grants by grant folder > add missing on the folder (shar_root, else the source) > drop extra > index updated; after all sources: drop grants left on a folder that is no root any more
// I/O: Net + source (caller) > Diff (added, dropped); sources with one shar_root share one grant; files inside inherit it, files moved out lose it
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const netz = @import("ru-netz-ctxz.zig"); const rows = @import("st-indx-rows.zig"); const sqli = @import("st-indx-sqli.zig"); const dfil = @import("nt-driv-file.zig");
pub const ANYO = "anyone";
pub const Diff = struct { adds: u32 = 0, drop: u32 = 0 };
pub fn wantOf(src: cfgz.Srcz) []const []const u8 { if (std.mem.eql(u8, src.shar_mode, "link")) return &.{ANYO}; if (std.mem.eql(u8, src.shar_mode, "mail")) return src.mail_list; return &.{}; }
fn inList(list: []const []const u8, item: []const u8) bool { for (list) |one| { if (std.ascii.eqlIgnoreCase(one, item)) return true; } return false; }
pub fn diffOf(allo: std.mem.Allocator, want: []const []const u8, have: []const rows.Shar) !struct { adds: []const []const u8, drop: []const rows.Shar } { var adds: std.ArrayList([]const u8) = .empty; var drop: std.ArrayList(rows.Shar) = .empty; for (want) |targ| { var got = false; for (have) |hav| { if (std.ascii.eqlIgnoreCase(hav.targ, targ)) got = true; } if (!got and !inList(adds.items, targ)) try adds.append(allo, targ); } for (have) |hav| { if (!inList(want, hav.targ)) try drop.append(allo, hav); } return .{ .adds = adds.items, .drop = drop.items }; }
pub fn applyOne(net: *netz.Net, src: cfgz.Srcz) !Diff { var out: Diff = .{}; const key = cfgz.rootOf(src); const fid = try netz.pathId(net, key); const have = try rows.sharAll(net.dbzz, net.allo, key); const dif = try diffOf(net.allo, wantOf(src), have); for (dif.adds) |targ| { const pid = try netz.retr(net, dfil.permAdd, .{ &net.ctx, fid, if (std.mem.eql(u8, targ, ANYO)) "" else targ, net.run.cfg.shar_mail_noti }); try rows.sharPut(net.dbzz, key, targ, pid); out.adds += 1; } for (dif.drop) |hav| { try netz.retr(net, dfil.permDel, .{ &net.ctx, fid, hav.perm }); try rows.sharPut(net.dbzz, key, hav.targ, ""); out.drop += 1; } return out; }
fn isRoot(srcs: []const cfgz.Srcz, key: []const u8) bool { for (srcs) |src| { if (std.mem.eql(u8, cfgz.rootOf(src), key)) return true; } return false; }
pub fn staleKeys(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, srcs: []const cfgz.Srcz) ![]const []const u8 { var out: std.ArrayList([]const u8) = .empty; for (try rows.sharKeys(dbzz, allo)) |key| { if (!isRoot(srcs, key)) try out.append(allo, key); } return out.items; }
pub fn dropStale(net: *netz.Net, srcs: []const cfgz.Srcz) !u32 { var cnt: u32 = 0; for (try staleKeys(net.dbzz, net.allo, srcs)) |key| { const fid = try netz.pathKnown(net, key); for (try rows.sharAll(net.dbzz, net.allo, key)) |hav| { if (fid) |one| { netz.retr(net, dfil.permDel, .{ &net.ctx, one, hav.perm }) catch |err| { if (err != error.NotFound and err != error.Inherited) return err; }; } try rows.sharPut(net.dbzz, key, hav.targ, ""); cnt += 1; } } return cnt; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
