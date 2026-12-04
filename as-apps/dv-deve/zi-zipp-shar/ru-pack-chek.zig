// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Plan a folder (walk) and scan every kept text file for secret-like values
// Flo: walk > per file read (up to scan_maxk KB) > scanText > Chek (plan, finds, unscanned count)
// I/O: root folder + Conf > Chek; reads only
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const walk = @import("ru-pack-walk.zig"); const scan = @import("ru-pack-scan.zig");
pub const Chek = struct { plan: walk.Plan, finds: []scan.Find, skip_big: usize, total: u64 };
pub fn chek(allo: std.mem.Allocator, iozz: std.Io, root: []const u8, conf: cfgz.Conf) !Chek { const plan = try walk.plan(allo, iozz, root, conf); var fnd: std.ArrayList(scan.Find) = .empty; var big: usize = 0; var total: u64 = 0; const lim: u64 = @as(u64, conf.scan_maxk) * 1024; for (plan.items) |itm| { total += itm.size; if (itm.size > lim) { big += 1; continue; } const path = try std.fs.path.join(allo, &.{ root, itm.rela }); const byte = try std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(@intCast(lim))); try fnd.appendSlice(allo, try scan.scanText(allo, conf, itm.rela, byte)); } return .{ .plan = plan, .finds = fnd.items, .skip_big = big, .total = total }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
