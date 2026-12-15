// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The partner's loca-list.json (Zalo group id > city) and each product's city from it
// Flo: read data/loca-list.json (missing = empty) > refuse a bad file > city of the first post in list order whose group has one
// I/O: our data folder (caller) > Map (arena owned); typed BadLoca with one log line; never a default city
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .file = "loca-list.json", .maxz = 1 << 20, .locamax = 100 };
pub const Grou = struct { name: []const u8 = "", loca: []const u8 = "" };
pub const Map = std.json.ArrayHashMap(Grou);
fn bad(what: []const u8) error{BadLoca} { logz.logz("loca", .erro, what, CF.file, "fix loca-list.json (see CONFIG.md)"); return error.BadLoca; }
pub fn pars(allo: std.mem.Allocator, byte: []const u8) !Map { const text = if (std.mem.startsWith(u8, byte, "\xEF\xBB\xBF")) byte[3..] else byte; const map = std.json.parseFromSliceLeaky(Map, allo, text, .{ .allocate = .alloc_always }) catch return bad("not a JSON object of group id to {name, loca}"); for (map.map.values()) |one| { if (one.loca.len > CF.locamax) return bad("a loca is longer than 100 characters"); } return map; }
pub fn read(allo: std.mem.Allocator, iozz: std.Io, data: []const u8) !Map { const path = try std.fs.path.join(allo, &.{ data, CF.file }); const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return bad("cannot read the file"); }; return pars(allo, byte); }
// list = the product's posts, the one that counts first (still there, newest); a group with no city is passed over
pub fn cityOf(map: Map, list: anytype) []const u8 { for (list) |one| { if (map.map.get(one.thre)) |got| { if (got.loca.len > 0) return got.loca; } } return ""; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
