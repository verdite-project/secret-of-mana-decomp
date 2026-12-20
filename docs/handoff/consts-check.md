# Hand-off: consts-check (verification of the constants pass)

Agent "consts-check", 2026-12-20, on main 2f91971 plus the working tree shared with struct2, reloc5
and the header verifiers. Nothing committed. Work files (untracked) are in build/consts-check/:
triage.py (the mechanical triage), triage.tsv (its output), sites.tsv (one row per site with class,
verdict and the deciding instruction), verdicts.txt (the hand verdicts that differ from the
default), sample.py / sample.txt (the PROVEN sample), view.py (listings), mksites.py, fam.py, ci.py.

## Result in one paragraph

1,478 sites checked. The triage put 1,243 in PROVEN and 235 in SUSPECT. Every SUSPECT site was read
by hand: 233 right, 2 wrong, 0 right on some paths only. A fixed-seed sample of 128 PROVEN sites,
spread over all families, was read by hand: 0 wrong. The family checks found 2 more wrong sites in the
PROVEN class (SetupObject::state compares through a leader pointer that can point at an object of
another kind: right on some paths only) and 1 constant whose name said less than the bit does (7
lines renamed, no pairing error). 4 operand lines deleted, 2 constants dropped, 1 constant renamed.
Build MATCH, lint 0 errors, 0 warnings.

## Triage rule (build/consts-check/triage.py)

PROVEN: the immediate's other side is unambiguous in straight-line code, no label between, same
register and width:
`lda #imm / sta FIELD` adjacent (or `ldx|ldy #imm` to `stx|sty FIELD`, or to the `jsr`/`jsl` of an
argument family with nothing writing that register between); `lda FIELD / and|cmp|bit|ora|eor #imm`
adjacent; the second of two tests on the same freshly loaded value is SUSPECT (distance 2+).
Memory-mode `inc/dec/asl/trb/tsb` and conditional branches out are not writes to A. Labels, `rep/sep`,
and writes to the register only count when they lie between the load and the first use.

SUSPECT: a label between, another write to the register between (`pla`, transfers, `xba`, calls),
a width change between, the value passed through the stack/another register/RAM, distance over 2,
an immediate width that does not match the constant without `.hibyte`/`.lobyte`, a composite with a
residual number (`NAME|$1`). The 74 actor-step/bound sites are SUSPECT by family (the register is a
pointer only by data flow), so all were read.

## Counts per family

| family | PROVEN | SUSPECT | sampled | deleted | renamed |
|---|---:|---:|---:|---:|---:|
| ActionKind | 1 | 1 | 1 | 0 | 0 |
| ActorKind | 25 | 0 | 2 | 0 | 0 |
| AiAction | 2 | 0 | 1 | 0 | 0 |
| AiTarget | 48 | 0 | 4 | 0 | 0 |
| AiType | 9 | 2 | 1 | 0 | 0 |
| AnimKey | 21 | 1 | 2 | 0 | 0 |
| Bg3Scene | 1 | 0 | 1 | 0 | 0 |
| Buff | 8 | 5 | 1 | 0 | 0 |
| Cgwsel | 11 | 0 | 1 | 0 | 0 |
| Coldata | 7 | 0 | 1 | 0 | 0 |
| CombatEvent | 12 | 0 | 1 | 0 | 0 |
| CombatFlag | 4 | 0 | 1 | 0 | 0 |
| DMA parameters, B-bus and PPU register numbers | 163 | 0 | 15 | 0 | 0 |
| DialogueDma | 11 | 0 | 1 | 0 | 7 |
| DialogueFlag | 17 | 6 | 2 | 0 | 0 |
| DialogueReq | 24 | 0 | 2 | 0 | 0 |
| DmaChannel | 258 | 0 | 23 | 0 | 0 |
| EFFECT_STATE_MASK | 3 | 2 | 1 | 0 | 0 |
| EffectState | 9 | 7 | 1 | 0 | 0 |
| Element | 2 | 0 | 1 | 0 | 0 |
| EventState | 9 | 1 | 1 | 0 | 0 |
| FACING_LEFT_BIT | 5 | 5 | 1 | 0 | 0 |
| FACING_UP (Facing) | 16 | 10 | 1 | 0 | 0 |
| Hvbjoy | 15 | 0 | 1 | 0 | 0 |
| Inidisp | 15 | 1 | 1 | 0 | 0 |
| Interrupts | 10 | 0 | 1 | 0 | 0 |
| JabberHead | 2 | 0 | 1 | 0 | 0 |
| Joypad | 76 | 18 | 7 | 1 | 0 |
| Layer | 17 | 0 | 2 | 0 | 0 |
| M7sel | 5 | 0 | 1 | 0 | 0 |
| MapChangeFlags | 9 | 2 | 1 | 0 | 0 |
| MapChangeState | 3 | 0 | 1 | 0 | 0 |
| MenuFlags | 6 | 0 | 1 | 0 | 0 |
| MenuModeFlags | 11 | 0 | 1 | 0 | 0 |
| MenuResult | 3 | 1 | 1 | 0 | 0 |
| MenuState | 2 | 0 | 1 | 0 | 0 |
| NmiRequest | 11 | 0 | 1 | 0 | 0 |
| Reaction | 9 | 0 | 1 | 0 | 0 |
| Refresh | 9 | 0 | 1 | 0 | 0 |
| Ring | 15 | 5 | 1 | 0 | 0 |
| RingModeFlags | 9 | 1 | 1 | 0 | 0 |
| RingState | 2 | 2 | 1 | 0 | 0 |
| ScreenEffects | 3 | 0 | 1 | 0 | 0 |
| SetupObjDraw | 4 | 0 | 1 | 0 | 0 |
| SetupObjFlags | 40 | 54 | 4 | 0 | 0 |
| SetupObject::state values | 68 | 0 | 6 | 2 | 0 |
| ShopMode | 8 | 1 | 1 | 0 | 0 |
| SlotState | 48 | 8 | 4 | 0 | 0 |
| SoundCommand | 15 | 0 | 1 | 0 | 0 |
| Spell | 3 | 0 | 1 | 0 | 0 |
| Status | 95 | 23 | 9 | 1 | 0 |
| TaskState | 12 | 1 | 1 | 0 | 0 |
| TextCode | 3 | 0 | 1 | 0 | 0 |
| TimerState | 9 | 1 | 1 | 0 | 0 |
| UiSound | 0 | 1 | 0 | 0 | 0 |
| Vmain | 37 | 1 | 3 | 0 | 0 |
| WindowKind | 1 | 1 | 1 | 0 | 0 |
| actor record steps and slot bounds | 2 | 74 | 1 | 0 | 0 |
| total | 1243 | 235 | 128 | 4 | 7 |

## SUSPECT verdicts (235)

233 right, 2 wrong, 0 right on some paths. Typical right cases: a branch target between load and
test where every incoming edge carries the same field (e.g. C0:E4F0, both edges come from
`lda effectState`); `pla` of a value pushed from the same field (C0:06CA); A = field XOR/OR a shadow
of the same layout (C0:3B5A, C0:3B6E, C8:E326); SetupObj_Allocate's Y argument with residual numbers,
which is stored verbatim into SetupObject::flags (C2:0D55/0D86), the residuals lying inside the
camera/phase fields; all 74 actor-pointer sites (the register is an actor offset on every path, e.g.
Entity_FindSpawnable X = slot, Combat_TestWeaponBoxes Y = object).

## Lines deleted or corrected

| address | module | said | what the value really is |
|---|---|---|---|
| C0:D55C | actor | `STATUS_TANGLED` | `lda status / ora status+1 / bit #$04`: bit 2 of either status byte, i.e. TANGLED ($0004) or BARREL ($0400). One name is false; prints `$04` again. |
| C0:310E | menu | `JOY_X\|JOY_A` | `lda menuPreviousPads / ora menuPreviousPads+1 / and #$C0`: bits 7-6 of either pad byte = A/X or B/Y. The name gives one half only; prints `$C0` again. |
| C2:7839 | bosses | `GREATVIPERSEGMENT_WAIT_BURST_END` | GreatViperSegment_Follow: `ldy ViperSegment::leader,x / lda state,y / cmp #7 / bcs`. The first segment's leader is the GreatViper head (its own state table: GreatViper_ExtraStates from state 4, state 7 = GreatViper_WaitBurstEnd); only later segments have a segment as leader. Right on some paths only; prints `$0007`. |
| C2:7865 | bosses | `GREATVIPERTAIL_WAIT_BURST_END` | GreatViperTail_Follow, same shape: tail 1's leader is the last GreatViperSegment, tail 2's leader is tail 1. The tail-table name is false for tail 1; prints `$0007`. |
| C9:FD8A, C9:FF59, CC:090A, CC:0AD9 (cutscene), C0:1C38 (text) | | `DIALOGUE_DMA_TILEMAP` (alone or `\|DIALOGUE_DMA_CREDITS_TILES`) | renamed to `DIALOGUE_DMA_STAGING_TILEMAP`, pairing was right. |

The sites.tsv rows say 7 renamed lines because C9:FF79 and CC:0AF9, in the same block, use only
`DIALOGUE_DMA_CREDITS_TILES` and are marked there too. Only the 5 lines above changed text.

## Constants dropped or renamed

- Dropped `GREATVIPERSEGMENT_WAIT_BURST_END` and `GREATVIPERTAIL_WAIT_BURST_END`
  (db/modules/bosses/consts.txt): their only users were the two deleted lines. The compare is also
  a threshold (`bcs`, "leader is dying": state 7 or more), not an equality, so an equality state
  name did not fit even for the segment leaders.
- Renamed `DIALOGUE_DMA_TILEMAP` → `DIALOGUE_DMA_STAGING_TILEMAP` (db/global/consts.txt).
  Evidence: Dialogue_UploadTilemap (text/upload.s) runs the tilemap DMA whenever
  `dialogueRequests & DIALOGUE_REQ_TILEMAP`. Bit $01 of dialogueDmaFlags only picks the source:
  set → uiTileStaging (7E:9400) to VRAM $5800, clear → windowTilemap to $5820. The old name read as
  "upload the tilemap", which the request bit does.
- The tracked src/ still holds the old names (src/include/constants.inc, src/cutscene/staff_roll.s,
  staff_roll_unused.s, src/object/bosses/great_viper.s). src/ is generated and not mine to write:
  it needs the next `--write-src` regeneration.

## PROVEN sample

128 sites, seed 20261220, stratified by family (at least 1 per family, the rest by size): 0 wrong.
The family check below found 2 wrong PROVEN sites the sample missed. The rule that let them through
is "an adjacent `lda FIELD,y / cmp #imm`" where Y was loaded from a pointer field: adjacency proves
the field but not which object kind's table names the value. Re-triage of everything that rule
accepted: the only per-kind families are the SetupObject state values (68) and JabberHead (2). All 13
state sites that index through a pointer to another object were read: the 2 above wrong, the other 11
right (Brambler params = Tropicallo, set by Tropicallo_SpawnBramblers; TropicalloBlink params+4 =
Tropicallo; WallFace parts through ::wall; LimeSlimeBody::slime). Both JabberHead sites index the head
itself. Flags/status fields reached through a pointer have the same layout in every actor, so the
rule is sound for them.

## Error rate

Found: 4 wrong lines of 1,478 = 0.27% (exact binomial 95% interval 0.07%-0.69%). This is a lower
bound: about 1,040 PROVEN sites were not read one by one. For them the sample gives 0 of 128,
upper 95% bound 2.84%. Counting the 7 renamed lines as errors too: 11 of 1,478 = 0.74%
(0.37%-1.33%). In the hand-read set (235 SUSPECT + 128 sample + 68 state = 431 distinct-ish sites)
2 SUSPECT wrong of 235 = 0.85% (0.10%-3.04%).

## Family-level checks

- Hardware families: every global constant value checked against the standard SNES register bit
  definitions (from memory of the standard docs; no page consulted, so docs/sources.md is unchanged):
  INIDISP (force blank $80, brightness $0F), NMITIMEN (NMI $80, V $20, H $10, joypad $01;
  NMITIMEN_GAME $B1), HVBJOY (vblank $80, hblank $40, auto-read busy $01), VMAIN (increment on high
  $80, step bits), DMAP (B→A $80, fixed $08, modes 0-4), DMA_CH0-7 = 1<<n, TM/TS/TMW/TSW layer bits
  BG1-4 $01-$08, OBJ $10, CGADSUB, CGWSEL (bits 5-4 math region), COLDATA (R $20, G $40, B $80),
  M7SEL. All match. Values written to ppuShadow cells count: Ppu_FlushQueue writes the queued values to
  $21xx and Ppu_CommitShadow copies the same values into ppuShadow at the register's low byte;
  hdmaenShadow is copied to HDMAEN in the NMI. JOY_* as words: Joy_Poll's soft reset
  `cmp #$3030` (L+R+Select+Start) fixes the layout B $8000 Y $4000 Select $2000 Start $1000 Up $0800
  Down $0400 Left $0200 Right $0100 A $0080 X $0040 L $0020 R $0010. Byte-half sites: all use
  `.hibyte` against the high byte except C0:310E (deleted, it ORs both halves).
- `.sizeof(Actor)` steps and 3*/6*/12* bounds: all 76 read; every register is an actor-array offset.
- 46 SetupObject::state constants: each table is indexed by state*2 (`lda state / asl / tax /
  jmp (X_States,x)`), every name matches its table entry; parent-table use as above; 2 deleted.
- Flag families: DialogueReq (STREAM, TILES, WINDOW, TILEMAP, CHOICE), DialogueFlag, DialogueDma,
  MenuModeFlags, MenuFlags, RingModeFlags, CombatEvents: writer and reader found for each bit and the
  name says what the bit does, except: DIALOGUE_DMA_TILEMAP renamed (above); DIALOGUE_GOLD_PENDING
  ($04) and MENU_SETTING_UP ($80) have writers but no reader found, names kept because they
  describe the writer's meaning; ringModeFlags bits proven from writers (SELECTION_DONE set C0:7616,
  cleared C0:68E4; EQUIPMENT C0:742C; CHOOSING_TARGET D0:DB9F; ENTRY_PICKED C0:71DB/C0:7E34;
  SPIRIT_SPELLS C0:6870) and the readers at the sites.
- One proof each: SPELL_CURE_WATER / SPELL_REVIVIFIER: Spell_EffectHandlers indexed by
  Actor::spellId, entry $0B = Spell_CureWater, $21 = Spell_Revivifier. AI_TYPE_FIRST_BOSS /
  AI_TYPE_FIRST_NONCOMBAT: Stats_ClassifyActor (base type ≥ $57 → ACTOR_KIND_BOSS; characters ≥ $83 →
  noncombat). AI_TARGET_NONE: Ai_GetTargetA `cmp #$FF`. ANIM_KEY_RESTART: Actor_RunAnimScript
  compares the facing/anim word with animKey, $FF never matches so the script restarts.
  REACTION_*: readers test with bpl/bmi ($FF = none); REACTION_RELEASED proven from the release
  routines (writer side only). FACING_*: UP 0, DOWN 1, RIGHT 2, LEFT $82, LEFT_BIT $80, consistent
  with the `eor` sites and Ai_FacingToDirection. SLOT_ACTIVE/SLOT_OFF: Event_OpPartyAdd /
  Event_OpPartyRemove write them to Actor::slotState and the slot loops test them.

## Counts after the fixes

418 constants (lint), 1,474 constants-pass operand lines (1,478 - 4). Lint: 0 errors, 0 warnings,
every override applied. Build: MATCH, SHA-1 8133041a363e3cc68cedef40b49b6d20d03c505d.

## Not checked

- About 1,040 PROVEN sites outside the sample and outside the fully read families were accepted on
  the adjacency rule alone (upper 95% bound on their error rate 2.84%).
- The names of the partner operands themselves (struct fields, RAM symbols, contexts) were taken
  as given; a site is "right" if the immediate fits the field the listing names.
- Immediates the pass did not name (raw numbers left raw) were not looked at.
- DIALOGUE_GOLD_PENDING and MENU_SETTING_UP have no reader; REACTION_RELEASED is writer-proven.
- No emulator run; all verdicts are from the code.
- The tracked src/ still uses the old/dropped names until it is regenerated (not my files).
