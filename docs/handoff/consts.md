# Constants pass (agent "consts")

Base: main 4270538, worked in the live tree alongside fix2, struct2 and reloc5. Final check:
`python tools/build.py --build-dir build/consts/full --strict-assets` prints MATCH, and
`python tools/lint.py` ends `0 error(s)`. The 3 warnings at the end are in
db/modules/boot/frames.txt ("frame name … names no operand"), another agent's file. During the
run, lint briefly showed 4 errors and some context warnings in other agents' lines. They cleared
without anyone touching them.

## Numbers

| | before | after |
|---|---|---|
| constants (lint count) | 258 | 420 |
| constant groups (families) | 47 | 82 |
| immediates, symbolic / total (census) | 1,090 / 16,401 (6.6%) | 2,584 / 16,401 (15.8%) |
| operand lines this pass added | | 1,478, all accepted (lint reports no skipped override) |

The census counts every immediate operand except REP/SEP, which gives 16,401. The brief's figure
of about 21,600 probably counted those, data words or both. The "before" figure was taken
after the first minutes of the other agents' edits; at 4270538 the census gave 1,087.

Symbolic immediates per module (before → after): actor 16 → 236, ai 220 → 282, boot 25 → 100,
bosses 161 → 359, combat 92 → 228, cutscene 24 → 62, event 11 → 44, field 62 → 197,
fx 90 → 115, magic 51 → 88, menu 78 → 155, object 97 → 218, party 7 → 42, ringmenu 35 → 137,
shop 11 → 13, sound 27 → 27, system 17 → 37, text 44 → 103, worldmap 22 → 141.

## Families

**Existing families, now applied everywhere the census pairs them with their field.** Lines per
family:

- Status: 108 on `Actor::status`, plus 10 on newStatus / statusSeen / statusApplied / statusProtect.
  - 8-bit accesses to the high byte print as `.hibyte(STATUS_…)`.
  - Clear masks print as `$FFFF ^ (…)` or `.hibyte($FFFF ^ …)`, whichever form needs fewer names.
- ActorKind, CombatFlag, Refresh, Buff, SetupObjFlags, SetupObjDraw, HpChange, AiAction,
  EventState, ScreenEffects, NmiRequest, MapChange*, ActionKind, SoundCommand, ShopMode, Bg3Scene,
  FxDmaKind: 166 together.
- EffectState (enum and `EFFECT_STATE_MASK` for `bit`/`and #$E0`), JabberHead, MenuResult,
  MenuState, RingState, Ring, AiType: 56 together.
  - Ai_OpCastSpell and Ai_OpCastSpellOnGroup were skipped, as the brief asked.
- UiSound, TextCode, WindowKind: 6.
- SetupObjFlags written as spawn flags (`SetupObj_Allocate` Y and stores to flags): 52.
  - These use a residual form: `SETUPOBJ_ANIMATED|SETUPOBJ_LOW_CELLS|SETUPOBJ_UPPER_SLOT|$1`.
  - The trailing number is the camera field (bits 0-1) or the phase field (bits 8-9). Those are
    field values, not flags.
- ELEMENT_* on `Actor::attackElement`: 2.

**New families:**

- Joypad, in db/global: `JOY_B` … `JOY_R` as words, with the standard SNES bit layout that
  joypadHeld's note confirms.
  - Applied to joypadHeld(+1/+2/+4), ringPad(+1), menuPreviousPads(+1), padHigh, remapPadHigh and
    moveDirection.
  - Byte variables that hold the pad's high byte print as `.hibyte(JOY_…)`.
- Standard register bits, in db/global:
  - INIDISP_*, NMITIMEN_* (joins the existing Interrupts group with NMITIMEN_GAME), HVBJOY_*.
  - VMAIN_*.
  - DMAP_* (transfer pattern + flags), DMA_CH0-7 (MDMAEN / HDMAEN / hdmaenShadow).
  - LAYER_* + CGADSUB_* (TM / TS / TMW / CGADSUB and their shadows).
  - CGWSEL_*, COLDATA_*, M7SEL_*.
  - 455 lines through apply.py.
- DMA parameters and register numbers (dmap.py), 163 lines:
  - 16-bit DMAPn writes print as `DMAP_2REGS | (<VMDATAL << 8)`.
  - BBADn writes print as `<VMDATAL`, `<CGDATA`, `<WMDATA`, ….
  - The register-number argument of Ppu_BeginWrite / Fx_NewRegisterWrite(Far) prints as
    `<COLDATA`, `<INIDISP`, …. The built-in hardware names do this; no new constants.
- SlotState (`SLOT_ACTIVE`, `SLOT_OFF`; global): 56. Evidence: Object_FindFreeOrOffscreenSlot and
  Event_OpPartyRemove.
- Facing (`FACING_UP/DOWN/RIGHT/LEFT`, `FACING_LEFT_BIT`; global): 36. Evidence:
  Ai_FacingToDirection, Fx_FacingToHeading, Field_TryTalk.
- AiTarget (`AI_TARGET_NONE`) and AnimKey (`ANIM_KEY_RESTART`), global: 70.
- Reaction (`REACTION_NONE`, `REACTION_RELEASED`; global) with moveDirection: 25.
- AiType: `AI_TYPE_FIRST_BOSS` $57 and `AI_TYPE_FIRST_NONCOMBAT` $83 (ai), taken from
  Stats_ClassifyActor's kind ranges: 8.
- Dialogue (global): DialogueReq (dialogueRequests), DialogueFlag (dialogueFlags), DialogueDma
  (dialogueDmaFlags).
- menuModeFlags / menuFlags bits (menu), ringModeFlags bits (ringmenu), combatEvents bits (combat).
- These flag families add 95 lines. Their names come from the RAM notes, which give the
  readers and writers.
- TaskState and TimerState, in a new file db/modules/boot/consts.txt: 23. Evidence: the TaskBlock /
  TimerSlot notes, Task_Yield, Task_Create, Task_MakeReady.
- SetupObject::state values (statefam.py), 46 constants in bosses and object consts.txt, 68 lines.
  - Each value is named after the handler it selects in the object's state table. Example:
    `TROPICALLO_SPAWN_BRAMBLERS` = index of Tropicallo_SpawnBramblers in Tropicallo_States.
  - Parts that test their parent's state use the parent's table (WallFaceEye → WallFace_States,
    Brambler → Tropicallo_States, LimeSlimeBody → LimeSlime_States).
- Spell (magic): `SPELL_CURE_WATER`, `SPELL_REVIVIFIER`, the two spells that code tests by
  number. Names come from the handler labels in Spell_EffectHandlers. No wiki was used, so
  docs/sources.md was not touched.
- Actor record steps and slot bounds: 76 lines, no new constants.
  - `adc/sbc #.sizeof(Actor)` for actor pointer steps.
  - `cpx/cpy #3*.sizeof(Actor)` (first non-character slot), `6*` and `12*` (end of the short / full
    table).

## Census top 40 (baseline order; symbolic now / total)

| key | total | sym before | sym now | what was done |
|---|---|---|---|---|
| `-` (unpaired) | 6570 | 440 | 523 | Actor steps / bounds as `.sizeof(Actor)`; most are counts, masks, coordinates or call results |
| MDMAEN | 255 | 0 | 250 | DMA_CH*; the 5 left are 0 / $FF (none / all) |
| VMADDL | 188 | 0 | 0 | VRAM addresses: plain numbers, left raw |
| `$01` (DP, D unknown) | 186 | 1 | 1 | no context, so the field is unknown; left |
| DASL4 | 123 | 0 | 0 | byte counts, left |
| Actor::status | 127 | 11 | 119 | Status. Left: $01/$02/$7E/$12 (flinch sub-bits), 0 / $FFFF |
| SetupRng_Range(A) | 113 | 0 | 0 | random ranges (numbers), left |
| SetupObj_SetAnimation(A) | 86 | 0 | 0 | animation ids; no names exist, left |
| SetupObject::state | 80 | 0 | 68 | per-object state constants |
| Actor::slotState | 72 | 0 | 56 | SLOT_*; left: `and #$00FF` (byte isolation) |
| SetupObject::stateTimer | 72 | 0 | 0 | frame counts, left |
| tileAnimSrcFrame | 69 | 0 | 0 | offsets / patterns, left |
| DASL7 | 64 | 0 | 0 | byte counts, left |
| DMAP7 | 61 | 0 | 61 | DMAP_* with B-bus register |
| SetupObject::flags | 76 | 24 | 74 | SetupObjFlags, with residual camera / phase numbers |
| `$0000` | 46 | 0 | 0 | DP scratch, left |
| WeaponTrailSlot::records | 46 | 0 | 0 | no struct fields yet (struct2's area), left |
| SetupObject::params | 45 | 0 | 0 | per-object parameters, left |
| SetupObj_Allocate(Y) | 44 | 0 | 44 | SetupObjFlags (+ residual) |
| A1B7 | 55 | 13 | 13 | bank bytes ($7E/$7F): reloc5's area, left |
| VMAIN | 41 | 0 | 38 | VMAIN_*; left: 0 and $03 (step 128, written as 3) |
| Actor::facing | 40 | 0 | 36 | Facing; left: `eor #$01` (flip up/down) |
| PpuWriteNode::value | 40 | 0 | 0 | the register is not known at the site, left |
| Actor::kindFlags | 47 | 8 | 33 | ActorKind; bits 1-3 have no name (see below) |
| WRMPYB | 38 | 0 | 0 | multipliers, left |
| Ppu_BeginWrite(A) | 38 | 0 | 38 | `<REGISTER` |
| dialogueRequests | 37 | 0 | 22 | DialogueReq; bit 2 ($04, also in $44 / $07) has no name |
| Actor::missileSlots | 35 | 0 | 0 | slot masks, meaning not settled, left |
| A1TL7 | 54 | 20 | 20 | addresses (reloc5 / pointers), left |
| `$03` | 34 | 0 | 0 | DP, left |
| BossObject::targetSlot | 33 | 0 | 0 | slot numbers, left |
| SetupObj_SpawnPaletteTask(A) | 32 | 0 | 0 | palette ids, left |
| uiLoopCount | 31 | 0 | 0 | counts, left |
| Actor::effectState | 44 | 13 | 34 | EffectState; left: `and #$00FF`, `and #$40` (AnimScript_Run) |
| `$02` | 32 | 1 | 1 | DP, left |
| DmaRequest::source | 32 | 1 | 1 | banks / addresses, left |
| joypadHeld+1 | 30 | 0 | 30 | JOY_* |
| Actor::tileBank | 30 | 0 | 0 | $00FF / $2000 masks, meaning not traced, left |
| SetupObj_SpawnPaletteTask(Y) | 30 | 0 | 0 | left |
| ringIndex | 34 | 5 | 25 | Ring; left: `and #$00FF` |

The full table is build/consts/census0.tsv (before) and build/consts/censusF.tsv (after).
build/ is not tracked.

## Not named, and why

- **Partly understood bits.** Readers and writers are known, but the effect is still open. These
  stay raw:
  - Actor::kindFlags bits 1-3 ($02, $04, $08). Combat_UpdateActorCheckKind's own comment calls them
    "bit 1/2".
  - Actor::combatFlags bits 0-3.
  - dialogueRequests bit 2.
  - menuModeFlags bit 2.
  - menuFlags bits 3-5.
  - ringModeFlags bit 4.
  - Actor::layerFlags $02 / $03.
  - eventState $20 / $08 tests (C0:D372, C1:B9E0).
  - TaskBlock::state $80 (Task_MakeReady).
  - Actor::reaction $24 / $19 / $07 / $2F. The same value is set by "grab", "swallow" and "release"
    routines, so the meaning is not clear.
  - typeId $EA and $54 / $55. Which of $55 / $56 is the orb is not established.
  - Spells $0C / $0D / $20 / $23. Spell_Damage is shared, and "ManaMagicTimerA/B" is not a spell
    name.
- **Sound effect and song numbers** (Setup_PlaySfx, Field_QueueControlledActorSound, soundOperands):
  naming a sound needs hearing it. Left raw.
- **Plain numbers**: VRAM addresses (VMADDL), DMA sizes (DASLn), random ranges, timers, animation
  and palette ids, slot numbers, coordinates, nibble masks.
- **Bank bytes / addresses**: A1Bn, A1TLn, DmaRequest::source. These belong to the pointer and
  relocation work (reloc5).
- **BGMODE mode numbers**: a mode number is a number. Only BG3 priority would be a flag, and it
  occurs once.

## Generator form missed

A constant can only be printed through one operands.txt line per instruction. The form I would
want is a binding in consts.txt, for example `bind <group> <Struct::field | ramSymbol | REGISTER>
[width]`. The generator would apply the group to every `lda/ldx #imm` → store, and every
`cmp/and/ora/eor/bit #imm` after a load, of that field. It would need the same decomposition rules
apply.py uses:

- OR of names.
- Complement for clear masks.
- `.hibyte()` for byte accesses at +1.
- Residual field values.
- Skip 0, all-ones and whole-family byte masks.

The lines it would replace come to about 1,200 of the 1,478, nearly everything except dmap.py
and the struct sizes:

- Actor::status 127.
- SetupObject::flags 74.
- MDMAEN / HDMAEN 250.
- The joypad words 60+.
- VMAIN 38.
- slotState 56.
- facing 36.
- The flag bytes about 100.

A binding would also cover new code without new lines. A second form, `arg <routine> <reg>
<group>` for documented enumeration arguments (SetupObj_Allocate Y, Ppu_BeginWrite A,
Ui_PlaySoundEffect A), would cover about 120 more.

## Files changed

- Constants:
  - db/global/consts.txt (appended Joypad, register bits, SlotState, Facing, AiTarget, AnimKey,
    Dialogue*, Reaction).
  - db/modules/{ai,bosses,combat,magic,menu,object,ringmenu}/consts.txt (appended).
  - db/modules/boot/consts.txt (new).
- Operand lines: db/modules/{actor,ai,boot,bosses,combat,cutscene,event,field,fx,magic,menu,
  object,party,ringmenu,shop,system,text,worldmap}/operands.txt.
  - Appended only, under `# constants pass (consts): <family>` comments.
  - Only addresses that had no override before. No address-operand line was touched.
- No comments.txt changes.
- Tools of this pass, all under build/consts/ (untracked; progress in progress.md):
  - census.py: census, with sites.tsv per run.
  - ctx.py: listing around sites.
  - apply.py: family to operand lines, by spec file.
  - dmap.py, statefam.py, jumptables.py.
  - spec_*.txt.

## Not checked

- No emulator runs: every name comes from static reading, struct and RAM notes, and handler
  labels.
- Most sites were accepted on the census pairing (load or test of the field within a few
  instructions), with spot checks of about 60 sites, not one-by-one reading of all 1,478. The
  pairing can be wrong where a branch target sits between the load and the test.
  - The build cannot catch this, because the value is the same.
  - The risk is highest in the hardware and flag families. Status, facing and state families
    were checked more closely.
- Flag bit meanings taken from the RAM notes (dialogue, menu, ring, combat events) were not
  re-proved by me.
- Joypad bit layout and register bit meanings are the standard SNES ones and were not verified
  in an emulator.
- I did not check the 6,130 unpaired immediates for families other than the actor record size.
