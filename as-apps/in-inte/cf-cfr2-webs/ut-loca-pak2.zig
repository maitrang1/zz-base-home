// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Label registry, second half: R2 buckets, objects, access, rules
// Flo: constant array of key + label list > joined into PACK by ut-loca-pack
// I/O: none (constants) > PACK2 rows (UNVERIFIED until cf-cfr2-webs map runs on the real site)
// ===================================================================
const Ent = struct { key: []const u8, labs: []const []const u8 };
pub const PACK2 = [_]Ent{
.{ .key = "r2zz_head", .labs = &.{ "R2 Object Storage", "R2 Overview" } }, .{ .key = "bkts_head", .labs = &.{ "Buckets", "Create bucket" } }, .{ .key = "buck_dtal", .labs = &.{ "Objects", "Settings" } },
.{ .key = "buck_name", .labs = &.{ "Bucket name", "Name" } }, .{ .key = "buck_save", .labs = &.{"Create bucket"} }, .{ .key = "buck_done", .labs = &.{ "Bucket created", "Objects" } },
.{ .key = "sett_tabz", .labs = &.{"Settings"} }, .{ .key = "sett_head", .labs = &.{ "Bucket Details", "Public access", "Public Development URL" } },
.{ .key = "metr_tabz", .labs = &.{"Metrics"} }, .{ .key = "metr_head", .labs = &.{ "Storage", "Operations", "Class A" } },
.{ .key = "objs_tabz", .labs = &.{"Objects"} }, .{ .key = "objs_head", .labs = &.{ "Upload", "Add directory", "Objects" } }, .{ .key = "objs_srch", .labs = &.{ "Search objects by prefix", "Search by prefix" } },
.{ .key = "upld_butt", .labs = &.{"Upload"} }, .{ .key = "upld_save", .labs = &.{ "Upload files", "Confirm upload" } }, .{ .key = "upld_done", .labs = &.{ "Upload complete", "Upload successful", "uploaded" } },
.{ .key = "obje_dele", .labs = &.{ "Delete", "Delete object" } },
.{ .key = "empt_butt", .labs = &.{ "Empty bucket", "Empty Bucket" } }, .{ .key = "empt_dial", .labs = &.{ "Empty bucket?", "cannot be recovered", "Are you sure" } }, .{ .key = "buck_dele", .labs = &.{ "Delete bucket", "Delete Bucket" } },
.{ .key = "pubd_enab", .labs = &.{ "Allow Access", "Allow access", "Enable r2.dev subdomain" } }, .{ .key = "pubd_dial", .labs = &.{ "Allow Public Access", "type allow", "allow" } },
.{ .key = "pubd_disa", .labs = &.{"Disable"} }, .{ .key = "pubd_boxz", .labs = &.{ "Type disallow to confirm", "disallow" } }, .{ .key = "pubd_conf", .labs = &.{"Disallow"} }, .{ .key = "pubd_done", .labs = &.{ "Not allowed", "Disallowed" } },
.{ .key = "domn_head", .labs = &.{ "Custom Domains", "Connect Domain" } }, .{ .key = "domn_newz", .labs = &.{ "Connect Domain", "Add" } }, .{ .key = "domn_name", .labs = &.{ "Domain", "Enter domain" } }, .{ .key = "domn_dial", .labs = &.{ "Add custom domain", "Domain name" } }, .{ .key = "domn_dele", .labs = &.{ "Delete Domain", "Disconnect" } }, .{ .key = "domn_conf", .labs = &.{ "Remove Domain", "Disconnect Domain" } },
.{ .key = "cors_head", .labs = &.{ "CORS Policy", "Cross-Origin Resource Sharing" } }, .{ .key = "cors_edit", .labs = &.{ "Add CORS policy", "Edit CORS policy" } }, .{ .key = "cors_dial", .labs = &.{ "AllowedOrigins", "Edit CORS policy" } },
.{ .key = "life_head", .labs = &.{ "Object lifecycle rules", "Lifecycle rules" } }, .{ .key = "life_newz", .labs = &.{ "Add rule", "Add lifecycle rule" } }, .{ .key = "life_dial", .labs = &.{ "Add lifecycle rule", "Rule name" } },
.{ .key = "notf_head", .labs = &.{ "Event notifications", "Event notification rules" } }, .{ .key = "lock_head", .labs = &.{ "Bucket lock rules", "Bucket lock" } },
.{ .key = "pric_head", .labs = &.{ "R2 pricing", "Pricing" } } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
