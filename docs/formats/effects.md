# Effect (Fx) data in bank `DC`

Own analysis of the effect engine (`module_e_2` in bank `C1`, the spell effects of `module_e_3`
in banks `D3` and `DC`). Codec: the misc codec, part `FX` of `tools/formats/misc/leftovers.py`,
asset `assets/misc/fx_effects.txt` (data5). Ranges: `DC:F800-F906` (263 bytes), `DC:FA91-FBE0`
(336), `DC:FC05-FE89` (645). `DC:FE8A-FF29` (`Fx_FieldSpawnIntervals`, `Fx_SineTable`) is the
`fx.txt` part ([tables.md](tables.md)). The structs named here are declared in
`db/modules/module_e_2/structs.txt` and `module_e_3/structs.txt`.

Every pointer into this data is a 16-bit address in bank `DC`; the readers subtract `$F800`
and index `DC:F800` (`lda f:DC:F800,x`).

## Effect definition (16 bytes)

Loaded by `Fx_LoadEffect` (`C1:37E7`, far `Fx_LoadEffectFar`) with X = the definition's
address; the palette part is read by `Fx_StartPaletteLayer` (`C1:332C`).

| Offset | Size | Field (`.fxeffect` key) | Use |
|---|---|---|---|
| `+0` | 1 | `tiles` | tiles to expand; the effect's tile buffer is `tiles * 32` bytes (`Fx_Alloc`); A of `Fx_ExpandEffectTiles` |
| `+1` | 2 | `source` | address in bank `D4` of the packed tiles (`Fx_ExpandEffectTiles` `C1:3007` passes X - `$2000` with DB = `$D4` to `Gfx_ExpandTilesWithColorSet`) |
| `+3` | 1 | `blocks` | number of VRAM blocks |
| `+4` | 2 | `list` | the VRAM block list (`Fx_QueueVramBlocks` `C1:302E`) |
| `+6` | 1 | `steps` | `FxPaletteLayer::stepKinds` |
| `+7` | 1 | `palInterval` | `FxPaletteLayer::paletteInterval` |
| `+8` | 2 | `frameColours` | address in bank `D1` of the palette frames, 5 colours each (`Fx_LoadColours` with A = `$D104`) |
| `+A` | 1 | `colInterval` | `FxPaletteLayer::colourInterval` |
| `+B` | 1 | `colourMath` | `FxPaletteLayer::colourMath`; nonzero: CGWSEL / CGADSUB / COLDATA are written |
| `+C` | 2 | `colours` | address in bank `C8` of 15 colours loaded into colours 1-15 of each target's palette (`Fx_LoadColours` with A = `$C81E`); 0 = none |
| `+E` | 2 | `sound` | argument of `Fx_PlayEffectSound` (`C1:37AD`) |

Definitions in the ROM: `DC:F81E` (`Fx_StartDarkForce` `D3:EA04`), `DC:F8A3`
(`Fx_StartFireball`), `DC:F8D7` (`Fx_StartEvilGate` `DC:F92B`), `DC:FAFD`, `FB0D`, `FB1D`, `FB2D`
(`Fx_StartTargetBursts` `C1:2C19`: spell kind 1, kind 3, a repeated round, the rest),
`DC:FC32` (`Fx_StartFireBouquet`), `DC:FD4A` (`Fx_StartLucentBeam`), `DC:FE72`
(`Fx_StartStreaks`). Text: `.fxeffect tiles=$14, source=$A758, ..., list=LABEL, ...`; `list`
is written as the label of the block list.

## VRAM block list (3 bytes a block)

`Fx_QueueVramBlocks` queues one DMA descriptor per block:

| Byte | Use |
|---|---|
| 0 | VRAM tile: destination word address `$7000 + 16 * V` |
| 1 | source tile in the effect's tile buffer (address + `32 * S`), or `$FF`: clear the block (fixed-source DMA of `Fx_ZeroWord`) |
| 2 | bits 0-6 tile count (size = `32 * N`); bit 7: read VRAM back into the buffer (DMAP `$81`, BBAD `$39`) instead of writing |

Text: `.vblock V, S|clear, N[, save]`. Lists: `DC:F800` (10), `DC:F847` (6), `DC:F8B3` (12),
`DC:FA8B` (38; its first four bytes are in `module_e`'s code file, the codec range starts at
`DC:FA91`), `DC:FC05` (15), `DC:FC6A` / `DC:FC7C` (6 each, `Fx_SaveVramBlocks` `C1:39A1` /
`Fx_RestoreVramBlocks` `C1:39BA`, count 6 passed directly), `DC:FD0E` (20), `DC:FE5A` (8).

## Sprite frame pieces (2 bytes a piece)

`Fx_SetSpriteFromFrame` (`C1:386F`) sets one `FxSprite` from the piece at X (offset from
`DC:F800`) and returns X + 2:

| Byte | Use |
|---|---|
| 0 | `$FF`: hide the sprite (byte 1 unused). Otherwise bits 0-5 tile (+`$10` from `$30` on, + `$100`), bits 6-7 `FxSprite::flags` (bit 6 horizontal flip, bit 7 vertical flip) |
| 1 | high nibble: y = `4 * n - 32`; low nibble: x = `4 * n - 32`, added to the position on the stack |

Text: `.piece T, Y, X[, hflip][, vflip]` or `.piece hide[, B]`. Frame tables (base, pieces per
frame, reader):

| Table | Pieces / frame | Index | Reader |
|---|---|---|---|
| `DC:F82E` | 1 (5 frames) | `age^2 / 37` rounded to even | `Fx_StepDarkForceParticle` `D3:EC44` |
| `DC:F859` | 1 (27) | `3 * frame + frameBase` | `Fx_DrawFireballTrailSprite` `D3:EF74` |
| `DC:F8E7` | 16 | `phase * 32`; phase 1 reads the 32 `$FF` bytes after the table (all hidden) | `Fx_DrawEvilGateFrame` `DC:FA25` |
| `DC:FB3D` | 10 | `frame * 20`; frame 8 runs into the `$FF` bytes after the range | `Fx_DrawBurstFrame` `C1:2D63` |
| `DC:FC42` | 4 (5 frames) | `frame * 8` | `Fx_DrawBouquetFlower` |
| `DC:FD5A` | 6 (16 kinds) | `kind * 12`, kind from the beam direction; the pieces are drawn one after another as the segment ages | `Fx_AdvanceLucentBeam` `D3:FB3F`, `Fx_AnimateLucentBeam` |
| `DC:FE1A`, `DC:FE3A` | 4 (4 directions) | `direction * 8`, table by approach side | `Fx_EndLucentBeam` |
| `DC:FE82` | 1 (4 frames) | `frame * 2` | `Fx_MoveStreaks` `D3:FE71` |

## Other tables

| Address | Size | Contents | Reader |
|---|---|---|---|
| `DC:F838`, `F83D`, `F842` | 3 x 5 | DMAP, VMAIN, BBAD by DMA kind 1-5 (VRAM, CGRAM, WRAM, OAM, HDMA) | `Fx_AllocDmaDescriptor` `C1:2896` |
| `DC:F88F` | 10 | `FxFireballTrail::frameBase` of the 10 trail sprites (index count - 1) | `Fx_AllocFireball` |
| `DC:F899` | 10 | `FxFireballTrail::historyIndex` (signed bytes) | `Fx_AllocFireball` |
| `DC:FC8E` | 52 | by PPU register `$2100-$2133`: where the high byte of a queued value goes | `Fx_NewRegisterWrite`, `Fx_WriteQueuedRegisters`, `Fx_CommitRegisterShadows` |
| `DC:FCC2` | 38 x 2 | (register, value) pairs queued at start-up | `Fx_WriteRegisterTable` `C1:445D` (24-bit pointer `#$FCC2` / `#$DC`) |

## Not covered

- `DC:F7FA-F7FF` (6 bytes) between the LZ blob `DC:F240` and `DC:F800`: the only read is
  `Lz_FetchToken` reading one byte past the end of that stream; no layout found.
- `DC:FA8B-FA90`: the first two blocks of the burst list; `DC:FA8B-FA8E` are a `.byte` line at
  the end of `module_e_dcf927.s` (code map), `FA8F-FA90` stay raw until that moves.
- Immediates that hold addresses of this data (`ldx #$F81E`, `adc #$F82E`, `ldy #$FC6A`,
  `ldx #$FCC2`, ...) are plain numbers in `module_e`; for relocation they need labels.

## Edit tests (data5)

On the extracted text: a piece offset `-8 -> -4` -> one byte (`DC:F82F` `$66 -> $76`); `vflip`
on a piece -> one byte (`DC:F830` `$02 -> $82`); a block made `clear` -> one byte (`DC:F804`);
a `sound` field -> one byte; a block removed from the Dark Force list and one added to the
fireball list (with `blocks` updated) -> the fireball list moves to `DC:F844` and its
definition's `list` word follows (`DC:F8A7` `$47 -> $44`); a piece offset that is not a
multiple of 4 is rejected.
