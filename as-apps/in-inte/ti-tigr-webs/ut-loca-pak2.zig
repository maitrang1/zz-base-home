// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Label registry, second half: buckets, objects, bucket settings
// Flo: constant array of key + label list > joined into PACK by ut-loca-pack
// I/O: none (constants) > PACK2 rows (UNVERIFIED until ti-tigr-webs map runs on the real site)
// ===================================================================
const Ent = struct { key: []const u8, labs: []const []const u8 };
pub const PACK2 = [_]Ent{
.{ .key = "bkts_head", .labs = &.{ "Buckets", "Your buckets" } }, .{ .key = "bkt_dtal", .labs = &.{ "Objects", "Settings" } }, .{ .key = "bkt_name", .labs = &.{"Bucket name"} }, .{ .key = "bkt_save", .labs = &.{"Create Bucket"} }, .{ .key = "bkt_done", .labs = &.{ "Bucket created", "is ready" } }, .{ .key = "bkt_dele", .labs = &.{"Delete bucket"} },
.{ .key = "objs_tabz", .labs = &.{"Objects"} }, .{ .key = "objs_head", .labs = &.{ "Object list", "Objects list" } }, .{ .key = "objs_srch", .labs = &.{ "Search objects", "Prefix" } }, .{ .key = "upld_butt", .labs = &.{"Upload objects"} }, .{ .key = "upld_save", .labs = &.{ "Upload files", "Start upload" } }, .{ .key = "upld_done", .labs = &.{ "Upload complete", "uploaded" } }, .{ .key = "obje_dele", .labs = &.{ "Delete object", "Delete objects" } }, .{ .key = "empt_butt", .labs = &.{"Empty bucket"} }, .{ .key = "empt_dial", .labs = &.{ "Empty bucket?", "cannot be undone" } },
.{ .key = "sett_tabz", .labs = &.{"Settings"} }, .{ .key = "sett_head", .labs = &.{ "Public Access", "Bucket Location", "Deletion Protection" } }, .{ .key = "metr_tabz", .labs = &.{"Metrics"} }, .{ .key = "metr_head", .labs = &.{ "Storage", "Requests" } },
.{ .key = "snap_tabz", .labs = &.{"Snapshots"} }, .{ .key = "snap_head", .labs = &.{ "Snapshots list", "Snapshots and Forks" } }, .{ .key = "snap_togg", .labs = &.{ "Snapshots and Forks", "Enable snapshots" } }, .{ .key = "fork_newz", .labs = &.{ "Create fork", "Fork bucket" } }, .{ .key = "fork_dial", .labs = &.{ "New fork name", "Fork this bucket" } },
.{ .key = "pubz_head", .labs = &.{ "Public Access", "Private" } }, .{ .key = "pubz_enab", .labs = &.{ "Make public", "Enable public access" } }, .{ .key = "pubz_dial", .labs = &.{ "Make bucket public?", "anyone on the internet" } }, .{ .key = "pubz_disa", .labs = &.{ "Make private", "Disable public access" } }, .{ .key = "pubz_conf", .labs = &.{ "Confirm private", "Make private now" } }, .{ .key = "pubz_done", .labs = &.{ "Bucket is private", "now private" } },
.{ .key = "shar_head", .labs = &.{ "Bucket Sharing", "Share" } },
.{ .key = "domn_head", .labs = &.{ "Custom Domains", "Domains" } }, .{ .key = "domn_newz", .labs = &.{"Add Custom Domain"} }, .{ .key = "domn_name", .labs = &.{ "Domain name", "Domain" } }, .{ .key = "domn_dial", .labs = &.{ "Connect domain", "DNS records" } }, .{ .key = "domn_dele", .labs = &.{"Remove Domain"} }, .{ .key = "domn_conf", .labs = &.{ "Confirm remove", "Remove" } },
.{ .key = "cors_head", .labs = &.{ "CORS", "CORS policy" } }, .{ .key = "cors_edit", .labs = &.{ "Edit CORS", "Edit CORS policy" } }, .{ .key = "cors_dial", .labs = &.{ "JSON editor", "CORS rules" } },
.{ .key = "life_head", .labs = &.{ "Object Lifecycle", "Lifecycle rules" } }, .{ .key = "life_newz", .labs = &.{ "Add lifecycle rule", "Add rule" } }, .{ .key = "life_dial", .labs = &.{ "New lifecycle rule", "Expiration" } },
.{ .key = "notf_head", .labs = &.{ "Object Notifications", "Notifications" } }, .{ .key = "notf_newz", .labs = &.{ "Add notification", "Add webhook" } }, .{ .key = "notf_dial", .labs = &.{ "Webhook URL", "New notification" } },
.{ .key = "lock_head", .labs = &.{"Deletion Protection"} }, .{ .key = "lock_togg", .labs = &.{"Deletion Protection"} }, .{ .key = "lock_offz", .labs = &.{ "Disable deletion protection", "Turn off protection" } }, .{ .key = "lock_dial", .labs = &.{ "Turn off deletion protection?", "Are you sure" } },
.{ .key = "tier_head", .labs = &.{ "Storage tier", "Default tier" } }, .{ .key = "tier_comb", .labs = &.{"Default tier"} }, .{ .key = "tier_save", .labs = &.{ "Save tier", "Save" } }, .{ .key = "tier_done", .labs = &.{ "Tier updated", "Saved" } },
.{ .key = "migr_head", .labs = &.{ "Data Migration", "Shadow bucket" } }, .{ .key = "migr_enab", .labs = &.{"Enable Data Migration"} }, .{ .key = "migr_dial", .labs = &.{ "Write-through", "access key" } } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
