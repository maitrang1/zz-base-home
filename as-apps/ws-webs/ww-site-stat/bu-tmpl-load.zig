// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Find a layout, partial or component, site first
// Flo: name check > cache ? hit : source/<kind>/<name>.html ? read : kit <kind>/<name>.html ? read : null > cache
// I/O: io, arena, site source folder, kit_dir, kind (templates | partials | components), name > ?Src{ text, file }
// ===================================================================
pub const std = @import("std");
pub const fa = @import("fs-file-atom.zig");
pub const kd = @import("st-kitz-data.zig");
pub const sc = @import("cf-site-conf.zig");
pub const ti = @import("bu-toke-inje.zig");
pub const CF = .{ .max = @as(usize, 4 << 20) };
pub const Tpl = struct {
io: std.Io,
a: std.mem.Allocator,
src_dir: []const u8,
kit_dir: []const u8,
cache: std.StringHashMapUnmanaged(?ti.Src) = .empty,
pub fn get(t: *Tpl, kind: []const u8, name: []const u8) !?ti.Src {
if (!sc.nameOk(name)) return null;
const key = try std.mem.concat(t.a, u8, &.{ kind, "/", name, ".html" });
if (t.cache.get(key)) |hit| return hit;
var found: ?ti.Src = null;
const own = try fa.under(t.a, t.src_dir, key);
if (try fa.readOpt(t.io, t.a, own, CF.max)) |text| {
found = .{ .text = text, .file = try std.mem.concat(t.a, u8, &.{ "source/", key }) };
} else if (try kd.get(t.io, t.a, t.kit_dir, key)) |text| {
found = .{ .text = text, .file = try std.mem.concat(t.a, u8, &.{ "kit/", key }) };
}
try t.cache.put(t.a, key, found);
return found;
}
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
