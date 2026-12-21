# Effect (Fx) data in bank `DC`

Own analysis of the effect engine (`fx` in bank `C1`, the spell effects of `fx`
in banks `D3` and `DC`). Codec: the misc codec, part `FX` of `tools/formats/misc/leftovers.py`,
asset `assets/misc/fx_effects.txt`. Ranges: `DC:F800-F906` (263 bytes), `DC:FA91-FBE0`
(336), `DC:FC05-FE89` (645). `DC:FE8A-FF29` (`Fx_FieldSpawnIntervals`, `Fx_SineTable`) is the
`fx.txt` part ([tables.md](tables.md)). The structs named here are declared in
`db/modules/fx/structs.txt` and `fx/structs.txt`.

Every pointer into this data is a 16-bit address in bank `DC`; the readers subtract the address of
`Fx_EffectData` (`DC:F800`) and index it (`lda f:Fx_EffectData,x`).

## Effect definition (16 bytes)

Loaded by `Fx_LoadEffect` (far `Fx_LoadEffectFar`) with X = the definition's
address; the palette part is read by `Fx_StartPaletteLayer`.

| Offset | Size | Field (`.fxeffect` key) | Use |
|---|---|---|---|
| `+0` | 1 | `tiles` | tiles to expand; the effect's tile buffer is `tiles * 32` bytes (`Fx_Alloc`); A of `Fx_ExpandEffectTiles` |
| `+1` | 2 | `source` | address in bank `D4` of the packed tiles (`Fx_ExpandEffectTiles` passes X - `$2000` with DB = `$D4` to `Gfx_ExpandTilesWithColorSet`) |
| `+3` | 1 | `blocks` | number of VRAM blocks |
| `+4` | 2 | `list` | the VRAM block list (`Fx_QueueVramBlocks`) |
| `+6` | 1 | `steps` | `FxPaletteLayer::stepKinds` |
| `+7` | 1 | `palInterval` | `FxPaletteLayer::paletteInterval` |
| `+8` | 2 | `frameColours` | address in bank `D1` of the palette frames, 5 colours each (`Fx_LoadColours` with A = `$D104`) |
| `+A` | 1 | `colInterval` | `FxPaletteLayer::colourInterval` |
| `+B` | 1 | `colourMath` | `FxPaletteLayer::colourMath`; nonzero: CGWSEL / CGADSUB / COLDATA are written |
| `+C` | 2 | `colours` | address in bank `C8` of 15 colours loaded into colours 1-15 of each target's palette (`Fx_LoadColours` with A = `$C81E`); 0 = none |
| `+E` | 2 | `sound` | argument of `Fx_PlayEffectSound` |

Definitions in the ROM: `Fx_DarkForceEffect` (`Fx_StartDarkForce`), `Fx_FireballEffect`
(`Fx_StartFireball`), `Fx_EvilGateEffect` (`Fx_StartEvilGate`), the four of `Fx_BurstEffects`
(`Fx_StartTargetBursts`: spell kind 1, kind 3, a repeated round, the rest),
`Fx_FireBouquetEffect` (`Fx_StartFireBouquet`), `Fx_LucentBeamEffect` (`Fx_StartLucentBeam`),
`Fx_StreakEffect` (`Fx_StartStreaks`). Text: `.fxeffect tiles=$14, source=$A758, ..., list=LABEL, ...`; `list`
is written as the label of the block list.

## VRAM block list (3 bytes a block)

`Fx_QueueVramBlocks` queues one DMA descriptor per block:

| Byte | Use |
|---|---|
| 0 | VRAM tile: destination word address `$7000 + 16 * V` |
| 1 | source tile in the effect's tile buffer (address + `32 * S`), or `$FF`: clear the block (fixed-source DMA of `Fx_ZeroWord`) |
| 2 | bits 0-6 tile count (size = `32 * N`); bit 7: read VRAM back into the buffer (DMAP `$81`, BBAD `$39`) instead of writing |

Text: `.vblock V, S|clear, N[, save]`. Lists: `Fx_EffectData` (10, Dark Force), `Fx_FireballBlocks` (6), `Fx_EvilGateBlocks` (12),
`Fx_BurstBlocks` (38; its first two blocks are a raw piece before the codec range, which starts at
`DC:FA91`), `Fx_EffectData2` (15, Fire Bouquet), `Fx_VramSaveBlocks` / `Fx_VramRestoreBlocks`
(6 each, `Fx_SaveVramBlocks` / `Fx_RestoreVramBlocks`, count 6 passed directly),
`Fx_LucentBeamBlocks` (20), `Fx_StreakBlocks` (8).

## Sprite frame pieces (2 bytes a piece)

`Fx_SetSpriteFromFrame` sets one `FxSprite` from the piece at X (offset from
`DC:F800`) and returns X + 2:

| Byte | Use |
|---|---|
| 0 | `$FF`: hide the sprite (byte 1 unused). Otherwise bits 0-5 tile (+`$10` from `$30` on, + `$100`), bits 6-7 `FxSprite::flags` (bit 6 horizontal flip, bit 7 vertical flip) |
| 1 | high nibble: y = `4 * n - 32`; low nibble: x = `4 * n - 32`, added to the position on the stack |

Text: `.piece T, Y, X[, hflip][, vflip]` or `.piece hide[, B]`. Frame tables (base, pieces per
frame, reader):

| Table | Pieces / frame | Index | Reader |
|---|---|---|---|
| `Fx_DarkForceFrames` | 1 (5 frames) | `age^2 / 37` rounded to even | `Fx_StepDarkForceParticle` |
| `Fx_FireballTrailFrames` | 1 (27) | `3 * frame + frameBase` | `Fx_DrawFireballTrailSprite` |
| `Fx_EvilGateFrames` | 16 | `phase * 32`; phase 1 reads the 32 `$FF` bytes after the table (all hidden) | `Fx_DrawEvilGateFrame` |
| `Fx_BurstFrames` | 10 | `frame * 20`; frame 8 runs into the `$FF` bytes after the range | `Fx_DrawBurstFrame` |
| `Fx_BouquetFlowerFrames` | 4 (5 frames) | `frame * 8` | `Fx_DrawBouquetFlower` |
| `Fx_BeamSegmentFrames` | 6 (16 kinds) | `kind * 12`, kind from the beam direction; the pieces are drawn one after another as the segment ages | `Fx_AdvanceLucentBeam`, `Fx_AnimateLucentBeam` |
| `Fx_BeamEndFramesA`, `Fx_BeamEndFramesB` | 4 (4 directions) | `direction * 8`, table by approach side | `Fx_EndLucentBeam` |
| `Fx_StreakFrames` | 1 (4 frames) | `frame * 2` | `Fx_MoveStreaks` |

## Other tables

| Address | Size | Contents | Reader |
|---|---|---|---|
| `Fx_DmaKindDmap`, `Fx_DmaKindVmain`, `Fx_DmaKindBbad` | 3 x 5 | DMAP, VMAIN, BBAD by DMA kind 1-5 (VRAM, CGRAM, WRAM, OAM, HDMA) | `Fx_AllocDmaDescriptor` |
| `Fx_FireballTrailFrameBases` | 10 | `FxFireballTrail::frameBase` of the 10 trail sprites (index count - 1) | `Fx_AllocFireball` |
| `Fx_FireballTrailHistory` | 10 | `FxFireballTrail::historyIndex` (signed bytes) | `Fx_AllocFireball` |
| `Fx_RegisterHighTargets` | 52 | by PPU register `$2100-$2133`: where the high byte of a queued value goes | `Fx_NewRegisterWrite`, `Fx_WriteQueuedRegisters`, `Fx_CommitRegisterShadows` |
| `Fx_RegisterInitTable` | 38 x 2 | (register, value) pairs queued at start-up | `Fx_WriteRegisterTable` (24-bit pointer, count 38) |

## Not covered

- `DC:F7FA-F7FF` (6 bytes) between the LZ blob `DC:F240` and `DC:F800`: the only read is
  `Lz_FetchToken` reading one byte past the end of that stream; no layout found.
- `DC:FA8B-FA90`: the first two blocks of the burst list (`Fx_BurstBlocks`), a raw piece at the
  start of `fx/effect_data.s`.

## Edit tests

On the extracted text: a piece offset `-8 -> -4` -> one byte (`DC:F82F` `$66 -> $76`); `vflip`
on a piece -> one byte (`DC:F830` `$02 -> $82`); a block made `clear` -> one byte (`DC:F804`);
a `sound` field -> one byte; a block removed from the Dark Force list and one added to the
fireball list (with `blocks` updated) -> the fireball list moves to `DC:F844` and its
definition's `list` word follows (`DC:F8A7` `$47 -> $44`); a piece offset that is not a
multiple of 4 is rejected.
