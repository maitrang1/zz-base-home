// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read-only source: the pt-prod-temp spec sheet of each product (trim, gear, fuel, engine, seats, body, drive, origin, battery owner and kWh), shared by all partners
// Flo: facts with a sheet link (spec_iden, not a fall-back) > one lookup per sheet in table spev > Spec codes on the Fact; no sheet, no DB or a bad DB = the Fact keeps an empty Spec; a "base" sheet proves no trim or drive, and engine, gear or fuel only when its same_list names them (electric stays: the model proves it; the gear the seller wrote stays)
// I/O: pt SQLite path + Facts (caller) > Facts changed in place (arena owned text); never writes
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const tmpl = @import("ru-copy-tmpl.zig"); const logz = @import("lo-logz-line.zig");
const SQ = .{ .vals = "SELECT name, valu FROM spev WHERE spec_iden = ?1;" };
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
fn eq(one: []const u8, two: []const u8) bool { return std.mem.eql(u8, one, two); }
fn warn(what: []const u8, path: []const u8) void { logz.logz("spec", .warn, what, path, "titles use no sheet values until pt-prod-temp is readable"); }
// one sheet's values onto a Spec: only the 11 names the title and caption use
fn specSet(spec: *tmpl.Spec, keyz: []const u8, valu: []const u8) void { if (eq(keyz, "trim_name")) spec.trim = valu else if (eq(keyz, "gear_type")) spec.gear = valu else if (eq(keyz, "fuel_type")) spec.fuel = valu else if (eq(keyz, "engn_size")) spec.engn = valu else if (eq(keyz, "seat_coun")) spec.seat = valu else if (eq(keyz, "batt_owne")) spec.owne = valu else if (eq(keyz, "batt_kwhz")) spec.kwhz = valu else if (eq(keyz, "body_type")) spec.body = valu else if (eq(keyz, "driv_type")) spec.driv = valu else if (eq(keyz, "orig_type")) spec.orig = valu else if (eq(keyz, "same_list")) spec.same = valu; }
fn baseOf(iden: []const u8) bool { var iter = std.mem.splitScalar(u8, iden, '|'); _ = iter.next(); _ = iter.next(); return std.ascii.eqlIgnoreCase(iter.next() orelse "", "base"); }
// same_list names the fields that are the same on every version of this model year: a base sheet keeps only those
fn same(spec: *const tmpl.Spec, name: []const u8) bool { var iter = std.mem.tokenizeAny(u8, spec.same, " ,"); while (iter.next()) |one| { if (eq(one, name)) return true; } return false; }
fn bare(spec: *tmpl.Spec, gear: []const u8) void { spec.trim = ""; spec.driv = ""; if (!same(spec, "engn_size")) spec.engn = ""; const said = tmpl.gearCode(gear); if (said.len > 0) spec.gear = said else if (!same(spec, "gear_type")) spec.gear = ""; if (!same(spec, "fuel_type") and !std.ascii.eqlIgnoreCase(spec.fuel, "elec")) spec.fuel = ""; }
pub fn attach(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8, facts: []tmpl.Fact) !void { if (!fileHas(iozz, path)) return warn("pt-prod-temp DB not found", path); var dbzz = sq.Db.openRo(path) catch return warn("pt-prod-temp DB cannot be opened", path); defer dbzz.close(); var stm = dbzz.prep(SQ.vals) catch return warn("pt-prod-temp DB has no spev table", path); defer stm.fini();
for (facts) |*one| { if (one.spec.iden.len == 0 or one.spec.fall) continue; stm.reset(); try stm.bindText(1, one.spec.iden); var spec = one.spec; while (try stm.step()) specSet(&spec, stm.colText(0), try allo.dupe(u8, stm.colText(1))); if (baseOf(spec.iden)) bare(&spec, one.gear); one.spec = spec; } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
