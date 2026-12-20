# Names proposed by name-j (engine_3, engine_7) for other modules

name-j named `engine_3` (`C0:D1FE-FFB0`) and `engine_7` (`C2:A000-D411`). Below: things
for other owners. Module docs: `docs/modules/engine_3.md`, `docs/modules/engine_7.md`;
animation script format: `docs/formats/animation-scripts.md`.

## Routines

| Address | Module | Proposed name | Evidence |
|---|---|---|---|
| `C0:005D` | ui_1 | `BattleMsg_UpdateEntryFar` | `jmp BattleMsg_UpdateEntry`; the only caller is `Dialogue_RunFrame` (`C2:C792`) when no text is shown and no event runs |
| `C2:0000` | vm (module of the set-up interpreter) | keep the vm name; note | `Entity_TrySpawn` (`C0:DDE3`) starts types `$57-$7F` here with `$0300/$0302` = position and `objectSetupMode = $80` |
| `C2:0003` | vm | `Setup_AnimateObjectFar` | `Object_AnimateOne` (`C0:FD12`) calls it instead of the animation script while `objectSetupMode` bit 7 and the object's `effectState` is not negative |
| `C2:0006` | vm | `Setup_DrawObjectFar` | `Object_Draw` (`C0:E3CF`) calls it for set-up objects |
| `C2:000C` | vm | `Setup_DrawFar` | `Object_DrawAll` (`C0:E38E`) calls it once per frame while `objectSetupMode` bit 7 |

`C1:C9F1` (engine_5): called by `Party_UpdateAttackGauge` (`C0:EBDF`); purpose still not
clear to me either (it only acts when `colorCycle` bit 3 is set), no name proposed.

## Comments to correct

- engine_6 `AnimScript_Cmd1Byte` (`C1:D5C0`): only commands `$80-$AF` reach it
  (`AnimScript_Run` sends `$B0-$EF` to `Cmd2Byte`, `$F0-$F7` to `Cmd3Byte`, `$F8-$FA` to
  `Cmd4Byte` and handles `$FB-$FF` itself).
- engine_2's note on `paletteAltSource` (`$2A`) can add: bit 6 = tint all 256 colours (else
  16-255), bit 7 = fading back; `Palette_StepTint` clears it when the tint is back at 0.

## RAM / struct

- New global `struct Actor` fields (appended in offset order): `slotState $00`,
  `layerFlags $0B`, `frameChanged $0C`, `displayFlags $0E`, `hideTimer $0F`, `animId $11`,
  `animScriptPos $16`, `animScriptStart $18`, `actionKind $1C`, `frameFlags $28`,
  `animKey $30`, `entityOffset $34`, `shakeTimer $39`, `animStepActive $41`,
  `entityFlags $44`, `triggerTile $4B`, `weaponTrailActive $61`, `attackAnimTable $65`,
  `weaponPieceTable $6A`, `frameFlip $88`, `shadowSize $89`, `oamAttr $8B`,
  `colorCycle $100`, `colorCycle2 $104`, `attackRecoveryTimer $1ED`. Other modules use the
  same offsets raw (engine_4/5/6 `+$11`, `+$1C`, `+$30`, `+$61`, `+$1ED` ...): their
  owners can now bind them with `.loword(actors+Actor::field)` overrides.
- **Overlap for the RAM owner / engine_4:** `spritePieceBuffers` (`7E:C000`, `$C00`, engine_4)
  covers `7E:C600` (sprite palette save of `Palette_SaveSprites`), `7E:C700`
  (`animSpeedTable`) and `7E:C800-CB3F` (`entityTable` and the bytes `Object_ClearAll` clears
  after it). The buffer is `$100` per slot at `actor / 2`, so slots 6-11 would collide with
  these tables; either those slots never build pieces there, or the symbol is too wide. I
  named `animSpeedTable` and `entityTable` as their own symbols; lint accepts it, but which
  name an operand gets should be checked by whoever settles the layout.
- `entityListCount`/`entityListPointer` (`7E:E800/E802`) lie inside actor slot 4: the map
  header stores them there before `Object_ClearAll` (which reads the pointer first, then
  clears `7E:E600-F7FF`).
- Unnamed actor bytes seen in my code: `+$1A/$1B`, `+$1D`, `+$26`, `+$29`, `+$2E`, `+$32`,
  `+$36/$37`, `+$43`, `+$48/$49` (possibly two uses), `+$63`, `+$6E`, `+$8A`,
  `+$114-$117`, `+$126`, `+$128-$135` (see the module docs).

## For the graphics / codec owner: bank `$D1` animation data

Format in `docs/formats/animation-scripts.md`. A heuristic scan from the 77 distinct type
tables (type record `+5`) and every script they reach (following `$F1` calls) finds:

| Range | Content (heuristic) |
|---|---|
| `D1:37CC-3EB6`, `D1:49B6-5510`, `D1:5AE4-5B3E` | animation tables: words, entry `(anim * 3 + dir)`, pointers to scripts in bank `$D1` |
| `D1:5C00-62C9` | scripts |
| `D1:784C-7861`, `D1:8071-85C6` | scripts |
| `D1:9800-CD28` | scripts (the largest block) |
| `D1:D25E-EFF8` | small groups of scripts (about 25 pieces) |

Table lengths are a guess (a table ends where the lowest script it points to starts), and
the tables reached from attack records (`attackAnimTable`, `D0:1000 + 12 * n`) and type
record `+$B` / `+$D` were not scanned, so expect more ranges. Scripts end with `$FF`;
command lengths are fixed by the command byte, frame entries are 2 bytes.

## For the tools owner

- `C2:AD52-ADAA` was tier 2 code (one `RTS` byte after `WorldMap_InitHdma`'s neighbour);
  it is data read by `WorldMap_InitHdma`. Added `notcode 02:AD52-02:ADAA` to
  `db/modules/engine_7/trace.txt` and reran `trace.py --module engine_7` (`--check`
  reported only engine_7 changing). Now typed in `data.txt`.
- No other wrong M/X or cut tables seen in these modules.
