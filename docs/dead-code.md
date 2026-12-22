# Code the game never runs

A port of this source needs to know which routines it can leave out. This page lists the code
that cannot run on this cartridge in an unmodified game, with the evidence for each group, so
that a reader can check it again. It also lists the code that runs only with hardware or RAM
state outside normal play, and the two routines that run only from RAM and so never show in a
coverage file of the ROM.

Every routine named here is still assembled and kept byte for byte; nothing is removed. Each
one's header comment in `db/modules/<module>/comments.txt` says that it never runs and why.

Contents: [how a routine was judged dead](#how-a-routine-was-judged-dead),
[summary](#summary), [cannot run on this cartridge](#cannot-run-on-this-cartridge),
[dead branches inside live routines](#dead-branches-inside-live-routines),
[runs only with hardware or state outside normal play](#runs-only-with-hardware-or-state-outside-normal-play),
[runs from RAM](#runs-from-ram), [not decided](#not-decided).

## How a routine was judged dead

A routine counts as dead when no path from the reset and interrupt vectors, or from any data the
game reads, can reach it. One of these holds for each routine on this page:

- **No reference.** Nothing in the database refers to the routine or to any byte inside it: no
  instruction operand, no pointer field, no codec pointer, no operand expression
  (`python tools/show.py --refs <name>` prints the references; `tools/unrefcheck.py` lists the
  unreferenced labels). The instruction before it is an `rts`, `rtl`, `rti`, `jmp`, `jml`, `bra`
  or `brl`, so nothing falls into it either.
- **Only dead code refers to it**, directly or through a table that only dead code reads.
- **An opcode no script uses.** The AI and event interpreters reach their opcode handlers only
  through their dispatch tables, indexed by the opcode byte of a script. A handler whose opcodes
  occur in no script cannot run.
- **A value the data never holds.** The routine is selected only by a value that no record of
  the table the value comes from contains, or that the code that computes it cannot produce.

Two checks support the static reading. The address of every routine with no reference was
searched for as a 16-bit word (and as the word minus one, the form an `rts` table uses) in all
data bytes of the ROM: none of the matches is an entry of a pointer table; they lie in graphics,
tile, set-up script, sine and sound data, or across the bytes of two other words. And no emulator run executed any of these routines, apart from the event opcode handlers
that forced jobs ran through injected scripts (below).

The [coverage figures](relocation.md#what-it-covers-and-what-it-does-not) count 12,797 code
bytes that no compared run executed. Of these, 7,991 lie in the dead routines of this page and
1,461 in the dead branches of live routines; the other 3,345 can run but no input or job
reached them ([listed there](relocation.md#code-that-can-run-and-no-comparison-executed)).

## Summary

| Group | Routines | Bytes | Why it cannot run |
|---|---:|---:|---|
| [AI opcodes no script uses](#ai-opcodes-no-script-uses) | 108 | 2,254 | no AI script contains the opcode |
| [Helpers only those opcodes call](#helpers-only-those-opcodes-call) | 21 | 1,131 | called only by the handlers above |
| [Other AI interpreter code](#other-ai-interpreter-code) | 22 | 475 | no reference |
| [Event opcodes no script uses](#event-opcodes-no-script-uses) | 20 | 402 | no event script contains the opcode |
| [Missile kinds 3 and 4](#missile-kinds-3-and-4) | 4 | 644 | no spell record has kind 3 or 4 |
| [Lunar Magic's ninth effect](#lunar-magics-ninth-effect) | 1 | 10 | the random index is 0-7 |
| [Mana Beast's buff spells](#mana-beasts-buff-spells) | 5 | 37 | no reference to the routine that picks them |
| [Tropicallo's blinker](#tropicallos-blinker) | 5 | 169 | nothing spawns it |
| [Set-up script opcodes no script uses](#set-up-script-opcodes-no-script-uses) | 9 | 146 | no set-up script contains the opcode |
| [Object sprite-script commands no script uses](#object-sprite-script-commands-no-script-uses) | 9 | 218 | no object sprite script contains the command |
| [Action-script opcodes no script uses](#action-script-opcodes-no-script-uses) | 6 | 71 | no action script contains the opcode |
| [Aegagropilon's swallow attack](#aegagropilons-swallow-attack) | 3 | 157 | the boss's mode is never `$8000` |
| [Mana Beast's defeat event](#mana-beasts-defeat-event) | 1 | 36 | nothing sets state `$14` |
| [Wave-scrolled layers](#wave-scrolled-layers) | 3 | 170 | no map selects a wave scroll preset |
| [The second staff roll engine](#the-second-staff-roll-engine) | 16 | 603 | no reference |
| [Far-call entries and stubs with no caller](#far-call-entries-and-stubs-with-no-caller) | 28 | 274 | no reference |
| [Fx engine helpers](#fx-engine-helpers) | 11 | 468 | no reference |
| [Set-up object helpers and maths](#set-up-object-helpers-and-maths) | 14 | 610 | no reference |
| [Other leftovers](#other-leftovers) | 12 | 272 | no reference |
| [Routines only dead branches call](#routines-only-dead-branches-call) | 3 | 135 | called only from [dead branches](#dead-branches-inside-live-routines) |
| **Total** | **301** | **8,282** | |

Bytes are the routine's code bytes, from its label to the next routine (for
`ManaBeast_ChooseSpellByBuffs` to the live label inside it). 291 of the 8,282 bytes, all in event
opcode handlers, are marked executed in the coverage only because forced jobs injected those
opcodes; the other 7,991 were never executed. By module, the dead bytes that were never executed
are: `ai` 3,744, `object` 1,045, `magic` 713, `fx` 630, `cutscene` 603, `bosses` 500, `field`
238, `system` 171, `ringmenu` 155, `event` 111, `actor` 43, `sound` 20, `combat` 18. The dead
branches add 1,461 bytes, none of them executed: `field` 448, `fx` 421, `actor` 341, `magic` 142,
`ai` 60, `bosses` 33, `object` 7, `combat` 7, `system` 1, `sound` 1.

## Cannot run on this cartridge

### AI opcodes no script uses

- **The routines.** 108 opcode handlers of the AI interpreter (`Ai_Step`, dispatch table
  `Ai_OpcodeHandlers` at C1:2257). The script form is the one `tools/formats/vm/ai_ops.py` gives.

| Opcode | Script form | Routine | Address | Bytes |
|---|---|---|---|---:|
| `$06` | `jz c0, rel` | `Ai_OpJzC0` | C1:0685 | 16 |
| `$07` | `jz c1, rel` | `Ai_OpJzC1` | C1:0695 | 16 |
| `$0E` | `jeq c0, b, rel` | `Ai_OpJeqC0` | C1:1795 | 21 |
| `$0F` | `jeq c1, b, rel` | `Ai_OpJeqC1` | C1:17AA | 21 |
| `$10` | `jeq c2, b, rel` | `Ai_OpJeqC2` | C1:17BF | 21 |
| `$11` | `jeq c3, b, rel` | `Ai_OpJeqC3` | C1:17D4 | 21 |
| `$12` | `jgt c0, b, rel` | `Ai_OpJgtC0` | C1:17E9 | 23 |
| `$13` | `jgt c1, b, rel` | `Ai_OpJgtC1` | C1:1800 | 23 |
| `$16` | `jlt c0, b, rel` | `Ai_OpJltC0` | C1:1845 | 21 |
| `$19` | `jlt c3, b, rel` | `Ai_OpJltC3` | C1:1884 | 21 |
| `$1B` | `inc c1` | `Ai_OpIncC1` | C1:05E4 | 10 |
| `$1C` | `inc c2` | `Ai_OpIncC2` | C1:05EE | 10 |
| `$1D` | `inc c3` | `Ai_OpIncC3` | C1:05F8 | 10 |
| `$22` | `mov c1, c0` | `Ai_OpMovC1C0` | C1:062A | 9 |
| `$23` | `mov c2, c0` | `Ai_OpMovC2C0` | C1:0633 | 9 |
| `$24` | `mov c3, c0` | `Ai_OpMovC3C0` | C1:063C | 9 |
| `$33` | `jnfind special, d==1, rel` | `Ai_OpJnfindSpecialDist1` | C1:0DB1 | 16 |
| `$35` | `jnot tb, d==1, rel` | `Ai_OpJnotTargetBDist1` | C1:1286 | 21 |
| `$36` | `jnotslot b, d==1, rel` | `Ai_OpJnotSlotDist1` | C1:1899 | 43 |
| `$37` | `jnfind party, d==2, rel` | `Ai_OpJnfindPartyDist2` | C1:08F3 | 16 |
| `$38` | `jnfind monster, d==2, rel` | `Ai_OpJnfindMonsterDist2` | C1:0B6A | 16 |
| `$39` | `jnfind special, d==2, rel` | `Ai_OpJnfindSpecialDist2` | C1:0DF8 | 16 |
| `$3A` | `jnot ta, d==2, rel` | `Ai_OpJnotTargetADist2` | C1:11AA | 21 |
| `$3B` | `jnot tb, d==2, rel` | `Ai_OpJnotTargetBDist2` | C1:129B | 21 |
| `$3C` | `jnotslot b, d==2, rel` | `Ai_OpJnotSlotDist2` | C1:18C4 | 43 |
| `$3D` | `jnfind party, d==4, rel` | `Ai_OpJnfindPartyDist4` | C1:093A | 16 |
| `$3E` | `jnfind monster, d==4, rel` | `Ai_OpJnfindMonsterDist4` | C1:0BB1 | 16 |
| `$3F` | `jnfind special, d==4, rel` | `Ai_OpJnfindSpecialDist4` | C1:0E3F | 16 |
| `$40` | `jnot ta, d==4, rel` | `Ai_OpJnotTargetADist4` | C1:11BF | 21 |
| `$41` | `jnot tb, d==4, rel` | `Ai_OpJnotTargetBDist4` | C1:12B0 | 21 |
| `$42` | `jnotslot b, d==4, rel` | `Ai_OpJnotSlotDist4` | C1:18EF | 43 |
| `$43` | `jnfind party, d==8, rel` | `Ai_OpJnfindPartyDist8` | C1:0981 | 16 |
| `$44` | `jnfind monster, d==8, rel` | `Ai_OpJnfindMonsterDist8` | C1:0BF8 | 16 |
| `$45` | `jnfind special, d==8, rel` | `Ai_OpJnfindSpecialDist8` | C1:0E86 | 16 |
| `$47` | `jnot tb, d==8, rel` | `Ai_OpJnotTargetBDist8` | C1:12C5 | 21 |
| `$48` | `jnotslot b, d==8, rel` | `Ai_OpJnotSlotDist8` | C1:191A | 43 |
| `$4B` | `jnfind special, d<=2, rel` | `Ai_OpJnfindSpecialDistLe2` | C1:0ECF | 16 |
| `$4D` | `jnot tb, d<=2, rel` | `Ai_OpJnotTargetBDistLe2` | C1:12DA | 23 |
| `$50` | `jnfind special, d<=4, rel` | `Ai_OpJnfindSpecialDistLe4` | C1:0F18 | 16 |
| `$52` | `jnot tb, d<=4, rel` | `Ai_OpJnotTargetBDistLe4` | C1:12F1 | 23 |
| `$55` | `jnfind special, d<=8, rel` | `Ai_OpJnfindSpecialDistLe8` | C1:0F61 | 16 |
| `$57` | `jnot tb, d<=8, rel` | `Ai_OpJnotTargetBDistLe8` | C1:1308 | 23 |
| `$59` | `jnot ta, d<=30, rel` | `Ai_OpJnotTargetADistLe30` | C1:122E | 23 |
| `$5B` | `jnot tb, d<=30, rel` | `Ai_OpJnotTargetBDistLe30` | C1:125A | 23 |
| `$5C` | `jnot tb, d>=10, rel` | `Ai_OpJnotTargetBDistGe10` | C1:1271 | 21 |
| `$5E` | `setb party, d>=10` | `Ai_OpSetTargetBPartyDistGe10` | C1:1515 | 18 |
| `$63` | `jnfind party, vline, rel` | `Ai_OpJnfindPartyInColumn` | C1:06FD | 16 |
| `$64` | `op_64 rel` | `Ai_OpJnfindMonsterInColumn` | C1:078D | 16 |
| `$65` | `jnfind special, vline, rel` | `Ai_OpJnfindSpecialInColumn` | C1:081D | 16 |
| `$67` | `jnot tb, vline, d<=8, rel` | `Ai_OpJnotTargetBInColumnDistLe8` | C1:102B | 31 |
| `$69` | `jnot tb, vline, d<=4, rel` | `Ai_OpJnotTargetBInColumnDistLe4` | C1:104A | 31 |
| `$6B` | `jnot tb, vline, d<=30, rel` | `Ai_OpJnotTargetBInColumnDistLe30` | C1:1069 | 31 |
| `$6C` | `jnfind party, hline, rel` | `Ai_OpJnfindPartyInRow` | C1:0745 | 16 |
| `$6D` | `op_6D rel` | `Ai_OpJnfindMonsterInRow` | C1:07D5 | 16 |
| `$6E` | `jnfind special, hline, rel` | `Ai_OpJnfindSpecialInRow` | C1:0865 | 16 |
| `$70` | `jnot tb, hline, d<=8, rel` | `Ai_OpJnotTargetBInRowDistLe8` | C1:1088 | 31 |
| `$72` | `jnot tb, hline, d<=4, rel` | `Ai_OpJnotTargetBInRowDistLe4` | C1:10A7 | 31 |
| `$74` | `jnot tb, hline, d<=30, rel` | `Ai_OpJnotTargetBInRowDistLe30` | C1:10C6 | 31 |
| `$76` | `jnot tb, horiz, rel` | `Ai_OpJnotTargetBHorizontal` | C1:113D | 22 |
| `$78` | `jnot tb, horiz.b, rel` | `Ai_OpJnotTargetBHorizontalB` | C1:1153 | 22 |
| `$7A` | `jnot tb, horiz.c, rel` | `Ai_OpJnotTargetBHorizontalC` | C1:1169 | 22 |
| `$7C` | `jnot tb, horiz.d, rel` | `Ai_OpJnotTargetBHorizontalD` | C1:117F | 22 |
| `$A1` | `seta tb` | `Ai_OpSetTargetAFromB` | C1:14BC | 9 |
| `$A4` | `seta self` | `Ai_OpSetTargetASelf` | C1:14AB | 17 |
| `$A7` | `seta special, d==1` | `Ai_OpSetTargetASpecialDist1` | C1:142D | 18 |
| `$A8` | `seta party, d==2` | `Ai_OpSetTargetAPartyDist2` | C1:1331 | 18 |
| `$A9` | `seta monster, d==2` | `Ai_OpSetTargetAMonsterDist2` | C1:13C1 | 18 |
| `$AA` | `seta special, d==2` | `Ai_OpSetTargetASpecialDist2` | C1:143F | 18 |
| `$AB` | `seta party, d==4` | `Ai_OpSetTargetAPartyDist4` | C1:1343 | 18 |
| `$AC` | `seta monster, d==4` | `Ai_OpSetTargetAMonsterDist4` | C1:13D3 | 18 |
| `$AD` | `seta special, d==4` | `Ai_OpSetTargetASpecialDist4` | C1:1451 | 18 |
| `$AE` | `seta party, d==8` | `Ai_OpSetTargetAPartyDist8` | C1:1355 | 18 |
| `$AF` | `seta monster, d==8` | `Ai_OpSetTargetAMonsterDist8` | C1:13E5 | 18 |
| `$B0` | `seta special, d==8` | `Ai_OpSetTargetASpecialDist8` | C1:1463 | 18 |
| `$B3` | `seta special, d<=2` | `Ai_OpSetTargetASpecialDistLe2` | C1:1475 | 18 |
| `$B6` | `seta special, d<=4` | `Ai_OpSetTargetASpecialDistLe4` | C1:1487 | 18 |
| `$B9` | `seta special, d<=8` | `Ai_OpSetTargetASpecialDistLe8` | C1:1499 | 18 |
| `$C5` | `setb party, d==1` | `Ai_OpSetTargetBPartyDist1` | C1:14CD | 18 |
| `$C6` | `setb monster, d==1` | `Ai_OpSetTargetBMonsterDist1` | C1:155D | 18 |
| `$C7` | `setb special, d==1` | `Ai_OpSetTargetBSpecialDist1` | C1:15DB | 18 |
| `$C8` | `setb party, d==2` | `Ai_OpSetTargetBPartyDist2` | C1:14DF | 18 |
| `$C9` | `setb monster, d==2` | `Ai_OpSetTargetBMonsterDist2` | C1:156F | 18 |
| `$CA` | `setb special, d==2` | `Ai_OpSetTargetBSpecialDist2` | C1:15ED | 18 |
| `$CB` | `setb party, d==4` | `Ai_OpSetTargetBPartyDist4` | C1:14F1 | 18 |
| `$CC` | `setb monster, d==4` | `Ai_OpSetTargetBMonsterDist4` | C1:1581 | 18 |
| `$CD` | `setb special, d==4` | `Ai_OpSetTargetBSpecialDist4` | C1:15FF | 18 |
| `$CE` | `setb party, d==8` | `Ai_OpSetTargetBPartyDist8` | C1:1503 | 18 |
| `$CF` | `setb monster, d==8` | `Ai_OpSetTargetBMonsterDist8` | C1:1593 | 18 |
| `$D0` | `setb special, d==8` | `Ai_OpSetTargetBSpecialDist8` | C1:1611 | 18 |
| `$D1` | `setb party, d<=2` | `Ai_OpSetTargetBPartyDistLe2` | C1:1527 | 18 |
| `$D2` | `setb monster, d<=2` | `Ai_OpSetTargetBMonsterDistLe2` | C1:15A5 | 18 |
| `$D3` | `setb special, d<=2` | `Ai_OpSetTargetBSpecialDistLe2` | C1:1623 | 18 |
| `$D4` | `setb party, d<=4` | `Ai_OpSetTargetBPartyDistLe4` | C1:1539 | 18 |
| `$D5` | `setb monster, d<=4` | `Ai_OpSetTargetBMonsterDistLe4` | C1:15B7 | 18 |
| `$D6` | `jnfind_seta monster, d<20, rel` | `Ai_OpJnfindSetTargetAMonsterDistLt20` | C1:0D20 | 19 |
| `$D7` | `setb party, d<=8` | `Ai_OpSetTargetBPartyDistLe8` | C1:154B | 18 |
| `$DA` | `vor obj, b, b` | `Ai_OpVor` | C1:210E | 22 |
| `$DB` | `vand obj, b, b` | `Ai_OpVand` | C1:2124 | 22 |
| `$E7` | `act_c1 from_tb, b, b` | `Ai_OpMoveFromTargetB` | C1:1AC8 | 70 |
| `$EB` | `act_c0 b, b` | `Ai_OpPlaySound` | C1:1F66 | 50 |
| `$EC` | `act_03` | `Ai_OpAct03` | C1:1DAA | 10 |
| `$F0` | `seta b` | `Ai_OpSetTargetASlot` | C1:1FD1 | 13 |
| `$F1` | `setb b` | `Ai_OpSetTargetBSlot` | C1:1FDE | 13 |
| `$F6` | `op_F6 rel` | `Ai_OpJnoMonsterOrPartyFar` | C1:1CFF | 83 |
| `$F7` | `act_82 b, b` | `Ai_OpAct82` | C1:1F98 | 27 |
| `$F9` | `set_19b b` | `Ai_OpSetAttackLevel` | C1:19F1 | 13 |
| `$FA` | `act_02 b` | `Ai_OpAttackAtLevel` | C1:1D8E | 28 |
| `$FB` | `set_19b c0` | `Ai_OpSetAttackLevelC0` | C1:1657 | 9 |

- **Why they cannot run.** `Ai_Step` executes `jsr (Ai_OpcodeHandlers,x)` with the opcode byte at
  the script position; nothing else calls these handlers. AI scripts start at the type entries of
  the type table, at the type entry + 3 (`Ai_Restart`) and at the three entries of the reaction
  table (`Ai_CallReaction`); `docs/formats/ai-scripts.md` describes the entry points. Following
  every instruction from those starts through every branch and call reaches 26,985 of the 27,563
  script bytes (no start leads to the rest), and none of the instructions reached has one of
  these opcodes. A further 37 unused opcodes (`$7D-$9C` except `$80` and `$85`, `$A2`, `$A3`,
  `$C2`, `$C3`, `$D9`, `$DD`, `$DE`) share the handler of `end` with used ones, which is live.
- **To check it again.** The codec's own decoder lists the opcodes no script uses:

  ```
  python -c "import sys; sys.path[:0] = ['tools/formats', 'tools/formats/vm']; from vm import ai; a = ai.analyse(open('baserom.sfc', 'rb').read()); used = {i['op'] for g in ('primary', 'secondary') for i in a[g].values()}; print(' '.join('%02X' % o for o in range(256) if o not in used))"
  ```

  The decoded scripts are in `assets/vm/ai/scripts.ais` after the first build.
- **What they appear to be.** The opcode set is built in regular families: the same test or
  target choice for party members, monsters and "special" records (slots 0-11), each at the
  distance classes 1, 2, 4, 8 and "up to" 2, 4, 8, for both targets A and B, and the counter tests
  for each of c0-c3. The scripts use part of each family. Nothing in the code marks the unused
  members as removed features; they are the rest of a complete set.
- **Opcode `$EA` is live.** `Ai_OpCastSpellOnGroup` is used only by the script of monster type
  `$2D`, and that type appears in play in two ways, both through `act_81 $05,$2D`, which turns the
  acting monster into type `$2D`: the chest script (type `$EA`) does it for an armed chest whose
  trap kind (AI variable `$48`) is 7, and type `$4F`, which is placed on maps `$011`, `$02B`,
  `$0C3`, `$0F9` and `$0FA`, does it at random (1 in 13) when at most two monsters are left. A job
  that opens such a chest through the game's own chest event ran the handler.

### Helpers only those opcodes call

| Routine | Address | Bytes |
|---|---|---:|
| `Ai_IsValidSpecial` | C1:0598 | 13 |
| `Ai_FindPartyInColumn` | C1:06C5 | 56 |
| `Ai_FindPartyInRow` | C1:070D | 56 |
| `Ai_FindMonsterInColumn` | C1:0755 | 56 |
| `Ai_FindMonsterInRow` | C1:079D | 56 |
| `Ai_FindSpecialInColumn` | C1:07E5 | 56 |
| `Ai_FindSpecialInRow` | C1:082D | 56 |
| `Ai_FindPartyDist2` | C1:08BC | 55 |
| `Ai_FindPartyDist4` | C1:0903 | 55 |
| `Ai_FindPartyDist8` | C1:094A | 55 |
| `Ai_FindMonsterDist2` | C1:0B33 | 55 |
| `Ai_FindMonsterDist4` | C1:0B7A | 55 |
| `Ai_FindMonsterDist8` | C1:0BC1 | 55 |
| `Ai_FindMonsterDistLt20` | C1:0CE3 | 61 |
| `Ai_FindSpecialDist1` | C1:0D7A | 55 |
| `Ai_FindSpecialDist2` | C1:0DC1 | 55 |
| `Ai_FindSpecialDist4` | C1:0E08 | 55 |
| `Ai_FindSpecialDist8` | C1:0E4F | 55 |
| `Ai_FindSpecialDistLe2` | C1:0E96 | 57 |
| `Ai_FindSpecialDistLe4` | C1:0EDF | 57 |
| `Ai_FindSpecialDistLe8` | C1:0F28 | 57 |

- **Why they cannot run.** Every caller of each routine is one of the unused opcode handlers above
  (`python tools/show.py --refs <name>`). `Ai_IsValidSpecial` is called only by the `Special`
  finders.
- **Note.** `Ai_FindMonsterInColumn` and `Ai_FindMonsterInRow` contain an original slip (they
  start at the wrong record and step by `$200`); their headers describe it. It has no effect in
  play because the routines never run.

### Other AI interpreter code

| Routine | Address | Bytes |
|---|---|---:|
| `Unused_OldCopy_Ai_OpEnd` | C1:0085 | 12 |
| `Unused_OldCopy_Ai_AdvanceAndYield` | C1:0091 | 16 |
| `Unused_OldCopy_Ai_Advance1` | C1:00A1 | 10 |
| `Unused_OldCopy_Ai_Advance2` | C1:00AB | 16 |
| `Unused_OldCopy_Ai_Advance3` | C1:00BB | 16 |
| `Unused_OldCopy_Ai_Advance4` | C1:00CB | 16 |
| `Unused_OldCopy_Ai_GetCounter0` | C1:00DB | 14 |
| `Unused_OldCopy_Ai_GetCounter1` | C1:00E9 | 16 |
| `Ai_Advance3` | C1:013B | 16 |
| `Ai_SkipBranchAt3` | C1:0224 | 10 |
| `Ai_TakeBranchAt3` | C1:0296 | 10 |
| `Ai_IsActiveMonster` | C1:057E | 13 |
| `Unused_Ai_OpJnotSlotOrDist1` | C1:1945 | 43 |
| `Unused_Ai_OpJnotSlotOrDist2` | C1:1970 | 43 |
| `Unused_Ai_OpJnotSlotOrDist4` | C1:199B | 43 |
| `Unused_Ai_OpJnotSlotOrDist8` | C1:19C6 | 43 |
| `Unused_OldCopy_Ai_HighestSetBit` | C1:2729 | 24 |
| `Unused_OldCopy_Ai_Random` | C1:275A | 21 |
| `Unused_OldCopy2_Ai_HighestSetBit` | C1:276F | 24 |
| `Unused_OldCopy_Ai_CommitCallDepth` | C1:2787 | 24 |
| `Unused_OldCopy2_Ai_Random` | C1:279F | 21 |
| `Unused_OldCopy3_Ai_HighestSetBit` | C1:27B4 | 24 |

- **Why they cannot run.** No reference (above). The `Unused_Ai_OpJnotSlotOr*` handlers are in no
  entry of `Ai_OpcodeHandlers`.
- **What they appear to be.**
  - C1:0080-00FF is an older copy of C1:0100-017F, byte for byte except one `jsr` operand, and
    C1:2729-27CB holds copies of `Ai_HighestSetBit`, `Ai_Random` and part of
    `Ai_CommitCallDepth`: earlier versions of live routines left in place.
  - `Unused_Ai_OpJnotSlotOrDist1-8` have the shape of `Ai_OpJnotSlotDist1-8` with the distance
    test inverted, and no entry of the dispatch table points at them.
  - `Ai_Advance3`, `Ai_SkipBranchAt3`, `Ai_TakeBranchAt3` and `Ai_IsActiveMonster` are members
    of helper families (`Ai_Advance1-4`, `Ai_SkipBranchAt1-5` and `Ai_TakeBranchAt*`, the validity
    tests) that no handler calls.

### Event opcodes no script uses

| Opcode | Routine | Address | Bytes |
|---|---|---|---:|
| `$0B` | `Event_OpSaveMap` | C1:EAA3 | 10 |
| `$0C` | `Event_OpClearSavedMap` | C1:EAAD | 7 |
| `$0D` | `Event_OpWarpSavedMap` | C1:EAB4 | 13 |
| `$0B`, `$0C` | `Event_AdvanceYield` (their common tail) | C1:EAEB | 5 |
| `$33` | `Event_OpSetBackdrop` | C1:EFB8 | 25 |
| `$3A` | `Event_OpSetAnimStep` | C1:F04B | 36 |
| `$3B` | `Event_OpIfController` | C1:F06F | 87 |
| `$3C` | `Event_OpIfPlayerCount` | C1:F0C6 | 35 |
| `$3D` | `Event_OpStall3D` | C1:F0E9 | 1 |
| `$3E` | `Event_OpStall3E` | C1:F0EA | 1 |
| `$3F` | `Event_OpStall3F` | C1:F0EB | 1 |
| `$41` | `Event_OpDrawMapPiece` | C1:F10E | 50 |
| `$43` | `Event_OpCombineFlag` | C1:F16F | 79 |
| none | `Unused_Event_SkipFiveBytes` | C1:F1BE | 13 |
| `$44` | `Event_OpStall44` | C1:F1CB | 1 |
| `$45` | `Event_OpStall45` | C1:F1CC | 1 |
| `$46` | `Event_OpStall46` | C1:F1CD | 1 |
| `$47` | `Event_OpStall47` | C1:F1CE | 1 |
| `$48` | `Event_OpCombineFlags` | C1:F1CF | 34 |
| `$4F` | `Event_OpStall4F` | C1:F279 | 1 |

- **Why they cannot run.** The event interpreter reaches these handlers only through
  `Event_OpcodeHandlers` (C1:E922), indexed by the opcode byte. The event codec decodes every
  byte of both script blocks from the first script to the end of the last one, text and
  conditions included; none of these opcodes occurs. `Event_AdvanceYield` is reached only from
  `$0B` and `$0C`. `Unused_Event_SkipFiveBytes` has no reference; its last two instructions
  (`Event_StorePtrContinue`) are also the tail of `$43`, which is itself unused.
- **To check it again.** After the first build, `assets/event/c9/*.evs` and `assets/event/ca/*.evs`
  hold the decoded scripts. The source forms of these opcodes (`save_map`, `clear_saved_map`,
  `warp_saved_map`, `op_33`, `op_3A`, `if op_3B(...)`, `if player_count() == n`, `op_3D`-`op_3F`,
  `op_41`, `op_43`-`op_48`, `op_4F`; table in `tools/formats/event/opcodes.py`) occur in none of
  them. `docs/formats/event-script.md` gives the same list of unused opcodes, with `$4C` and `$4D`
  as well; those two share the handler of the byte tests `$49-$4E`, which scripts use, so it is
  live.
- **In the coverage.** Forced jobs ran the handlers of `$33`, `$3A`, `$3B`, `$3C`, `$41`, `$43`
  and `$48` through injected scripts, so 291 of their bytes show as executed. That proves the
  handlers work as described, not that the game reaches them.
- **What they appear to be.** `$0B`-`$0D` store, clear and use a saved door (`returnDoor`), a
  return-to-saved-map feature the scripts never use. `$3B` and `$3C` test the controller
  assignment and the number of players. The stall opcodes are a bare `rts` that does not step
  the script, so a script that used one would stop on it.

### Missile kinds 3 and 4

| Routine | Address | Bytes |
|---|---|---:|
| `Spell_SteerMissiles` | C1:894D | 276 |
| `Spell_SetupSpreadMissiles` | C1:8A61 | 197 |
| `Spell_RotateMissiles` | C1:8B26 | 92 |
| `Spell_OffsetTriplePiece` | C1:90B7 | 79 |

- **Why they cannot run.** A caster's missile kind is byte +1 of the spell's effect block in
  `Stats_Spells` (`Spell_SetupMissiles` stores it in all three missile slots; the slot's kind is
  `effectKind` of the caster). Other code stores only 0, or a copy of slot 0's kind, into a
  slot. Kind 4 selects `Spell_SetupSpreadMissiles` (`Spell_SetupMissiles`) and `Spell_RotateMissiles` and
  `Spell_SteerMissiles` (`Effect_AnimateMissiles`); `Spell_SteerMissilesStep` lies inside
  `Spell_SteerMissiles` and is reached only from it and `Spell_RotateMissiles`.
  `Spell_OffsetTriplePiece` is called only by `Spell_GetTripleSprite` after the three slots'
  kinds OR to exactly 3. In the 42 records, the kind bytes of all six effect blocks hold only
  `$00`, `$01`, `$02`, `$05`, `$06`, `$07`, `$0C`, `$0D` and `$0E`; with all three slots given
  the same kind, the OR is never 3.
- **To check it again.** The columns `b1_kind` to `b6_kind` of `assets/tables/spells.tsv`.
- **What they appear to be.** A missile style that no spell uses: a chain of three missiles that
  follow each other (kind 4) and a three-part sprite in front of the caster (kind 3).

### Lunar Magic's ninth effect

| Routine | Address | Bytes |
|---|---|---:|
| `Spell_LunarMagicHalveMaxMp` | C8:EFE6 | 10 |

- **Why it cannot run.** Its only reference is entry 8 of `Spell_LunarMagicEffects`.
  `Spell_LunarMagic` picks the entry with `Random_Below(8)`, which returns the high byte of
  8 x (a random byte) from the hardware multiplier: at most 8 x 255 / 256, so 0-7.
- **What it appears to be.** A ninth effect (halving the caster's maximum MP) left out of the draw.

### Mana Beast's buff spells

| Routine | Address | Bytes |
|---|---|---:|
| `ManaBeast_ChooseSpellByBuffs` (to `ManaBeast_ChooseAttackSpell`) | C2:93DD | 17 |
| `ManaBeast_CastDefenderOnSelf` | C2:9429 | 5 |
| `ManaBeast_CastLunarBoostOnSelf` | C2:942E | 5 |
| `ManaBeast_CastSpeedUpOnSelf` | C2:9433 | 5 |
| `ManaBeast_CastLucidBarrierOnSelf` | C2:9438 | 5 |

- **Why they cannot run.** `ManaBeast_ChooseSpellByBuffs` has no reference; the labels after it
  (`ManaBeast_ChooseAttackSpell`, `ManaBeast_CastSpellByIndex`) are entered from the live
  `ManaBeast_ChooseSpell`. The four cast routines are entries 1-4 of `ManaBeast_SpellRoutines`,
  read only by `ManaBeast_CastSpellByIndex`; the live paths give it index 0 (Wall on itself),
  5 or 6, and only the dead routine produces 1-4.
- **What they appear to be.** Another way of choosing the boss's spell (buff spells on itself
  while it has none), not connected.

### Tropicallo's blinker

| Routine | Address | Bytes |
|---|---|---:|
| `Tropicallo_SpawnBlink` | C2:4535 | 25 |
| `TropicalloBlink_Update` | C2:50BA | 8 |
| `TropicalloBlink_Start` | C2:50C8 | 38 |
| `TropicalloBlink_ShowFirst` | C2:50EE | 49 |
| `TropicalloBlink_ShowSecond` | C2:511F | 49 |

- **Why they cannot run.** `Tropicallo_SpawnBlink` has no reference. It alone spawns an object
  with the handler `TropicalloBlink_Update`, and the state table `TropicalloBlink_States` is read
  only by that handler.
- **What it appears to be.** A palette blinker for the Tropicallo fight (it fades palette row 15
  between two palettes chosen by the spawn parameter) that the boss's code never spawns.

### Set-up script opcodes no script uses

| Opcode | Routine | Address | Bytes |
|---|---|---|---:|
| `$02`, `$03` | `Setup_OpNop` | C2:222A | 1 |
| `$05`, `$06` | `Setup_OpNopAlt` | C2:223C | 1 |
| `$07` | `Setup_OpClearObjects` | C2:223D | 3 |
| `$07` (its only caller is `Setup_OpClearObjects`) | `SetupObj_ClearAll` | C2:0CEA | 104 |
| `$08` | `Setup_OpSound` | C2:2240 | 9 |
| `$14` | `Setup_OpSkipWord` | C2:226C | 9 |
| `$15` | `Setup_OpSkipWordAlt` | C2:2275 | 9 |
| `$14`, `$15` (reached only from the two above) | `Setup_DoNothing` | C2:272C | 1 |
| `$1A` | `Setup_OpUnpackVramHigh` | C2:23E7 | 9 |

- **Why they cannot run.** The set-up scripts are run by `Setup_RunScript`, which reaches its
  handlers only through `Setup_OpcodeHandlers` (C2:21DA; one reader, `Setup_Dispatch`), indexed
  by the opcode byte. Its three calls run the common script `Setup_Scripts` and the entries of the
  two 44-word tables `Setup_StartScripts` (C2:00EE) and `Setup_Phase2Scripts` (C2:0146), indexed
  by object type. Decoded with
  `tools/formats/vm/setup.py` (`assets/vm/setup/scripts.oss`), the scripts use only the opcodes
  `$01`, `$04`, `$11`-`$13`, `$16`-`$19` and `$1B`-`$1E`. Opcode `$00` shares its handler with
  `$01`, and `$09`-`$10` share theirs with `$11`, so those handlers are live.
- **To check it again.** The opcode names in `assets/vm/setup/scripts.oss`.
- **What they appear to be.** Script opcodes of the engine that the finished scripts do not need:
  two that do nothing, one that clears every object record, a sound command, two that skip a word
  and an unpack to the VRAM high bytes.

### Object sprite-script commands no script uses

| Command | Routine | Address | Bytes |
|---|---|---|---:|
| `$03` | `ObjAnim_ToggleVFlip` | C2:146E | 12 |
| `$05` | `ObjAnim_ClearHFlip` | C2:147A | 12 |
| `$09` | `ObjAnim_ClearVFlip` | C2:1486 | 12 |
| `$0B` | `ObjAnim_SetVFlip` | C2:149E | 12 |
| `$0F` | `ObjAnim_Nop` | C2:17E4 | 3 |
| `$13` | `ObjAnim_SetParam` | C2:17F0 | 18 |
| `$21` | `ObjAnim_SetLinkedAnimStep` | C2:18D6 | 48 |
| `$23` | `ObjAnim_SetLinkedSpeed` | C2:1906 | 45 |
| `$27` | `ObjAnim_ClearBgMap` | C2:19CE | 56 |

- **Why they cannot run.** `SetupObj_RunAnimCommand` is the only reader of
  `ObjAnim_CommandHandlers`; command n (odd) selects entry (n - 1) / 2. The commands come from the
  sprite scripts of the set-up objects behind `SetupAnim_ScriptTable` (DB:F9A8, 380 words, up to
  `SetupFrames_DB`). Decoded with `tools/formats/setup/sprite.py` (`assets/setup/scripts.txt`),
  every script uses only the commands `$01`, `$07`, `$0D`, `$11`, `$15`, `$17`, `$19`, `$1B`,
  `$1D`, `$1F`, `$25`, `$29`, `$2B`, `$2D`, `$2F`, `$31` and `$33`, and frames.
- **To check it again.** The command names in `assets/setup/scripts.txt`.
- **What they appear to be.** Flip, parameter and linked-object commands that no boss or object
  script uses.

### Action-script opcodes no script uses

| Opcode | Routine | Address | Bytes |
|---|---|---|---:|
| `$07` | `ActionOp_SetVFlip` | C2:3866 | 15 |
| `$08` | `ActionOp_ToggleHFlip` | C2:3875 | 12 |
| `$09` | `ActionOp_ToggleVFlip` | C2:3881 | 12 |
| `$0B` | `ActionOp_ClearVFlip` | C2:3899 | 12 |
| `$0C` | `ActionOp_SetAttackRecord` | C2:38A5 | 10 |
| `$0D` | `ActionOp_SetShadow` | C2:38AF | 10 |

- **Why they cannot run.** `ScriptedObj_DispatchOp` is the only reader of `ActionOp_Handlers`.
  Decoded with `tools/formats/setup/actions.py` (`assets/setup/actions.txt`, every action of the
  15 records, jumps followed), no action uses `vflip_on`, `hflip_toggle`, `vflip_toggle`,
  `vflip_off`, `attack_record` or `shadow`.
- **To check it again.** `assets/setup/actions.txt` ([formats/action-scripts.md](formats/action-scripts.md)).
- **What they appear to be.** The rest of the flip set and two record setters that the actions of
  the finished game do not use.

### Aegagropilon's swallow attack

| Routine | Address | Bytes |
|---|---|---:|
| `Aegagropilon_SwallowTarget` | C2:52B7 | 57 |
| `Aegagropilon_MarkHitOnTarget` | C2:52F0 | 57 |
| `Aegagropilon_ReleaseTarget` | C2:5329 | 43 |

- **Why they cannot run.** They are called only by actions `$14`-`$16` of
  `Aegagropilon_AttackList04`, and that list is chosen only when `BossObject::mode` (+`$7E`) is
  `$8000`: bit 15 set with low byte 0 (`Aegagropilon_IdleListMode0` and
  `Aegagropilon_AttackMode0`, whose branches are in the [dead branches](#dead-branches-inside-live-routines)).
  Every write of the word is known: the action pokes `$0001` (action `$09`), `$0000` (actions
  `$0F`, `$14`, `$18`) and `$8000` (action `$17`); `Aegagropilon_AttackMode1` ORs in `$8000`
  only while the low byte is 1; `Actor_LoadAttackRecord` stores a word of the weapon piece table
  there (`Actor::mode` shares the offset), and those words, sets 0-72 of `Pieces_Weapons`, are all
  below `$8000`. Object records 3-11 are cleared when the entity list is loaded. Actions `$17` and
  `$18` are in none of the object's 16 lists (C2:D8F2-D919).
- **What it appears to be.** A swallow-and-release attack (hold a character at the boss's
  position, then let it go) that the boss's lists never pick.

### Mana Beast's defeat event

| Routine | Address | Bytes |
|---|---|---:|
| `ManaBeast_TriggerDefeatEvent` | C2:977B | 36 |

- **Why it cannot run.** It is state `$14` of `ManaBeast_States`, which only `ManaBeast_Update`
  reads. The state writes in `bosses/mana_beast.s` store `$01`, `$05`-`$09`, `$0B`, `$0D`-`$12`
  or increment (1 -> 2 -> 3 -> 4, 9 -> 10, 11 -> 12, `$12` -> `$13`), and state `$13` sets `$10`.
  The generic routines that increment a set-up object's state are not in the table. Nothing sets
  `$14`.
- **What it appears to be.** A defeat event like `GreatViper_TriggerDefeatEvent`; the copy
  `LimeSlime_TriggerDefeatEventUnused` (below) is another.

### Wave-scrolled layers

| Routine | Address | Bytes |
|---|---|---:|
| `Layer_AutoScrollWave` | C0:DB48 | 86 |
| `Layer_SetWaveFromTable` | C2:A7AD | 40 |
| `Layer_SetWaveParams` | C2:A7D5 | 44 |

- **Why they cannot run.** A map's scroll preset is header byte 4 & `$1F`;
  `Map_ApplyScrollPreset`, called only from `Map_Load` after the header is read, turns its record
  in `Map_ScrollPresets` into the modes of `layerScrollState`, whose mode bytes (+2) only it, the
  routines it calls and the clear write. The 396 map headers select presets 0, 1, 3, 4, 6, 7, 8 and
  10-19. Wave scrolling needs a mode nibble of 8 (`Layer_SetScrollMode` `@mode8Wave`: presets 5 and
  9) or a non-zero byte-3 nibble (`Layer_SetWaveFromTable`: presets 20-31, the `$FF` fill); speed 8
  needs a speed nibble of 7 or 15, which no used preset has. So the mode bytes are only ever 0 or
  2, and `Layer_AutoScroll` never calls `Layer_AutoScrollWave`. The branches of `Layer_AutoScroll`,
  `Map_ApplyScrollPreset` and `Layer_SetScrollMode` that lead to them are in the
  [dead branches](#dead-branches-inside-live-routines).
- **To check it again.** `scroll_preset` in `assets/maps/maps/*.json` and
  `assets/maps/scroll_presets.json`.
- **What they appear to be.** A sine-wave layer scroll that the finished maps do not use.

### The second staff roll engine

| Routine | Address | Bytes |
|---|---|---:|
| `CreditsDup_Update` | C9:FD80 | 29 |
| `CreditsDup_LoadFont` | C9:FD9D | 63 |
| `CreditsDup_ClearScreen` | C9:FDDC | 59 |
| `CreditsDup_PrintLine` | C9:FE17 | 54 |
| `CreditsDup_CharColumn` | C9:FE4D | 21 |
| `CreditsDup_CharSkip` | C9:FE62 | 6 |
| `CreditsDup_CharEndBlock` | C9:FE68 | 12 |
| `CreditsDup_CharEndRow` | C9:FE74 | 6 |
| `CreditsDup_CharGlyph` | C9:FE7A | 49 |
| `CreditsDup_ScrollLine` | C9:FEAB | 34 |
| `CreditsDup_ScrollOut` | C9:FECD | 56 |
| `CreditsDup_Finish` | C9:FF05 | 28 |
| `CreditsDup_LoadTiles` | C9:FF21 | 95 |
| `CreditsDup_CopyBlock` | C9:FF80 | 55 |
| `CreditsDup_NextRow` | C9:FFB7 | 23 |
| `CreditsDup_ClearRow` | C9:FFCE | 13 |

- **Why they cannot run.** `CreditsDup_Update` has no reference; its step and character tables
  (`CreditsDup_StepHandlers`, `CreditsDup_CharHandlers`) are read only by `CreditsDup_Update`
  and `CreditsDup_PrintLine`, and the other routines are called only from these.
- **What it appears to be.** A copy of the staff roll engine of bank CC (`Credits_*`) that
  differs from it only in relocated addresses, left in bank C9.

### Far-call entries and stubs with no caller

| Routine | Address | Bytes |
|---|---|---:|
| `Stub_Combat_NoOpB` | C0:0042 | 3 |
| `Stub_Combat_NoOpC` | C0:0069 | 3 |
| `Combat_NoOpEntryB` | C0:382A | 3 |
| `Combat_NoOpEntryC` | C0:3830 | 3 |
| `Combat_NoOpEntryD` | C0:3833 | 3 |
| `Combat_NoOpEntryE` | C0:3836 | 3 |
| `Combat_NoOpEntryF` | C0:3839 | 3 |
| `Combat_NoOpEntryG` | C0:3851 | 3 |
| `Inventory_AdjustItemCountEntry` | C0:6406 | 3 |
| `Icons_ExpandTileEntry` | C0:640E | 3 |
| `Icons_ExpandTileFar` | C0:642E | 5 |
| `Icons_ExpandTile` | D0:CA10 | 94 |
| `RingMenu_DimPaletteEntry` | C0:641A | 3 |
| `RingMenu_RestorePaletteEntry` | C0:641D | 3 |
| `RingMenu_DimPaletteFar` | C0:6460 | 20 |
| `RingMenu_RestorePaletteFar` | C0:6474 | 13 |
| `Unused_Fx_DimRingMenuPalette` | C1:3312 | 13 |
| `Unused_Fx_RestoreRingMenuPalette` | C1:331F | 13 |
| `Fade_OutFastFar` | C0:8B05 | 4 |
| `Stub_Gfx_ExpandTilesForActor` | C1:8006 | 3 |
| `Stub_Actor_StartActionAnim` | C1:800C | 3 |
| `Actor_StartActionAnim` | C1:8052 | 29 |
| `Stub_Map_DrawScreenFarResetDP` | C1:8012 | 3 |
| `Map_DrawScreenFarResetDP` | C1:803D | 21 |
| `Map_DrawScreenFar` | C0:CB8C | 4 |
| `Hud_DrawNumbersFar` | C1:E335 | 4 |
| `Hud_LoadIconTilesFar` | C1:E6A4 | 4 |
| `Fx_StartStreaksThunk` | C1:4810 | 5 |

- **Why they cannot run.** The `*Entry` and `Stub_*` labels are entries of the jump tables that
  other banks call with `jsl`; no `jsl`, pointer or operand refers to these entries, except
  `RingMenu_DimPaletteEntry` and `RingMenu_RestorePaletteEntry`, called only by
  `Unused_Fx_DimRingMenuPalette` and `Unused_Fx_RestoreRingMenuPalette`, which nothing calls,
  and `Combat_NoOpEntryB` and `Combat_NoOpEntryG`, reached only from the two unused
  `Stub_Combat_NoOp*` entries. The routines
  they lead to (`Icons_ExpandTileFar` and `Icons_ExpandTile`, `RingMenu_DimPaletteFar` and
  `RingMenu_RestorePaletteFar`, `Actor_StartActionAnim`, `Map_DrawScreenFarResetDP` and
  `Map_DrawScreenFar`) have no other caller. `Fade_OutFastFar`, `Hud_DrawNumbersFar`,
  `Hud_LoadIconTilesFar` and `Fx_StartStreaksThunk` are far or near wrappers of live routines
  that every caller bypasses.
- **What they appear to be.** Parts of the cross-bank call interface that the finished game did
  not use.

### Fx engine helpers

| Routine | Address | Bytes |
|---|---|---:|
| `Fx_FreeDmaQueue` | C1:284B | 33 |
| `Unused_Fx_FindFreeDmaGroup` | C1:286C | 42 |
| `Fx_FreeSprites` | C1:3E7B | 33 |
| `Fx_FreePalettePool` | C1:4190 | 21 |
| `Fx_FreeRegisterWrite` | C1:44F7 | 29 |
| `Fx_RotateColoursBackward` | C1:42E6 | 88 |
| `Fx_GetPaletteSlotIndex` | C1:4398 | 30 |
| `Fx_WriteRegisterTable` | C1:445D | 68 |
| `Fx_BitMask` | C1:4708 | 24 |
| `Fx_SignExtendByte` | C1:47EC | 21 |
| `Unused_Fx_CopyBytesLong` | C1:479D | 79 |

- **Why they cannot run.** No reference.
- **What they appear to be.** The release half of the Fx engine's allocators (free lists of DMA
  descriptors, sprites, palettes and register writes) and small utilities that nothing calls.
  `Unused_Fx_FindFreeDmaGroup` has a loop that never advances; its header describes it.

### Set-up object helpers and maths

| Routine | Address | Bytes |
|---|---|---:|
| `SetupObj_GetSlotDamageLevelHalved` | C2:0989 | 43 |
| `SetupObj_ClassifySlotStatus` | C2:09D6 | 79 |
| `SetupObj_TestSlotAttackLevel` | C2:0A25 | 26 |
| `Unused_SetupObj_ReturnMinusOne` | C2:0A3F | 4 |
| `Unused_SetupObj_ReturnMinusOneB` | C2:0A43 | 4 |
| `SetupObj_StepSubpixel` | C2:0A9A | 99 |
| `SetupObj_FindStunnedCharacter` | C2:328D | 47 |
| `ScriptedObj_CallHitRoutine` | C2:3622 | 11 |
| `Setup_SendSoundCommand` | C2:30FD | 13 |
| `Math_MultiplySigned8` | C2:2B68 | 44 |
| `Math_MultiplySigned8Ppu` | C2:2C0A | 37 |
| `Math_MultiplySigned16Ppu` | C2:2C2F | 98 |
| `Math_Divide8` | C2:2C91 | 46 |
| `Math_DivideSigned8` | C2:2D2E | 59 |

- **Why they cannot run.** No reference, except `Math_Divide8`, whose only caller is
  `Math_DivideSigned8`.
- **What they appear to be.** Utilities of the set-up object engine of bank C2 (slot tests,
  movement, signed multiply and divide on the CPU and on the PPU multiplier) that no set-up
  script or boss routine calls. `Math_MultiplySigned8` and `Math_MultiplySigned16Ppu` give wrong
  results for some inputs; their headers say which.

### Other leftovers

| Routine | Address | Bytes |
|---|---|---:|
| `Fade_In` | C0:8B23 | 13 |
| `Screen_StartMosaic` | C0:8B3D | 15 |
| `Screen_StartFlash` | C0:8B4C | 17 |
| `RingMenu_WaitYReleased` | C0:6922 | 11 |
| `Unused_Map_TestStepBothAxes` | C1:BC2C | 11 |
| `Unused_Hud_ClearForAiAllies` | C1:E2BC | 41 |
| `Unused_Spell_RunEffectOverMenu` | C1:CAE7 | 43 |
| `Unused_Sound_RebaseSrcPtr` | C3:05DF | 20 |
| `Unused_BitingLizard_IdleListByDir` | C2:60AD | 10 |
| `LimeSlime_DeathBurstUnused` | C2:8829 | 54 |
| `LimeSlime_TriggerDefeatEventUnused` | C2:885F | 36 |
| `Dragon_ReturnUnused` | C2:8CF9 | 1 |

- **Why they cannot run.** No reference (`RingMenu_WaitYReleased` refers only to itself, its
  loop branch).
- **What they appear to be.** Screen effects with no caller (`Fade_In`, `Screen_StartMosaic`,
  `Screen_StartFlash`), versions of live routines (`LimeSlime_DeathBurstUnused` is like
  `ManaBeast_DeathBurst`, `LimeSlime_TriggerDefeatEventUnused` a copy of
  `ManaBeast_TriggerDefeatEvent`), a lone `rts` (`Dragon_ReturnUnused`) and helpers whose callers
  are gone. `Unused_Hud_ClearForAiAllies` never stores its loop index; its header describes it.

### Routines only dead branches call

| Routine | Address | Bytes |
|---|---|---:|
| `Fx_FindFreeSpriteGroup` | C1:3FD0 | 95 |
| `Fx_RunDmaQueueNow` | C1:2A5C | 36 |
| `Entity_InitMonsterFar` | C0:E034 | 4 |

- **Why they cannot run.** Each has one caller, and the caller is a dead branch of the next
  section: `Fx_FindFreeSpriteGroup` is called only at C1:4060, in the sprite-group path of
  `Fx_AllocSprite` (`fxSingleSprites` is never 0), `Fx_RunDmaQueueNow` only from `@runNow` of
  `Fx_KickDmaQueue` (`fxDmaImmediate` is never set), and `Entity_InitMonsterFar` only at C1:D9DD,
  in the clone action of `Ai_RunAndApplyAction` (no AI action is ever 5).
- **What they appear to be.** The group allocator of the Fx sprite pool, a way to run the DMA
  queue outside the NMI and the far entry of the monster set-up for a cloned monster; the game
  uses none of them.

## Dead branches inside live routines

Live routines hold code that only a value the data never holds can reach, and a few hold bytes
after their last return or jump that nothing reaches at all. These bytes are not in
the table above; they are 1,461 in all.

| Routine | Dead part | Bytes | Reached only when |
|---|---|---:|---|
| `Actor_DecodeWeaponPieces` | C0:FA87-FB81 (`@mergeMissiles` to before `@return`) | 251 | `effectKind` = 4 |
| `Spell_GetTripleSprite` | C1:902A-90B6 (`@threeMissiles` to the end) | 141 | the three slot kinds OR to 3 |
| `TileAnim2_StepRecord` | C1:C04B-C087 (`@modes2And3`), C1:C09D-C09E (mode 5), C1:C0C9-C124 (`@modesFrom10` to before `@modesFrom12`), C1:C136-C161 (`@modesFrom13` to before `@shiftLoop`) | 199 | a tile animation record has mode 2, 3, 5, 10, 11, 13, 14 or 15 |
| `Field_NmiUploadHudAndTiles` | C0:C378-C399 (word modes 2 and 3 in `@uploadRecord`), C0:C3ED-C42B (`@fourWords`) | 97 | the same |
| `Fx_CommitRegisterShadows` | C1:4600-463B (the persistent list), C1:4670-468B (a high-byte target in the frame list) | 88 | a node on the persistent list, or a queued register with a high-byte target |
| `Fx_WriteQueuedRegisters` | C1:4565-4597 (the persistent list), C1:45B8-45C0 (INIDISP), C1:45C9-45D0 (a high-byte target) | 68 | the same, or register 0 (INIDISP) queued |
| `Fx_NewRegisterWrite` | C1:44E0-44E5 (the shadow of a register with a high-byte target) | 6 | a register with a high-byte target |
| `Fx_SubmitDmaDescriptor` | C1:29D2-2A17 (`@programHdma`) | 70 | a descriptor of kind HDMA (5) |
| `Fx_ReleaseDmaDescriptor` | C1:293E-2959 (`@uncountGroup`), C1:2961-298F (the HDMA release) | 75 | a group of 1-`$20`, or kind HDMA |
| `Fx_ExecuteDmaQueue` | C1:2AED-2AFD (`@setWramAddress`) | 17 | a descriptor of kind WRAM (3) |
| `Fx_RetireDmaQueue` | C1:2BA7-2BB2 (the `Fx_Free` of the source) | 12 | a descriptor with `FX_DMA_FREE_SOURCE` (`$08`) |
| `Fx_AllocDmaDescriptor` | C1:28E4-28F3 (`@countInGroup`) | 16 | a group of 1-`$20` |
| `Fx_AllocSprite` | C1:405E-4089 (`@allocGroup`) | 44 | `fxSingleSprites` = 0 |
| `Fx_FreeSprite` | C1:40FD-4112 (`@freeGroup`) | 22 | `fxSingleSprites` = 0 |
| `Fx_KickDmaQueue` | C1:2A3F-2A41 (`@runNow`) | 3 | `fxDmaImmediate` (7E:8210) non-zero |
| `Aegagropilon_IdleListMode0` | C2:51AD-51B0 (the choice of `Aegagropilon_AttackList04`) | 4 | the boss's mode is `$8000` |
| `Aegagropilon_AttackMode0` | C2:51E7-51FE (the same) | 24 | the same |
| `Layer_AutoScroll` | C0:DB2B-DB2F, C0:DB39-DB3B (the calls of `Layer_AutoScrollWave`) | 8 | a map selects a wave scroll preset |
| `Map_ApplyScrollPreset` | C2:A71E-A722, C2:A749-A74D (the calls of `Layer_SetWaveFromTable`) | 10 | the same |
| `Layer_SetScrollMode` | C2:A794-A795 (speed 8), C2:A79A-A7AC (`@mode8Wave`) | 21 | a speed nibble of 7 or 15, or a mode nibble of 8 |
| `AnimScript_ExecCmd1Byte` | C1:D66D-D671 (`$8C`), C1:D681 (`$8E`) | 6 | an animation script holds the command |
| `AnimScript_ExecCmd2Byte` | C1:D701-D703 and C1:D8F2 (`$E0`-`$EF`), C1:D78D-D7A1 (`$B6`, `$B7`), C1:D7A6 (`$B8`), C1:D7DE (`$BD`-`$BF`), C1:D840-D877 (`$D0`) | 83 | the same |
| `AnimScript_Cmd4Byte` | C1:D502 (`$FA`; `$FB`-`$FE` in effect scripts) | 1 | the same |
| `AttackAnim_GetTargetRange` | C1:E520-E522, C1:E5A5-E611 (`@monsterNearest` to the end of its search) | 112 | a monster attacker enters with carry clear |
| `Ai_RunAndApplyAction` | C1:D9C4-D9E2 (`@spawnClone`, action 5), C1:DAC2-DADC (action `$C0`) | 58 | an AI action of 5 or `$C0` |
| 17 routines (below) | the bytes after their last return or jump | 25 | never: nothing refers to them |

The first two belong to [Missile kinds 3 and 4](#missile-kinds-3-and-4), the two Aegagropilon
rows to [its swallow attack](#aegagropilons-swallow-attack) and the three layer-scroll rows to
[wave-scrolled layers](#wave-scrolled-layers). The evidence for the others, by group:

- **Tile animation modes no record uses (296 bytes).** The generated tile animations of a map
  come from `TileAnim2_FramePtrs` (C8:0600): 65 ascending words, so set n (`mapHeaderArg` & `$3F`)
  has the record words from entry n to entry n + 1. They are the 31 words at C8:0682-06BF; only
  sets 0, 1, 2, 5, 14, 15, 22, 23, 26 and 27 have records, the other 54 are empty. A record's mode is bits 12-15 of its word, and the only store of the
  mode into the records in RAM is `TileAnim2_BuildFrames`' word store (C1:B1E5-B1ED). The 31
  words hold modes 1, 4, 6, 7, 9 and 12 (1, 22, 1, 2, 2 and 3 records); no word has mode 0, 2, 3,
  5, 8, 10, 11, 13, 14 or 15. `TileAnim2_StepRecord` and the NMI upload handle only the first
  `tileAnim2Count` records, so their cases for those modes never run.
  - Only maps `$1F0-$1FF` select an empty set. They have no header record in the map data:
    their words in `Map_ObjectPointers` (C8:73E0-73FF) all hold `$E068`, where the map object
    data ends, so `Map_LoadHeader` reads their header from the `$FF` filler bytes at C8:E068-E0AF.
    Byte 0 = `$FF` has bit 6 set and selects set `$3F` = 63, which is empty (every other map
    with bit 6 selects a set that has records). That makes
    `TileAnim2_Setup` store a count of 0 and then run its build loop 65,536 times (the
    `dec / bne` wraps), over words past the table. `tileAnim2Count` stays 0, so the per-frame and
    NMI code still sees no record, but the build code does see arbitrary modes there: a door job
    into map `$1F0` executed the build cases of modes 2, 3, 5, 10 and 15, and a job that held the
    mode bytes of the record slots those of 13 and 14. The build cases
    (`TileAnim2_BuildWideFrames` modes 13 and 14, `TileAnim2_MirrorWide`,
    `TileAnim2_WideShiftColumnsUp`) are therefore live and are not on this page. No door trigger
    or event warp leads to maps `$1F0-$1FF`, and in the original the loop ends in a crash
    ([original-bugs.md](original-bugs.md#tileanim2_setup-runs-its-build-loop-65536-times-for-an-empty-set-c1b1c8)).
- **Fx register writes: the persistent list and high bytes (162 bytes).** `fxRegPersistentList`
  is written only by `Fx_InitRegisterWrites` (`stz`); `Fx_SubmitRegisterWrite` appends only to
  `fxRegFrameList`, so both loops over the persistent list end at once. The register numbers come
  only from the callers of `Fx_NewRegisterWriteFar`, in `fx/palette_layer.s` and
  `fx/lucent_beam.s`: CGWSEL (`$30`), CGADSUB (`$31`) and COLDATA (`$32`).
  `Fx_WriteRegisterTable`, which could queue others, has no reference (above). The entries of
  `Fx_RegisterHighTargets` (DC:FC8E) for `$30`, `$31` and `$32` are 0, so the high-byte paths
  never run, and register 0 (INIDISP) is never queued.
- **Fx DMA kinds HDMA, WRAM and free source (146 bytes).** `FxDma::kind` is set only by
  `Fx_AllocDmaDescriptor` from its argument, cleared by the release and ORed with `$80` (queued) by
  the submit. The six calls pass 2 (CGRAM: `Fx_Nmi`, `Fx_BeginSpellEffect`, `Fx_UploadPalette`,
  `Fx_ReadPaletteFromCgram`), 1 (VRAM: `Fx_QueueVramBlocks`) or 4 (OAM: `Fx_QueueOamUpload`); never
  3, 5 or a value with bit 3.
- **Fx DMA group counting (44 bytes).** The group is the high byte of A at the call of
  `Fx_AllocDmaDescriptor`; no table holds it, so it was followed through the code of each call.
  Four calls load the kind with a 16-bit `lda #`, so the group is 0; `Fx_QueueOamUpload` loads
  `$FF`. `Fx_Nmi` loads its kind with an 8-bit `lda #2` (C1:2FBC) right after
  `Fx_QueueOamUpload`, so the high byte is what the code before it left in A: the high byte of a
  work RAM address in the Fx variables and heap (7E:8400 on), `$84` or above; never 1-`$20`.
- **Fx sprite groups (66 bytes, and `Fx_FindFreeSpriteGroup`).** `fxSingleSprites` (7E:8420) is
  written only by `Fx_InitSprites` (C1:3DAF, bit 0 of A). Its two callers pass `$0F01`
  (`magic/spell.s`) and `$0F03` (`fx/util.s`), so it is always 1.
- **Fx immediate DMA (3 bytes, and `Fx_RunDmaQueueNow`).** `fxDmaImmediate` (7E:8210) has two
  reads and no write. `Fx_InitHeap` clears 7E:8200 onwards before either init path uses the
  queue, so it is always 0.
- **Animation-script commands no script uses (90 bytes).** `AnimScript_ExecCmd1Byte`,
  `AnimScript_ExecCmd2Byte` and `AnimScript_Cmd4Byte` take their command byte from the animation
  and effect scripts of bank D1, or from `Setup_RunAnimCommand`, which is called with `$8A00`,
  `$8B00` and the script value `$BCEF` (command `$BC`) only. Decoded in both dialects with
  `tools/formats/anim/bank.py`, the scripts leave no gap undecoded but fill, and no command
  `$8C`, `$8E`, `$B6`-`$B8`, `$BD`-`$BF`, `$D0` or `$E0`-`$EF` occurs; nor does `$FA`, or `$FB`-`$FE`
  in the effect scripts, which reach the same return.
- **Target range for a monster attacker (112 bytes).** `AttackAnim_GetTargetRange` searches the
  nearest target when it is entered with carry clear, and takes the monster path when X (the
  attacker) is `$600` or more. Carry is clear only from `Actor_StartSwing` (`clc`) and from
  `Actor_StartAttack` with `useAiTarget` = 0. `Actor_StartSwing` is reached from
  `Character_StartSwing`, with X = (`controllerCharMask` & 6) << 8, and from
  `Ai_RunAndApplyAction` behind `cpx #$600 / bcs`; `Actor_StartAttack` with `useAiTarget` = 0 only
  from `Character_ReleaseCharge`, with the same X. Every writer of `controllerCharMask` stores 0,
  1, 2, 4, `$81` or an OR with `$80`, so X is below `$600`. `Actor_StartAttackFar`, the entry a
  monster takes, sets `useAiTarget` to `$FF`.
- **AI actions 5 and `$C0` (58 bytes, and `Entity_InitMonsterFar`).** `aiAction` (+`$140`) is
  written with constants only: 0, 1, 2, 3, 4, 6, 7, `$40`, `$43`, `$44`, `$81`, `$82`, `$C1`, and
  `$C0` by `Ai_OpPlaySound` (opcode `$EB`), which no AI script uses (above). Nothing stores 5.
- **Bytes after a routine's last return or jump (25 bytes).** In each of these routines the
  bytes follow an `rts`, `rtl`, `jmp` or `bra`, and nothing branches, jumps or points to them:

  | Routine | Bytes | What they are |
  |---|---|---|
  | `Stub_Boot_ReloadProgram` | C0:0078 | an `rtl` after the `jmp` |
  | `Combat_SendStatusReaction`, `Ai_HighestSetBit`, `Field_ApplyItemResult`, `Setup_OpClearBgMap`, `Mantis_ChooseAttackMetal`, `Minotaur_ChooseAttack`, `SpringBeak_ChooseAttackAxe`, `Vampire_ChooseAttack`, `MechRider_ChooseAttackThird` | C0:3F27, C1:2728, C1:DC37, C2:2389, C2:3E26, C2:4411, C2:67AC, C2:6BAC, C2:7271 | a second `rts` after the last one |
  | `Ai_OpVset` | C1:214C | an `rts` after a `jmp` |
  | `Effect_UpdateMotion` | C1:8380 | an `rtl` after a `bra` |
  | `Stats_StoreWeaponExp`, `Stats_Recalculate`, `Stats_ClampAttributes` | C0:4459-445A, C0:457A-457B, C0:4BF7-4BF8 | a `rep #$10` after the `rts`/`rtl`, which would fall into the next routine |
  | `Projectile_RegisterHit` | C2:9FF8-9FFD | a copy of the routine's last three instructions (`sta struckMask,y` / `rep #$20` / `rts`) after its `rts` |
  | `Sound_Init` | C3:0003 | a `nop` between the two jump vectors at the start of bank C3 |

  All but the last are instructions left over in the source (the `rts` or `rtl` that ended a
  routine before a jump was put in front of it, a stray mode switch, a repeated tail). The last is
  a filler byte that the database lists as an instruction; it is counted here because it is in the
  code ranges.

Other branches of live routines that depend on a value the data never holds may exist; these
were found while looking for the reason a branch did not run in any job. No full search was made.

## Runs only with hardware or state outside normal play

These routines are live: a player can reach them with the right hardware, or they test RAM that
the game itself never sets. They count among the bytes that can run.

| Routine | Address | Bytes | Needs |
|---|---|---:|---|
| `Joypad_ReadMultitapPort2` | CF:FF2A | 118 | a multitap in controller port 2 |
| `Debug_ShowLeaderPosition` | D0:DE29 | 89 | event flag `$F5` (7E:CFF5) non-zero |
| `Field_FlashMarkerTiles` | C2:CFB8 | 29 | the button combination below |

- **`Joypad_ReadMultitapPort2`.** `Joypad_ReadMultitap` calls it when `Joypad_DetectMultitap`
  has found a multitap on port 2. It reads five pads. It is ordinary code for that hardware: a
  job with a multitap in port 2 (`port2_multitap`, below) ran it, and it is identical on the
  moved ROMs ([relocation.md](relocation.md#jobs-run-on-both-roms)).
- **Event flag `$F5`.** `RingMenu_Run` calls `Debug_ShowLeaderPosition` (`jsl` at C0:65B0). It
  returns at once unless the byte 7E:CFF5 (event flag `$F5`) is non-zero. With it set, it
  shows the leader's map coordinates (bits 4-11 of `xPos` and `yPos`) as four hexadecimal digits
  in one sprite. No event script sets, increments or decrements flag `$F5`, and no code writes
  7E:CFF5; only a RAM change (or a save made with it set) turns it on. A forced job with the
  byte poked ran it.
- **The marker-tile combination (`debugComboCount`, 7E:002B).** `Field_HandleMenuButtons`
  counts up `debugComboCount` each time R is pressed while A, L and R are held, as long as event
  flag `$00` is non-zero and no event runs. When the count reaches `$27` (39) on a map whose
  header byte 7 is `$FF` (`mapEntityMode` bit 7, set by `Map_LoadNpcPalettes`; many map headers
  have it), `Field_UpdateMapChange` waits for R held alone and then calls
  `Field_FlashMarkerTiles`, which shows `Field_FlashTileGraphics` in two VRAM tiles for 64
  frames; on other maps the count is cleared. So it is a hidden button combination that normal
  play can reach, not RAM-only state. A forced job with the count poked to `$27` ran it.

## Runs from RAM

These routines are copied to RAM and run there. The coverage log of the ROM records only
execution from ROM, so their ROM bytes show as never executed although the code runs.

| Routine | Address | Bytes | Where it runs |
|---|---|---:|---|
| `WorldMap_RowUnpacker` | C0:9A60 | 49 | copied to RAM `$0B00` by `WorldMap_InstallUnpacker`; `WorldMap_UnpackRowAt` patches its two `lda` operands |
| `Lz_CopyLoopTemplate` | C1:4C06 | 42 | copied into its stack frame by `Lz_Decompress` (`mvn`), which patches the bank operands and the `bne` displacement |

A port should treat both as live code (or as the routine they are copied into). They count among
the bytes that can run.

## Not decided

- **Data-dependent dead code is not searched for in full.** The groups "a value the data never
  holds" rest on the tables named in each entry. Other routines may be unreachable for the same
  kind of reason and are counted among the bytes that can run.
- **The static reading.** "No reference" relies on the database knowing every address the code
  forms. An address built by arithmetic, or kept in a table the database has not typed, would
  not show. The word search and the coverage above make that unlikely for these routines, but
  they do not prove it.
- **Branches that no job ran and that may be dead, not added.**
  - `Object_DrawPiecesAt`, the `drawJitter` flash (C0:E616-E63E, 41 bytes): the only stores to
    `Actor::drawJitter` (+`$0D`) are the two in the branch itself, but no code was found that
    clears the records of characters 0-2, and indirect stores through the record were not ruled
    out, so a non-zero value there is not excluded.
  - `Object_DrawShadow`, shadow sizes 2 and 3 (C0:E7B0-E7B1, C0:E7E9-E806 for size 3): the size
    comes from bits 4-5 of a frame entry's delay byte (`Actor_UpdateAnimation`), and the actor
    scripts hold such entries (101 with size 2, 88 with size 3), so the data does not rule them
    out; why no job drew those shadows was not traced.
  - `Hexas_ChooseAttack` with mode bit 15 and mode 4: executed only with the mode forced; the
    writers of the boss's mode were not read.
  - `Treasure_GiveDrop` C8:E1D5-E1D8 (drop kind 0, the second drop): the six records of kind 0
    (types `$05`, `$20`, `$2C`, `$2E`, `$3F`, `$4F`) have chance 0 and types `$54`-`$7F` have `$FF`
    records, so no record of types `$00`-`$7F` selects it; a `deathInfo` value of `$80` or more
    was not ruled out.
  - `Hud_DrawFrames` without character 0: executed only with a forced script; no `party_remove`
    in the event scripts removes character 0 (operands `$01` and `$02` only), but other writers of
    slot 0's state were not ruled out.
