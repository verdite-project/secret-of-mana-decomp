# Module `engine_5` (C1:A991-D42A)

Runs in mirror bank `$01`. Several neighbouring field subsystems; 92 of 95 routines are
named.

| Range | Content | Proposed subsystem / file |
|---|---|---|
| `A991-B033` | sprite-tile streaming handlers for objects 3-11 (D = `$4300`) | `gfx/sprite_stream.s` (with engine_4) |
| `B033-B17E` | map tile animation, list mode (`TileAnim_*`) | `map/tile_anim.s` |
| `B17E-B729`, `BFE0-C583` | generated tile animation frames (`TileAnim2_*`) | `map/tile_anim_gen.s` |
| `B729-B93E` | sidestepping around obstacle corners | `actor/sidestep.s` |
| `B93E-BFE0` | map collision for a movement step | `map/collision.s` |
| `C583-C9F1` | packed tile expansion into `effectTileBuffer` | `gfx/tile_expand.s` |
| `C9F1-CB38` | palette cycle, attack reset, stop motion, far anim command | `actor/actor_state.s` |
| `CB38-CD4E` | menu call from the field, camera save/restore | `field/menu_call.s`, `map/camera_save.s` |
| `CD4E-D42A` | party/object contacts, weapon boxes, striking map tiles | `party/contacts.s` |

## Tile animation

- Map header byte 0 bit 7: a list at `7F:8000` built by `TileAnim_Setup` / `TileAnim_AddEntry`,
  stepped each frame by `TileAnim_Update`.
- Bit 6: generated animations. Records at `7F:8200`, frames built once into `7F:8400` by
  `TileAnim2_Setup` / `TileAnim2_BuildFrames`, played by `TileAnim2_Update`. Modes 0-7 work on
  8px tiles (row/column shifts, waves via transpose), 8-15 on two-tile 16px frames
  (`TileAnim2_BuildWide*`, mirroring via `TileAnim2_ReverseBits16`).

## Movement

- `Map_TestActorStep` (jsl from `C0:D74F`) splits a move into horizontal, vertical or
  diagonal tests; `Map_TestTileShape*` handle tile shapes. Out: carry set = blocked.
- `Actor_SteerAroundObstacle` (jsl from `C0:EE8C` after 6 blocked frames, counter `$2D`)
  sidesteps along the other axis using `Map_TestSidestep*` / `Map_IsTileSolid`; timer `$0A`.

## Contacts (`Party_UpdateObjectContacts`, jsl from `Field_MoveActors`)

Per character: distance and facing tests against each object, weapon box (`$C0/$C2`)
against hurt box (`Combat_TestWeaponBoxes`, sets `pendingHits`), contact bits latched per
character (`$4E`, `$50-$58`, left unnamed), and `Party_StrikeMapTile` for breakable tiles
(`pendingRowFlags/Offset`).

## RAM

`cameraSaveState` (`7E:CD00`: camera X1/Y1/X2/Y2, map id) and `cameraSaveBackup`
(`7E:CE00`). Contexts give DB = `$7E` inside the camera routines.

## Not understood (left automatic)

- `C1:BC2C`: unreferenced (horizontal then vertical step test).
- `C1:CAE7`: unreferenced (menu object redraw + spell effect + OAM clear).
- `C1:C9F1`: sets palette `$8D` when `$100` bit 3 is set; caller's purpose unknown.

## Bugs / oddities noted

- `TileAnim2_BuildWideRight` (`C1:C195`): the `jsr C1:C357 / bne` loop has no `dex`.
- `Party_LatchContactBit` / `Party_TestFacingContact` do **not** pop their caller's return
  address (an earlier note said so). `phx / pla / pla` with 8-bit A pulls X back and leaves
  A = X's high byte (character 0/1/2 -> 0/2/4), the source of the character's contact bit;
  the same idiom is inline at `C1:CF71`. Runtime coverage agrees (they return normally), and
  the code after the calls (`C1:CF61`, `CFC3`, `CFD0-CFE4`) is now traced as code (review-a).
- `C1:CB12` (`AnimScript_ExecCmdFar`) shows as not reached although the stub `C1:8003`
  (called with jsl) jumps to it.
