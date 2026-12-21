# Module `party`

The three characters as a party: which controller drives which character and how characters are
taken over or handed back to their AI, the per-frame party update, followers walking after the
leader, moving the characters with their screen limits, entering a map, contacts between the characters and objects (weapon boxes against hurt
boxes, breakable map tiles), ending statuses and attack charges, and dashing. Objects, and the
steps of every actor against the map tiles, are moved by `actor`, which also draws all actors; damage is computed in `combat`.

## Files

| File | Range | What it holds |
|---|---|---|
| `src/party/controllers.s` | `C0:BCF3-C0:BEFC` | controllers taking and releasing characters, `Trigger_SetupForMap` |
| `src/party/movement.s` | `C0:D5ED-C0:D74F` | `Party_MoveCharacter`, `Party_MoveWithCollision`, `Party_LimitToScreen` |
| `src/party/screen_limits.s` | `C0:D962-C0:DA6E` | the scroll-margin tests of `Party_LimitToScreen` (`Move_TestLeaveScreenX/Y`, `Move_CancelIfOtherLeavesX/Y`) |
| `src/party/frame.s` | `C0:EB06-C0:ED08` | `Party_UpdateFrame`, attack gauge, HUD digits |
| `src/party/follow.s` | `C0:EE8C-C0:F1AE` | `Party_FollowLeader`, `Party_ComputeFollowSpeed`, gathering at triggers |
| `src/party/contacts.s` | `C1:CD4E-C1:D42A` | `Party_UpdateObjectContacts`, weapon hit boxes, striking map tiles |
| `src/party/map_entry.s` | `C1:DC8F-C1:DFCF` | entering a map, entry walks, ground tiles, palette rows of the characters |
| `src/party/character_init.s` | `C1:E06F-C1:E0D7` | `Party_InitCharacter`: one character set up for the new map |
| `src/party/status_reset.s` | `C2:AFD0-C2:B091` | ending the Barrel status and attack charges, stopping an idle party |
| `src/party/dash.s` | `C2:B59D-C2:B75E` | controller checks for taking a character, `Ppu_ResetRegisters`, `Party_HandleDashInput` |

## Entry points

- `Party_UpdateFrame` (`C0:EB06`, every field frame): characters, followers, objects.
- `Party_UpdateObjectContacts` (jsl from `Actor_MoveAll`, `actor`).
- `Controller_ToggleCharacter` (far form `Controller_ToggleCharacterFar`): from Select, from the
  multitap change in `Joypad_ReadHardware`, and from `Event_OpPartyRemove`.
- `Party_GatherToTrigger` (`C0:F025`, event VM), `Party_HandleDashInput` (`C2:B665`, field frame),
  `Ppu_ResetRegisters` (`C2:B5E7`, reset and file load).
- `Combat_ResetPartyState`, `Party_InitNewGame`, `Stats_ReequipPartyWeapons` and
  `Party_SaveTriggerPosition` are in `combat` (far entries of `C0:3800`).

## Controllers and characters

`controllerCharMask` (`$D9-$DB`) holds the character bit each controller drives; the actor's
`controllerMask` (`+$2C`) holds the controller number (1, 2, 4). While the actor is frozen or
petrified, `Actor_ApplyRefreshFlags` (`C1:939C`) moves it to `heldControllerMask` (`+$8C`), which
also blocks `Controller_TakeCharacter`. `Controller_ToggleCharacter` drops or takes a character;
released characters go back to their AI (`Actor_RestartAi` -> `Ai_StartFar`).
`Hud_DrawControllerMarks` writes the controller digit (BG3 tiles `$21-$23`, `$16` = none) above
each HUD record.

## Contacts

`Party_UpdateObjectContacts`, per character: distance and facing tests against each object, the
weapon box (`$C0/$C2`) against the hurt box (`Party_TestWeaponBoxes`, sets `pendingHits`),
contact bits latched per character (`$4E`, `$50-$58`, unnamed), and `Party_StrikeMapTile` for
breakable tiles (`pendingRowFlags/Offset`).

`Party_LatchContactBit` and `Party_TestFacingContact` do not pop their caller's return address:
`phx / pla / pla` with 8-bit A pulls X back and leaves A = X's high byte (character 0/1/2 ->
0/2/4), the source of the character's contact bit. The same idiom is inline at `C1:CF71`. The
runtime coverage agrees (they return normally), and the code after the calls (`C1:CF61`,
`C1:CFC3`, `C1:CFD0-CFE4`) is traced as code.

## RAM

`controllerCharMask` (`$D9-$DB`), `partyScriptControl` (`$F1`), `bgPaletteShadow` /
`spritePaletteShadow` (`$0600` / `$0700`) with saved copies at `bgPaletteCopy` / `spritePaletteCopy`, `oamBuffer` /
`oamHighBuffer` / `oamIndex`, `hudCharacters` (`$0A50`, 16 bytes per character), `nmiRequest`
(`$EC`); see `db/modules/party/ram.txt` and `db/global/ram.txt`. Actor fields: `controllerMask`,
`heldControllerMask`, `returnTileFlag`, `chargeGauge` (`struct Actor`, `db/global/structs.txt`).

## Not understood

- Actor bytes used here without a name: `+$1A/$1B` (cleared at an action's end), `+$1D`, `+$26`
  (index into `weaponPieceTable`), `+$29` (forced-move bits), `+$2E` (hit mask for trails), `+$32`
  (despawn request), `+$36/$37` (frame skip; which one reloads is open), `+$43`, `+$48/$49` (tile
  kind from the collision code, and the value animation commands `$8A-$8C/$BC` write: possibly two
  uses), `+$63`, `+$6E`, `+$8A`, `+$114-$117`, `+$126`.
- `Party_ComputeFollowSpeed` and `Party_FollowLeader`: the exact trail of positions the followers
  use was not followed in detail.
- The ground-effect tile kind `$20` (probably slippery) and the forced-move bits.
