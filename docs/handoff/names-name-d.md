# Names proposed by name-d for routines outside module_e_2

Seen while naming `module_e_2` (`C1:2257-8000`). Proposals only; the owner applies them
when the code agrees.

## module_e_1 (C1:0000-2257)

The AI helper and opcode handler names in [`vm.md`](vm.md) section 1 match what the core
in `module_e_2` expects (handlers return `$FFFF` to continue, 0 to end the frame). Two
differences from vm.md for routines in `module_e_2`:

| Address | vm.md | Applied here | Why |
|---|---|---|---|
| `C1:24D7` | `Ai_ReverseDirection` | `Ai_ReverseActionDirection` | it flips the direction bits of the action arguments, not the facing |
| `C1:2599` | `Ai_NotifyCharacter` | `Ai_RecalculateCharacterStats` | its only call is `JSL C0:0036`, already named `Stats_RecalculateEntry` |
| `C1:2534` | (not analysed) | `Ai_SetFacingMoveAction` | action `$C1` (move) toward the direction from `C1:0502`, args `dir, 0, 5` |

Far stubs (`JSR` + `RTL` / `JML`) at the start of the bank:

| Address | Proposed name | Evidence |
|---|---|---|
| `C1:0010` | `Boot_ResetFar` | `JML Boot_Reset` |
| `C1:0014` | `Lz_DecompressFar` | `JSR Lz_Decompress`, `RTL` |
| `C1:0018` | `Boot_ResetToAlternateFar` | `JML Boot_ResetToAlternate` |
| `C1:0020` / `0024` / `0028` | `Ai_StartFar` / `Ai_CallReactionFar` / `Ai_RunFar` | as vm.md |
| `C1:0030` | `Fx_InitFieldEffectFar` | `JSR Fx_InitFieldEffect`, `RTL` |
| `C1:0034` | `Fx_UpdateFieldEffectFar` | `JSR Fx_UpdateFieldEffect`, `RTL` |
| `C1:0038` | `Fx_RunSpellEffectFar` | `JSR Fx_RunSpellEffect`, `RTL`; callers `C1:8CAD`, `C1:CAFD` |

## module_e_3 / banks D3, DC (effect code)

- The spell kind handlers (`Fx_SpellKindHandlers`, `C1:3B2E`) are `JSL` + `RTS` thunks
  into D3/DC: kinds 0-6 = `C1:2BE8` (`D3:EE5C`), `2C06`, `2BF7`, `2800` (`D3:EA00`),
  `2EDD` (`D3:F228`), `2C06` again, `4801`. The unreferenced thunks next to them
  (`2805 280A 2BED 2BF2 2BFC 2C01 2EE2 2EE7 4806-481A`, e.g. `2BED` -> `D3:F159`,
  `2BF2` -> `D3:EE14`) are probably step/end handlers whose addresses D3 code stores as
  immediates. Name the D3 targets first; the thunks can then take `<Target>Thunk` names. That code allocates with `Fx_AllocFilledFar` (`D3:EBA5`, `D3:ED80`,
  `D3:F2A9`, `D3:F510`, `D3:F8EF`, `D3:FDDF`, `DC:F9D3`) and uses the other far wrappers
  at `C1:2E78-2ED9`. Its routines would read best as `Fx_<Spell>Start` / `Fx_<Spell>Step`.
- `DC:F800` (effect entries, byte 0 = record size / 32), `DC:F838/F83D/F842` (DMAP, VMAIN,
  BBAD per DMA kind 1-5), `DC:FC6A/FC7C` (VRAM block list, bit 7 = save), `DC:FC8E`
  (register write modes), `DC:FEA8` (sine table, 8.8): proposed `FxEffectTable`,
  `FxDmaModes`, `FxDmaVmain`, `FxDmaBbad`, `FxVramBlocks`, `FxRegisterModes`, `SineTable`.

## RAM / globals

- `7E:0021 tmShadow`, `0022 tsShadow`, `0023 cgadsubShadow`, `0029 bgModeShadow` are in
  `module_e_2/ram.txt`; the main game writes them too, so they are candidates for
  `db/global/ram.txt`.
- `C1:37D9` (`lda $0022,x` in `Fx_PlayEffectSound`) and `C1:48B4/48B7/48BC` were given
  `tsShadow` / `lastDoor` / `fadeTargetColour` by the generator; they are record fields
  and are forced back to numbers in `operands.txt`.
