# CONFIG
File: `aa-conf-main.json` beside the app (or `--conf <file>`). An unknown key stops the app. No file = the defaults below. The installed copy in `~/.zz-base-bins` reads the one in the repo app folder.

## Program
| key | default | meaning |
|---|---|---|
| text_maxz_kb | 256 | biggest answer it reads, KB (1-10240) |

## Settings
| key | default | meaning |
|---|---|---|
| prof_list | copy-json, seoz-json, text-line | check profiles (see below) |
| junk_list | 16 phrases ("as an ai", "i'm sorry", "lorem ipsum", "{{", "[todo]", ...) | phrases no AI answer may hold |

## A profile
| key | default | meaning |
|---|---|---|
| name | (needed) | lowercase letters, digits, - and _ |
| kind | text | `text` or `json` |
| minz / maxz | 1 / 4000 | characters of the whole answer |
| line_maxz | 0 | most non-empty lines (0 = any) |
| fenc_okay | true | JSON may come inside one ``` fence |
| bann_list | [] | phrases this profile refuses |
| keys | [] | JSON keys: `name`, `type` (`text` or `list`), `need` (true), `minz`/`maxz` (characters, or items for a list), `item_maxz` (200, characters per list item) |

Setting `prof_list` replaces all default profiles: copy the ones you keep.
