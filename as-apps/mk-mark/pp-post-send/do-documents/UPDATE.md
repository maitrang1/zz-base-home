# UPDATE

## 2026-12-10 (0.2.0)
1. The Marketplace price is now pm-prod-mast's public price (`pric_publ`, pm 0.4.0+).

## 2026-12-09 (0.1.0)
1. First version: `stat`, `runz`, `list`, `settle`.
2. Posts due Marketplace items through fb-face-webs and tells qp-post-queu.
3. A post cut off mid-way blocks later runs until you settle it, so nothing is posted twice.
4. A JPEG XL photo now uses its px-imag-batc JPEG (config `phot_chan`, default fbmp), so photos that were blocked become ready.
5. After a confirmed post, the product is marked `live` in pm-prod-mast (config `pmzz_exez_*`). Best effort: a refusal is logged, never retried.
