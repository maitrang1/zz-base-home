# CONFIG

## Program
- File: `vi-text-clea` (`vi-text-clea.exe` on Windows)
- Run: `vi-text-clea <command> [flags]` · `vi-text-clea help`
- Commands: `stat` · `clea` · `chek` · `bulk`
- Output: text on screen, or one JSON document with `--json`. Exit 0 ok · 1 failed · 2 wrong use · 3 finding (`chek` would change the text, or `bulk` met a line that is not JSON) · 4 blocked (out file exists, another run is active).
- Built with: Zig 0.17.0 (nothing else).

## Settings
Put `aa-conf-main.json` next to the exe (or pass `--conf <file>`). A missing file means the defaults below. An unknown name stops the program.
| Name | Does | Default | Allowed |
|---|---|---|---|
| data_dirz_wind | Data folder on Windows (holds `run.lock` during a live `bulk`) | `E:\.zz-base-part\as-apps\ai-mind\vi-text-clea` | any path, `~` ok |
| data_dirz_unix | Data folder on Linux and macOS | `~/.zz-base-part/as-apps/ai-mind/vi-text-clea` | any path, `~` ok |
| utf8_keep | Keep a bad byte as the replacement mark (�) instead of dropping it | false | true, false |
| mojb_enab | Repair broken letters like "Ä‘Æ°á»£c" | true | true, false |
| char_enab | Fix odd characters (full-width, hidden, odd spaces, line ends) | true | true, false |
| comp_enab | Join a letter and its separate marks into one letter | true | true, false |
| tone_styl | Where the tone mark goes in hòa / hoà, khỏe / khoẻ, thủy / thuỷ | new | new, old, none |
| stre_minz | Shrink a letter repeated this many times or more to one | 3 | 0 (off), 3-100 |
| punc_maxz | Most copies of a repeated mark (!!! ???) | 3 | 0 (off), 1-100 |
| teen_enab | Expand short forms (ko, dc, lh) | true | true, false |
| teen_skip | Built-in short forms to leave alone (case does not matter) | [] | list of words |
| teen_file | Your own short forms (JSON `{"word": "full form"}`) | "" (none) | file path, `~` ok |
| teen_rows_maxz | Most rows in your file | 5000 | 1-100000 |
| spac_enab | Squeeze spaces, trim lines, cap blank lines | true | true, false |
| line_keep | Most line breaks in a row | 2 | 1-100 |
| text_byte_maxz | Biggest text for `clea` and `chek`, in bytes | 1048576 | 1-1073741824 |
| file_byte_maxz | Biggest file for `bulk`, in bytes | 268435456 | 1-1073741824 |
| bulk_fiel_srcz | Field `bulk` reads | text | letters, digits, `_` |
| bulk_fiel_dest | Field `bulk` writes (must differ from the one it reads) | text_clea | letters, digits, `_` |

## Short forms built in
ko · hok · hem · k · dc · đc · vs · bth · mn · mng · ae · sdt · sđt · đt · lh · stk · ib · inb · bnh · ntn · j · gj · z · r · wa · wá · cx · thik · bik · đag · dag · trc · nhg · nma · ngta · cty · oke · okie · okê. One-letter ones (k j z r) stay when a number is right before them ("350 k").

## Input
- `clea`, `chek`: one of `--text`, `--in <file>`, `--in -` (stdin). UTF-8 text.
- `bulk`: `--in <file>` with one JSON object per line, `--out <new file>`.

## Output
- `clea`: the cleaned text. `--json`: `text`, `changed`, `steps`.
- `bulk`: a new file; a count line (`--json`: `lines`, `cleaned`, `unchanged`, `nofield`, `bad`, `blank`, `dry_run`, `out`).

## Files
| File | Where | Holds |
|---|---|---|
| `aa-conf-main.json` | next to the exe | the settings above |
| `run.lock` | data folder | exists only while a live `bulk` runs |
| `<out>.part` | next to `--out` | the file while it is written; renamed at the end |
