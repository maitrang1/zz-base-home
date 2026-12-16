# Settings of za-zalo-post
## Program
| Item | Value |
|---|---|
| File | za-zalo-post |
| Run | `za-zalo-post status`, `grou`, `mess`, `clou`, `prof`, `zaoa` or `help` |
| Output | text, or one JSON document with `--json` |
| Built with | Zig 0.17.0, SQLite |

## Settings (aa-conf-main.json)
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind · data_dirz_unix | data root | E:\.zz-base-part · ~/.zz-base-part | folder |
| secr_dirz | secrets folder | ~/.zz-base-secr/as-apps/ch-chat/za-zalo-post | folder |
| part_list | partners: part_iden, part_fold, zalo_acct, self_chat, zaoa_auth, phone_iden | account `main`, chat `My Documents` | list |
| part_list cars_pool_iden · cars_pool_fold · cars_nich | whose `pd-prod-data` database and photos `cars` reads | empty · empty · `cars` | partner id, folder |
| part_list cars_chat | chat or group `cars` posts to, by its exact Zalo name; empty = `self_chat` | empty | a chat name |
| part_list cars_scrb | `cars` posts the partner's scrubbed copy (`pd-prod-desc-scrb-<nich>.db`, stat ok) for sorted cars only (`pp-prod-part-<nich>.db`, view `memb_fina`) | false | true or false |
| post_argz | how `cars` calls the Zalo agent for photos and text in one session | see file | list with `{name}` and `{text}` |
| zalo_exec | Zalo app to call | za-zalo-webs | program |
| zalo_data_wind · zalo_data_unix | its data folder (holds `outb`) | under the data root | folder |
| send_argz · file_argz · agai_argz | words passed to it | see file | list with {name} {text} {file} {acct} |
| chek_exec · chek_argz | claim checker; `""` = off | lw-clai-chec | program, list with {text} |
| forc_argz | word added for `mess --stranger` | --force | list |
| cons_exec · cons_argz | opt-in checker for strangers; `""` = no strangers at all | cn-cons-ledg | program, list with {name} |
| mess_cap_dayz | `mess` messages a day per partner | 10 | 1 or more |
| tzon_mins | time zone offset | 420 | -840 to 840 |
| hour_open · hour_shut | posting hours | 8 · 21 | 0 to 24 |
| post_cap_dayz | group posts a day per partner | 10 | 1 or more |
| grou_cap_dayz | posts a day per group | 2 | 1 or more |
| post_gapz_mins | minutes between posts in one group | 120 | 0 or more |
| grou_wait_secs · grou_jitr_secs | pause between groups, plus random | 90 · 60 | 0 to 3600 |
| run_grou_maxz | groups per run | 5 | 1 or more |
| fail_strk_maxz | failures in a row before stopping | 2 | 1 or more |
| text_tryz_maxz | `cars`: calls to send a car's text in one run when the text did not go (the first failed one inside the post call is not counted) | 3 | 1-10 |
| text_gap_secs | `cars`: wait between those calls | 20 | 0-600 |
| runz_secs_maxz | time limit per tool call | 600 | 1 or more |
| text_byte_maxz | longest text | 3000 | 1 to 4000 |
| medi_maxz · medi_byte_maxz | files per post · size each | 10 · 104857600 | 1 or more |
| medi_exts | media types | jpg jpeg png gif webp mp4 mov | list |
| busy_msec | database wait | 5000 | number |
| zaoa_tokn_urlz · zaoa_crea_urlz · zaoa_veri_urlz | Zalo OA addresses | see file | https |
| zaoa_stat | article visibility | show | show, hide |
| zaoa_tmoz_secs · zaoa_wait_secs | call limit · wait before check | 30 · 3 | 1 or more · 0 to 60 |
| andr_exec | adb program | adb | program or full path |
| andr_pkg | Zalo app id on the phone | com.zing.zalo | app id |
| andr_dirz | photo folder on the phone | /sdcard/DCIM/zzown-post | under /sdcard/ |
| andr_wait_msec · andr_find_secs | pause between taps (up to double) · wait for a screen | 1200 · 30 | 0 to 60000 · 0 to 600 |
| prof_cap_dayz | profile page posts a day | 3 | 1 or more |
| diar_steps | screen steps: act (tap, text, pick, post), find, need (medi, text), last | see file | one post, at the end; needs a text and a pick step |

In `find`, a word must equal the label on screen. `~word` means the label contains it. `id:name` matches the element id.

## Input
Text file (UTF-8, `---` splits versions) · media files (`grou`, `mess`, `clou`, `prof`) or https image links (`zaoa`) · `cf-grou-list.json`.

## Output and files
Partner folder: sent logs (`st-post-rawz.db`, `st-mess-sent.db` (holds names and phone numbers), `st-clou-rawz.db`, `st-prof-rawz.db`, `st-zaoa-rawz.db`), `run.lock`, `stop`, `prof-screen.xml` (last screen that did not match; it can hold private text). Media copies go to the Zalo app's `outb` folder.
