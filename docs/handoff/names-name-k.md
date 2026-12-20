# Names and notes from name-k (finishing engine_1 / engine_2)

Proposals for modules name-k does not own, and places where a field direct-page name now
shows on an unrelated use. The owner of each module decides.

## Routines outside engine_1 / engine_2

| Address | Proposed name | Evidence |
|---|---|---|
| `C2:AFD0` | (now `Party_ReloadWeaponsIfFlagged`, engine_7) | name-j's name is fine; consider `Party_ClearBarrelStatusFar`: C2:AFE3 clears status + 1 bit 2 (`STATUS_BARREL`) |
| `C2:AFE3` | (now `Actor_ReloadWeaponIfFlagged`) | active actor with status + 1 bit 2 and none of `$C1`: clears the bit; when `effectState` = 0 cancels `actionKind` (unless `ACTION_SWING`) and `animId`, sets `animKey = $FF`, reloads weapon graphics. Possible name `Actor_ClearBarrelStatus` |
| `C2:B01E` | (now `Actor_ResetAttackCharge`) | its `stz a:$E085,x` / `$E01A,x` / `$E01B,x` can now be bound: `$1A`/`$1B` are `Actor::chargeGauge` (step, level); `$85` see below |
| `C1:E40E` | (still `sub_C1E40E`, engine_6) | called by `Actor_StartAttack` / `Actor_StartSwing` (C0:B279, C0:B2DC); its result goes to `animId` |

## Actor fields

Added to `struct Actor`: `chargeGauge` (`$1A`), `returnTileFlag` (`$4A`), `heldControllerMask`
(`$8C`). Seen but not added:

| Offset | What the engine_2 code shows |
|---|---|
| `$0A` | walk timer of a door walk: `Door_StartTransition` sets `$20` / `$10` / `$18`, `Door_FinishWalk` waits for 0 |
| `$1F` | charge step delay: `Character_ChargeAttack` decrements it and steps the gauge when it goes negative (reset to 1: a step every other frame) |
| `$85` | nonzero: the AI wants a charge (`Field_HandleActionButtons` runs `Character_ChargeAttackA8` for characters without a controller); written by `Character_ChargeAttack`, cleared by `Actor_ResetAttackCharge` |
| `$36`, `$1D` | cleared when an attack starts (`Actor_StartAttack`, `Actor_StartSwing`) |

## Field names on unrelated uses (for the owners; not edited)

The field direct-page names are unscoped. Absolute operands below `$2000` are named even
without a `DB=`/`D=` context, so record offsets used as `abs,x` pick them up:

- **object modules (C2:0000-9FFF, `object_1` ... )**: about 1,000 `abs,x` operands such as
  `stz a:bg3SceneState,x`, `a:bg1ScrollX,x`, `a:tileAnimVram,x`, `a:bg1ScrollY,x` - X points
  at an object/effect record in bank-0 low RAM, so these are record fields (examples:
  `sub_C274F9`, `sub_C20A9A`, `sub_C20E9B`).
  A struct and `.loword(...)`-style overrides (or raw `$00B0`) would fix them.
- `Object_SortDrawLists` (engine_3, C0:E8D7): runs with D = `$0500` / `$0540` after the `tcd`
  at C0:E911 but shows `z:bg3ScrollX`, `z:paletteAltSource,x`, `z:displaySettingByte,x`:
  its context needs `D=?` (or the right record) from C0:E911 on.
- `Mode7Scene_*` (module_h, scope `mode7Scene`): `z:displaySettingByte` (`$30`) in
  `Mode7Scene_SetMatrix`, `_Main`, `_Multiply`, `_DivideSine`, `_BuildOam` - a scene variable,
  not the map header byte; needs a `mode7Scene`-scoped name.
- `Event_OpText` uses `z:mapHeaderFlags` (`$B8`) and `Effect_AnimateOnTarget` uses `z:doorMode`
  (`$E0`): check whether these modules run with D = 0 there.
- `Fx_StartTargetBursts` (`a:paletteAltSource,x`), `Fx_InitRegisterWrites`
  (`a:displaySettingByte,x`), `Dialogue_BindWindowObject` (`a:tileAnim2Count,x`,
  `a:layer1Width,x`): indexed record offsets, as above.

Checked and consistent (same meaning): `cameraStepX/Y` in `Actor_ApplyMove` and
`Layer_AutoScrollConstant`; `layer1Width/Height`, `layer2Width/Height` in the `Entity_*` spawn
window code; `layer1PixelWidth/Height` in the movement and weapon-trail code;
`pendingRowFlags` / `pendingRowOffset` in `Party_StrikeMapTile`.

## For the tools owner

- The tracer and generator handled all changes; `trace.py --check` reports no change in other
  modules after the engine_1 / engine_2 retrace.
- Wish: a way to stop the bank-0 low-RAM default for one `abs,x` operand class (record
  offsets) without writing a raw override per instruction.
