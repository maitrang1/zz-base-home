// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One partner's AI rewrite settings (aa-conf-main.json in the partner data folder): on or off, run cap, day cap
// Flo: read <partner data>/aa-conf-main.json > refuse unknown keys and bad ranges > the app switch AND the partner switch decide > partner caps beat the app caps
// I/O: partner data folder (caller) + Conf > Conf.rewr_call changed in place; missing file = off; bad file = BadConfig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .file = "aa-conf-main.json", .maxz = 4096 };
pub const Rew = struct { enab: bool = false, runz: ?u32 = null, dayz: ?u32 = null };
pub const Part = struct { rewr_call: Rew = .{} };
fn bad(what: []const u8, path: []const u8) error{BadConfig} { logz.logz("conf", .erro, what, path, "fix the partner file (see CONFIG.md, Partner file)"); return error.BadConfig; }
pub fn pars(allo: std.mem.Allocator, byte: []const u8, path: []const u8) !Part { const bom = if (std.mem.startsWith(u8, byte, "\xEF\xBB\xBF")) byte[3..] else byte; const part = std.json.parseFromSliceLeaky(Part, allo, bom, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return bad("not valid JSON, an unknown key or a wrong value type (only rewr_call: enab runz dayz)", path); if (part.rewr_call.runz) |one| { if (one < 1 or one > 100) return bad("rewr_call.runz is 1-100", path); } if (part.rewr_call.dayz) |one| { if (one < 1 or one > 10000) return bad("rewr_call.dayz is 1-10000", path); } return part; }
pub fn load(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8) !Part { const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return bad("cannot read the partner file (over 4 KB?)", path); }; return pars(allo, byte, path); }
pub fn apply(conf: *cfgz.Conf, part: Part) void { if (!conf.rewr_call.enab or !part.rewr_call.enab) { conf.rewr_call.enab = false; return; } if (part.rewr_call.runz) |one| conf.rewr_call.runz = one; if (part.rewr_call.dayz) |one| conf.rewr_call.dayz = one; }
pub fn overlay(allo: std.mem.Allocator, iozz: std.Io, conf: *cfgz.Conf, dirz: []const u8) !void { if (!conf.rewr_call.enab) return; apply(conf, try load(allo, iozz, dirz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
