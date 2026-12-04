// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Append-only upload ledger, one JSON line per state change
// Flo: read lines > latest line per key wins > append pend before a call, sent or fail or unsu after > count caps by local day
// I/O: ledger path + Entr (caller) > Entr list, cap counts; file only grows
// ===================================================================
const std = @import("std"); const datz = @import("ut-date-calc.zig");
const CF = .{ .maxz = 67108864, .week = 6 };
pub const PEND = "pend"; pub const SENT = "sent"; pub const FAIL = "fail"; pub const UNSU = "unsu";
pub const Entr = struct { keyz: []const u8 = "", stat: []const u8 = "", hash: []const u8 = "", tims: i64 = 0, loca: []const u8 = "", cate: []const u8 = "", name: []const u8 = "", msgz: []const u8 = "" };
pub const Caps = struct { dayz: u32 = 0, wekz: u32 = 0 };
pub fn load(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) ![]Entr { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return &.{}; return err3; }; var outp: std.ArrayList(Entr) = .empty; var iter = std.mem.splitScalar(u8, byte, '\n'); while (iter.next()) |item| { const line = std.mem.trim(u8, item, " \r\t"); if (line.len == 0) continue; const entr = std.json.parseFromSliceLeaky(Entr, allo, line, .{ .ignore_unknown_fields = true, .allocate = .alloc_always }) catch return error.BadLedg; if (entr.keyz.len == 0) return error.BadLedg; try outp.append(allo, entr); } return outp.items; }
pub fn latest(list: []const Entr, keyz: []const u8) ?Entr { var indx = list.len; while (indx > 0) { indx -= 1; if (std.mem.eql(u8, list[indx].keyz, keyz)) return list[indx]; } return null; }
pub fn append(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, path: []const u8, entr: Entr) !void { try std.Io.Dir.cwd().createDirPath(iozz, dirz); const body = try std.json.Stringify.valueAlloc(allo, entr, .{}); defer allo.free(body); const line = try std.fmt.allocPrint(allo, "{s}\n", .{body}); defer allo.free(line); var file = try std.Io.Dir.cwd().createFile(iozz, path, .{ .truncate = false, .read = true }); defer file.close(iozz); const lenz = try file.length(iozz); try file.writePositionalAll(iozz, line, lenz); try file.sync(iozz); }
pub fn hashOf(buff: *[16]u8, payl: []const u8) []const u8 { return std.fmt.bufPrint(buff, "{x:0>16}", .{std.hash.Wyhash.hash(0, payl)}) catch ""; }
pub fn isLast(list: []const Entr, indx: usize) bool { for (list[indx + 1 ..]) |nxt| { if (std.mem.eql(u8, nxt.keyz, list[indx].keyz)) return false; } return true; }
fn counts(entr: Entr) bool { return std.mem.eql(u8, entr.stat, PEND) or std.mem.eql(u8, entr.stat, SENT) or std.mem.eql(u8, entr.stat, UNSU); }
pub fn capUse(list: []const Entr, loca: []const u8, mill: i64, offs: i32) Caps { const nowz = datz.locaOf(mill, offs).dayn; var outp: Caps = .{}; for (list, 0..) |entr, indx| { if (!isLast(list, indx) or !counts(entr) or !std.mem.eql(u8, entr.loca, loca)) continue; const dayn = datz.locaOf(entr.tims, offs).dayn; if (dayn == nowz) outp.dayz += 1; if (dayn <= nowz and dayn >= nowz - CF.week) outp.wekz += 1; } return outp; }
pub fn sentOf(allo: std.mem.Allocator, list: []const Entr, loca: []const u8) ![]Entr { var outp: std.ArrayList(Entr) = .empty; for (list, 0..) |entr, indx| { if (isLast(list, indx) and std.mem.eql(u8, entr.stat, SENT) and std.mem.eql(u8, entr.loca, loca)) try outp.append(allo, entr); } return outp.items; }
pub fn tally(list: []const Entr, stat: []const u8) u32 { var outp: u32 = 0; for (list, 0..) |entr, indx| { if (isLast(list, indx) and std.mem.eql(u8, entr.stat, stat)) outp += 1; } return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
