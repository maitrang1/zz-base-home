// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Photo row to Google media create JSON
// Flo: format PHOTO > category > upload ref > caption only when set
// I/O: Phot + resource name (caller) > JSON text (arena owned)
// ===================================================================
const std = @import("std"); const phoz = @import("ru-phot-load.zig");
const Asso = struct { category: []const u8 };
const Dref = struct { resourceName: []const u8 };
const Medi = struct { mediaFormat: []const u8 = "PHOTO", locationAssociation: Asso, dataRef: Dref, description: ?[]const u8 = null };
pub fn bodyBuil(allo: std.mem.Allocator, phot: phoz.Phot, rnam: []const u8) ![]u8 { const medi: Medi = .{ .locationAssociation = .{ .category = phot.cate }, .dataRef = .{ .resourceName = rnam }, .description = if (phot.desc.len > 0) phot.desc else null }; return std.json.Stringify.valueAlloc(allo, medi, .{ .emit_null_optional_fields = false }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
