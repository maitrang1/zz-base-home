# UPDATE

## 2026-12-15 (0.4.0)
1. New: `car <code>` saves one car's form, description and photo list for a Marketplace listing.

## 2026-12-15 (0.3.0)
1. Added: Zalo chats as a source (`zalo_*` tables). The database holds private chats and stays on this device; `sale_fina` is unchanged.
2. Changed: renamed from `pj-prod-join` to `pd-prod-data` (app, skill, database file, hub step `prod-data`).

## 2026-12-14 (0.2.0)
1. Removed: `pp-prod-part` as a source, and with it the `body` and `pric_rang` columns and the `part_*` tables.
2. Fixed: `list` shows how many cars are for sale, not only how many rows it prints.
3. Fixed: a file that is not ours is now left byte for byte.

## 2026-12-14 (0.1.0)
1. Added: first version: `stat`, `runz`, `list`. One database per account with every car detail, a public for-sale list and each car's media.
