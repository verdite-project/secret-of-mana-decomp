# Names proposed by name-h for routines outside engine_1 / engine_2

Seen while naming `engine_1` and `engine_2`. Proposals only; the owner applies them when
the code agrees.

| Address | Proposed name | Evidence |
|---|---|---|
| `C0:FD22` | `SineTable` (quarter wave) | read by `WorldMap_LookupSinCos` with the quadrant folded by `WorldMap_SetQuadrantSigns` |
| `CF:FE00` | `Joy_ReadMultitap` | called by `Joy_ReadHardware`; returns A = `$FFFF` when a multitap is present, else the pad words |
| `C0:E640` | `Oam_PutBlock4` | draws a 4-tile sprite at X / Y |
| `C2:B1DB` | `WorldMap_EnterFieldAtDestinationFar` | `jml WorldMap_EnterFieldAtDestination` |
| `C0:DA81` | `Camera_MoveBody` | target of `Camera_Move` (`C0:D1F9`); moves the camera by `cameraStepX/Y` |
| `C1:CB38` | (name-a: `Menu_CallAndApply`) | opened by `Field_OpenRingMenu` after the camera is moved so the party is below screen y `$64` |
| `C2:B59D`, `C2:B5C9` | `Party_CanTakeCharacter*` (two checks) | `Controller_ReassignCharacter` calls C2:B59D with A = 0, 2, 4, then C2:B5C9 the same way, and takes the first character for which a call returns carry clear |

## Actor fields seen (not added to `struct Actor`)

| Offset | Meaning | Where |
|---|---|---|
| `$1C` | action state: `$80` attack (`Actor_StartAttack`), `$20` (C0:B2A7) | |
| `$4A` | nonzero: trigger check goes to `C0:BBD1` instead of the tile test | `Field_UpdateMapChange` |
| `$4B` | renumbered tile under the actor, compared with `firstTriggerTile` | `Field_UpdateMapChange` |
| `$8C` | controller number kept while the actor is busy | `Controller_TakeCharacter` |
