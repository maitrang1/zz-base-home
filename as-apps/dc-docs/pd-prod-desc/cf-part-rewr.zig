// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One partner's settings (aa-conf-main.json in the partner data folder): AI rewrite on or off with caps, the contact line, the scrub (scrb) block
// Flo: read <partner data>/aa-conf-main.json > refuse unknown keys and bad values > rewrite: the app switch AND the partner switch decide, partner caps beat the app caps > contact line replaces every niche's cont_line
// I/O: partner data folder (caller) + Conf > Conf changed in place; missing file = all off, no contact line; bad file = BadConfig
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .file = "aa-conf-main.json", .maxz = 4096, .contz = 120 };
pub const Rew = struct { enab: bool = false, runz: ?u32 = null, dayz: ?u32 = null };
pub const Scr = struct { enab: bool = false, ai_chek: bool = false, pool: []const u8 = "", sort: bool = false };
pub const Part = struct { rewr_call: Rew = .{}, cont_line: []const u8 = "", scrb: Scr = .{} };
fn bad(what: []const u8, path: []const u8) error{BadConfig} { logz.logz("conf", .erro, what, path, "fix the partner file (see CONFIG.md, Partner file)"); return error.BadConfig; }
fn poolOk(pool: []const u8) bool { const at = std.mem.findScalar(u8, pool, ':') orelse return false; return cfgz.partOk(pool[0..at]) and cfgz.foldOk(pool[at + 1 ..]); }
pub fn pars(allo: std.mem.Allocator, byte: []const u8, path: []const u8) !Part { const bom = if (std.mem.startsWith(u8, byte, "\xEF\xBB\xBF")) byte[3..] else byte; const part = std.json.parseFromSliceLeaky(Part, allo, bom, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return bad("not valid JSON, an unknown key or a wrong value type (keys: rewr_call enab runz dayz; cont_line; scrb enab ai_chek pool sort)", path); if (part.rewr_call.runz) |one| { if (one < 1 or one > 100) return bad("rewr_call.runz is 1-100", path); } if (part.rewr_call.dayz) |one| { if (one < 1 or one > 10000) return bad("rewr_call.dayz is 1-10000", path); }
if (part.cont_line.len > CF.contz or std.mem.findAny(u8, part.cont_line, "\r\n\t") != null) return bad("cont_line is one line, up to 120 bytes", path); if (part.scrb.pool.len > 0 and !poolOk(part.scrb.pool)) return bad("scrb.pool must look like pa_...:a000/b000/c000", path); return part; }
pub fn load(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8) !Part { const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return bad("cannot read the partner file (over 4 KB?)", path); }; return pars(allo, byte, path); }
pub fn apply(conf: *cfgz.Conf, part: Part) void { if (part.cont_line.len > 0) { for (conf.nich_list.map.values()) |*one| one.cont_line = part.cont_line; } if (!conf.rewr_call.enab or !part.rewr_call.enab) { conf.rewr_call.enab = false; return; } if (part.rewr_call.runz) |one| conf.rewr_call.runz = one; if (part.rewr_call.dayz) |one| conf.rewr_call.dayz = one; }
pub fn overlay(allo: std.mem.Allocator, iozz: std.Io, conf: *cfgz.Conf, dirz: []const u8) !void { apply(conf, try load(allo, iozz, dirz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
