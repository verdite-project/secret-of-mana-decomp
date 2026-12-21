# Dialogue text

Text is drawn by the window engine in bank `$C0` (per-frame entry `Dialogue_Update`, reached
through the stub `Stub_Dialogue_Update`). Its input is a byte stream addressed by the 24-bit
pointer `textStreamPtr`. For dialogue that stream is the event script itself: the event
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
`Gfx_DialogueFont + 12 * (code - $80)` (`$D2:DC00`).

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

The line builder (`Text_BuildLine`) expands bytes `$60-$7E` and `$D3-$FF` into two characters
from a 61-entry table of 2-byte pairs `Text_PairTable` (`$C7:7299`) (`$60 + n` and `$C3 + n` both select
entry *n*, so entries `$10-$1E` have two codes). The table holds common English letter
pairs. **No text the USA game shows uses these codes**; the codec writes them as `[$XX]`
and never produces them. Two unused leftovers (`$C0:36A2`, `$CC:0B79`, below) use pair codes
of an older table.

### Line break

`$7F` ends the current row. A row also ends by itself when it is full; the text simply
continues on the next row.

## Control codes

Codes `$50-$52` and `$5D-$5F` are commands for the window as a whole; the per-frame
dispatcher (`Dialogue_Update`) runs them through `Dialogue_CodeHandlers` when it finds them at
the start of a piece of text. Codes `$53-$5C` are handled by the line builder through
`Text_CodeHandlers` while it lays out a row. A window command in the middle of a row
ends the row and is then executed.

| Code | Bytes | Notation | Handler | Effect |
|---|---|---|---|---|
| `$50` | 1 | `[open]` | `Dialogue_CodeOpen` | runs the window open sequence (draws the dialogue window) |
| `$51` | 1 | `[close]` | `Dialogue_CodeClose` | closes the dialogue window |
| `$52` | 1 | `[clear]` | `Dialogue_CodeClear` | blanks the window and moves the cursor back to its top left |
| `$53` | 1 | `[code53]` | `Text_CodeNop` | does nothing (it is the internal "printing" state of the dispatcher; unused as a byte) |
| `$54 nn` | 2 | `[str_8CF N]` | `Text_CodeMonsterName` | prints string `$8CF + N` of the string table, then continues after the operand |
| `$55 nn` | 2 | `[str_832 N]` | `Text_CodeItemName` | prints string `$832 + N` |
| `$56 nn` | 2 | `[str_800 N]` | `Text_CodeSpellName` | prints string `$800 + N` |
| `$57 nn` | 2 | `[name N]` | `Text_CodeName` | prints the 12-byte name record *N* at `characterNames + 12 * N` (0-2 are the three characters) |
| `$58` | 1 | `[options]` | `Text_CodeOptions` | starts a list of choices (option count = 0) |
| `$59 nn` | 2 | `[col N]` | `Text_CodeColumn` | continues at column *N* of the row |
| `$5A nn` | 2 | `[option N]` | `Text_CodeOption` | continues at column *N* and records it as the start of the next choice |
| `$5B` | 1 | `[choose]` | `Text_CodeChoose` | records the end of the last choice, ends the row and starts the selection (`Dialogue_ChoiceStep`) |
| `$5C nn` | 2 | `[col_b N]` | `Text_CodeColumnB` | continues at column *N* (same effect as `$59`; used by the menu strings) |
| `$5D` | 1 | `[open_gold]` | `Dialogue_CodeOpenGold` | opens the small second window |
| `$5E` | 1 | `[close_gold]` | `Dialogue_CodeCloseGold` | closes the second window |
| `$5F` | 1 | `[gold]` | `Dialogue_CodeGold` | prints the party's gold (`gold`, converted to decimal, followed by the string at `Text_StatusScreen` + 798) in the second window |

### Sub-strings

`$54-$56` save the stream position, point the stream at an entry of the pointer table
of the `ca` script block (`EventScripts_High + base + 2 * N`, base `$099E`, `$0864`, `$0800`) and
set a flag (`dialogueFlags` bit 3). The first byte that is not text (the `$00` that ends every table string)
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

`$7D` at the start of a piece of text selects a different renderer (`Credits_Update`): bytes
are copied up to and including the next `$7E` and drawn by that routine.
Inside the block: `$20` space, `$2E` full stop, `$41-$5A` letters (code minus `$40` is
the glyph number), `$7F` line break, `$7C nn` column, `$7D` ignored. Notation:
`credits "TEXT\nMORE"`, with `[col N]` and `[$XX]` for anything else.

## Engine state

| Address | Size | Meaning |
|---|---|---|
| `dialogueFlags` (`$1D00`) | 1 | flags: bit 3 inside a sub-string, bit 7 choice pending |
| `textStreamPtr` (`$1D01-$1D03`) | 3 | text stream pointer |
| `dialogueRequests` (`$1D04`) | 1 | flags: bit 0 text engine owns the stream (cleared when it meets a byte below `$50`) |
| `dialogueBgMode` (`$1D05`) | 1 | set from `mapHeaderFlags` bits 6-7 by the VM when text starts and from `bgModeShadow` bits 0-2 (the BG mode written to `BGMODE`) every frame; 7 selects a separate set of window routines |
| `windowOpenStep` (`$7E:A15C`) | 1 | step of the window open sequence |
| `printStep` (`$7E:A15D`) | 1 | step of the print sequence (`Print_Steps`) |
| `choiceStep` (`$7E:A160`) | 1 | step of the choice sequence (`Choice_Steps`) |
| `windowKind` (`$7E:A162`) | 1 | window being drawn: 2 = the second (gold) window |
| `dialogueCode` (`$7E:A170`) | 1 | control code in progress (0 = fetch the next byte) |
| `textLineBuffer` (`$7E:A1A4`) | 33 | character buffer of the row being built |
| `textColumn` (`$7E:A1CE`) | 1 | column reached in the row; bit 7 = row ended by a line break |
| `textSavedStream` (`$7E:A1D1-A1D3`) | 3 | saved stream position of a sub-string |
| `choiceCount` (`$7E:A1D4`) | 1 | number of recorded choices |
| `choiceSlotPtr` (`$7E:A1D5`) | 2 | address of the first slot after `[choose]` |
| `choiceColumns` (`$7E:A1D7+`) | 1 each | start column of each choice, then the end column |
| `goldText` (`$7E:A1E0`) | 16 | text of the gold amount |
| `choiceHighlight` (`$7E:A200`) | 1 | highlighted choice |
| `textNameCopy` (`$7E:A22F`) | 13 | copy of the name printed by `[name N]` |
| `characterNames` (`$7E:CC00+`) | 12 each | name records |

## Other text in the same encoding

These are runs of zero-terminated strings outside the script blocks. They are decoded to
`assets/event/tables/<name>.txt`, one quoted string per line, and rebuilt byte for byte.
They are reached through pointer tables in code banks, so for now an edit must keep the
encoded length of every string.

| Table | ROM range | Strings | Contents | Referenced from |
|---|---|---|---|---|
| `title_help` | `$C0:33F0-36A1` | 5 | help text of the title, save, window-edit, naming and action-grid screens | 24-bit pointers `Menu_HelpTextPointers` |
| `battle_messages` | `$C0:5E6B-637C` | 107 | battle window messages, enemy attack names, weapon type names, level-up and treasure messages | 88 16-bit pointers `BattleMsg_StatusTexts`; the last 19 strings are addressed directly |
| `menu_labels` | `$C7:7313-74E9` | 9 | fixed-layout captions of the menu screens | 16-bit pointers in `Menu_LayoutRecords` |
| `status_text` | `$C7:784C-7BB6` | 39 | status-screen help, stat names, ailment names, stat labels (these use `$5C nn`), `GP`, weapon type names | 24-bit pointers `Menu_HelpTextPointers` + 15, 16-bit pointers `Menu_StatusTextPointers` and `WeaponLevels_TypeNamePtrs` |

Names of spells, weapons, armour, items and monsters, the weapon and spell
descriptions and the place names are in the string table of script block `ca`.

More text in this encoding, rebuilt by the misc codec (statements `.text "..."` and
`.textz "..."`, the same notation, `.textz` adds the `$00`; bytes that are not characters are
written `[$XX]`, so every byte string round-trips):

| Range | Asset (`assets/misc/`) | Contents | Reader |
|---|---|---|---|
| `$C7:7299-7312` | `menus_v2.txt` (`Text_PairTable`) | the 61 letter pairs, one `.text` each | `Text_BuildLine` |
| `$C7:7805-7809` | `menus_v2.txt` | the empty-save-slot word, 5 characters, no terminator | `FileMenu_PutSlotName` |
| `$D9:FE20-FEF3` | `ring_messages_v2.txt` | 9 shop messages (`$7F`, `[clear]`, text, `$00`) | `Shop_ShowMessage` (X = address, loaded as `ldx #$FExx` immediates in `shop`); the text labels each message after the first so their addresses follow an edit, named by the routine that loads them (`ShopMsg_NoGold` ... `ShopMsg_Confirm`, `tools/formats/misc/itemnames.py`) |
| `$C0:637D-6380` | `leftovers.txt` | `[open]` `$00`, `[close]` `$00`: the codes the battle message window runs | `BattleMsg_OpenWindow` / `BattleMsg_CloseWindow` |
| `$C0:36A2-37AC` | `leftovers.txt` | unused: 34 status names in the dialogue set using pair codes of an **older pair table** (they read correctly only if those codes stand for other pairs than `$C7:7299` gives, e.g. the code that the USA table expands to `ou` must be `on`), then copies of part of the list, one in inverted case | none (no reference, no coverage read) |
| `$CC:0B79-0BF2` | `leftovers.txt` | unused: one help text (of the naming screen, by its words) in the dialogue set with the same older pair codes; it sits after the credits engine's character handler table but is **not** in the staff-roll encoding | none |

Unused strings in an encoding that is not the USA one (character bytes outside the USA set
where letters must be; written as `.byte` rows split at `$00`, kind `zb`):
`$C0:6381-63FF` (after an event-opcode pair `$28 $04`; the last 6 bytes repeat `$C0:637D-6382`)
and `$C7:7BD4-7BFF` (9 strings after the weapon type pointers `$C7:7BB7` and 13 bytes of
pointer words of an older layout, `$C7:7BC7-7BD3`). No character table for them is in the
ROM, so they stay bytes.

Not decoded: the large menu and credits fonts, and menu text drawn as tile maps rather than
through this engine, belong to the menu code. `$C0:37AD-37FF` (83 bytes after the old status
names) is not text: a `$00`, two words, nine copies of the credits colour triple
(`$7FFF $7FFF $5694`, as at `$C9:FFDB` / `$CC:0B5B`), then 24 bytes of no known shape; no reader.
`$CC:0BF3-0BFF` (13 bytes after the old help text): no reader, no shape found.
