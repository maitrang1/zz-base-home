// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The partner's group list file and its filters
// Flo: grou-list.json > checked rows > tag filter > region rule
// I/O: JSON file [{url,name,tags,regi}] > rows (arena owned); missing = none
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .maxz = 1048576, .rows = 500 };
pub const Grou = struct { url: []const u8, name: []const u8, tags: []const []const u8 = &.{}, regi: []const u8 = "" };
fn bad(what: []const u8, whyz: []const u8) error{BadList} { logz.logz("grou", .erro, what, whyz, "fix grou-list.json"); return error.BadList; }
pub fn urlOk(url: []const u8) bool { return (std.mem.startsWith(u8, url, "https://www.facebook.com/groups/") or std.mem.startsWith(u8, url, "/groups/")) and std.mem.findAny(u8, url, " \t\r\n\"") == null; }
// one place written two ways (full or short address, trailing slash, group tracking tail) is still one place
pub fn placeOf(url: []const u8) []const u8 { const site = "https://www.facebook.com"; var out = if (std.mem.startsWith(u8, url, site)) url[site.len..] else url; if (std.mem.startsWith(u8, out, "/groups/")) out = out[0 .. std.mem.findScalar(u8, out, '?') orelse out.len]; return std.mem.trimEnd(u8, out, "/"); }
pub fn pars(allo: std.mem.Allocator, byte: []const u8) ![]const Grou { const rows = std.json.parseFromSliceLeaky([]const Grou, allo, byte, .{ .ignore_unknown_fields = false, .allocate = .alloc_always }) catch return bad("not a list of groups", "JSON, unknown key or wrong type"); if (rows.len > CF.rows) return bad("too many groups", "500 at most"); for (rows) |one| { if (!urlOk(one.url)) return bad("group url must be a facebook.com/groups/ address", one.url); if (one.name.len == 0 or std.mem.findScalar(u8, one.name, '|') != null) return bad("group name must be set, without |", one.url); } return rows; }
pub fn load(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) ![]const Grou { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch |err3| { if (err3 == error.FileNotFound) return &.{}; return bad("cannot read the group list", @errorName(err3)); }; return pars(allo, byte); }
pub fn tagHit(one: Grou, tag: []const u8) bool { if (tag.len == 0) return true; for (one.tags) |have| { if (std.ascii.eqlIgnoreCase(have, tag)) return true; } return false; }
// a group of another region is never used; a group or partner without a region has no rule
pub fn regiOk(part: []const u8, grou: []const u8) bool { return part.len == 0 or grou.len == 0 or std.ascii.eqlIgnoreCase(part, grou); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
