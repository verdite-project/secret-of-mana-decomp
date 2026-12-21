# Set-up object sprites: sprite scripts, frames, BG blocks, cell tables, palettes

The sprite data of the **set-up object engine** (module `object`, `docs/modules/object.md`):
the bosses and scripted map objects that the bank `$C2` set-up scripts create. Codec:
`tools/formats/setup/`, manifest `db/assets/setup.txt`, text under the gitignored
`assets/setup/`. The same codec holds the action scripts ([action-scripts.md](action-scripts.md)).

```
python tools/formats/setup/cli.py extract [--force]     ROM -> assets/setup/*.txt
python tools/formats/setup/cli.py build [--build-dir D] text -> <D>/assets/setup/*.bin (the !build step)
python tools/formats/setup/cli.py verify                round trip of every range
python tools/formats/setup/cli.py report                counts, unreached bytes
python tools/formats/setup/cli.py ptrfields             ptrfield lines for db/seeds.txt (relocation, below)
```

## Where the data is

| Range | What | Reader |
|---|---|---|
| `DB:F9A8-FC9F` | sprite script table (`SetupAnim_ScriptTable`): 380 words, address in bank `$C1` of script n (0 = none) | `SetupObj_StepAnimScript` |
| `C1:664E-7FFF` | sprite scripts; `C1:7DEB-7FFF` is script data no table entry reaches (frame lists) | `SetupObj_StepAnimScript`, `SetupObj_RunAnimCommand` |
| `CA:BE58-FF6F` | sprite frames of bank `$CA`, the default frame bank | `SetupObj_BuildFrame` |
| `C7:C4F5-FA21` | sprite frames of bank `$C7` (11 bytes of `$FF` first) | same, after script command `bank $C7` |
| `DB:FCA0-FF89` | sprite frames of bank `$DB` | same, after `bank $DB` |
| `CA:B57C-BDFF` | frames no script refers to; two stretches repeat `CA:BE62-BE8B` and `CA:BE8C-C1FC` byte for byte | none found |
| `C1:4D80-61B9` | BG frame blocks (raw or packed cells) | `SetupObj_DrawBgBlock` |
| `C1:651A-664D` | four 77-byte cell tables | `SetupObj_LoadCellTable` |
| `D0:BAC0-BC33` | graphics sets and the palette id table | `Setup_UnpackSetListToRam`, `Setup_LoadPaletteRow` |
| `D0:BC52-BDC0` | graphics entries (8 bytes) | `Setup_UnpackEntryToRam`, `Setup_UnpackLzEntryToVram` |
| `C2:F19C-FFDB` | 114 palettes of 16 colours (label `Setup_PaletteRowData`, as in object) | `Setup_LoadPaletteRow`, `Setup_CopyPaletteRow` |

The event-script document said `CA:B57C-FF6F` "holds sprite frame definitions"; this is that
data. `docs/formats/graphics.md` listed `CA:B57A-BDFF`, `CA:BE58-FF6F` and `C7:C4F5-FFFF` as not
identified with no reader: the reader is `SetupObj_BuildFrame` (the coverage logs show it reading
all three banks). `C7:FA22-FFFF` is not frames: it holds the world map compass tiles and the menu colours and
tiles ([graphics.md](graphics.md#menus-icons-font)) and a block no code reads
([Not identified](graphics.md#not-identified)).

## Sprite scripts

`SetupObj_SetAnimation` starts script A: `animScript` = A, position 0, delay 1, frame
bank `$CA`. Each update `SetupObj_UpdateAnimation` counts `animDelay` down; at 0 it steps the
script: bytes are read from `C1:(SetupAnim_ScriptTable[animScript]) + animPos`.

- An **even** byte starts a frame entry of 3 bytes: frame address (word, bank = the frame bank),
  delay byte. The frame is shown for `delay` updates; delay 0 = the script stops on that frame
  (`animDelay` = 0 is what the action scripts test as "sprite script ended"). Stopped is not
  ended: when something sets `animDelay` again (an action script `poke` of the object's `+$9E`,
  `C2:3931`), the script goes on with the entry after it. 211 entries have delay 0: 207 stand
  right before the start of another script and one after the last script (`anim_379`, which
  the Lime Slime body shows before it frees itself), so they end their script; three stand
  inside a script (`C1:6A35`, `C1:6AA5`, `C1:6B11`) and are holds that an action script
  releases (`anim_092`, table entry `$5C`, is released after `C1:6AA5` by a `poke $009E, $0003` in the Minotaur action scripts, C2:D86F). The
  extractor walks on after a hold, so the frame addresses after it are written as labels and
  reported as pointer words.
- An **odd** byte is a command, `ObjAnim_CommandHandlers[byte & $FE]`, 26 entries:

| Byte | Text | Operands | Handler |
|---|---|---|---|
| `01` | `toggle_hflip` | - | `ObjAnim_ToggleHFlip` |
| `03` | `toggle_vflip` | - | `ObjAnim_ToggleVFlip` |
| `05` | `clear_hflip` | - | `ObjAnim_ClearHFlip` |
| `07` | `set_hflip` | - | `ObjAnim_SetHFlip` |
| `09` | `clear_vflip` | - | `ObjAnim_ClearVFlip` |
| `0B` | `set_vflip` | - | `ObjAnim_SetVFlip` |
| `0D` | `move dx, dy` | 2 signed bytes | `ObjAnim_Move` |
| `0F` | `nop` | - | `ObjAnim_Nop` |
| `11` | `jump L` | word: offset from the script start | `ObjAnim_Jump` |
| `13` | `param off, val` | 2 words | `ObjAnim_SetParam` |
| `15` | `start n` | word: script number (starts it from 0) | `ObjAnim_StartScript` |
| `17` | `sound n` | word | `ObjAnim_Sound` |
| `19` | `bank b` | byte: frame bank | `ObjAnim_SetFrameBank` |
| `1B` | `restart` | - | `ObjAnim_Restart` |
| `1D` | `link_byte b` | byte | `ObjAnim_SetLinkedReaction` |
| `1F` | `link_place dx, dy` | 2 signed bytes | `ObjAnim_PlaceLinked` |
| `21` | `link_step a, b` | 2 bytes | `ObjAnim_SetLinkedAnimStep` |
| `23` | `link_speed x, y, n` | 3 bytes | `ObjAnim_SetLinkedSpeed` |
| `25` | `child n, dx, dy` | word, 2 signed bytes | `ObjAnim_SpawnChild` |
| `27` | `clear_bg` | - | `ObjAnim_ClearBgMap` |
| `29` | `flicker` | - | `ObjAnim_StartFlicker` |
| `2B` | `no_flicker` | - | `ObjAnim_StopFlicker` |
| `2D` | `anim_cmd w` | word | `ObjAnim_RunActorAnimCommand` |
| `2F` | `screen_y w` | word | `ObjAnim_SetScreenY` |
| `31` | `piece_offset w` | word | `ObjAnim_SetPieceOffset` |
| `33` | `child_flags n, f, dx, dy` | 2 words, 2 signed bytes | `ObjAnim_SpawnChildWithFlags` |

`jump`, `start` and `restart` do not fall through. Measured: 337 distinct scripts behind the
380 table words, no unknown command byte. One script (`C1:77F8`, table entry 281) switches to bank
`$C7` and ends on frame `$BE58`, which lies inside the boot data LZ blob at `C7:B480`: it was
probably meant for the empty frame `CA:BE58`; the text keeps the number.

## Sprite frames

At `framePtr` (`SetupObj_BuildFrame`), first byte = count, second byte = flags:

- **Sprite frame** (flags bit 7 clear): `count` pieces of 4 bytes: x, y (signed, added to
  `pieceXOffset/pieceYOffset`, mirrored by the flip flags), tile/attribute word (9-bit tile; bit 5
  of the high byte picks the piece size 16 or 32, `SetupObj_PieceSizes`, always 16 for `SETUPOBJ_CELL_TILES` objects, whose tile number is a cell that
  `SetupObj_AllocateFrameCells` maps to VRAM). `SetupObj_BuildPieceList`.
- **BG frame** (flags bit 7 set): x word, y word, then `count` blocks of 6 bytes: column, row,
  width, height (bytes), address in bank `$C1` of the block's cells. `SetupObj_DrawBgFrameBlocks`.
- After the pieces / blocks, `SetupObj_LoadFrameBoxes` reads three boxes: hurt, weapon, guard;
  each a size word and, when the size is not 0, an offset word. **A frame with count 0 reads the
  boxes from its own first byte** (the source pointer is not advanced).

The boxes are optional in the data: 563 box triples are stored (500 of them outside the unused
`CA:B57C-BDFF` frames); many frames are followed
directly by the next frame, whose first bytes the game then reads as this frame's boxes (the
frames of such objects never use the boxes, or rely on that). The text therefore writes a
`boxes` line only where box words lie between two frames.

## BG blocks

`SetupObj_DrawBgBlock` writes `width * height` cells into the frame map `7F:BC00` (rows of `$40`
bytes); a cell is 2 bytes, or 1 byte for `SETUPOBJ_MODE7` objects. The block data starts with a
byte: `0` = the cells follow raw; anything else = packed: mask bytes, MSB first, bit set = a
literal byte follows, bit clear = repeat the byte output two positions earlier (both history bytes
start at 0); exactly `N` bytes come out, so the last mask may be cut short. The cell size is not
stored: the codec picks the one whose stream ends at the next block (1 for the blocks from
`C1:58CF` on, 2 before). All 49 blocks re-encode exactly with the canonical encoder (literal
exactly where the byte differs from the one two back, unused mask bits 0).

## Cell tables

`setupCellTableSource` (set by `poke $02CB` in the set-up scripts: values `$651A`, `$6567`,
`$65B4`, `$6601`) selects a 77-byte table copied to `cellSlotTiles`. The four tables are
`Setup_CellTables + 77 n` (`C1:651A`).

## Graphics sets, palette rows, graphics entries

- `SetupGfx_Sets` (`D0:BAC0`, 31 bytes): set n -> list offset / 4; `D0:BADF`: lists of block numbers, 4 bytes
  each, `$FF` ends; `D0:BB0C`: 12 words, block k -> address in bank `$DB` of a mask-and-history
  block of `$400` bytes, unpacked to `setupGfxBuffer + $1000 + $400 * (list position & 3)`.
- `D0:BB24`: 136 words, palette id -> address in bank `$C2` of 16 colours. Palettes are
  `Setup_PaletteRowData + 32 n` (114 of them, id 0 = all zero).
- `SetupGfx_Entries` (`D0:BC52`): 8-byte entries: source bank, destination bank, source, destination, size. 45 entries
  and 7 bytes of a 46th, cut off by the special-attack table at `D0:BDC1`.

## Text form

A listing assembler shared by the codec parts (`tools/formats/setup/listing.py`): `.org BB:AAAA`,
`NAME:` labels, `.byte`, `.word` (numbers or labels: a label stands for the low word of its
address), `.fill N, V`, plus the statements above and:

| Statement | Bytes |
|---|---|
| `.script NAME` | a label that is also the base of the `jump` offsets that follow |
| `show FRAME, DELAY` | frame entry (FRAME = label or number, must be even) |
| `frame FLAGS` + `piece X, Y, ATTR` lines | sprite frame; count = number of piece lines |
| `bgframe FLAGS, X, Y` + `block COL, ROW, W, H, DATA` lines | BG frame |
| `boxes HURT, WEAPON, GUARD` | each `0` or `SIZE@OFFSET` |
| `bgdata raw\|FLAG, W, H, CELL` + `data` rows | a BG block, cells decoded; packed again when FLAG is not `raw` |

Sizes never depend on label values; labels are global over all files, so frames, scripts and
blocks can grow or shrink inside their range and every pointer follows. The ranges keep their
size (the build accepts a codec range only at its ROM size).

## Relocation

Pointer words written as labels in the text are rebuilt by the codec at the addresses of the
original layout. For the build to write them as label references (so they follow when code or
data before them moves), `tools/dis/reloc.py` reads the codec's `*_ptrfields` report and writes
every such word as a pointer field (the codec link feed, [database.md](../database.md)); they are
not `ptrfield` lines in `db/seeds.txt`. `cli.py ptrfields` prints the same list as `ptrfield`
lines (about 3,600, the code routine words of the action scripts included).
