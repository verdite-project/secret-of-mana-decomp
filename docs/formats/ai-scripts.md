# AI scripts

Every active object record (`7E:E000 + $200 * slot`: slots 0-2 are the three characters,
3 and up map objects) can run a byte-code script that decides what the object does: it
measures distances and directions to other objects, picks targets, keeps counters and
sets the object's action state. The interpreter is in bank `$C1`; the scripts are in
bank `$D0`. Characters run one too (type ids `$80-$82`), so the same language drives the
computer-controlled allies.

Codec: `tools/formats/vm/` (`cli.py extract | build | verify`, codec name `ai`). Decoded
scripts are game content and live only in the gitignored `assets/vm/ai/`.

Analysis is static only (no emulator run). The handlers below are routines in bank `$C1`.

## Where the data is

| Range | Size | Contents |
|---|---|---|
| `D0:0000-0FFF` | 4,096 | object type table: 256 records of 16 bytes, indexed by type id. Bytes 9-10 (little endian) = script address of the type. The other fields (tiles, frame pointers, animation and attack tables, frame lists, hit sound) are read by other code ([graphics.md](graphics.md#object-type-records-d00000), [animation-scripts.md](animation-scripts.md)); `types.txt` writes them as named columns |
| `D0:4ED3-4F14` | 66 | reaction table: 3 script addresses (indices 0-2 of `Ai_CallReaction`), then 60 bytes of `$FF` |
| `D0:4F15-BABF` | 27,563 | the scripts, then an unreferenced tail (`D0:BA4C-BABF`) |

A **script address** is a 16-bit offset from `D0:4F15` (`LDA $D04F15,X` with X = the
address). All scripts lie below `D0:BA4C`.

The tail `D0:BA4C-BABF` is not reached: `D0:BA4C-BA74` repeats byte-code from the end of
the scripts, `D0:BA75-BABF` is an older copy of the list that starts at `D0:BAC0`
(read by `Setup_UnpackSetListToRam`, not part of this format).

## Running scripts

Per object record (Y = record address, DBR = `$7E`):

| Offset | `Actor` field | Size | Meaning |
|---|---|---|---|
| `$0144` | `aiScriptPos` | 2 | script position (script address of the next instruction) |
| `$0146` / `$0147` | `aiCounters` | 1 / 1 | counters `c0` (`aiCounters` bits 0-3), `c1` (bits 4-7), `c2` (`aiCounters+1` bits 0-3), `c3` (`aiCounters+1` bits 4-7) |
| `$014F` | `aiCallDepth` | 1 | call depth (0-15) |
| `$0150-$016F` | `aiCallStack` | 32 | call stack: 16 return addresses |
| `$0148` / `$014A` | `aiMarkX` / `aiMarkY` | 2 / 2 | position remembered by `mark` (x, y - height) |
| `$0180` | `typeId` | 1 | type id (index into `D0:0000`) |
| `$01AC` / `$01AD` | `aiTargetA` / `aiTargetB` | 1 / 1 | target A / target B: a slot number, `$FF` = none |
| `$0140-$0143` | `aiAction`, `aiActionArgs` | 4 | action state and its three parameters, written by the `act_*` instructions |

Entry points (all far stubs in `C1:0010-0037`):

- `Ai_StartFar` -> `Ai_Start` **start** (A = type id, X = record): position = script address of
  the type, counters, flags (`aiFlags`, `aiClearedByte`) and call depth cleared, targets = `$FF`.
  For type ids `$80-$82` it also calls reaction 1 when `status & $5760` is nonzero,
  and `Stub_Stats_Recalculate`.
- `Ai_Restart` **restart** (A = type id): the same, but the position is the script address
  **+ 3**. Every type script that is restarted begins with a 3-byte `call` (its set-up
  subroutine), which the restart skips. Restart happens through `end` and on call-stack
  overflow or underflow.
- `Ai_CallReactionFar` -> `Ai_CallReaction` **reaction** (A = index 0-2): pushes the current position on the
  call stack and continues at reaction-table entry A, so the reaction script ends with
  `return` and the interrupted script resumes. Callers: `Combat_SendStatusReaction` (index 1 or 2),
  `Combat_ClearTransientState` (1), `RingMenu_SelectSetting` (0).
- `Ai_RunFar` -> `Ai_Run` **run** (X = record), once per frame per object: for the three
  characters it first calls `Ai_CheckPartyControl` (which may restart the script and skip the frame),
  then executes instructions until one returns 0 (*yield*), at most 256 per frame; after
  256 the script is restarted (`Ai_OpEnd`). Then `Ai_ReverseActionDirection` reverses the direction of a
  pending action `$C1`/`$40` when `status` bit 7 is set, and `aiAction` is copied to
  `aiLastAction`.

`Ai_Step` executes one instruction: `LDX aiScriptPos,Y`, opcode = `D0:4F15,X`, `JSR (Ai_OpcodeHandlers,X)`
with M = 8 bits, X = 16 bits. A handler returns A = 0 to end the frame (*yield*) or
non-zero to execute the next instruction in the same frame (*continue*).

## Branches

Branch operands have a variable length, decided by bit 7 of the first byte
(`Ai_TakeBranch` takes a branch, `Ai_SkipBranchOperand` skips one):

| First byte | Length | Displacement |
|---|---|---|
| `1xxxxxxx`, bit 6 clear | 1 | `+(b & $7F)`: 0 to +127 |
| `11xxxxxx` | 1 | `b - $100`: -64 to -1 |
| `0sxxxxxx yyyyyyyy` | 2 | 15-bit two's complement `(b & $7F) << 8 | y` with bit 14 as sign: -16384 to +16383 |

The displacement counts from the byte after the operand. A branch operand is always the
last operand of its instruction. The scripts use the long form for 232 branches, 210 of
which would fit the short form; the source marks those with `.l` (see below).

All conditional instructions follow one pattern: **the branch is taken when the
condition is false** (`jnot ta, d<=4, @x` = "unless target A is within distance class 4,
go to @x"; `jnz c3, @x` = "if c3 is not zero go to @x"). The mnemonics below say when the
branch is taken.

## Source language

`assets/vm/ai/scripts.ais`:

```
type_00:    ; type $00                 label (comment: who uses it)
    call sub_0043                      instruction, operands separated by commas
L_0003:
    jvgt16 self, $02, $0009, L_000E
    jz.l c0, L_0100                    .l = keep the 2-byte branch form
L_2FB2 = L_2FB1 + 1                    label inside an instruction (a branch lands there)
    ; unreferenced
    .byte $00                          bytes no entry point reaches, kept as they are
```

- Labels are generated from script addresses: `type_XX` (first type using it), `react_N`,
  `sub_XXXX` (call targets), `L_XXXX` (branch targets). They can be renamed freely; the
  encoder works only from labels, never from the numbers in their names.
- A label operand may also be a number (`$1234`), taken as an absolute script address.
- `.l` on a branching mnemonic forces the 2-byte branch operand. Without it the encoder
  picks the short form when the displacement fits (branch sizes are relaxed until stable).
- `;` starts a comment.

`types.txt`: one line per record, `$NN` then the columns `tiles frames unk_4 anim attack ai
frame_list frame_list_alt hit_sound` (hex numbers; `ai` is a script label or `$XXXX`, the
animation columns are labels of `assets/anim/`). `reactions.txt`: `entry <label>` three times, then `.byte`
lines for the filler.

## Operands

| Field | Size | Notes |
|---|---|---|
| `cN` | in the opcode | counter 0-3 (4 bits; `inc`/`dec` wrap) |
| byte `$XX` | 1 | |
| word `$XXXX` | 2 | little endian |
| object `obj` | 1 | `self` (`$80`), `ta` (`$81`, the record in target A), `tb` (`$82`), `$00-$7F` slot number, `$83-$FF` the block `7E:CA80 + c` (the code adds c, not `$100 * c`), read through `statBlock` (`+$180`), so the byte is at `7E:CC00 + c + offset`, c = character index of the running record (bits 9-10 of its address) |
| call target | 2 | **big endian** absolute script address |
| branch | 1-2 | see above |

`jv*`/`v*` instructions address the byte (word for `*16`) at `obj + $0180 + offset`
(`Ai_GetObjectOperand`); offset 0 is the type id.

### Distances and directions

`Ai_GetDistanceClass` gives a distance class from the squared distance of the two objects (x = `screenX`,
y = `screenY - height`): `1` up to 16 pixels, `2` up to 32, `4` up to 48, `8` up to 64, `$10`
up to 96, `$30` farther. An axis difference of 256 or more gives `8` (an original quirk).
`d==N` tests one class, `d<=N` a class or nearer, `d>=10` the classes `$10` and `$30`
(bit 4), `d<20` (meant as a signed compare) everything nearer than `$30`. The signed tests here and in
`joffscreen` / `jonscreen` are `cmp` followed by `bmi` and `bvs` / `bvc`; CMP does not write V, so the
overflow half uses whatever V the handler holds (clear on the usual paths, where the tests behave as
intended).

`Ai_GetDirection` classifies the position of the other object (X) relative to the running one
(Y). Direction bits: 1 = right, 2 = left, 4 = down, 8 = up (screen directions, y grows
downwards). It returns:

- high byte: bits 0-3 = the direction of the **main axis** only (the larger of |dx|,
  |dy|), bits 4-7 = the offset along the other axis, rounded down to 16 pixels;
- low byte: bits 0-3 = the direction to the other object, both axes when the offset is
  close to diagonal (`0.75 * (major - minor) < minor`), bits 4-7 = both sign bits.

So `vline` (high byte `& $F3` = 0) = the other object is above or below within 16 pixels
of the same column, `hline` (`& $FC` = 0) = left or right within 16 pixels of the same
row, `up`/`down`/`left`/`right` = that main-axis direction, `horiz` = main axis
horizontal.

Groups searched by `jnfind`/`seta`/`setb` (first match in slot order):

| Group | Slots | Condition (`Ai_IsValidOther`, `Ai_IsValidMonster`, `Ai_IsValidSpecial`) |
|---|---|---|
| `party` | 0-2 | active (`slotState` = 1), on screen (x < 256, y - height < 224), not the running record, `status & $8460` = 0 |
| `monster` | 3-5 | the same and type id < `$80` |
| `special` | 0-11 | the same and type id >= `$83` |

`ta`/`tb` conditions also need the target to be valid: slot not `$FF`, record active and
on screen (`Ai_GetTargetA`, `Ai_GetTargetB`).

## Opcodes

Len = bytes, `+r` = plus the branch operand. Flow: *cont* = next instruction in the same
frame, *yield* = next instruction next frame.

### Control flow

| Op | Handler | Source form | Len | Flow / effect |
|---|---|---|---|---|
| `00` | `Ai_OpReturn` | `return` | 1 | cont at the popped address; underflow restarts the script |
| `01` | `Ai_TakeBranchAt1` | `goto L` | 1+r | cont at L |
| `FF` | `Ai_OpCall` | `call L` | 3 | pushes the next address, cont at L; overflow (16 levels) restarts |
| `7D-9C`, `A2`, `A3`, `C2`, `C3`, `D9`, `DD`, `DE`, `F8` | `Ai_OpEnd` | `end` (`F8`), `end $XX` | 1 | restart the script of the record's type, yield |

### Counters

| Op | Handler | Source form | Len | Branch taken when / effect |
|---|---|---|---|---|
| `02-05` | `Ai_OpJnzC0` `Ai_OpJnzC1` `Ai_OpJnzC2` `Ai_OpJnzC3` | `jnz cN, L` | 1+r | cN != 0 |
| `06-09` | `Ai_OpJzC0` `Ai_OpJzC1` `Ai_OpJzC2` `Ai_OpJzC3` | `jz cN, L` | 1+r | cN == 0 |
| `0A-0D` | `Ai_OpJneC0` `Ai_OpJneC1` `Ai_OpJneC2` `Ai_OpJneC3` | `jne cN, $v, L` | 2+r | cN != v |
| `0E-11` | `Ai_OpJeqC0` `Ai_OpJeqC1` `Ai_OpJeqC2` `Ai_OpJeqC3` | `jeq cN, $v, L` | 2+r | cN == v |
| `12-15` | `Ai_OpJgtC0` `Ai_OpJgtC1` `Ai_OpJgtC2` `Ai_OpJgtC3` | `jgt cN, $v, L` | 2+r | cN > v |
| `16-19` | `Ai_OpJltC0` `Ai_OpJltC1` `Ai_OpJltC2` `Ai_OpJltC3` | `jlt cN, $v, L` | 2+r | cN < v |
| `1A-1D` | `Ai_OpIncC0` `Ai_OpIncC1` `Ai_OpIncC2` `Ai_OpIncC3` | `inc cN` | 1 | cont |
| `1E-21` | `Ai_OpDecC0` `Ai_OpDecC1` `Ai_OpDecC2` `Ai_OpDecC3` | `dec cN` | 1 | cont |
| `22-24` | `Ai_OpMovC1C0` `Ai_OpMovC2C0` `Ai_OpMovC3C0` | `mov c1/c2/c3, c0` | 1 | cont |
| `25-28` | `Ai_OpSetC0` `Ai_OpSetC1` `Ai_OpSetC2` `Ai_OpSetC3` | `set cN, $v` | 2 | cN = v & 15, cont |
| `29-2C` | `Ai_OpRandC0` `Ai_OpRandC1` `Ai_OpRandC2` `Ai_OpRandC3` | `rand cN, $v` | 2 | cN = random 0..v (`Stub_Random_Next` -> `Random_Next`, a lagged-Fibonacci generator), cont |

### Record bytes

| Op | Handler | Source form | Len | Branch taken when / effect |
|---|---|---|---|---|
| `2D` | `Ai_OpJvset` | `jvset obj, $off, $mask, L` | 4+r | byte & mask != 0 |
| `2E` | `Ai_OpJvclr` | `jvclr obj, $off, $mask, L` | 4+r | byte & mask == 0 |
| `2F` | `Ai_OpJvlt` | `jvlt obj, $off, $v, L` | 4+r | byte < v |
| `30` | `Ai_OpJvgt` | `jvgt obj, $off, $v, L` | 4+r | byte > v |
| `BA-BD` | `Ai_OpJvset16` `Ai_OpJvclr16` `Ai_OpJvlt16` `Ai_OpJvgt16` | `jvset16`, `jvclr16`, `jvlt16`, `jvgt16` `obj, $off, $vvvv, L` | 5+r | the same on the word |
| `DA` | `Ai_OpVor` | `vor obj, $off, $v` | 4 | byte \|= v, cont |
| `DB` | `Ai_OpVand` | `vand obj, $off, $v` | 4 | byte &= v, cont |
| `DC` | `Ai_OpVset` | `vset obj, $off, $v` | 4 | byte = v, cont |

### Searches and targets

All 1 byte plus a branch where marked; *seta*/*setb* forms continue.

| Ops | Handlers | Source form | Branch taken when / effect |
|---|---|---|---|
| `31 37 3D 43`, `49 4E 53 58` | `Ai_OpJnfindPartyDist1` `Ai_OpJnfindPartyDist2` `Ai_OpJnfindPartyDist4` `Ai_OpJnfindPartyDist8`, `Ai_OpJnfindPartyDistLe2` `Ai_OpJnfindPartyDistLe4` `Ai_OpJnfindPartyDistLe8` `Ai_OpJnfindPartyDistLe30` | `jnfind party, d==1/2/4/8, L`; `d<=2/4/8/30` | no party member matches |
| `32 38 3E 44`, `4A 4F 54` | `Ai_OpJnfindMonsterDist1` `Ai_OpJnfindMonsterDist2` `Ai_OpJnfindMonsterDist4` `Ai_OpJnfindMonsterDist8`, `Ai_OpJnfindMonsterDistLe2` `Ai_OpJnfindMonsterDistLe4` `Ai_OpJnfindMonsterDistLe8` | `jnfind monster, ...` | no monster matches |
| `33 39 3F 45`, `4B 50 55` | `Ai_OpJnfindSpecialDist1` `Ai_OpJnfindSpecialDist2` `Ai_OpJnfindSpecialDist4` `Ai_OpJnfindSpecialDist8`, `Ai_OpJnfindSpecialDistLe2` `Ai_OpJnfindSpecialDistLe4` `Ai_OpJnfindSpecialDistLe8` | `jnfind special, ...` | no special object matches |
| `34 3A 40 46`, `4C 51 56 59`, `5A` | `Ai_OpJnotTargetADist1` `Ai_OpJnotTargetADist2` `Ai_OpJnotTargetADist4` `Ai_OpJnotTargetADist8`, `Ai_OpJnotTargetADistLe2` `Ai_OpJnotTargetADistLe4` `Ai_OpJnotTargetADistLe8` `Ai_OpJnotTargetADistLe30`, `Ai_OpJnotTargetADistGe10` | `jnot ta, d==N / d<=N / d>=10, L` | target A invalid or condition false |
| `35 3B 41 47`, `4D 52 57 5B`, `5C` | `Ai_OpJnotTargetBDist1` `Ai_OpJnotTargetBDist2` `Ai_OpJnotTargetBDist4` `Ai_OpJnotTargetBDist8`, `Ai_OpJnotTargetBDistLe2` `Ai_OpJnotTargetBDistLe4` `Ai_OpJnotTargetBDistLe8` `Ai_OpJnotTargetBDistLe30`, `Ai_OpJnotTargetBDistGe10` | `jnot tb, ...` | the same for target B |
| `36 3C 42 48` | `Ai_OpJnotSlotDist1` `Ai_OpJnotSlotDist2` `Ai_OpJnotSlotDist4` `Ai_OpJnotSlotDist8` | `jnotslot $s, d==1/2/4/8, L` (2+r) | slot s inactive or distance differs |
| `63`, `6C` | `Ai_OpJnfindPartyInColumn`, `Ai_OpJnfindPartyInRow` | `jnfind party, vline / hline, L` | no party member in line |
| `65`, `6E` | `Ai_OpJnfindSpecialInColumn`, `Ai_OpJnfindSpecialInRow` | `jnfind special, vline / hline, L` | |
| `66 68 6A`, `6F 71 73` | `Ai_OpJnotTargetAInColumnDistLe8` `Ai_OpJnotTargetAInColumnDistLe4` `Ai_OpJnotTargetAInColumnDistLe30`, `Ai_OpJnotTargetAInRowDistLe8` `Ai_OpJnotTargetAInRowDistLe4` `Ai_OpJnotTargetAInRowDistLe30` | `jnot ta, vline / hline, d<=8/4/30, L` | |
| `67 69 6B`, `70 72 74` | `Ai_OpJnotTargetBInColumnDistLe8` `Ai_OpJnotTargetBInColumnDistLe4` `Ai_OpJnotTargetBInColumnDistLe30`, `Ai_OpJnotTargetBInRowDistLe8` `Ai_OpJnotTargetBInRowDistLe4` `Ai_OpJnotTargetBInRowDistLe30` | `jnot tb, vline / hline, d<=8/4/30, L` | |
| `75 77 79 7B` | `Ai_OpJnotTargetAUp` `Ai_OpJnotTargetADown` `Ai_OpJnotTargetALeft` `Ai_OpJnotTargetARight` | `jnot ta, up / down / left / right, L` | |
| `76 78 7A 7C` | `Ai_OpJnotTargetBHorizontal` `Ai_OpJnotTargetBHorizontalB` `Ai_OpJnotTargetBHorizontalC` `Ai_OpJnotTargetBHorizontalD` | `jnot tb, horiz` (`.b`, `.c`, `.d` for the copies) | four handlers with identical code: all test the horizontal axis |
| `64`, `6D` | `Ai_OpJnfindMonsterInColumn`, `Ai_OpJnfindMonsterInRow` | `op_64 L`, `op_6D L` | meant as `jnfind monster, vline/hline` (`Ai_IsValidMonster`), but the loop starts at `7E:E006` (not a record start), so it tests byte 6 of records 0-2: probably a typo for `$E600` (slot 3) |
| `D6` | `Ai_OpJnfindSetTargetAMonsterDistLt20` | `jnfind_seta monster, d<20, L` | none found; when found also sets target A |
| `F5` | `Ai_OpJmonstersGt` | `jmonsters_gt $n, L` (2+r) | more than n records in slots 3-5 are active and on screen |
| `5F` / `60` | `Ai_OpJoffscreen` / `Ai_OpJonscreen` | `joffscreen obj, L` / `jonscreen obj, L` (2+r) | obj outside / inside x 8..248, y - height 8..216 (signed tests that rely on V being clear, see [Distances and directions](#distances-and-directions); with V set at entry `joffscreen` takes every object as outside). (`Ai_GetObjectOperand` also reads the branch byte as an offset; it is discarded) |
| `9F` | `Ai_OpMark` | `mark` | remembers the position |
| `9D` / `9E` | `Ai_OpJstill` / `Ai_OpJmoved` | `jstill L` / `jmoved L` | position equals / differs from the mark |
| `A5-B9` | `Ai_OpSetTargetAPartyDist1` ... `Ai_OpSetTargetASpecialDistLe8` | `seta party/monster/special, d==1 ... d<=8` | target A = first match, else `$FF` (row order as in the table: party, monster, special per class) |
| `C5-D5`, `D7`, `D8` | `Ai_OpSetTargetBPartyDist1` ... `Ai_OpSetTargetBMonsterDistLe8` | `setb ...` | the same for target B (no `special, d<=4` and `special, d<=8`) |
| `5D` / `5E` | `Ai_OpSetTargetAPartyDistGe10` / `Ai_OpSetTargetBPartyDistGe10` | `seta party, d>=10` / `setb party, d>=10` | |
| `A0` `A1` `A4` | `Ai_OpClearTargetA` `Ai_OpSetTargetAFromB` `Ai_OpSetTargetASelf` | `seta none` / `seta tb` / `seta self` | |
| `C0` `C1` `C4` | `Ai_OpClearTargetB` `Ai_OpSetTargetBFromA` `Ai_OpSetTargetBSelf` | `setb none` / `setb ta` / `setb self` | |
| `F0` / `F1` | `Ai_OpSetTargetASlot` / `Ai_OpSetTargetBSlot` | `seta $s` / `setb $s` (2) | |

### Actions

Actions write the record's action state `aiAction` and its parameters `aiActionArgs` (3 bytes); what
each state does is decided by the object code outside this interpreter, so the states
keep their numbers. The `act_c1` forms yield when the action is set; the forms that need a
target continue (without acting) when the target is invalid.

| Op | Handler | Source form | Len | Effect |
|---|---|---|---|---|
| `E0` | `Ai_OpMove` | `act_c1 $d, $p, $q` | 4 | `aiAction` = `$C1`, `aiActionArgs` = d, p, q; yield |
| `E4` / `E5` | `Ai_OpMoveToTargetA` / `Ai_OpMoveToTargetB` | `act_c1 to_ta / to_tb, $p, $q` | 3 | d = direction to the target (low byte of `Ai_GetDirection`, diagonal-aware) |
| `E6` / `E7` | `Ai_OpMoveFromTargetA` / `Ai_OpMoveFromTargetB` | `act_c1 from_ta / from_tb, $p, $q` | 3 | d = direction from the target to the running object |
| `BE` / `BF` | `Ai_OpMoveToTargetAMainAxis` / `Ai_OpMoveFromTargetAMainAxis` | `act_c1 to_ta4 / from_ta4, $p, $q` | 3 | d = main-axis direction only |
| `FD` / `FE` | `Ai_OpMoveToTargetASigns` / `Ai_OpMoveFromTargetASigns` | `act_c1 to_ta_sign / from_ta_sign, $p, $q` | 3 | d = both sign bits |
| `E3` | `Ai_OpMoveAlongVelocity` | `act_c1 moving, $p, $q` | 3 | d from the record's velocity bytes `xSpeed`/`ySpeed`, else from its `facing` (`Ai_FacingToDirection`: 0 -> up, 1 -> down, 2 -> right, other -> left). The sign test is `BIT $80` (a direct-page byte of the stack frame), not `BIT #$80`: an original slip |
| `E1` | `Ai_OpStop` | `act_01` | 1 | `aiAction` = 1, yield |
| `E8` | `Ai_OpAttack` | `act_02` | 1 | unless `attackRecoveryTimer` is set: `attackLevel` = `weaponLevels` (first byte), `aiAction` = 2, yield |
| `DF` | `Ai_OpAttackClearFlag` | `act_02_clear` | 1 | unless `attackRecoveryTimer`: clears `aiFlags` bit 0, `aiAction` = 2, yield |
| `FA` | `Ai_OpAttackAtLevel` | `act_02 $v` | 2 | unless `attackRecoveryTimer`: `attackLevel` = v, `aiAction` = 2, yield |
| `EC` | `Ai_OpAct03` | `act_03` | 1 | `aiAction` = 3, yield |
| `EE` | `Ai_OpDeactivate` | `act_04` | 1 | `aiAction` = 4, yield |
| `F3` | `Ai_OpAct06` | `act_06` | 1 | if `aiChargeLevel + slot` != 0 and `aiFlags` bit 0 clear: sets it, `aiAction` = 6, yield |
| `F4` | `Ai_OpAct07` | `act_07` | 1 | if `aiFlags` bit 0 set: clears it, `aiAction` = 7, yield |
| `E2` | `Ai_OpAct40` | `act_40 $v` | 2 | `aiAction` = `$40`, `aiActionArgs` = v, yield |
| `ED` | `Ai_OpAct43` | `act_43 $v` | 2 | `aiAction` = `$43`, `aiActionArgs` = v, yield |
| `E9` | `Ai_OpCastSpell` | `act_44 $a, $b` | 3 | needs target B valid, `mp` >= byte `$3F` (MP cost) of the 64-byte `Stats_Spells` record b, `status` bit 7 (`STATUS_CONFUSED`) clear, `effectState` != `$E0`: `aiAction` = `$44`, `aiActionArgs` = a, `spellId` = b, `spellTargetCount`, `spellSpirit` and `spellTargets` = one target (target B + 1), `Stub_Spell_BeginCast`; else `Ai_SetFacingMoveAction`. Yield |
| `EA` | `Ai_OpCastSpellOnGroup` | `act_44_all $a, $b` | 3 | the same with target B's group as targets (slots 0-2 when target B < 3, else slots 3-5; slot + 1 in `spellTargets`, count in `spellTargetCount`), but target B need not be valid, the confusion and `effectState` tests run only when MP is short (and do not stop the cast then unless one fails), and the target loop never advances its record pointer: it tests the group's first record three times, so all three slots or none become targets |
| `EF` | `Ai_OpChangeType` | `act_81 $a, $b` | 3 | `aiAction` = `$81`, `aiActionArgs` = a, b; yield |
| `F7` | `Ai_OpAct82` | `act_82 $a, $b` | 3 | `aiAction` = `$82`, ...; yield |
| `EB` | `Ai_OpPlaySound` | `act_c0 $a, $b` | 3 | `aiAction` = `$C0`, a, b, `aiActionArgs+2` = clamp((x / 2 + 4) / 8, 1, 15), x = the low byte of `screenX`; yield |

### Other

| Op | Handler | Source form | Len | Effect |
|---|---|---|---|---|
| `F9` | `Ai_OpSetAttackLevel` | `set_19b $v` | 2 | `attackLevel` = v, cont |
| `FB` | `Ai_OpSetAttackLevelC0` | `set_19b c0` | 1 | `attackLevel` = c0, cont |
| `61` | `Ai_OpTriggerTrapOnTargetA` | `op_61` | 1 | `Stub_Treasure_TriggerTrap` with X = target A record (not checked for validity), Y = running record; cont |
| `62` | `Ai_OpJmonsterAndPartyNear` | `op_62 L` | 1+r | branch when some monster (slots 3-5, `Ai_IsValidMonster`) is valid and no character is in distance class `$30` |
| `F6` | `Ai_OpJnoMonsterOrPartyFar` | `op_F6 L` | 1+r | branch when no monster is valid or no character is nearer than class `$30` |
| `F2` | `Ai_OpJchargeLevel` | `op_F2 $v, L` | 2+r | compares `aiChargeLevel + c` (c = bits 9-10 of the record address: right for slots 0-2; slot 3 reads the byte after the 3-byte array, slots 4 / 5 read entries 0 / 1) with `attackLevel`: v = 0 -> branch when it is > `attackLevel`, otherwise branch when it is <= `attackLevel` |
| `FC` | `Ai_OpToggleWeapon` | `op_FC` | 1 | if `status` high byte `& $DF` = 0: toggles `weaponType` bit 7, `attackRecord` = `weaponAlt` (bit set) or `weapon`, `weaponType` = that bit 7 \| byte 0 of 12-byte `Stats_Weapons` record `attackRecord` (the old low 7 bits are dropped), `Stub_Stats_RecalculateMonster`; cont |

Opcodes not listed are `end`. 147 of the 256 opcodes do not occur in the scripts.

## Facts about the data (measured; the codec does not depend on them)

- 256 type records name 95 distinct scripts; 11,085 instructions are reached from the type
  and reaction tables (736 call targets).
- Two places are entered in the middle of an instruction: one branch target inside a
  `jnz` operand, and the restart points (+3) of the type scripts whose first instruction
  is not a `call` (types `$54`, `$83` and `$F9-$FF`). The source keeps the instruction that
  starts first and writes the inner entry as `name = label + k`.
- 578 bytes in 126 runs are not reached (`.byte` in the source): mostly single `return`
  bytes after a `goto`, nine larger unreferenced subroutines, and the tail.
