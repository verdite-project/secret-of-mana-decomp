# Dialogue text

Text is drawn by the window engine in bank `$C0` (per-frame entry `$C0:012C`, reached
through the stub at `$C0:0003`). Its input is a byte stream addressed by the 24-bit
pointer `$1D01-$1D03`. For dialogue that stream is the event script itself: the event
VM hands over at any byte of `$50` or more and takes the stream back at the first byte
below `$50` (see [event-script.md](event-script.md)).

Codec: `tools/formats/event/text.py`; the notation below is what appears inside
`text "..."` in script source and in the string tables.

## Byte classes

| Bytes | Meaning |
|---|---|
| `$00-$4F` | not text: ends the text (event opcode); ends a sub-string |
| `$50-$5F` | control codes |
| `$60-$7E` | two-character pairs, table entries `$00-$1E` |
| `$7F` | line break |
| `$80-$D2` | single characters |
| `$D3-$FF` | two-character pairs, table entries `$10-$3C` |

### Characters

Glyphs are 8 pixels wide and 12 rows high, one bit per pixel, 12 bytes each at
`$D2:DC00 + 12 * (code - $80)`.

| Codes | Characters |
|---|---|
| `$80` | space |
| `$81-$9A` | `a`-`z` |
| `$9B-$B4` | `A`-`Z` |
| `$B5-$BE` | `0`-`9` |
| `$BF` `$C0` `$C1` `$C2` | `.` `,` `/` `'` |
| `$C3` `$C4` | opening and closing double quote, written `“` and `”` |
| `$C5` `$C6` `$C7` `$C8` | `:` `-` `%` `!` |
| `$C9` `$CA` `$CB` `$CC` | `&` `?` `(` `)` |
| `$CD` | a cross, written `×` |
| `$CE` | a down-pointing triangle (the "more" mark), written `▼` |
| `$CF` `$D0` `$D1` `$D2` | arrows, written `←` `→` `↑` `↓` |

Source files are UTF-8. Any other byte is written `[$XX]`.

### Pairs

The line builder (`$C0:16B8`) expands bytes `$60-$7E` and `$D3-$FF` into two characters
from a 61-entry table of 2-byte pairs at `$C7:7299` (`$60 + n` and `$C3 + n` both select
entry *n*, so entries `$10-$1E` have two codes). The table holds common English letter
pairs. **No text in the USA ROM uses these codes**; the codec writes them as `[$XX]`
and never produces them.

### Line break

`$7F` ends the current row. A row also ends by itself when it is full; the text simply
continues on the next row.

## Control codes

Codes `$50-$52` and `$5D-$5F` are commands for the window as a whole; the per-frame
dispatcher (`$C0:012C`) runs them through the table at `$C0:10DA` when it finds them at
the start of a piece of text. Codes `$53-$5C` are handled by the line builder through
the table at `$C0:1A22` while it lays out a row. A window command in the middle of a row
ends the row and is then executed.

| Code | Bytes | Notation | Handler | Effect |
|---|---|---|---|---|
| `$50` | 1 | `[open]` | `$C0:0229` | runs the window open sequence (draws the dialogue window) |
| `$51` | 1 | `[close]` | `$C0:0611` | closes the dialogue window |
| `$52` | 1 | `[clear]` | `$C0:12FF` | blanks the window and moves the cursor back to its top left |
| `$53` | 1 | `[code53]` | `$C0:1877` | does nothing (it is the internal "printing" state of the dispatcher; unused as a byte) |
| `$54 nn` | 2 | `[str_8CF N]` | `$C0:1804` | prints string `$8CF + N` of the string table, then continues after the operand |
| `$55 nn` | 2 | `[str_832 N]` | `$C0:1811` | prints string `$832 + N` |
| `$56 nn` | 2 | `[str_800 N]` | `$C0:181E` | prints string `$800 + N` |
| `$57 nn` | 2 | `[name N]` | `$C0:182B` | prints the 12-byte name record *N* at `$7E:CC00 + 12 * N` (0-2 are the three characters) |
| `$58` | 1 | `[options]` | `$C0:1878` | starts a list of choices (option count = 0) |
| `$59 nn` | 2 | `[col N]` | `$C0:1883` | continues at column *N* of the row |
| `$5A nn` | 2 | `[option N]` | `$C0:189D` | continues at column *N* and records it as the start of the next choice |
| `$5B` | 1 | `[choose]` | `$C0:18BA` | records the end of the last choice, ends the row and starts the selection (`$C0:1A46`) |
| `$5C nn` | 2 | `[col_b N]` | `$C0:1893` | continues at column *N* (same effect as `$59`; used by the menu strings) |
| `$5D` | 1 | `[open_gold]` | `$C0:0F6C` | opens the small second window |
| `$5E` | 1 | `[close_gold]` | `$C0:0F59` | closes the second window |
| `$5F` | 1 | `[gold]` | `$C0:0F87` | prints the party's gold (`$7E:CC6A`, converted to decimal, followed by the string at `$C7:7B6A`) in the second window |

### Sub-strings

`$54-$56` save the stream position, point the stream at an entry of the pointer table
of the `ca` script block (`$CA:0000 + base + 2 * N`, base `$099E`, `$0864`, `$0800`) and
set a flag. The first byte that is not text (the `$00` that ends every table string)
restores the position. `$57` does the same with a copy of a name in RAM. There is one
saved position, so sub-strings do not nest. None of the event scripts use `$54-$56`;
strings containing them are built in RAM by game code.

The three bases are where the table's groups start: spell and elemental names from
`$800`, weapon, armour and item names and menu captions from `$832`, monster names from
`$8CF`. The string table itself is decoded with the event scripts (events `$800-$A00`
of block `ca`).

### Choices

```
text "([options][option 3]Yes[option 9]No )[choose]"
jump $124        # cancel
jump $125        # option 1
jump $124        # option 2
```

`[option N]` positions the text and remembers the column; the cursor highlights the
cells from one recorded column to the next. After `[choose]` the engine waits for the
player and then moves the stream pointer to a two-byte slot: `2 * (k + 1)` bytes after
`[choose]` for option *k* (counted from 0), or directly after `[choose]` on cancel.
Cancel is refused when that slot is two zero bytes. The slot is executed by the event
VM as ordinary byte code.

## Staff roll

`$7D` at the start of a piece of text selects a different renderer (`$CC:0900`): bytes
are copied up to and including the next `$7E` and drawn by that routine.
Inside the block: `$20` space, `$2E` full stop, `$41-$5A` letters (code minus `$40` is
the glyph number), `$7F` line break, `$7C nn` column, `$7D` ignored. Notation:
`credits "TEXT\nMORE"`, with `[col N]` and `[$XX]` for anything else.

## Engine state

| Address | Size | Meaning |
|---|---|---|
| `$1D00` | 1 | flags: bit 3 inside a sub-string, bit 7 choice pending |
| `$1D01-$1D03` | 3 | text stream pointer |
| `$1D04` | 1 | flags: bit 0 text engine owns the stream (cleared when it meets a byte below `$50`) |
| `$1D05` | 1 | set from `$B8` bits 6-7 by the VM when text starts and from `$29` bits 0-2 (the BG mode written to `BGMODE`) every frame; 7 selects a separate set of window routines |
| `$7E:A15C` | 1 | step of the window open sequence |
| `$7E:A15D` | 1 | step of the print sequence (table at `$C0:1A0C`) |
| `$7E:A160` | 1 | step of the choice sequence (table at `$C0:1BB7`) |
| `$7E:A162` | 1 | window being drawn: 2 = the second (gold) window |
| `$7E:A170` | 1 | control code in progress (0 = fetch the next byte) |
| `$7E:A1A4` | 33 | character buffer of the row being built |
| `$7E:A1CE` | 1 | column reached in the row; bit 7 = row ended by a line break |
| `$7E:A1D1-A1D3` | 3 | saved stream position of a sub-string |
| `$7E:A1D4` | 1 | number of recorded choices |
| `$7E:A1D5` | 2 | address of the first slot after `[choose]` |
| `$7E:A1D7+` | 1 each | start column of each choice, then the end column |
| `$7E:A1E0` | 16 | text of the gold amount |
| `$7E:A200` | 1 | highlighted choice |
| `$7E:A22F` | 13 | copy of the name printed by `[name N]` |
| `$7E:CC00+` | 12 each | name records |

## Other text in the same encoding

These are runs of zero-terminated strings outside the script blocks. They are decoded to
`assets/event/tables/<name>.txt`, one quoted string per line, and rebuilt byte for byte.
They are reached through pointer tables in code banks, so for now an edit must keep the
encoded length of every string.

| Table | ROM range | Strings | Contents | Referenced from |
|---|---|---|---|---|
| `title_help` | `$C0:33F0-36A1` | 5 | help text of the title, save, window-edit, naming and action-grid screens | 24-bit pointers at `$C0:33B5` |
| `battle_messages` | `$C0:5E6B-637C` | 107 | battle window messages, enemy attack names, weapon type names, level-up and treasure messages | 88 16-bit pointers at `$C0:5DBB`; the last 19 strings are addressed directly |
| `menu_labels` | `$C7:7313-74E9` | 9 | fixed-layout captions of the menu screens | 16-bit pointers at `$C7:780A` |
| `status_text` | `$C7:784C-7BB6` | 39 | status-screen help, stat names, ailment names, stat labels (these use `$5C nn`), `GP`, weapon type names | 24-bit pointers at `$C0:33C4`, 16-bit pointers at `$C0:33D0` and `$C7:7BB7` |

Names of spells, weapons, armour, items and monsters, the weapon and spell
descriptions and the place names are in the string table of script block `ca`.

Located but not decoded:

- `$C0:36A2-37AD`: a second set of ailment names with letter-pair codes that do not
  match the pair table at `$C7:7299` (it reads correctly only with a different pair
  table, which is not in the ROM), partly repeated with the case inverted. Looks like
  a leftover; no reference found yet.
- `$C0:637D-63FF`: a short script fragment and strings in the pre-USA encoding
  (leftover).
- `$C7:7805`: the 5-character word shown for an empty save slot, without a terminator,
  between two tables.
- The large menu and credits fonts, and menu text drawn as tile maps rather than
  through this engine, belong to the menu code and are not covered here.
