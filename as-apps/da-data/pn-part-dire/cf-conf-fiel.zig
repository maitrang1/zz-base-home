// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Locked partner field list: key names and value types for meta
// Flo: key > conf fiel_list (or built-in list) > type or null > check one value by type > task_done holds at most one item
// I/O: Conf + meta object (top-level keys) > ok or BadMeta
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const logz = @import("lo-logz-line.zig");
const CF = .{ .onez = "task_done" };
const Pair = struct { []const u8, []const u8 };
const DFLT = [_]Pair{
.{ "kind", "text" }, .{ "lega_name", "text" }, .{ "trad_name", "text" }, .{ "disp_name", "text" }, .{ "alia_list", "list" }, .{ "sour_name", "text" }, .{ "dupe_keyz", "text" },
.{ "lega_form", "text" }, .{ "regi_ctry", "text" }, .{ "regi_numb", "text" }, .{ "taxz_iden", "text" }, .{ "vatz_iden", "text" }, .{ "leiz_iden", "text" }, .{ "duns_iden", "text" }, .{ "foun_date", "date" }, .{ "indu_code", "text" }, .{ "size_band", "text" }, .{ "webs_urlz", "text" },
.{ "firs_name", "text" }, .{ "midd_name", "text" }, .{ "last_name", "text" }, .{ "nick_name", "text" }, .{ "birt_date", "date" }, .{ "gend", "text" }, .{ "titl", "text" }, .{ "salu", "text" }, .{ "role", "text" }, .{ "empl_iden", "text" }, .{ "lang", "text" }, .{ "phot_urlz", "text" }, .{ "docu_numb", "text" },
.{ "addr_regi", "obje" }, .{ "addr_bill", "obje" }, .{ "addr_ship", "obje" },
.{ "chat_iden", "text" }, .{ "soci_urlz", "list" }, .{ "pref_chan", "text" }, .{ "pers_list", "list" },
.{ "pare_iden", "text" }, .{ "root_iden", "text" }, .{ "chil_list", "list" }, .{ "bran_list", "list" }, .{ "memb_list", "list" }, .{ "owne_list", "list" }, .{ "repo_iden", "text" },
.{ "role_list", "list" }, .{ "tier", "text" }, .{ "cate", "text" }, .{ "ownr_iden", "text" },
.{ "bank_ibaz", "text" }, .{ "bank_swif", "text" }, .{ "curr", "text" }, .{ "payt_term", "text" }, .{ "payt_meth", "text" }, .{ "cred_limi", "real" }, .{ "taxz_stat", "text" }, .{ "comm_rate", "real" }, .{ "with_rate", "real" },
.{ "agre_iden", "text" }, .{ "star_date", "date" }, .{ "stop_date", "date" }, .{ "rene_date", "date" }, .{ "slaz", "text" }, .{ "terr", "text" }, .{ "pric_list", "list" }, .{ "sign_list", "list" },
.{ "kycz_stat", "text" }, .{ "bene_list", "list" }, .{ "sanc_stat", "text" }, .{ "sanc_date", "date" }, .{ "peps_stat", "text" }, .{ "medi_stat", "text" }, .{ "taxf_form", "text" }, .{ "form_cert", "text" }, .{ "insu_cert", "text" }, .{ "insu_date", "date" }, .{ "lice_list", "list" }, .{ "risk_scor", "real" }, .{ "cons_flag", "bool" }, .{ "rete_date", "date" },
.{ "last_cont", "date" }, .{ "orde_coun", "inte" }, .{ "tick_coun", "inte" }, .{ "trai_stat", "text" }, .{ "rati", "real" }, .{ "note", "text" }, .{ "tags", "list" }, .{ "atta_list", "list" },
.{ "task_next", "list" }, .{ "task_done", "list" }, .{ "pers_note", "text" }, .{ "shor_dema", "text" }, .{ "long_dema", "text" }, .{ "buyi_stag", "text" }, .{ "date_next", "date" },
};
pub fn fielTyp(conf: cfgz.Conf, keyz: []const u8) ?[]const u8 { if (conf.fiel_list) |lisz| { const valu = lisz.object.get(keyz) orelse return null; return valu.string; } for (DFLT) |pair| { if (std.mem.eql(u8, pair[0], keyz)) return pair[1]; } return null; }
fn dateOkay(text: []const u8) bool { if (text.len != 10 or text[4] != '-' or text[7] != '-') return false; const yean = std.fmt.parseInt(u16, text[0..4], 10) catch return false; const mont = std.fmt.parseInt(u8, text[5..7], 10) catch return false; const dayz = std.fmt.parseInt(u8, text[8..10], 10) catch return false; return yean > 0 and mont >= 1 and mont <= 12 and dayz >= 1 and dayz <= 31; }
pub fn typeOkay(typz: []const u8, valu: std.json.Value) bool { if (std.mem.eql(u8, typz, "text")) return valu == .string; if (std.mem.eql(u8, typz, "inte")) return valu == .integer; if (std.mem.eql(u8, typz, "real")) return valu == .integer or valu == .float or valu == .number_string; if (std.mem.eql(u8, typz, "bool")) return valu == .bool; if (std.mem.eql(u8, typz, "date")) return valu == .string and dateOkay(valu.string); if (std.mem.eql(u8, typz, "list")) return valu == .array; if (std.mem.eql(u8, typz, "obje")) return valu == .object; return false; }
pub fn fielChek(conf: cfgz.Conf, meta: std.json.Value) !void { var iter = meta.object.iterator(); while (iter.next()) |item| { if (item.value_ptr.* == .null) continue; const typz = fielTyp(conf, item.key_ptr.*) orelse { logz.logz("meta", .erro, "key not in the field list", item.key_ptr.*, "use a listed key or add it to fiel_list"); return error.BadMeta; }; if (!typeOkay(typz, item.value_ptr.*)) { logz.logz("meta", .erro, "wrong value type for key", item.key_ptr.*, typz); return error.BadMeta; } if (std.mem.eql(u8, item.key_ptr.*, CF.onez) and item.value_ptr.* == .array and item.value_ptr.array.items.len > 1) { logz.logz("meta", .erro, "key keeps only the last item, got more", item.key_ptr.*, "send a list of one item"); return error.BadMeta; } } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
