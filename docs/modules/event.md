# Module `event`

The event script interpreter: the bytecode machine that runs the game's story scripts, door and
spot records. A script moves actors, changes maps, shows text (every byte `>= $50` is text for
the dialogue engine), sets and tests the 256 event flags, opens shops and menus, and waits for
the player or for timers. The scripts themselves are data in banks C9 and CA, decoded by the
`event` codec; their format is in [event-script.md](../formats/event-script.md).

## Files

| File | Range | What it holds |
|---|---|---|
| `src/event/interpreter.s` | `C1:E753-C1:E9C4` | `Event_Trigger`, `Event_Update`: triggering and running event scripts |
| `src/event/flow_ops.s` | `C1:E9C4-C1:EE83` | flow, party, map, shop, flag and screen-effect opcodes |
| `src/event/actor_ops.s` | `C1:EE83-C1:F403` | actions, walking, actor bytes, conditions, text, wait states |

The code runs in mirror bank `$01` (long references to its own tables are `$01xxxx`), with D = 0
and DB = `$7E` (`context.txt`).

## Entry points

- `Event_Trigger` (`C1:E77B`, A = id, 16-bit), with the far wrappers `Event_TriggerFar` and
  `Event_TriggerFarResetDP` (the latter is also the `magic` stub `C1:8000`, used by orb and Mana
  magic, the set-up object engine and treasure chests).
- `Event_Update` (`C1:E8D3`, once per field frame; far wrapper `Event_UpdateFar`, called by
  `Field_RunFrame` when `eventState` != 0 and `fieldFramePhase` = 3).
- Triggers come from doors and trigger tiles (`Field_UpdateMapChange`, `field`), from talking to
  an actor, and from the field start (`Field_StartFromFileSelect` triggers the saved map's door).

## How a script runs

- Ids: below `$0400` scripts in bank C9, `$0400-$07FF` in CA (pointer tables
  `EventScripts_Low` / `EventScripts_High`), `$0800-$0BFF` doors (`Map_Doors`, `C8:3000`),
  `$0C00` / `$0D00` records at `Map_SpotsC00` / `Map_SpotsD00` (`C6:7A80` / `C6:7C80`).
- `eventState` (`$D0`): 0 idle, 1 running, `$FF` in a call, `$80+n` wait state n
  (`Event_WaitHandlers`, 16 entries, 7 used; constants `EVENT_WAIT_*`).
- `Event_OpcodeHandlers`: 81 entries, opcodes `$00-$50`; every byte `>= $50` is text
  (`Event_OpText` hands `textStreamPtr` to the dialogue engine and waits). Handlers run with A/X/Y
  8-bit, `eventOpcode` / `eventOperand` at `$04/$05`, and either `brl Event_Update` to continue in
  the same frame or `rts` to end it. Opcodes `$3D-$3F`, `$44-$47` and `$4F` are bare `rts`
  (unused; the VM would stop on them).
- Script flags: `eventFlags` (`7E:CF00`, 256 bytes, values in the low nibble). Event flag numbers
  that the code tests are listed in the module docs that test them (for example `$F5` in
  [ringmenu.md](ringmenu.md), `$F8` in [text.md](text.md)).
- Opcode handlers of note: `Event_OpToggleCharacterDisplayBit7`, `Event_OpRebuildMap`,
  `Event_OpDrawMapPiece` (both through `Map_RefreshLayersFar`, `field`), `Event_OpTriggerSpot`,
  `Event_OpTriggerWorldSpot`, `Event_OpScreenEffect`, `Event_OpPartyRemove`,
  `Event_OpIncFlag` (also starts `IrisEffect_Run`), `Event_OpRestore` (with its helper
  `Event_RunCombatUpdate`).
- Event op `$1F` (`Event_OpSystem`) reaches the naming screen (`$00-$02`), the save screen
  (`$06`), and by default reloads the boot program or resets the game
  ([system.md](system.md)).

## RAM

`eventState` (`$D0`), `eventOpcode` / `eventOperand` (`$04/$05`), `eventFlags` (`7E:CF00`),
`eventTriggerActor`; see `db/modules/event/ram.txt` and `db/global/ram.txt`.

## Data and formats

- Event scripts (`C9:0000-FD80`, `CA:0000-B57C`) and their pointer tables: `event` codec,
  [event-script.md](../formats/event-script.md); text inside them: [text.md](../formats/text.md).
- Doors and spots: [maps.md](../formats/maps.md).

## Unused code

`Unused_Event_SkipFiveBytes` (`C1:F1BE`) has no caller.

## Not understood

- `Field_InitDialogueWindowHdma` / `Field_CopyDialogueWindowHdma` (`C1:F29C` / `C1:F2AC`, at the
  end of `event/actor_ops.s`): at map load they copy colours 1-7 of `bgPaletteShadow` to
  `bgPaletteCopy` and 40 bytes from `Field_DialogueWindowHdma` (`C1:F3C9`) to `7E:05D0`; the copy
  overruns the 33-byte tables by 7 bytes into the code after them. `Field_NmiDialogueWindow` uses
  the `$05D0` copy for the open dialogue window; why 40 bytes are copied is not known.
