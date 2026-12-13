# CONFIG

## Program
| | |
|---|---|
| File | `E:\zz-base-home\as-apps\op-oper\dd-dupe-find\zig-out\bin\dd-dupe-find.exe` |
| Run | `dd-dupe-find <stat|hash|find|chek|show> [--nich id] [--live] [--max N] [--json] [--conf file]` |
| Output | one line per command, or one JSON document with `--json` |
| Built with | Zig 0.17.0, SQLite 3.54.1 (built in) |

## Settings
File `aa-conf-main.json` beside the app folder (or `--conf <file>`). A missing file = the defaults below. An unknown key stops the app (exit 2). The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.
| name | does | default | allowed |
|---|---|---|---|
| data_loca_wind | data root on Windows | `E:\.zz-base-part` | a folder |
| data_loca_unix | data root on Linux and macOS | `~/.zz-base-part` | a folder |
| part_iden | your partner id | empty | letters, digits, `_`, `-` |
| part_fold | your partner folder | empty | `aNNN/bNNN/cNNN` |
| nich_list | the niches, by 4-letter id, each with the settings below | `{}` | up to 50 |
| host_list | the only sites photos are fetched from (and their subdomains) | `["zdn.vn","zadn.vn"]` | 1-50 bare lowercase domains |
| plai_http | allow `http://` links too (tests only) | false | true, false |
| user_agen | browser name sent with each fetch (empty = built-in) | empty | 0-200 characters |
| fetc_tmoz_secs | give up on one photo after | 60 | 5-600 |
| file_maxz_mebi | biggest photo read (MiB) | 20 | 1-100 |
| hash_runz_maxz | most photos per run | 40 | 1-1000 |
| hash_dayz_maxz | most photos per 24 hours | 400 | 1-20000 |
| hash_tryz | tries before a failing photo is left alone | 4 | 1-20 |
| back_base_secs | first wait after a failure (doubles each try, max 1 day) | 600 | 60-86400 |
| runz_maxz_secs | longest run, seconds (the shipped file sets 60) | 240 | 30-3600 |
| gone_stop_rowz | dead links in a row that stop the run | 10 | 1-1000 |
| pace_shor_mill | usual wait between photos (ms) | 2500 | 500-60000 |
| pace_long_mill | long wait (ms) | 20000 | pace_shor_mill-600000 |
| pace_long_pcnt | share of long waits (%) | 20 | 1-50 |
| phot_bund_maxz | photos used per listing | 4 | 1-20 |
| urlz_swap | text swaps on each link after its `?...` part is dropped, to get the JPEG copy | `[["/gr/jxl/","/gr/jpg/"],["/no/jxl/","/no/jpg/"],[".jxl",".jpg"]]` | 0-8 pairs |

## Niche settings
Inside `nich_list.<id>`. An unknown key stops the app (exit 2).
| name | does | default | allowed |
|---|---|---|---|
| bran_list | brands, `name|alias|alias` (first = the name kept); where two entries match, the longest wins | `[]` | up to 500 |
| modl_list | `[word or words, brand, model]`: a listing with no brand word that has them (like `vf7`, `wigo`, `corolla cross`) gets that brand and model; two different cars give none | `[]` | up to 500 |
| comp_list | phrases that mark the next car as only compared with (`hon ca`, `re hon`); written folded (no accents); such a car is passed over only when the ad names another one | `[]` | up to 500 |
| modl_alia | `[brand, words as typed, model]`: the model written after that brand becomes `model` (two-word names `corolla cross`, glued trims `crvl`, seller typos `everet`); the longest match wins | `[]` | up to 500 |
| pric_fild | pb fields read for the price, first found wins | `["pric_publ"]` | 0-8 names |
| year_fild | pb field for the year | `year` | a name |
| kmzz_fild | pb field for the km | `km` | a name |
| plat_scan | look for plates in the text | true | true, false |
| wind_days | most days between two listings compared | 60 | 1-3650 |
| scor_higz | score for `dupl` | 70 | 1-100, above scor_lowz |
| scor_lowz | score for `same` | 45 | 1-100 |
| wegt_plat | points for the same plate or VIN | 60 | 0-100 |
| wegt_shaz | points for the same photo file | 60 | 0-100 |
| wegt_dhas | points for a near-same photo (if no same file) | 45 | 0-100 |
| wegt_modl | points for the same brand + model | 20 | 0-100 |
| wegt_text | points × text likeness | 25 | 0-100 |
| wegt_kmzz | points for km within kmzz_pcnt | 10 | 0-100 |
| wegt_pric | points for price within pric_pcnt | 5 | 0-100 |
| wegt_sell | points for the same seller | 5 | 0-100 |
| dhas_maxz | photo fingerprint bits that may differ | 6 | 0-20 |
| kmzz_pcnt | km closeness (%) | 10 | 1-100 |
| pric_pcnt | price closeness (%) | 15 | 1-100 |
| typo_fact | a price this many times off the group middle is a typo | 3 | 2-100 |
| sold_scor_minz | least score to match a sold line from the same seller | 60 | 1-100 |

## Files
| what | where |
|---|---|
| our database | `<data root>\pn-part-data\<part_fold>\<part_iden>\APPs-zzOWN.com\op-oper\dd-dupe-find\data\dd-dupe-find-<niche>.db` |
| locks | same folder: `run-hash.lock`, `run-find.lock` |
| listings (read-only) | pb-prod-bund `pb-prod-bund-<niche>.db` |
| photo links (read-only) | mb-medi-bund `mb-medi-bund-<niche>.db` |
