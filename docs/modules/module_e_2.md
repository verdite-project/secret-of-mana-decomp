# Module `module_e_2` (C1:2257-C1:8000)

Runs in mirror bank `$01`. Four unrelated parts, all using the frame prologue
(`PHD / PHP / REP #$20 / TSC / SEC / SBC #n / TCD / TCS`): direct-page operands are stack
locals. 146 of 179 routines are named; the 33 left automatic are listed at the end.

| Range | Content | Proposed subsystem / file |
|---|---|---|
| `2257-2728` | AI interpreter core: opcode table, step/run/start/restart, reaction calls | `ai/interpreter.s` |
| `2728-280F` | dead copies of `2710`/`26FB`/`26E0`, `$FF` padding, D3/DC thunks | (stays with `ai/interpreter.s`) |
| `280F-2C0B` | Fx DMA queue | `fx/dma.s` |
| `2C0B-2EEC` | spell kind 1 bursts; far wrappers used by D3/DC effect code | `fx/burst.s`, `fx/far.s` |
| `2EEC-302E` | Fx NMI handler, frame wait | `fx/nmi.s` |
| `302E-3711` | VRAM save/clear blocks, palette capture, palette layer and its step handlers | `fx/palette_layer.s` |
| `376A-3BD3` | sounds, effect loading, sprite helpers, spell effect driver | `fx/spell.s` |
| `3BD3-3D8F` | heap of 64-byte blocks | `fx/heap.s` |
| `3D8F-4161` | sprite pool and OAM | `fx/sprites.s` |
| `4161-43F1` | palette slots | `fx/palettes.s` |
| `43F1-46B0` | queued PPU register writes | `fx/registers.s` |
| `46B0-4B64` | random, bit and memory helpers, field effect, sine/cosine scaling | `fx/math.s`, `fx/field.s` |
| `4C00-4CE5` | LZ decompressor | `lz/lz.s` |
| `4CE5-4D44` | reset hand-over to the boot program | `boot/reset.s` |
| `4D80-7FFF` | data owned by the codecs (`db/assets/vm.txt`) | assets |

## AI interpreter core (`2257-2728`)

Format and handler semantics: [`ai-scripts.md`](../formats/ai-scripts.md), names of the
handlers in `module_e_1`: [`handoff/vm.md`](../handoff/vm.md).

- Entries: `Ai_Start` (far `C1:0020`), `Ai_CallReaction` (far `C1:0024`), `Ai_Run` (far
  `C1:0028`, from `C1:D948`). Every routine works on `struct Actor` (Y = record, DB = `$7E`).
- `Ai_Run` normalises X to `$E000 + (X & $1FFF)`, holds characters with
  `Ai_CheckPartyControl`, then calls `Ai_Step` until a handler returns 0 (256 steps at
  most, then the script is restarted through `C1:0100`).
- Fields added to `struct Actor` in `db/global/structs.txt`: `screenY` `$22`, `height`
  `$45`, `aiScriptPos` `$144`, `aiCounters` `$146`, `aiFlags` `$14C`, `aiLastAction`
  `$14D`, `aiCallDepth` `$14F`, `aiCallStack` `$150` (16 words).
- `Ai_CommitCallDepth` (`26E0`) is an `entry`: the call-depth tail of `Ai_CallReaction`.

## The Fx engine (`280F-4B64`)

A self-contained engine for spell and field visual effects. It installs its own NMI
handler for the duration of an effect (`Fx_InstallNmiHandler` patches the NMI vector
bytes with `JML Fx_Nmi`; nested installs count `fxNmiDepth`). All its variables live at
`7E:8200-8437` (`ram.txt`, prefix `fx`).

- **Heap** (`Fx_InitHeap`): 240 blocks of 64 bytes from `7E:8200`; `fxHeapRuns` holds the
  run length at each run's first block, `fxHeapOwners` the owner. The engine's own
  variables and the game's region `7E:9000-A25F` are reserved at init. `Fx_Alloc` takes a
  byte size in X and returns the address in X.
- **DMA queue**: 32 `FxDma` records (`structs.txt`). `kind` is `FX_DMA_VRAM` ...
  `FX_DMA_HDMA`, plus `FX_DMA_FREE_SOURCE` (free the source block after the transfer) and
  `FX_DMA_QUEUED`. DMAP, VMAIN and BBAD per kind come from `DC:F838/F83D/F842`. The queue
  runs in `Fx_Nmi`, or at once when `fxDmaImmediate` is set.
- **Sprites**: 64 `FxSprite` and 16 `FxSpriteGroup` (4 sprites each), written to the OAM
  buffer in priority order by `Fx_WriteSpriteToOam` and uploaded with a kind-4 DMA.
- **Palette slots**: 16 slots of 32 bytes at `fxPalettes`, saved copies at `+$200`; word 0
  bit `$8000` marks a free slot.
- **Register writes**: 64 nodes of 4 bytes (register, -, value word). The persistent list
  (`fxRegPersistentList`) and the per-frame list (`fxRegFrameList`) are written in the NMI;
  `DC:FC8E` gives per PPU register where the high byte of the value goes: 0 = nowhere
  (byte register), 1 = the next register, other = that register index.
  `Fx_CommitRegisterShadows` applies the lists to `fxRegShadows` the same way.
- **Effect slots**: an effect record starts with 4 `FxEffectSlot` (target, arg, step and
  end handler). Handlers are called through `PEA return / PHA handler-1 / RTS`; a step
  handler returns `$FF` while running and 0 when done.
- **Spell effects**: `Fx_RunSpellEffect` (far `C1:0038`, from `C1:8CAD` and `C1:CAFD`)
  maps the caster's `spellId` `$0C $0D $24 $25 $10 $1F $28` to kind 0-6 and calls
  `Fx_SpellKindHandlers[kind]`; the entries are `JSL` thunks into D3/DC effect code that
  calls back through the far wrappers at `2E78-2ED9`. `FxSpellEffect` holds the slots,
  the caster position (`Fx_GetActorPosition`: screenX, screenY - height), heading (256-step angle of the caster's facing, `Fx_FacingToHeading`),
  targets and a repeat count.
- **Field effect**: `Fx_InitFieldEffect` / `Fx_UpdateFieldEffect` (far `C1:0030` /
  `C1:0034`), driven by `eventFlags+$F7`; record at `fxFieldEffect`.
- **Sine**: `Fx_Sine` reads the 8.8 table at `DC:FEA8`; `Fx_Cosine` is sine of A + `$40`.

## LZ and reset (`4C00-4D44`)

See [`lz.md`](../formats/lz.md) and [`handoff/boot.md`](../handoff/boot.md).
`Lz_Decompress` copies `Lz_CopyLoopTemplate` (`4C06-4C2F`, never executed in place) to
the stack, patches its `MVN` bank operands and returns through `Lz_Exit` (pushed as
`Lz_Exit-1`). `Boot_Reset` / `Boot_ResetToAlternate` (far `C1:0010` / `C1:0018`) reset the
stack, decompress the boot program `C7:7C00` to `7E:8000` (`Boot_LoadProgram`) and jump to
`Boot_Main` / `Boot_MainAlternate`.

## Tables

`Ai_OpcodeHandlers` (`2257`, 256), `Fx_PaletteStepHandlers` (`36BC`, 4),
`Fx_ColourStepHandlers` (`36C4`, 8) and `Fx_SpellKindHandlers` (`3B2E`, 7) are jump
tables found by the tracer. `data.txt` types `Fx_ZeroWord` (`302C`, words) and
`Lz_TypeMasks` (`4C00`, 6 bytes). `27CC-2800` and `4B64-4C00` are `$FF` fill.

## Not understood / left automatic

| Address | Why |
|---|---|
| `2728 2729 275A 276F 2787 279F 27B4` | unreferenced stale copies of `2710`/`26FB`/`26E0` (tier 2/3) |
| `286C` | unreferenced; its loop never advances X |
| `2800 2BE8 2BF7 2C06 2EDD 4801` | `Fx_SpellKindHandlers` entries: `JSL` into D3/DC (`module_e_3`, unanalysed) |
| `2805 280A 2BED 2BF2 2BFC 2C01 2EE2 2EE7 4806 480B 4810 4815 481A` | unreferenced `JSL` thunks into D3/DC; probably handler addresses stored by D3 code as immediates |
| `3007` | calls `C1:8009` -> `C1:C583`, not analysed |
| `3113`, `31E4` | palette-slot selection for `Fx_CapturePalettes`, not fully traced |
| `3312`, `331F` | unreferenced tier 2; `JSL C0:641A` / `C0:641D` |
| `479D` | unreferenced; uses the caller's D frame |

Also open: the four 77-byte blocks at `C1:651A-664D` (codec data region), `7E:8218` and
`7E:8422` (written but purpose unclear), and the record layout of the burst (`2CC7`,
fields `$14-$18`) and field-effect records. `Fx_DrawBurstFrame`, `Fx_RandomizeBurst`,
`Fx_StepTargetBurst` and the burst handlers are tier-2 code reached only from the burst
slot handlers; their decoding is consistent.
