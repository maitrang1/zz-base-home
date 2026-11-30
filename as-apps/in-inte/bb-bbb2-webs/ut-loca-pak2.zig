// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Label registry, second half: buckets, lifecycle, files, lists
// Flo: constant array of key + label list > joined into PACK by ut-loca-pack
// I/O: none (constants) > PACK2 rows (UNVERIFIED until bb-bbb2-webs map runs on the real site)
// ===================================================================
const Ent = struct { key: []const u8, labs: []const []const u8 };
pub const PACK2 = [_]Ent{
.{ .key = "bkts_head", .labs = &.{ "Buckets", "B2 Cloud Storage Buckets" } }, .{ .key = "bkbz_dtal", .labs = &.{ "Bucket Settings", "Lifecycle Settings" } }, .{ .key = "bkbz_newz", .labs = &.{"Create a Bucket"} }, .{ .key = "bkbz_name", .labs = &.{ "Bucket Unique Name", "Bucket name" } }, .{ .key = "bkbz_make", .labs = &.{ "Create Bucket", "Create" } }, .{ .key = "bkbz_done", .labs = &.{ "Bucket created", "Success" } }, .{ .key = "bkbz_dele", .labs = &.{"Delete Bucket"} },
.{ .key = "bset_butt", .labs = &.{"Bucket Settings"} }, .{ .key = "bset_head", .labs = &.{ "Bucket Info", "Bucket ID" } }, .{ .key = "bset_save", .labs = &.{ "Update Bucket", "Save settings" } }, .{ .key = "bset_done", .labs = &.{ "Bucket updated", "Updated" } }, .{ .key = "type_publ", .labs = &.{"Public"} }, .{ .key = "type_priv", .labs = &.{"Private"} }, .{ .key = "encr_togg", .labs = &.{ "Default Encryption", "Enable Default Encryption" } }, .{ .key = "lock_head", .labs = &.{ "Object Lock", "Default Retention" } }, .{ .key = "cors_head", .labs = &.{ "CORS Rules", "Share everything in this bucket" } },
.{ .key = "life_butt", .labs = &.{"Lifecycle Settings"} }, .{ .key = "life_head", .labs = &.{ "Lifecycle Rules", "Keep all versions" } }, .{ .key = "life_cust", .labs = &.{ "Use custom lifecycle rules", "Custom" } }, .{ .key = "life_keep", .labs = &.{"Keep all versions"} }, .{ .key = "life_days", .labs = &.{ "Days until hidden", "Days till hide" } }, .{ .key = "life_save", .labs = &.{ "Save lifecycle", "Update lifecycle" } }, .{ .key = "life_done", .labs = &.{ "Lifecycle updated", "Lifecycle saved" } },
.{ .key = "file_butt", .labs = &.{ "Upload/Download", "Browse Files" } }, .{ .key = "file_head", .labs = &.{ "Browse Files", "Upload" } }, .{ .key = "fold_newz", .labs = &.{ "Create a Folder", "New Folder" } }, .{ .key = "fold_name", .labs = &.{ "Folder name", "Name of folder" } }, .{ .key = "fold_save", .labs = &.{"Create Folder"} }, .{ .key = "fold_done", .labs = &.{ "Folder created", "Created" } }, .{ .key = "fold_dele", .labs = &.{"Delete Folder"} }, .{ .key = "fold_conf", .labs = &.{ "Remove Files", "Confirm" } },
.{ .key = "file_dele", .labs = &.{"Delete File"} }, .{ .key = "finf_head", .labs = &.{ "File Information", "File ID" } }, .{ .key = "link_butt", .labs = &.{ "Get Share Link", "Share" } }, .{ .key = "link_head", .labs = &.{ "Share link", "Friendly URL" } },
.{ .key = "snap_butt", .labs = &.{"Snapshots"} }, .{ .key = "snap_head", .labs = &.{ "Snapshot list", "Snapshots of" } },
.{ .key = "evnt_head", .labs = &.{ "Event Notifications", "Notification Rules" } }, .{ .key = "repl_head", .labs = &.{ "Cloud Replication", "Replication Rules" } } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
