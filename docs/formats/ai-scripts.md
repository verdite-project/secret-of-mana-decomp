# AI scripts

Every active object record (`7E:E000 + $200 * slot`: slots 0-2 are the three characters,
3 and up map objects) can run a byte-code script that decides what the object does: it
measures distances and directions to other objects, picks targets, keeps counters and
sets the object's action state. The interpreter is in bank `$C1`; the scripts are in
bank `$D0`. Characters run one too (type ids `$80-$82`), so the same language drives the
computer-controlled allies.

Codec: `tools/formats/vm/` (`cli.py extract | build | verify`, codec name `ai`). Decoded
scripts are game content and live only in the gitignored `assets/vm/ai/`.

Analysis is static only (no emulator run). Handler addresses below are in bank `$C1`.

## Where the data is

| Range | Size | Contents |
|---|---|---|
| `D0:0000-0FFF` | 4,096 | object type table: 256 records of 16 bytes, indexed by type id. Bytes 9-10 (little endian) = script address of the type. Bytes 0, 1 and 15 are read by other code (`C1:DFE8`, `D0:D48E`, `D0:D4D1`, `D0:D511`, `C0:47EC`); their meaning is not part of this format and they are kept raw |
| `D0:4ED3-4F14` | 66 | reaction table: 3 script addresses (indices 0-2 of `C1:2698`), then 60 bytes of `$FF` |
| `D0:4F15-BABF` | 27,563 | the scripts, then an unreferenced tail (`D0:BA4C-BABF`) |

A **script address** is a 16-bit offset from `D0:4F15` (`LDA $D04F15,X` with X = the
address). All scripts lie below `D0:BA4C`.

The tail `D0:BA4C-BABF` is not reached: `D0:BA4C-BA74` repeats byte-code from the end of
the scripts, `D0:BA75-BABF` is an older copy of the list that starts at `D0:BAC0`
(read by `C2:2476`, not part of this format).

## Running scripts

Per object record (Y = record address, DBR = `$7E`):

| Offset | `Actor` field | Size | Meaning |
|---|---|---|---|
| `$0144` | `aiScriptPos` | 2 | script position (script address of the next instruction) |
| `$0146` / `$0147` | `aiCounters` | 1 / 1 | counters `c0` (`aiCounters` bits 0-3), `c1` (bits 4-7), `c2` (`aiCounters+1` bits 0-3), `c3` (`aiCounters+1` bits 4-7) |
| `$014F` | `aiCallDepth` | 1 | call depth (0-15) |
| `$0150-$016F` | | 32 | call stack: 16 return addresses |
| `$0148` / `$014A` | `aiMarkX` / `aiMarkY` | 2 / 2 | position remembered by `mark` (x, y - height) |
| `$0180` | `typeId` | 1 | type id (index into `D0:0000`) |
| `$01AC` / `$01AD` | `aiTargetA` / `aiTargetB` | 1 / 1 | target A / target B: a slot number, `$FF` = none |
| `$0140-$0143` | `aiAction`, `aiActionArgs` | 4 | action state and its three parameters, written by the `act_*` instructions |

Entry points (all far stubs in `C1:0010-0037`):

- `C1:0020` -> `C1:25B6` **start** (A = type id, X = record): position = script address of
  the type, counters, flags (`aiFlags`, `aiClearedByte`) and call depth cleared, targets = `$FF`.
  For type ids `$80-$82` it also calls reaction 1 when `status & $5760` is nonzero,
  and `C0:0036`.
- `C1:263C` **restart** (A = type id): the same, but the position is the script address
  **+ 3**. Every type script that is restarted begins with a 3-byte `call` (its set-up
  subroutine), which the restart skips. Restart happens through `end` and on call-stack
  overflow or underflow.
- `C1:0024` -> `C1:2698` **reaction** (A = index 0-2): pushes the current position on the
  call stack and continues at reaction-table entry A, so the reaction script ends with
  `return` and the interrupted script resumes. Callers: `C0:3F1E` (index 1 or 2),
  `C0:5D9D` (1), `C0:73E8` (0).
- `C1:0028` -> `C1:2552` **run** (X = record), once per frame per object: for the three
  characters it first calls `C1:2457` (which may restart the script and skip the frame),
  then executes instructions until one returns 0 (*yield*), at most 256 per frame; after
  256 the script is restarted (`C1:0100`). Then `C1:24D7` reverses the direction of a
  pending action `$C1`/`$40` when `status` bit 7 is set, and `aiAction` is copied to
  `aiLastAction`.

`C1:251A` executes one instruction: `LDX aiScriptPos,Y`, opcode = `D0:4F15,X`, `JSR ($2257,X)`
with M = 8 bits, X = 16 bits. A handler returns A = 0 to end the frame (*yield*) or
non-zero to execute the next instruction in the same frame (*continue*).

## Branches

Branch operands have a variable length, decided by bit 7 of the first byte
(`C1:0245` takes a branch, `C1:01F7` skips one):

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

`types.txt`: one line per record, `$NN  b0 .. b8  script  b11 .. b15` (hex bytes; the
script is a label or `$XXXX`). `reactions.txt`: `entry <label>` three times, then `.byte`
lines for the filler.

## Operands

| Field | Size | Notes |
|---|---|---|
| `cN` | in the opcode | counter 0-3 (4 bits; `inc`/`dec` wrap) |
| byte `$XX` | 1 | |
| word `$XXXX` | 2 | little endian |
| object `obj` | 1 | `self` (`$80`), `ta` (`$81`, the record in target A), `tb` (`$82`), `$00-$7F` slot number, `$83-$FF` the block `7E:CA80 + c` (the code adds c, not `$100 * c`), c = character index of the running record (bits 9-10 of its address) |
| call target | 2 | **big endian** absolute script address |
| branch | 1-2 | see above |

`jv*`/`v*` instructions address the byte (word for `*16`) at `obj + $0180 + offset`
(`C1:1FEB`); offset 0 is the type id.

### Distances and directions

`C1:0358` gives a distance class from the squared distance of the two objects (x = `screenX`,
y = `$0022 - $0045`): `1` up to 16 pixels, `2` up to 32, `4` up to 48, `8` up to 64, `$10`
up to 96, `$30` farther. An axis difference of 256 or more gives `8` (an original quirk).
`d==N` tests one class, `d<=N` a class or nearer, `d>=10` the classes `$10` and `$30`
(bit 4), `d<20` (signed compare) everything nearer than `$30`.

`C1:0404` classifies the position of the other object (X) relative to the running one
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

| Group | Slots | Condition (`C1:054A`, `C1:058B`, `C1:0598`) |
|---|---|---|
| `party` | 0-2 | active (`slotState` = 1), on screen (x < 256, y - height < 224), not the running record, `status & $8460` = 0 |
| `monster` | 3-5 | the same and type id < `$80` |
| `special` | 0-11 | the same and type id >= `$83` |

`ta`/`tb` conditions also need the target to be valid: slot not `$FF`, record active and
on screen (`C1:05A5`, `C1:05BA`).

## Opcodes

Len = bytes, `+r` = plus the branch operand. Flow: *cont* = next instruction in the same
frame, *yield* = next instruction next frame.

### Control flow

| Op | Handler | Source form | Len | Flow / effect |
|---|---|---|---|---|
| `00` | `02F8` | `return` | 1 | cont at the popped address; underflow restarts the script |
| `01` | `0285` | `goto L` | 1+r | cont at L |
| `FF` | `02B7` | `call L` | 3 | pushes the next address, cont at L; overflow (16 levels) restarts |
| `7D-9C`, `A2`, `A3`, `C2`, `C3`, `D9`, `DD`, `DE`, `F8` | `0100` | `end` (`F8`), `end $XX` | 1 | restart the script of the record's type, yield |

### Counters

| Op | Handler | Source form | Len | Branch taken when / effect |
|---|---|---|---|---|
| `02-05` | `0645 0655 0665 0675` | `jnz cN, L` | 1+r | cN != 0 |
| `06-09` | `0685 0695 06A5 06B5` | `jz cN, L` | 1+r | cN == 0 |
| `0A-0D` | `1741 1756 176B 1780` | `jne cN, $v, L` | 2+r | cN != v |
| `0E-11` | `1795 17AA 17BF 17D4` | `jeq cN, $v, L` | 2+r | cN == v |
| `12-15` | `17E9 1800 1817 182E` | `jgt cN, $v, L` | 2+r | cN > v |
| `16-19` | `1845 185A 186F 1884` | `jlt cN, $v, L` | 2+r | cN < v |
| `1A-1D` | `05DA 05E4 05EE 05F8` | `inc cN` | 1 | cont |
| `1E-21` | `0602 060C 0616 0620` | `dec cN` | 1 | cont |
| `22-24` | `062A 0633 063C` | `mov c1/c2/c3, c0` | 1 | cont |
| `25-28` | `16B8 16C7 16D6 16E5` | `set cN, $v` | 2 | cN = v & 15, cont |
| `29-2C` | `171D 1726 172F 1738` | `rand cN, $v` | 2 | cN = random 0..v (`C0:0018` -> `C0:38A0`, a lagged-Fibonacci generator), cont |

### Record bytes

| Op | Handler | Source form | Len | Branch taken when / effect |
|---|---|---|---|---|
| `2D` | `2042` | `jvset obj, $off, $mask, L` | 4+r | byte & mask != 0 |
| `2E` | `205A` | `jvclr obj, $off, $mask, L` | 4+r | byte & mask == 0 |
| `2F` | `2072` | `jvlt obj, $off, $v, L` | 4+r | byte < v |
| `30` | `208A` | `jvgt obj, $off, $v, L` | 4+r | byte > v |
| `BA-BD` | `20A4 20BE 20D8 20F2` | `jvset16`, `jvclr16`, `jvlt16`, `jvgt16` `obj, $off, $vvvv, L` | 5+r | the same on the word |
| `DA` | `210E` | `vor obj, $off, $v` | 4 | byte \|= v, cont |
| `DB` | `2124` | `vand obj, $off, $v` | 4 | byte &= v, cont |
| `DC` | `213A` | `vset obj, $off, $v` | 4 | byte = v, cont |

### Searches and targets

All 1 byte plus a branch where marked; *seta*/*setb* forms continue.

| Ops | Handlers | Source form | Branch taken when / effect |
|---|---|---|---|
| `31 37 3D 43`, `49 4E 53 58` | `08AC 08F3 093A 0981`, `0A01 0A4A 0A93 0ADC` | `jnfind party, d==1/2/4/8, L`; `d<=2/4/8/30` | no party member matches |
| `32 38 3E 44`, `4A 4F 54` | `0B23 0B6A 0BB1 0BF8`, `0C41 0C8A 0CD3` | `jnfind monster, ...` | no monster matches |
| `33 39 3F 45`, `4B 50 55` | `0DB1 0DF8 0E3F 0E86`, `0ECF 0F18 0F61` | `jnfind special, ...` | no special object matches |
| `34 3A 40 46`, `4C 51 56 59`, `5A` | `1195 11AA 11BF 11D4`, `11E9 1200 1217 122E`, `1245` | `jnot ta, d==N / d<=N / d>=10, L` | target A invalid or condition false |
| `35 3B 41 47`, `4D 52 57 5B`, `5C` | `1286 129B 12B0 12C5`, `12DA 12F1 1308 125A`, `1271` | `jnot tb, ...` | the same for target B |
| `36 3C 42 48` | `1899 18C4 18EF 191A` | `jnotslot $s, d==1/2/4/8, L` (2+r) | slot s inactive or distance differs |
| `63`, `6C` | `06FD`, `0745` | `jnfind party, vline / hline, L` | no party member in line |
| `65`, `6E` | `081D`, `0865` | `jnfind special, vline / hline, L` | |
| `66 68 6A`, `6F 71 73` | `0F71 0F90 0FAF`, `0FCE 0FED 100C` | `jnot ta, vline / hline, d<=8/4/30, L` | |
| `67 69 6B`, `70 72 74` | `102B 104A 1069`, `1088 10A7 10C6` | `jnot tb, vline / hline, d<=8/4/30, L` | |
| `75 77 79 7B` | `10E5 10FB 1111 1127` | `jnot ta, up / down / left / right, L` | |
| `76 78 7A 7C` | `113D 1153 1169 117F` | `jnot tb, horiz` (`.b`, `.c`, `.d` for the copies) | four handlers with identical code: all test the horizontal axis |
| `64`, `6D` | `078D`, `07D5` | `op_64 L`, `op_6D L` | like `jnfind party, vline/hline`, but the loop starts at `7E:E006` (not a record start), so it tests byte 6 of records 0-2: probably a typo for `$E600` |
| `D6` | `0D20` | `jnfind_seta monster, d<20, L` | none found; when found also sets target A |
| `F5` | `0D63` | `jmonsters_gt $n, L` (2+r) | more than n records in slots 3-5 are active and on screen |
| `5F` / `60` | `2194` / `21DD` | `joffscreen obj, L` / `jonscreen obj, L` (2+r) | obj outside / inside x 8..248, y - height 8..216. (`C1:1FEB` also reads the branch byte as an offset; it is discarded) |
| `9F` | `2183` | `mark` | remembers the position |
| `9D` / `9E` | `214D` / `2168` | `jstill L` / `jmoved L` | position equals / differs from the mark |
| `A5-B9` | `131F ... 1499` | `seta party/monster/special, d==1 ... d<=8` | target A = first match, else `$FF` (row order as in the table: party, monster, special per class) |
| `C5-D5`, `D7`, `D8` | `14CD ... 15C9` | `setb ...` | the same for target B (no `special, d<=4` and `special, d<=8`) |
| `5D` / `5E` | `1367` / `1515` | `seta party, d>=10` / `setb party, d>=10` | |
| `A0` `A1` `A4` | `14C5 14BC 14AB` | `seta none` / `seta tb` / `seta self` | |
| `C0` `C1` `C4` | `164F 1646 1635` | `setb none` / `setb ta` / `setb self` | |
| `F0` / `F1` | `1FD1` / `1FDE` | `seta $s` / `setb $s` (2) | |

### Actions

Actions write the record's action state `aiAction` and its parameters `aiActionArgs` (3 bytes); what
each state does is decided by the object code outside this interpreter, so the states
keep their numbers. The `act_c1` forms yield when the action is set; the forms that need a
target continue (without acting) when the target is invalid.

| Op | Handler | Source form | Len | Effect |
|---|---|---|---|---|
| `E0` | `1C8E` | `act_c1 $d, $p, $q` | 4 | `aiAction` = `$C1`, `aiActionArgs` = d, p, q; yield |
| `E4` / `E5` | `19FE` / `1A40` | `act_c1 to_ta / to_tb, $p, $q` | 3 | d = direction to the target (low byte of `C1:0404`, diagonal-aware) |
| `E6` / `E7` | `1A82` / `1AC8` | `act_c1 from_ta / from_tb, $p, $q` | 3 | d = direction from the target to the running object |
| `BE` / `BF` | `1B0E` / `1B51` | `act_c1 to_ta4 / from_ta4, $p, $q` | 3 | d = main-axis direction only |
| `FD` / `FE` | `1B98` / `1BDC` | `act_c1 to_ta_sign / from_ta_sign, $p, $q` | 3 | d = both sign bits |
| `E3` | `1C24` | `act_c1 moving, $p, $q` | 3 | d from the record's velocity bytes `xSpeed`/`ySpeed`, else from its `facing` (`C1:0502`: 0 -> up, 1 -> down, 2 -> right, other -> left). The sign test is `BIT $80` (a direct-page byte of the stack frame), not `BIT #$80`: an original slip |
| `E1` | `1D52` | `act_01` | 1 | `aiAction` = 1, yield |
| `E8` | `1D5C` | `act_02` | 1 | unless `attackRecoveryTimer` is set: `attackLevel` = `weaponLevels` (first byte), `aiAction` = 2, yield |
| `DF` | `1D74` | `act_02_clear` | 1 | unless `attackRecoveryTimer`: clears `aiFlags` bit 0, `aiAction` = 2, yield |
| `FA` | `1D8E` | `act_02 $v` | 2 | unless `attackRecoveryTimer`: `attackLevel` = v, `aiAction` = 2, yield |
| `EC` | `1DAA` | `act_03` | 1 | `aiAction` = 3, yield |
| `EE` | `1DF8` | `act_04` | 1 | `aiAction` = 4, yield |
| `F3` | `1DCD` | `act_06` | 1 | if `aiChargeLevel + slot` != 0 and `aiFlags` bit 0 clear: sets it, `aiAction` = 6, yield |
| `F4` | `1DB4` | `act_07` | 1 | if `aiFlags` bit 0 set: clears it, `aiAction` = 7, yield |
| `E2` | `1E02` | `act_40 $v` | 2 | `aiAction` = `$40`, `aiActionArgs` = v, yield |
| `ED` | `1F37` | `act_43 $v` | 2 | `aiAction` = `$43`, `aiActionArgs` = v, yield |
| `E9` | `1E47` | `act_44 $a, $b` | 3 | needs target B valid, `mp` >= byte 0 of the 64-byte record b of `D0:2ADF`, `status` bit 7 clear, `effectState` != `$E0`: `aiAction` = `$44`, `aiActionArgs` = a, `spellId` = b, `spellTargetCount`, `spellSpirit` and `spellTargets` = one target (target B + 1), `JSL C0:001B`; else `C1:2534`. Yield |
| `EA` | `1E98` | `act_44_all $a, $b` | 3 | the same with every valid record of target B's group as targets (slots 0-2 when target B < 3, else slots 3-5; slot + 1 in `spellTargets`, count in `spellTargetCount`) |
| `EF` | `1F4B` | `act_81 $a, $b` | 3 | `aiAction` = `$81`, `aiActionArgs` = a, b; yield |
| `F7` | `1F98` | `act_82 $a, $b` | 3 | `aiAction` = `$82`, ...; yield |
| `EB` | `1F66` | `act_c0 $a, $b` | 3 | `aiAction` = `$C0`, a, b, `aiActionArgs+2` = clamp((x / 2 + 4) / 8, 1, 15); yield |

### Other

| Op | Handler | Source form | Len | Effect |
|---|---|---|---|---|
| `F9` | `19F1` | `set_19b $v` | 2 | `attackLevel` = v, cont |
| `FB` | `1657` | `set_19b c0` | 1 | `attackLevel` = c0, cont |
| `61` | `1FC8` | `op_61` | 1 | `JSL C0:0024` with X = target A record, Y = running record; cont |
| `62` | `1CB0` | `op_62 L` | 1+r | branch when some monster (slots 3-5, `C1:058B`) is valid and no character is in distance class `$30` |
| `F6` | `1CFF` | `op_F6 L` | 1+r | branch when no monster is valid or no character is nearer than class `$30` |
| `F2` | `2226` | `op_F2 $v, L` | 2+r | compares `aiChargeLevel + character` with `attackLevel`: v = 0 -> branch when it is > `attackLevel`, otherwise branch when it is <= `attackLevel` |
| `FC` | `1673` | `op_FC` | 1 | if `$0191 & $DF` = 0: toggles `weaponType` bit 7, `attackRecord` = `weaponAlt` (bit set) or `weapon`, ORs byte 0 of 12-byte record `attackRecord` of `D0:1000` into `weaponType`, `JSL C0:003C`; cont |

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
