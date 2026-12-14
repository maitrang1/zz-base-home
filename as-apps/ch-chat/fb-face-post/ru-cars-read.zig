// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read one car file into the exact words of Facebook's vehicle form
// Flo: KEY: value lines > every value checked against the form's options > a bad or missing one is named, never guessed
// I/O: path + partner location > Car; BadCar with a log line
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
// kmin: the form's lowest mileage; big: Facebook refuses such a price typed in full (fb-face-webs drops three zeros)
const CF = .{ .maxz = 4096, .word = 60, .kmin = 300, .kmax = 9_999_999, .yold = 1980, .ynew = 2100, .big = 1_000_000_000 };
pub const Car = struct { year: []const u8, make: []const u8, model: []const u8, km: []const u8, body: []const u8, cond: []const u8, fuel: []const u8, trans: []const u8, loc: []const u8, raised: bool = false };
const KEYS = [_][]const u8{ "BRAND", "MODEL", "YEAR", "ODO_KM", "BODY_STYLE", "FUEL_TYPE", "TRANSMISSION", "CONDITION", "LOCATION" };
// each pair: what the file may say > the form's option
const BODY = [_][2][]const u8{ .{ "Coupe", "Coupe" }, .{ "Truck", "Truck" }, .{ "Pickup", "Truck" }, .{ "Sedan", "Sedan" }, .{ "Hatchback", "Hatchback" }, .{ "SUV", "SUV" }, .{ "Convertible", "Convertible" }, .{ "Wagon", "Wagon" }, .{ "Minivan", "Minivan" }, .{ "MPV", "Minivan" } };
const FUEL = [_][2][]const u8{ .{ "Diesel", "Diesel" }, .{ "Electric", "Electric" }, .{ "Gasoline", "Gasoline" }, .{ "Flex", "Flex" }, .{ "Hybrid", "Hybrid" }, .{ "Petrol", "Petrol" }, .{ "Plug-in hybrid", "Plug-in hybrid" } };
const GEAR = [_][2][]const u8{ .{ "Automatic", "Automatic transmission" }, .{ "Automatic transmission", "Automatic transmission" }, .{ "CVT", "Automatic transmission" }, .{ "DCT", "Automatic transmission" }, .{ "Manual", "Manual transmission" }, .{ "Manual transmission", "Manual transmission" } };
const COND = [_][2][]const u8{ .{ "Excellent", "Excellent" }, .{ "Very good", "Very good" }, .{ "Good", "Good" }, .{ "Fair", "Fair" }, .{ "Poor", "Poor" } };
fn badz(whyz: []const u8, what: []const u8) error{BadCar} { logz.logz("cars", .erro, whyz, what, "see HOW-TO.md, \"The car file\""); return error.BadCar; }
fn pick(list: []const [2][]const u8, val: []const u8, key: []const u8) ![]const u8 { for (list) |one| { if (std.ascii.eqlIgnoreCase(one[0], val)) return one[1]; } return badz("not an option of the form", key); }
fn digits(val: []const u8) ?u64 { if (val.len == 0) return null; for (val) |chr| { if (!std.ascii.isDigit(chr)) return null; } return std.fmt.parseInt(u64, val, 10) catch null; }
pub fn parse(allo: std.mem.Allocator, text: []const u8, loca: []const u8) !Car { var vals: [KEYS.len][]const u8 = @splat(""); const bom = if (std.mem.startsWith(u8, text, "\xEF\xBB\xBF")) text[3..] else text; if (!std.unicode.utf8ValidateSlice(bom)) return badz("not UTF-8", "car file");
var itr = std.mem.splitScalar(u8, bom, '\n'); while (itr.next()) |raw| { const line = std.mem.trim(u8, raw, " \t\r"); if (line.len == 0 or line[0] == '#') continue; const cut = std.mem.findScalar(u8, line, ':') orelse return badz("a line is not KEY: value", line); const key = std.mem.trim(u8, line[0..cut], " \t"); const at = for (KEYS, 0..) |one, idx| { if (std.ascii.eqlIgnoreCase(one, key)) break idx; } else return badz("unknown key", key); if (vals[at].len > 0) return badz("key given twice", key); vals[at] = std.mem.trim(u8, line[cut + 1 ..], " \t"); if (vals[at].len > CF.word) return badz("value too long", key); }
for (KEYS[0 .. KEYS.len - 1], 0..) |key, idx| { if (vals[idx].len == 0) return badz("missing", key); }
const loc = if (vals[8].len > 0) vals[8] else loca; if (loc.len == 0) return badz("missing (or set loca for the partner)", "LOCATION");
const year = digits(vals[2]) orelse return badz("not a year", "YEAR"); if (year < CF.yold or year > CF.ynew) return badz("not a year", "YEAR");
const km = digits(vals[3]) orelse return badz("digits only, no dots or commas", "ODO_KM"); if (km > CF.kmax) return badz("too big", "ODO_KM");
return .{ .year = try allo.dupe(u8, vals[2]), .make = try allo.dupe(u8, vals[0]), .model = try allo.dupe(u8, vals[1]), .km = try std.fmt.allocPrint(allo, "{d}", .{@max(km, CF.kmin)}), .body = try pick(&BODY, vals[4], "BODY_STYLE"), .fuel = try pick(&FUEL, vals[5], "FUEL_TYPE"), .trans = try pick(&GEAR, vals[6], "TRANSMISSION"), .cond = try pick(&COND, vals[7], "CONDITION"), .loc = try allo.dupe(u8, loc), .raised = km < CF.kmin }; }
pub fn read(allo: std.mem.Allocator, iozz: std.Io, path: []const u8, loca: []const u8) !Car { const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(CF.maxz)) catch return badz("cannot read the car file (missing or too big)", path); return parse(allo, byte, loca); }
pub fn title(allo: std.mem.Allocator, car: Car) ![]const u8 { return std.fmt.allocPrint(allo, "{s} {s} {s}", .{ car.year, car.make, car.model }); }
// what the preview shows, including every value the app changes
pub fn show(allo: std.mem.Allocator, car: Car, price: []const u8) ![]const u8 { const big = (std.fmt.parseInt(u64, price, 10) catch 0) >= CF.big; return std.fmt.allocPrint(allo, "car: {s} {s} {s} | {s} km{s} | {s} | {s} | {s} | {s} | {s} | price {s}{s}", .{ car.year, car.make, car.model, car.km, if (car.raised) " (raised to the form's minimum)" else "", car.body, car.cond, car.fuel, car.trans, car.loc, price, if (big) " (typed without the last three zeros: a form rule)" else "" }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
