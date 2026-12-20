# Module `object_1` (C2:0000-C2:27F2)

The **set-up object engine** of bank `$C2` (name-m). It runs the bosses and scripted map
objects for map entity types `$57-$7F`: a set-up script per type starts them, then each
object is an actor record driven by its own handler routine (in `object_2-4`). Every far entry
sets DB = `$7E` and D = `$0200`, so direct-page variables are `7E:02xx` (`ram.txt`).
188 of 196 routines are named; the 8 left automatic are listed at the end.

| Range | Content | Proposed file |
|---|---|---|
| `0000-001B` | JMP stub table (9 far entries) | `object/entry.s` |
| `001B-04C1` | far entry bodies: map start, phase 2, frame update, draw, NMI uploads (cells, BG frame, Mode 7) | `object/entry.s` |
| `0501-0A9A` | hit boxes: strikes both ways, guard boxes, distances and directions to a target | `object/hit.s` |
| `0AFD-0CEA` | death sequence state routines, explosions, palette cycling | `object/death.s` |
| `0CEA-0F91` | records: clear, allocate, per-frame update and handler dispatch | `object/core.s` |
| `0F91-1394` | drawing, BG-layer objects, colour commands, action handler, gravity, character contact | `object/draw.s` |
| `1394-1A81` | sprite script (`DB:F9A8`) and its 26 commands (`ObjAnim_*`), map/character collision | `object/anim.s`, `object/collide.s` |
| `1A81-21B7` | 16x16 frame cells in VRAM, frame building (pieces, BG blocks, boxes), OAM output | `object/frame.s` |
| `21B7-2476` | set-up script interpreter, 23 opcode handlers | `object/script.s` |
| `2476-26AC` | graphics entries `D0:BC52`, mask-and-history unpackers, LZ + unpack | `gfx/maskhist.s` |
| `26AC-27F2` | palette rows (`D0:BB24`), palette task object | `object/palette.s` |

## Entry points (`JSL C2:00xx`)

| Stub | Body | Caller / use |
|---|---|---|
| `0000` | `Setup_RunMapObjects` | map entry (`Entity_TrySpawn`): script `$61BA`, then `Setup_StartScripts[type-$54]` per entity |
| `0003` | `Setup_UpdateObjects` | per frame while `objectSetupMode` bit 7: `SetupObj_UpdateAll`, pending spell cast |
| `0006` | `Setup_DrawObject` | `Object_Draw` (engine_3) for one record (X = offset from E000) |
| `0009` | `Setup_UploadVram` | NMI (name-i), DB = `$00`: cell DMA, BG frame map, Mode 7, graphics block |
| `000C` | `Setup_DrawAll` | `Object_DrawAll`: self-drawn records (`selfDraw $8C`) |
| `000F` | `Setup_InitGame` | game start: constants `setupZero`/`setupAllOnes`, C2:3057, C0:0045 |
| `0012` | `Setup_RunPhase2` | ui_2 (name-e): `Setup_Phase2Scripts[type-$54]`, reload palettes |
| `0015` | `Setup_UpdateContacts` | records 3-5: characters blocked by solid objects |
| `0018` | `Setup_FlagNumberObjects` | when a field ring closes (module_c_1): byte +$61 = 1 for set-up records 3-5 whose +$60 = `$40` |

## Records

Objects live in actor records 3-11 (`7E:E600 + $200*n`, n = 0-8); busy bytes
`setupObjectBusy` (`7E:0E60`, 9). Records 3-5 are real actors (`Stats_InitActor`,
`Combat_UpdateActor`), so the record shares the `Actor` layout where both use a field; the
set-up engine's own fields are `struct SetupObject` (`structs.txt`): map position
(`mapX/mapY` with sub-pixels, `z`), speeds, `updateHandler $8E`, `actionHandler $90`,
`state $94`, `stateTimer $96`, `flags $98` (`SETUPOBJ_*` in `consts.txt`), sprite script
(`animScript $9A`, `animPos $9C`, `animDelay $9E`, `framePtr $A0`), `paletteRows $18`,
`params $B0`, and the three hit boxes `$C0-$CE` (also added to `Actor`). Per-object piece
lists are at `7E:F800 + $80*n`.

## Handlers: assignment and dispatch

- `SetupObj_Allocate` (`0D53`): X = handler, Y = flags; writes `updateHandler`. Callers
  supply the handler from: set-up script opcodes `spawn` (`222B`) and `spawn_main`
  (`227E`, operands in the C1 scripts); immediates `LDX #$3197` (`0C62`, explosion),
  `LDX #$31D4` (`194B`, `1A54`, child sprite), `LDX #$274C` (`2730`, palette task),
  `LDX #$34D8` (`C2:3438`, object_2).
- `SetupObj_CallHandler` (`0F83`): `lda updateHandler,x / sta $0276 / jmp ($0276)`; the
  handler returns by RTS to `0E21` (traced as a seed): carry set frees the record.
- `SetupObj_RunActionHandler` (`11F4`): same with `actionHandler $90` (from `Draw` and
  `DrawSelfDrawn`), skipped during events/dialogue or effectState `$C0`.
- `SetupObj_CallVector` (`0BC9`): `JMP ($020C)` for `deathRoutine $78`.
- Handlers switch on `state` through their own tables (in object_2-4); this module's death
  routines `0AFD`, `0B50`, `0B8B`, `0BCE`, `0B4F` are entries of those tables.
- Observed targets (coverage): from `0F8E` 274C 3D34 44A8 7AF4 7EC3 8009 8138 821B 8374
  83D8 8455 8883 89D1 8A91 995D; from `1222` 3F4C 9C20.

## Sprite script

`SetupObj_StepAnimScript`: scripts at `DB:F9A8[animScript]` in bank C1. An even byte starts a
frame entry (frame pointer word, delay byte); an odd byte is a command, dispatched through
`ObjAnim_CommandHandlers` (`142E`, by byte & `$FE`): flips, move, jump, params, sound, frame
bank, linked actor control, child spawn, flicker, engine_3 animation command on an actor (Setup_RunAnimCommand, C2:3963).

## Neighbours

engine_3 / engine_7 (draw and frame callers), the NMI (name-i), ui_2 (`0012`), module_c_1
(`0018`), C0 stubs (`Stub_Spell_BeginCast`, `Stub_Combat_UpdateActor`, `Stub_Combat_InitWorkArea`, `Stub_Combat_KillMonster`), and object_2 helpers
(`2CBF` divide, `2E2A/2E50/2E77` directions, `300B` random, `30C2/30E3` sound, `3438`,
`3963`, `3A9A`).

## Unknowns

- Automatic: `051C` (clears Actor `+$35`, set only outside bank C2; used by 5 state
  routines; review-c: what writes the byte is still unknown), `0A3F`, `0A43` (two `$FFFF` stubs; HP
  fraction, status class, attack level, constant `$FFFF` x2, sub-pixel step), `2389`
  (stray RTS).
- Original oddities: `0D53` clears `7E:0018/001A` (no `,x`), apparently meant for
  `paletteRows`; `SetupObj_BitMasks` (8 bytes) is indexed by object index up to 8;
  `0DB2` clears `7E:0E69`, the byte after the busy bytes.
- Raw operands left: `0BB8 $A7`, `0DA0 $62`, `18F8/192B $0A`, `22DC $92`, `22E4/22E7
  $46/$47` (actor bytes without a field name), `1336/1339` Actor `+$29` (block bits).
