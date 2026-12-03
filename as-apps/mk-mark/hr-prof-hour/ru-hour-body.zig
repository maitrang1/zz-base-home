// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Wishes to Google JSON bodies and update masks
// Flo: week to regularHours periods > upcoming special days to specialHours periods > changed attributes to an attributes body > masks
// I/O: Wish parts (caller) > JSON bytes (caller frees); wire names mirror the Google API
// ===================================================================
const std = @import("std"); const hol = @import("ru-hour-load.zig"); const datz = @import("ut-date-calc.zig");
const Tod = struct { hours: u8 = 0, minutes: u8 = 0 };
const Per = struct { openDay: []const u8, openTime: Tod, closeDay: []const u8, closeTime: Tod };
const Regu = struct { periods: []const Per };
const WrapR = struct { regularHours: Regu };
const Dat = struct { year: u16, month: u8, day: u8 };
const Spp = struct { startDate: Dat, endDate: Dat, openTime: ?Tod = null, closeTime: ?Tod = null, closed: bool };
const Sphr = struct { specialHourPeriods: []const Spp };
const WrapS = struct { specialHours: Sphr };
const Repe = struct { setValues: []const []const u8 };
const Atrb = struct { name: []const u8, values: ?[]const std.json.Value = null, repeatedEnumValue: ?Repe = null };
const WrapA = struct { name: []const u8, attributes: []const Atrb };
const CF = .{ .days = [_][]const u8{ "MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY", "SUNDAY" } };
fn todOf(mins: u16) Tod { return .{ .hours = @intCast(mins / 60), .minutes = @intCast(mins % 60) }; }
fn datOf(dayz: datz.Dayz) Dat { return .{ .year = dayz.year, .month = dayz.mont, .day = dayz.dayz }; }
fn jsonOf(allo: std.mem.Allocator, valu: anytype) ![]u8 { return std.json.Stringify.valueAlloc(allo, valu, .{ .emit_null_optional_fields = false }); }
pub fn reguBody(allo: std.mem.Allocator, week: [7][]const hol.Slot) ![]u8 { var list: std.ArrayList(Per) = .empty; for (week, 0..) |slots, indx| { for (slots) |slot| try list.append(allo, .{ .openDay = CF.days[indx], .openTime = todOf(slot.open), .closeDay = CF.days[indx], .closeTime = todOf(slot.clos) }); } return jsonOf(allo, WrapR{ .regularHours = .{ .periods = list.items } }); }
pub fn upcoming(allo: std.mem.Allocator, specs: []const hol.Spec, today: datz.Dayz) ![]const hol.Spec { var list: std.ArrayList(hol.Spec) = .empty; for (specs) |spec| { if (datz.numOf(spec.endz) >= datz.numOf(today)) try list.append(allo, spec); } std.mem.sort(hol.Spec, list.items, {}, specLess); return list.items; }
fn specLess(_: void, lhs: hol.Spec, rhs: hol.Spec) bool { const lnum = datz.numOf(lhs.star); const rnum = datz.numOf(rhs.star); if (lnum != rnum) return lnum < rnum; return lhs.slot.open < rhs.slot.open; }
pub fn speBody(allo: std.mem.Allocator, specs: []const hol.Spec, today: datz.Dayz) ![]u8 { const keep = try upcoming(allo, specs, today); var list: std.ArrayList(Spp) = .empty; for (keep) |spec| { if (spec.shut) { try list.append(allo, .{ .startDate = datOf(spec.star), .endDate = datOf(spec.endz), .closed = true }); } else { try list.append(allo, .{ .startDate = datOf(spec.star), .endDate = datOf(spec.endz), .openTime = todOf(spec.slot.open), .closeTime = todOf(spec.slot.clos), .closed = false }); } } return jsonOf(allo, WrapS{ .specialHours = .{ .specialHourPeriods = list.items } }); }
pub fn attBody(allo: std.mem.Allocator, locaz: []const u8, attrs: []const hol.Attr) ![]u8 { var list: std.ArrayList(Atrb) = .empty; for (attrs) |attr| { const name = try std.fmt.allocPrint(allo, "attributes/{s}", .{attr.name}); switch (attr.kind) { .bool => { const one = try allo.alloc(std.json.Value, 1); one[0] = .{ .bool = std.mem.eql(u8, attr.valu[0], "true") }; try list.append(allo, .{ .name = name, .values = one }); }, .enumz => { const one = try allo.alloc(std.json.Value, 1); one[0] = .{ .string = attr.valu[0] }; try list.append(allo, .{ .name = name, .values = one }); }, .repe => try list.append(allo, .{ .name = name, .repeatedEnumValue = .{ .setValues = attr.valu } }) } } return jsonOf(allo, WrapA{ .name = try std.fmt.allocPrint(allo, "{s}/attributes", .{locaz}), .attributes = list.items }); }
pub fn attMask(allo: std.mem.Allocator, attrs: []const hol.Attr) ![]u8 { var outp: std.ArrayList(u8) = .empty; for (attrs, 0..) |attr, indx| { if (indx > 0) try outp.append(allo, ','); try outp.print(allo, "attributes/{s}", .{attr.name}); } return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
