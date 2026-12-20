# Module `party`

The party: controllers and character switching, per-frame update, following the leader, entering a map, contacts with objects and map tiles, status resets, dashing.

Files (ranges and contents: `docs/layout.md`):

- `src/party/controllers.s` (`C0:BCF3-C0:C059`): controllers taking and releasing characters, triggers, HUD marks
- `src/party/frame.s` (`C0:EB02-C0:EE8C`): per-frame party update, HUD digits, palette cycles
- `src/party/follow.s` (`C0:EE8C-C0:F1AE`): following the leader, gathering at triggers
- `src/party/contacts.s` (`C1:CD4E-C1:D42A`): party/object contacts, weapon hit boxes, striking map tiles
- `src/party/map_entry.s` (`C1:DC8F-C1:E0D7`): entering a map, ground tiles, palettes, character init
- `src/party/status_reset.s` (`C2:AFD0-C2:B091`): ending the Barrel status and attack charges, stopping an idle party
- `src/party/dash.s` (`C2:B59D-C2:B75E`): controller checks for taking a character, PPU register reset, dashing

## Controllers and characters

`controllerCharMask` (`$D9-$DB`) holds the character bit each controller drives; the
actor's `controllerMask` (`+$2C`) holds the controller number (1, 2, 4); while the actor
is frozen or petrified Actor_ApplyRefreshFlags (C1:939C) moves it to `heldControllerMask` (`+$8C`), which also blocks
`Controller_TakeCharacter`. `Controller_ToggleCharacter` (Select, the multitap
change in `Joy_ReadHardware`, and `Event_OpPartyRemove`) drops or takes a character;
released characters go back to their AI (`Actor_RestartAi` -> `Ai_StartFar`).
`Hud_DrawControllerMarks` writes the controller digit (BG3 tiles `$21-$23`, `$16` = none)
above each HUD record.

## Contacts (`Party_UpdateObjectContacts`, jsl from `Field_MoveActors`)

Per character: distance and facing tests against each object, weapon box (`$C0/$C2`)
against hurt box (`Combat_TestWeaponBoxes`, sets `pendingHits`), contact bits latched per
character (`$4E`, `$50-$58`, left unnamed), and `Party_StrikeMapTile` for breakable tiles
(`pendingRowFlags/Offset`).

## Other state

`controllerCharMask` (`$D9-$DB`, which characters each controller drives),
`partyScriptControl` (`$F1`), `bgPaletteShadow`/`spritePaletteShadow` (`$0600/$0700`) with
saved copies at `7E:DE00/DF00`, `oamBuffer`/`oamHighBuffer`/`oamIndex`, `hudCharacters`
(`$0A50`, 16 bytes per character), `nmiRequest` (`$EC`).

## Not understood

- Actor bytes used here without a name: `+$1A/$1B` (cleared at an action's end), `+$1D`,
  `+$26` (index into `weaponPieceTable`), `+$29` (forced-move bits), `+$2E` (hit mask for
  trails), `+$32` (despawn request), `+$36/$37` (frame skip; which one reloads is open),
  `+$43`, `+$48/$49` (tile kind from the collision code, and the value commands
  `$8A-$8C/$BC` write: possibly two uses), `+$63`, `+$6E`, `+$8A`, `+$114-$117`, `+$126`.
- `Party_ComputeFollowSpeed` and `Party_FollowLeader`: the exact trail of positions the
  followers use was not followed in detail.
- The ground-effect tile kinds `$20` (probably slippery) and the forced-move bits.

## Bugs / oddities noted

- `Party_LatchContactBit` / `Party_TestFacingContact` do **not** pop their caller's return
  address (an earlier note said so). `phx / pla / pla` with 8-bit A pulls X back and leaves
  A = X's high byte (character 0/1/2 -> 0/2/4), the source of the character's contact bit;
  the same idiom is inline at `C1:CF71`. Runtime coverage agrees (they return normally), and
  the code after the calls (`C1:CF61`, `C1:CFC3`, `C1:CFD0-CFE4`) is now traced as code (review-a).
