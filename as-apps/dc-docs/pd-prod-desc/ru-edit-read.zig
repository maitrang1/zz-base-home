// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One partner's hand edits (desc-edit.json): contact line and per-car title and caption
// Flo: read <partner data>/desc-edit.json > refuse unknown keys and long text > look a car up by its code typed any way > set the contact line on the niche
// I/O: partner data folder (caller) > Edits (arena owned); missing file = no edits; bad file = BadEdit
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .file = "desc-edit.json", .maxz = 1048576, .cont = 500, .titl = 2000, .capt = 8000 };
pub const Edit = struct { titl: []const u8 = "", capt: []const u8 = "" };
pub const Edits = struct { cont_line: []const u8 = "", cars: std.json.ArrayHashMap(Edit) = .{} };
fn badz(what: []const u8, path: []const u8) error{BadEdit} { logz.logz("edit", .erro, what, path, "see HOW-TO.md, \"Edit one partner's copy\""); return error.BadEdit; }
pub fn pars(allo: std.mem.Allocator, byte: []const u8, path: []const u8) !Edits { const bom = if (std.mem.startsWith(u8, byte, "\xEF\xBB\xBF")) byte[3..] else byte; if (!std.unicode.utf8ValidateSlice(bom)) return badz("not UTF-8", path); const edits = std.json.parseFromSliceLeaky(Edits, allo, bom, .{ .allocate = .alloc_always }) catch return badz("not valid JSON or has an unknown key", path); if (edits.cont_line.len > CF.cont) return badz("cont_line is up to 500 bytes", path); var iter = edits.cars.map.iterator(); while (iter.next()) |item| { if (item.value_ptr.titl.len > CF.titl or item.value_ptr.capt.len > CF.capt) return badz("a car title or caption is too long", path); } return edits; }
pub fn load(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8) !Edits { const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return .{}; return badz("cannot read the file", path); }; return pars(allo, byte, path); }
pub fn norm(allo: std.mem.Allocator, code: []const u8) ![]const u8 { var outp: std.ArrayList(u8) = .empty; for (code) |chr| { if (std.ascii.isAlphanumeric(chr)) try outp.append(allo, std.ascii.toUpper(chr)); } return outp.items; }
pub fn of(allo: std.mem.Allocator, edits: Edits, publ: []const u8) !Edit { if (edits.cars.map.count() == 0) return .{}; const want = try norm(allo, publ); var iter = edits.cars.map.iterator(); while (iter.next()) |item| { if (std.mem.eql(u8, try norm(allo, item.key_ptr.*), want)) return item.value_ptr.*; } return .{}; }
pub fn contSet(nich: cfgz.Nich, edits: Edits) cfgz.Nich { var outp = nich; if (edits.cont_line.len > 0) outp.cont_line = edits.cont_line; return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
