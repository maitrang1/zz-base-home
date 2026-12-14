# UPDATE

## 2026-12-14 (0.5.0)
- New: `--pool pa_..:aNNN/bNNN/cNNN` runs on that partner's data; every other setting stays the same.

## 2026-12-11 (config)
- Changed: one download run now stops after 1 minute (was 4 minutes), so the 4-minute chain is not held up; the rest is picked up next run (setting only: `runz_maxz_secs`).

## 2026-12-10 (config)
- Fixed: "Innova Cross" is its own model, not an Innova with the version "Cross" (setting only).

## 2026-12-10 (config)
- Fixed: "Yaris Cross" is its own model, not a Yaris with the version "Cross" (setting only).

## 2026-12-10 (0.4.0)
- Fixed: a Pajero Sport is no longer filed as a Pajero (setting only).
- Fixed: a car the ad only compares with ("rẻ hơn cả VF3") is passed over when the ad names another car.
- Fixed: "Corolla Cross" with no brand word, and the Fadil, are found.
- Added: setting `comp_list`; `modl_list` takes two-word names.

## 2026-12-10 (0.3.0)
- Fixed: "Corolla Cross" and "Land Cruiser" are no longer cut to "Corolla" and "Land"; trims glued to the model (CRVL, CRVG) and common seller typos give the right model.
- Added: setting `modl_alia`.

## 2026-12-10 (0.2.0)
- Fixed: "Mercedes-Benz" no longer reads `benz` as the model; `GLC 300` and `GLC300` are the same model.
- Added: setting `modl_list` finds the brand from a model word alone (VF7, Mazda6, Altis, Wigo, Pajero, Soluto). New brand spellings: `vinfat`, `merd`.
- The next real run updates the brand and model of old listings. Nothing is merged or deleted by hand.
- Fixed: `chek` no longer reports a `size` or `lowe` gap for listings that are gone; it counts current listings only.

## 2026-12-08 (0.1.0, more photo links)
- Fixed: Zalo photo links under `/no/jxl/` now get their JPEG copy too (`urlz_swap`), so their listings are compared by photo. The 8 photos already marked `bad` stay that way.

## 2026-12-07 (0.1.0)
- Added: `find` scores likely duplicate listings (`dupl`, `same`, `uniq`) with the reason, groups them, marks the lowest real price of each group (`pric_lowe`) and matches sold lines to their listing. Practice run unless `--live`.
- Added: `hash` fetches a JPEG copy of the first photos of each listing at a human pace, with run and day caps, and keeps a small fingerprint to compare photos.
- Added: `chek` recounts every listing, group, price mark, label and sold line and lists any gap (exit 3).
- Added: `show` prints one listing's keys, group and pairs; `stat` prints the settings and counts.
- Added: the hub runs `hash --live` and `find --live` at the end of `bund-cars`.
