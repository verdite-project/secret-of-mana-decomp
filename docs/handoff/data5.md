# Hand-off: data5 (final data pass)

Agent data5 settled the raw `.incbin` leftovers from data4. This pass created no commits, pushes or uploads.
No outside sources were used, so `docs/sources.md` is unchanged.

## Raw count

| State | Build's "incbin from the ROM" |
|---|---|
| before data5 | 6,913 |
| after data5's codec work | 2,605 |
| after main's module moves (object_4 / module_c_2, seeds) | **2,599** |

The generated source's `.incbin "rom/..."` statements add up to 2,469 bytes in 27 pieces. The other
130 bytes come from a counting artefact, not from raw data:

- `C8:0600-0681` is a `ptr16` table (`db/modules/data/data.auto.txt`). It is emitted entirely
  as `.addr` lines.
- `tools/dis/gen.py` `_emit_incbin` still adds `e - s` for the whole region (`self.stats["incbin_bytes"] += e - s`).
  It also writes an unused `rom/C80600.bin`.
- **Proposal for the tools/dis owner:** count only the bytes actually emitted as `.incbin`, and skip
  writing the unused `.bin`.

## Ranges decoded

| Range | Bytes | Codec / file | Content |
|---|---|---|---|
| `C7:7129-7312` | 490 | misc `menus.txt` | window open/close positions, origin, size, text size, tilemap size, style colours, edge and side tiles, letter pair table `C7:7299` |
| `C7:74EA-784B` | 866 | misc `menus.txt` | menu tile lists, widget lists, tile blocks, file tile strip, empty-slot word, layout records `C7:780A` |
| `DC:F800-F906` | 263 | misc `fx_effects.txt` | Dark Force, Fireball, Evil Gate effect definitions, block lists, frame pieces, DMA kind tables |
| `DC:FA91-FBE0` | 336 | misc `fx_effects.txt` | burst block list (from entry 3), 4 burst effects, 10 burst frames |
| `DC:FC05-FE89` | 645 | misc `fx_effects.txt` | Fire Bouquet, VRAM save/restore blocks, register target and init tables, Lucent Beam, streak |
| `D9:FE12-FF07` | 246 | misc `ring_messages.txt` | setting status masks, 9 shop messages (dialogue text), spirit pulse colours |
| `D9:FF08-FFDE` | 215 | gfx `bits` | unused 8x8 1bpp hex digit font |
| `D2:7D0C-7DFF` | 244 | gfx `frames` (new `chain=` option) | 13 unused sprite frame records laid back to back, plus a 44-byte and a 5-byte raw block inside the text |
| `C0:36A2-37AC` | 267 | misc `leftovers.txt` | unused old status names (dialogue text) |
| `C0:637D-63FF` | 131 | misc `leftovers.txt` | battle message window codes, then unused old battle strings (older encoding, `zb`) |
| `C7:7BB7-7BFF` | 73 | misc `leftovers.txt` | weapon level type name pointers, old pointer copy, old type names |
| `CC:0B79-0BF2` | 122 | misc `leftovers.txt` | unused old naming help text (dialogue encoding with an older pair table) |
| `D2:8200-8399` | 410 | misc `leftovers.txt` | older copy of `RingMenu_Entries` (`D8:FD7E`, 37 bytes differ) |

In total data5 claimed 4,308 more bytes in codecs. The misc codec now holds 41 ranges and 15,614 bytes.
The gfx codec holds 212 ranges and 858,515 bytes. All manifests together hold 381 ranges and 1,886,551 bytes.

New formats are documented in `docs/formats/menus.md` and `docs/formats/effects.md`. The text ranges are in
`docs/formats/text.md`, the frame `chain=` option and hex font in `graphics.md`, and the table summary in `tables.md`.
`docs/formats/README.md` has the updated codec table and the final still-raw table.

The codec additions are:

- `tools/formats/misc/statements.py` adds the `.text/.textz`, `.tile/.run/.widget/.end`, `.vblock/.piece/.fxeffect`
  statements.
- `misc/layout.py` adds the kinds `tz tx tp zb mtiles mwidgets mblocks vblocks pieces fxeffect`.
- `setup/listing.py` is now quote-aware for commas and `;`.
- `misc/parts.py` now rejects any table that grows past its range.

## Animation `$F9` fix (coordinator note)

`$F9` (sound) is 3 bytes, not 4. The evidence is in the reader:

- `AnimScript_Cmd4Byte` does a `dec` at `C1:D4F9` for `$F9`, so the script pointer advances by 3.
- `AnimScript_SkipCommand` still counts 4 for `$F9`. This is a game quirk, documented as such.

What changed:

- `tools/formats/anim/script.py` `cmd_len` returns 3 for `$F9`, and the text form is `sound a b`.
- Four scripts at `D1:5C39/8467/85C9/86E5` and the 68 `$F1` calls are now decoded as labelled calls.
- The asset file was renamed `scripts.txt` → `scripts_v2.txt` so that older assets/ trees still build.
- The round trip is exact.
- `docs/formats/animation-scripts.md` is corrected.

**The workaround in `tools/dis/reloc.py` that feeds those 68 call pointers can be dropped.** I did not
edit tools/dis.

## Sync with main

I checked again after main's boundary moves (C2:D057-D3F8 to object_4, D0:DEEC-DEFB to module_c_2) and the `db/seeds.txt` setup feeds:

- All my ranges still verify.
- The strict build gives MATCH with 0 fallbacks.
- Two new small raw pieces appeared. They come from the moves, not from codec work:
  - `C2:D077-D07F` (9 bytes: `00 00 00 F7 F7 94 94 94 94`).
  - `D0:DEFB-DEFF` (5 bytes: `60 7F 97 99 98`).
  - The module owners may want to type them.

## Edit tests run (all as expected)

### misc text

- Changing one letter changes 1 byte (`D9:FE22`).
- A string that grows is rejected by the new range check.

### Letter pair table

- Changing entry 0 changes 1 byte.

### Menus

- Changing a tile row changes the 2-byte position word at `C7:7507`.
- Changing a frame size changes 1 byte (`C7:757B`).
- When the lists move, the record words follow: `C7:7826` `$7538`→`$753C`, `C7:7832` `$7522`→`$7526`.
- Changing a block word changes 1 byte.

### Fx

- Piece offset: `DC:F82F` `$66`→`$76`.
- vflip: `DC:F830` `$02`→`$82`.
- vblock `clear`: changes `DC:F804`.
- Sound field: changes 1 byte.
- When the list moves, `DC:F8A7` goes `$47`→`$44` and blocks go `$06`→`$07`.
- A piece offset that is not a multiple of 4 is rejected.

### frames chain

- piece x: `D2:7D3C` `$70`→`$74`.
- alt flag: `D2:7DF9` `$E9`→`$69`.

### bits hex font

- One pixel: `D9:FF0A` `$66`→`$76`.

### anim

- Sound operand: changes `D1:5C38`.
- Call retarget: `D1:5C3A` `$2C`→`$39`.
- A sound with 3 operands is rejected.

## Final raw list (build count 2,599)

| Range | Bytes | What was ruled out |
|---|---|---|
| `DC:F02F-F23F` | 529 | Ruled out: an LZ blob, any LZ header inside it, a stream ending at `F240` (token walks converge at `F267`), a copy of other ROM bytes, a static reference. Entropy is 7.0 bits/byte. The only coverage read is `Lz_FetchToken` one byte past the previous stream. Likely the tail of an older LZ stream; this cannot be proven. |
| `C0:FD22-FF23` | 514 | engine_3's `SineQuarterTable`; not mine, left alone |
| `C0:7EDF-7FFF` | 289 | Dead code of an older build (see the proposals below); not data |
| `C7:FA22-FAFF` | 222 | Ruled out: tiles, an LZ header (type `$91`), a title-picture Huffman container (node count `$94` needs a 445-byte header), a copy of other ROM bytes, any reader. Entropy is 6.8 bits/byte. |
| `DB:F79D-F82D` | 145 | No static reference and no coverage read; `D0:BB0C` pointer entries point into it (data4). No layout found. |
| `C0:FF24-FFAF` | 140 | A word ramp up to `$0100` (byte-shifted sine top); no reader |
| `DB:FF8A-FFEE` | 101 | Rising bytes `$C0`-`$FE` (sine top); no reader |
| `DC:FF2A-FF7F` | 86 | 10 words `$00FF`, then bytes, after `Fx_SineTable`; no reader |
| `C0:37AD-37FF` | 83 | Nine copies of the credits colour triple `7FFF 7FFF 5694`, then 24 bytes of no known shape; no reader |
| `C1:003C-0084` + `C1:2741-2759` | 98 | `$FF` padding around code with no caller (data4 proposal) |
| `C0:FFB0-FFDF` | 48 | Cartridge header area |
| `CF:FFD3-FFFF` | 45 | Not text; no reader |
| `C2:AECC-AEF3` | 40 | 1bpp-looking bytes, no reader |
| `C7:B464-B47F` | 28 | Past-the-end `Lz_FetchToken` read only; no LZ header, not a copy |
| `D1:F101-F117` + `D4:4D1C-4D27` | 35 | Parts of tiles shared with neighbouring anim ranges |
| `C7:FBD0-FBDF` | 16 | No reader |
| `CC:0BF3-0BFF` | 13 | After the old naming help text; no shape |
| `C2:D077-D07F` | 9 | New since main's object_4 move |
| `DC:F7FA-F7FF` | 6 | Past-the-end `Lz_FetchToken` read only |
| `D0:DEFB-DEFF` | 5 | New since main's module_c_2 move |
| `DC:FA8F-FA90` | 2 | Bytes 4-5 of the burst block list; see the proposal below |
| `C9:FFF9`, `D0:4ED0`, `C7:C1BD`, `D8:FF16` | 15 | Small gaps. `D8:FF16`'s only coverage read is a `RingMenu_SetCentre` underflow (X=`$FFFE` into `RingMenu_Angles`), not a reader. |

## Code-map corrections proposed (for the module owners; db/modules not edited)

### 1. `C0:7EDF-7FFF` is dead code from an older build, assembled at its own address

- `C0:7EF7-7FF1` is a copy of `C0:7DE4-7EDE` (m16 x16), apart from 2-byte operands.
- Calls inside the copy are shifted by `+$113`; calls out of it are shifted by `+$13F` / `+$138`.
- The message immediate is `#$FF3C` instead of `#$FEEC`.
- Around the copy:
  - `C0:7EDF-7EE2` and `7EEB-7EEE` are ASCII `RAMU`.
  - `7EE3-7EEA` and `7EEF-7EF4` are `tsb` / `jsl $D0D5C1` / `rts` fragments.
  - `7EF5-7EF6` is an operand tail.
  - `7FF2-7FFF` ends with `jsl $D0D5B4` / `rts`.
- Proposal: trace it as dead code with m16 x16 from `C0:7EF7`, and do not follow its calls, since
  they point into the wrong routines. Alternatively, leave it raw with a comment. I left it raw.

### 2. `DC:FA8B-FA8E` should become data

- The `.byte $00,$FF,$40,$40` at the end of `module_e_dcf927.s` is the first 4 bytes of the burst VRAM
  block list.
- Once the code map ends at `DC:FA8B`, the `fx_effects.txt` range can start at `FA8B` and
  `DC:FA8F-FA90` will be claimed.

### 3. Immediates that should become label operands, so the tables can move when edited

- **module_e:**
  - `ldx #$F81E/F8A3/F8D7/FAFD/FB0D/FB1D/FB2D/FC32/FD4A/FE72`
  - `adc #$F82E/F859/F8E7/FB3D/FC42/FD5A/FE82`
  - `ldy #$FC6A/FC7C/FE1A/FE3A`
  - `ldx #$FCC2`
- **module_c / module_c_1:** `ldx #$FE20` ... `#$FEEC` for the 9 shop messages. This includes `#$FED1`,
  which is loaded at module_c line ~1306.
- **ui:**
  - `ldy #$7703`
  - `adc #$780A`
  - `ldy #$75D2`
  - the `ldy #.loword(data_C776AF)` family, which should point to the menu asset labels.

### 4. Names (from the asset labels)

| Address | Name |
|---|---|
| `C7:7135..` | `Window_OpenPosition`, `Window_ClosePosition`, `Window_Origin`, `Window_Size`, `Window_TextSize`, `Window_TilemapSize`, `Window_StyleColoursB/A`, `Window_EdgeTiles`, `Window_SideTiles` |
| `C7:7299` | `Text_PairTable` |
| `C7:77E5` | `Menu_FileTileStrip` |
| `C7:7805` | `Menu_EmptySlotWord` |
| `C7:780A` | `Menu_LayoutRecords` |
| `C7:7BB7` | `WeaponLevels_TypeNamePtrs` |
| `D9:FE12` | `RingMenu_SettingStatusMasks` |
| `D9:FEF4` | `RingMenu_SpiritPulseColours` |
| `DC:F838` / `F83D` / `F842` | `Fx_DmaKindDmap` / `Fx_DmaKindVmain` / `Fx_DmaKindBbad` |
| `DC:FC8E` | `Fx_RegisterHighTargets` |
| `DC:FCC2` | `Fx_RegisterInitTable` |

### 5. tools/dis

- Drop the reloc.py `$F1` workaround (see the anim fix above).
- Fix the incbin byte count for pointer-only regions (see the raw-count section).

## Final checks

- **Codec verifies:** all ten passed (misc, event, tables, vm, setup, anim, lz 22/22, sound, gfx 232
  round trips, maps 27/27).
- **Strict build:** `python tools/build.py --build-dir build/data5/full --strict-assets` gives MATCH,
  381 codec ranges, 0 fell back, 2,599 incbin.
- **Lint:** `python tools/lint.py` ends `lint: 0 error(s), 0 warning(s)`.

## Not done

- **Undecodable without a reader:** `DC:F02F`, `C7:FA22`, `DB:F79D`, `C0:37AD` (tail), `CC:0BF3` and the
  sine-top fragments remain raw. Everything I tried is listed above. None of them has a reader, so no
  format can be proven.
- **Left raw pending code-map work:** `C0:7EDF` waits on the module owner's decision (dead code), and
  `DC:FA8F-FA90` waits on the code-map change.
- **Not touched:** the 130-byte count artefact (tools/dis owner), and engine_3's sine table `C0:FD22`.
