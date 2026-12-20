# Module `engine_6` (C1:D42A-C2:0000)

Runs in mirror bank `$01` (long references to its own tables are `$01xxxx`). It is not one
subsystem but five neighbouring ones; 159 of 181 routines are named.

| Range | Content | Proposed subsystem / file |
|---|---|---|
| `D42A-D942` | collision box test, animation-script commands with operands (`AnimScript_Cmd*`, called from the interpreter at `C0:F90B`), actor palette restore/load | `actor/anim_cmds.s` |
| `D942-DC8F` | AI action executor (`Ai_RunAndApplyAction`), direction to facing, menu-result handling | `actor/ai_action.s` |
| `DC8F-E0D7` | party placement on map entry, ground tiles, type records, character set-up | `party/map_entry.s` |
| `E0D7-E753` | HUD: frames, HP numbers, icon sprites and their tiles | `hud/hud.s` |
| `E753-F403` | event script VM | `event/vm.s` |
| `F403-FFFF` | map tile graphics and palettes, BG3, world-map graphics/OAM, actor frame tile DMA | `gfx/map_gfx.s`, `world/world_gfx.s` |

## Event VM (`E753-F403`)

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

## Actor record

`actors` = `7E:E000`, 12 records of `$200` bytes (0-2 the characters). Fields with clear
evidence are in `structs.txt` (`Actor`: position, speeds, facing, screenX, animation list
and step, controller mask, type record and derived tile base/bank, palette row, AI action,
type id, HP/MP). Operand overrides turn `a:$E0xx,x` into
`.loword(actors+Actor::field)`; they are generated from the struct by
`build/name-a/genops.py` (scratch, not in git): rerun it if fields are added.
Many other offsets are used (`$0B`, `$11`, `$1C`, `$30`, `$43`, `$63`, `$83`, `$8A`,
`$8E`, `$100-$10C`, ...) but their meaning is not settled.

## Other state

`controllerCharMask` (`$D9-$DB`, which characters each controller drives),
`partyScriptControl` (`$F1`), `bgPaletteShadow`/`spritePaletteShadow` (`$0600/$0700`) with
saved copies at `7E:DE00/DF00`, `oamBuffer`/`oamHighBuffer`/`oamIndex`, `hudCharacters`
(`$0A50`, 16 bytes per character), `nmiRequest` (`$EC`).

## Not understood (left automatic)

- `DBAE`, `DBC6`, `DC38`, `DC48`: handlers after `Menu_ApplyResult` for particular menu
  results; inputs from `$19F0-$19F3` not traced. `DC37` is a stray `rts` between them.
- `E40E`, `E4CC`: look up animation tables in bank `$D1`; their inputs are unclear.
- `EA26` (op `$04/$05`, toggles bit 7 of actor byte `$0E` on all three characters),
  `EA99` / `F10E` (ops `$0A`, `$41`: `jsl C0:CAFF` with carry set / clear and arguments),
  `EB19` / `EB2F` (ops `$1C/$1D`: trigger `$0C00+n` / `$0D00+n`), `ED35` (op `$2D`:
  palette fade set-up and screen flags): effect known, purpose not.
- `EE83`: `jsl C1:80BA` with A = `$FF` (status refresh of the restore op; C1:80BA unclear).
- `F29C`/`F2AC`: at map load, copies colours 1-7 of `bgPaletteShadow` to `bgPaletteCopy`
  and 40 bytes from `C1:F3C9` to `7E:05D0` (the copy overruns the 33-byte table into the
  code after it); purpose of the `$05D0` table unknown.
- `FAAF`, `FDB8` (`C7:FB00` to VRAM `$7000`): world-map helpers, content not identified.
- `E2BC`, `E335`, `E6A4`, `F1BE`: unreferenced.

## Bugs noted

- `C1:DADC`: `rts` inside `Ai_RunAndApplyAction`, which is entered with `jsl` (action
  `$C0` path) — would return to the wrong address if taken.
- `C1:D503`: loads Y from `$E10C,x` and then reads `screenX,x` again; probably meant
  `,y` (the pan is always the acting actor's).
