// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Append-only audit history, one JSON line per check
// Flo: load all lines (bad line = BadHist) > append a run's rows in one write + sync > latest row per location and site
// I/O: history path (caller) > Entr list (arena owned); never rewrites old lines
// ===================================================================
const std = @import("std");
const CF = .{ .maxz = 67108864 };
pub const Entr = struct { tims: i64 = 0, runz: []const u8 = "", loca: []const u8 = "", site: []const u8 = "", urlz: []const u8 = "", stat: []const u8 = "", code: u16 = 0, from: []const u8 = "", name: []const u8 = "", addr: []const u8 = "", phon: []const u8 = "", nsim: u32 = 0, asim: u32 = 0, gnam: []const u8 = "", gadr: []const u8 = "", gphn: []const u8 = "", mesg: []const u8 = "" };
pub fn load(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) ![]Entr { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return &.{}; return err3; }; var outp: std.ArrayList(Entr) = .empty; var iter = std.mem.splitScalar(u8, byte, '\n'); while (iter.next()) |item| { const line = std.mem.trim(u8, item, " \r\t"); if (line.len == 0) continue; const entr = std.json.parseFromSliceLeaky(Entr, allo, line, .{ .ignore_unknown_fields = true, .allocate = .alloc_always }) catch return error.BadHist; if (entr.loca.len == 0 or entr.site.len == 0) return error.BadHist; try outp.append(allo, entr); } return outp.items; }
pub fn append(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, path: []const u8, list: []const Entr) !void { if (list.len == 0) return; try std.Io.Dir.cwd().createDirPath(iozz, dirz); var body: std.ArrayList(u8) = .empty; defer body.deinit(allo); for (list) |entr| { const line = try std.json.Stringify.valueAlloc(allo, entr, .{}); defer allo.free(line); try body.appendSlice(allo, line); try body.append(allo, '\n'); } var file = try std.Io.Dir.cwd().createFile(iozz, path, .{ .truncate = false, .read = true }); defer file.close(iozz); const lenz = try file.length(iozz); try file.writePositionalAll(iozz, body.items, lenz); try file.sync(iozz); }
fn sameKey(lhs: Entr, rhs: Entr) bool { return std.mem.eql(u8, lhs.loca, rhs.loca) and std.mem.eql(u8, lhs.site, rhs.site); }
pub fn latest(allo: std.mem.Allocator, list: []const Entr) ![]Entr { var outp: std.ArrayList(Entr) = .empty; for (list) |entr| { var done = false; for (outp.items) |*have| { if (sameKey(have.*, entr)) { have.* = entr; done = true; break; } } if (!done) try outp.append(allo, entr); } return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
