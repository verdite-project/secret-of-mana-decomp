# Module `event`

The event script interpreter and its opcodes.

Files (ranges and contents: `docs/layout.md`):

- `src/event/interpreter.s` (`C1:E753-C1:E9C4`): triggering and running event scripts
- `src/event/flow_ops.s` (`C1:E9C4-C1:EE83`): flow, party, map, shop, flag and screen-effect opcodes
- `src/event/actor_ops.s` (`C1:EE83-C1:F403`): actions, walking, actor bytes, conditions, text, wait states

In `C1:E753-F403`: Runs in mirror bank `$01` (long references to its own tables are `$01xxxx`).

## Event VM (`C1:E753-F403`)

- Entries: `Event_Trigger` (`C1:E77B`, A = id, 16 bit; far wrappers `Event_TriggerFar`
  and `Event_TriggerFarResetDP`) and `Event_Update` (`C1:E8D3`, once per frame; far
  wrapper `Event_UpdateFar`). Runs with D = 0, DB = `$7E` (`context.txt`).
- Ids: below `$0400` scripts in bank `$C9`, `$0400-$07FF` in `$CA` (pointer tables
  `EventScripts_Low/High`), `$0800-$0BFF` doors (`C8:3000`), `$0C00`/`$0D00` records at
  `C6:7A80`/`C6:7C80`.
- `eventState` (`$D0`): 0 idle, 1 running, `$FF` in a call, `$80+n` wait state n
  (`Event_WaitHandlers`, 16 entries, 7 used; constants `EVENT_WAIT_*`).
- `Event_OpcodeHandlers`: 81 entries, opcodes `$00-$50`; every byte `>= $50` is text
  (`Event_OpText` hands `textStreamPtr` to the dialogue engine and waits). Handlers run
  with A/X/Y 8 bit, `eventOpcode`/`eventOperand` at `$04/$05`, and either `brl
  Event_Update` to continue in the same frame or `rts` to end it. Opcodes `$3D-$3F`,
  `$44-$47`, `$4F` are bare `rts` (unused; the VM would stop on them).
- Script flags: `eventFlags` (`7E:CF00`, 256 bytes, values in the low nibble).
- Names follow `docs/handoff/event.md`, checked against the code; formats in
  `docs/formats/event-script.md`.

## Not understood (left automatic)

review-a named most of the routines that were listed here (see docs/handoff/review-a.md):
`C1:DBAE` Menu_ReloadCharacterWeapon, `C1:DBC6` Menu_ApplyItemResult, `C1:DC38` Menu_ApplySpellResult,
`C1:DC48` Menu_StartItemEffect, `C1:E40E` AttackAnim_Choose, `C1:E4CC` AttackAnim_GetTargetRange,
`C1:EA26` Event_OpToggleCharacterDisplayBit7, `C1:EA99` Event_OpRebuildMap, `C1:F10E`
Event_OpDrawMapPiece, `C1:EB19` Event_OpTriggerSpot, `C1:EB2F` Event_OpTriggerWorldSpot, `C1:ED35`
Event_OpScreenEffect, `C1:EE83` Event_RunCombatUpdate, `C1:E335` Hud_DrawNumbersFar, `C1:E6A4`
Hud_LoadIconTilesFar. `C1:DC37` is a stray `rts`.

Still automatic (each has a header saying what the code does):

- `C1:F29C`/`C1:F2AC`: at map load, copies colours 1-7 of `bgPaletteShadow` to `bgPaletteCopy`
  and 40 bytes from `C1:F3C9` to `7E:05D0` (the copy overruns the 33-byte table into the
  code after it); purpose of the `$05D0` table unknown.

- `C1:E2BC`, `C1:F1BE`: unreferenced.
