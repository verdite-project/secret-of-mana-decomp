# Hand-off: pool (constant pool tables, pointer tables, type labels, setup --mod growth)

Agent pool, worktree `E:\code\som-pool`, branch `data/constpool` (from main 1bea991). Not
pushed. No emulator, no outside sources.

## Result

| Task | State | Numbers |
|---|---|---|
| 1. `ScriptedObj_ConstPool` tables | done | 133 tables labelled (89 list tables, 36 word, 8 byte, 1 routine table) + 6 unread runs; `ScriptedObj_ConstPool+N` operands 174 -> 1 |
| 2. word tables that are pointers | done | `GreatViper_HitLists` typed `ptr16 bank=C2`; projectile handler table `DC:E683` (31 routine words) and 3 Dark Lich list words now pointer fields; 6 `setupCallVector` table immediates made symbolic; scan found no other candidate |
| 3. type-number labels | partly | 7 of 134 named (127 keep their number) |
| 4. `--mod` list growth | done (local codec change) | grow +1 and shrink -1 of a Mantis list build; pool and record table follow |

## 1. Constant pool

`tools/formats/setup/pooltables.py`: `(offset, name, kind, reader)` per table; a table runs from
where its reader reads to the next table. Every reader was read with `python tools/show.py
<routine>` (72 routines, plus the 6 move routines that pass a direction table in
`setupCallVector`): name = owner (the routine's object) + what the routine does with the entry +
what it indexes by (`ByDirection` targetDir, `ByMode`, `ParamN` spawnParam N, `ByKind`, plain
plural for a random pick). The reader of each table is in the file and in the pool text comments.

`actions.py` `section_pool` writes the pool table by table (text `boss_pool_v3.txt`, new name
because the labels changed); `lists` words are written as list labels (pointer fields bank C2),
the `code` table as `NAME@XXXX` (pointer fields bank C2), the rest as words/bytes. List words in
the pool are now also list starts for labelling (`pool_list_targets`). `codeclabels.py`
publishes the table names (kind `table`). Remaining `ScriptedObj_ConstPool,x`: the table at
offset 0 (`Mantis_ChooseIdleList`) shares the range label's address, so it cannot carry an
interior label.

Found on the way:
- `Unused_DarkLich_List01-03` (C2:E866, E86C, E870) are read: they are entries of the pool tables
  `DarkLich_IdleListsMode1` / `DarkLich_IdleListsMode1Bit15` (DC:E479 / E481, mixed with zeros,
  which the old run detection missed). Renamed `DarkLich_IdleList15/16/17` (`listnames.py`;
  `LIST_RENAMES` translates an old text). Unused lists: 39 -> 36.
- The gaps between the list tables at DC:E048, E2F3, E440, E545, E5DB, E663 are direction tables
  for `SetupObj_AccelerateInDirection`, passed as `lda #$DC00 / sta setupCallVector+1 / lda #lo /
  sta setupCallVector` (HomingShot_Home, Gigas_ChaseTarget, VampireShot_Home, MechRiderShot_Home,
  Dragon_MoveAccelerating, TropicalloShot_Chase). These raw immediates were not relocatable;
  operand lines now write `#.bankbyte(T) << 8` / `#.loword(T)`.
- No reader: DC:E2A8 (`$60`), E313 (`$60`), E460 (`$60`), E565-E566 (`$18 $60`), E60B-E62A (a
  +-1 direction table like the others, no reference found), E7F7-E7FF (`$FF`s, `$00`).
- Tables read but not attributed: none.

Verification: setup `verify` MATCH; the source prints e.g. `lda f:Kilroy_AttackLists1,x`,
`lda f:MechRider_FirstAttackLists+2`. `--shift rotate` OK (C2 code and lists move; the pool's file
`DC:0000-F927` is `fixed`, so the pool itself never moves and the `setupCallVector` operands are
for readability and future layouts). `--mod` with Mantis_IdleList01 +1 byte and IdleList05 -1
(same range size): MOD BUILD OK; the 6 words of `Mantis_IdleListsByDirection` that point at the
moved lists changed by +1 and match the new list addresses.

## 2. Pointer tables

- `GreatViper_HitLists` C2:76DB: `ptr16 bank=C2` (prints `GreatViper_HitList`,
  `GreatViper_HitListDir1..3`); header corrected to bank C2.
- Scan (scripts in `build/pool/work/`, untracked): every `words` table of a `data.txt` whose
  non-zero entries all equal label addresses (banks C0, C1, C2, DC and its own), and every run of
  2+ words in untyped bank C2 bytes (outside code, codecs, pointer tables) whose values are C2
  labels. Hits D0:4D7E, D9:FD12, C2:9B80, C2:4DAB, C2:9B8F: small constants or tile words that
  equal low label addresses by chance (checked from their readers); nothing typed.

## 3. Type-number labels

`tables/names.py` `EVIDENCE_TYPE_NAMES` (merged into `type_label_names`, used by the anim labels
and `gfx/mkranges.py`; `ranges.txt` and `db/assets/gfx.txt` regenerated):

| Type | Name | Evidence | Labels |
|---|---|---|---|
| `$99` | `ShopkeeperDoublePrice` | `Shop_AdjustPrice` C0:7CD4 doubles the buying price when `shopkeeperType` (typeId of the actor the shop opened on) is `$99`; its map entities reach `shop_buy`/`shop_sell` in 9 entity records | `AnimTable_`, `Gfx_ObjTiles_` |
| `$CF` | `Shopkeeper` | map entities of type `$CF` reach `shop_buy`/`shop_sell` in 10 entity records | `AnimTable_`, `Gfx_ObjTiles_` |
| `$EA` | `MagicLock` | `Spell_ApplyToTarget` C8:E774 `cmp #$EA` (hit even when dead), `Spell_Analyzer` C8:EC00 opens it by skill level, `menuTargeting` bit 5 | `AnimTable_`, `FrameList_`, `Gfx_ObjTiles_` |

Entity evidence: map entity lists (C8:7000; byte 5 type, bytes 6-7 event id) joined with the
event scripts (extracted to `build/pool/event`, followed through `call`/`jump`). Found and left
numbered: `$9C` forges (`shop_forge`, 10 records) but owns no label (it shares a lower type's
tables); `$9A`, `$9F`, `$AF` open one shop each (one use).

Not named (127): characters `$80-$82` own no remaining type label; Flammie, Neko, weapon / orb
objects: no code or set-up evidence found that ties a type to them; `$54` (name `?`): no reader
evidence; the Mech Rider types `$60/$64/$72` own no remaining label.

## 4. `--mod` growth of setup lists

The refusal was not caused by the pointer fields: `setup/cli.py build` cut every range to its
manifest size, so a grown list came out as a same-size range with its tail lost, and the
old/new alignment then put the rest of the range "in the edited part". Fix (codec only): under
`SOM_MOD=1` each range is written from its start to where its assembled bytes end
(`listing.mod_range_bytes`, the anim codec's rule; bytes outside every range are an error). With
it: Mantis list +1 net (`actions_a` 889 -> 890) MOD BUILD OK, one padding byte of BANK_02 taken,
the record table and 52 pool bytes follow (checked against the new label addresses); -1 also OK.
Other setup ranges can now change size too (untested; same mechanism). The pool and the record
table sit in `fixed` files and keep their size. A warning the growth build prints, not from this
work: C2:D057 (`Field_FlashTileGraphics`, gfx) moves and nothing in the database refers to it.

## Gates

See the end of this file (filled in after the merge with main).

## Commits

- 36d12be Label the constant pool tables by reader; type GreatViper_HitLists as pointers
- 87b1adf Name three type-number labels by evidence; let setup ranges change size in --mod
- merges of origin/main, and this hand-off

## Hand-written db/modules lines (old layout; re-apply if needed)

Comment lines replace the existing lines with the same address and text position (only pool
offsets became table names; done by `build/pool/work/fixcomments.py`, plus the C2:8D29 line by
hand). Operand and data lines are new / replaced as shown.

`db/modules/object_2/comments.txt` (27 lines):

```
C2:33BE head   by z / 2). Handler = word Projectile_HandlersByKind[kind], flags = self's flags & 3 | $AA20; Projectile::parent = self,
C2:33BE head   target = target actor record, targetSlot = Y, kind = A, paletteId = word Projectile_PaletteIds[kind] (struct
C2:3D98 head   Mantis_AttackList05 (1/3); class 3: Mantis_AttackList06; nearer: word Mantis_AttackListsByDirection[targetDir].
C2:3DDB head Metal Mantis attack choice: distance class >= 3: Mantis_AttackList04 (2/3) or Mantis_MetalFarAttackLists[random 0-1]
C2:3DDB head   (1/3); class 2: Mantis_MetalMidAttackLists[random 0-1]; nearer: Mantis_AttackListsByDirection[targetDir].
C2:3E7F head   Mantis_HomingShotSpeeds[targetDir], targetSlot copied, params+0 = self. Called from a Mantis action
C2:3F12 head   table HomingShot_AccelByDirection, maximum 4; the params+2 counter is reset each time and never reaches
C2:3F93 head   Kilroy_IdleListsByDirection + targetDir * 2 + mode. In: X = self. Out: A = list.
C2:3FD9 head   Kilroy_AttackLists1 / Kilroy_AttackLists2 / Kilroy_AttackLists3 (Kilroy_HalfHpAttackLists1 / Kilroy_HalfHpAttackLists2 / Kilroy_HalfHpAttackLists3 at half HP) at random, by targetDir.
C2:40C3 head   changes, takes the byte for the parent's currentAction from KilroyTop_AnimByActionParam0 (parent's
C2:40C3 head   spawnParam 0) or KilroyTop_AnimByActionParam1: 0 = keep, $FF = hide (slotState 0), else the sprite script, with flip bits
C2:40C3 head   (& $C0) from KilroyTop_FlipByAction. Carry clear while kept.
C2:4213 head Kettle Kin idleRoutine: as Kilroy's with the word table KettleKin_IdleListsByDirection. Out: A = list.
C2:4235 head   else carry set; near, at random: KettleKin_AttackLists1 / KettleKin_AttackLists2 [targetDir] or KettleKin_AttackList07
C2:4235 head   (KettleKin_HalfHpAttackLists1 / KettleKin_HalfHpAttackLists2 or KettleKin_AttackList14 at half HP). Out: carry clear, A = list.
C2:42E8 head Minotaur idleRoutine: aims (dir 4); distance class < 2: word Minotaur_NearIdleLists1 (2/3) or Minotaur_NearIdleLists2
C2:42E8 head   (1/3) [targetDir]; farther: Minotaur_FarIdleLists [targetDir]. Out: A = list.
C2:4341 head Minotaur decideRoutine. On first reaching half HP: list Minotaur_HalfHpAttackLists[spawnParam]. Else aims
C2:4341 head   (dir 4), setupWorkA = spawnParam * 16 + mode, and by distance class: 0, on a coin flip: Minotaur_CloseAttackLists
C2:4341 head   [spawnParam * 2 + random 0-1]; 0 or 1: Minotaur_NearAttackLists1 or Minotaur_NearAttackLists2 (coin flip) [targetDir + setupWorkA / 2];
C2:4341 head   2 and up: Minotaur_AlignedAttackLists [same index] when lined up (SetupObj_TestAlignedWith) and that entry is non-zero,
C2:454E head   Tropicallo_FlipByDirection [dir 8]), sprite script $72, state 4; else state 3, params+10 = 0.
C2:4C74 head   count - 1, the new last segment gets its straight tile from Brambler_StraightVineTiles unless its
C2:4E35 head Replaces the last segment's tile byte with its bent form (Brambler_BentVineTiles [direction nibble / 2])
C2:4E4F head Moves the vine end (params+4 / +6) by the (x, y) step Brambler_VineSteps / Brambler_VineSteps+2 [direction nibble
C2:4E98 head   params+10. Out: setupScratch = tile word (bytes from Brambler_VineTileByDirection / Brambler_VineAttrByDirection [direction],
C2:4E98 head   | $1C00), setupScratch+2 / +4 = the piece's x, y offset (Brambler_VinePieceOffsets / Brambler_VinePieceOffsets+2 [tile
```

`db/modules/object_2/operands.txt` (4 lines):

```
# pool: setupCallVector = DC table address for SetupObj_AccelerateInDirection (`lda #$DC00 / sta setupCallVector+1`,
# `lda #lo / sta setupCallVector`): the table is a label of the setup codec's constant pool (pooltables.py)
C2:3F32 .bankbyte(HomingShot_AccelByDirection) << 8
C2:3F37 .loword(HomingShot_AccelByDirection)
```

`db/modules/object_3/comments.txt` (64 lines):

```
C2:4FEB head   (targetSlot) with SetupObj_AccelerateInDirection (8 directions, table TropicalloShot_AccelByDirection,
C2:53BD head Sets the part's sprite script from the parent's currentAction: word table AegagropilonPart_AnimByActionPart0 for
C2:53BD head   part 0, AegagropilonPart_AnimByActionPart1 for part 1; only when it changed (params+4). In: X = part, Y = parent. Out: X = part.
C2:540C head   from SpikeyTiger_NearIdleLists when closer than 3 tiles, else from SpikeyTiger_FarIdleLists.
C2:543D head   words at SpikeyTiger_TigerChanceAttackLists; else, target distance < 3 and 8-way direction 0-2 or 7:
C2:543D head   SpikeyTiger_AttackList07, otherwise one of the two words at SpikeyTiger_TigerAttackLists. Mode non-zero: on a 2-in-3 chance, if hitReaction
C2:543D head   bits 5-6 are clear, one of the three words at SpikeyTiger_TigerModeAttackLists; else clears hitReaction bits 4-7 and returns
C2:54C7 head   tables SpikeyTiger_BlueSpikeChanceAttackLists / SpikeyTiger_BlueSpikeAttackLists / SpikeyTiger_BlueSpikeModeAttackLists and SpikeyTiger_AttackList15 in place of SpikeyTiger_AttackList08.
C2:6073 head   list for targetDir at BitingLizard_NearLists unless it equals params (the current list), then
C2:6073 head   the one at BitingLizard_IdleLists; at 3 tiles the one at BitingLizard_IdleLists; farther the one at BitingLizard_FarIdleLists. Out: A = list.
C2:60AD head Unreferenced: returns the list for targetDir at Unused_BitingLizard_IdleLists, a fourth table after the three
C2:60CE head   BitingLizard_NearLists. Otherwise, at distance class < 4, when SetupObj_TestAlignedWith returns
C2:60CE head   (no effect, no displayFlags, reaction not $24): mode 2 and the grab list for targetDir at BitingLizard_GrabLists.
C2:6175 head BitingLizard_Record ChooseHitList hook: the list for mode at BitingLizard_HitListsByMode.
C2:630F head   distance class < 3: the list for spawnParam at Gigas_CloseAttackLists. Else one time in three
C2:630F head   the list for spawnParam at Gigas_ChanceAttackLists; otherwise a random one of two lists for spawnParam 0 (Gigas_AttackListsParam0) or 1
C2:630F head   (Gigas_AttackListsParam1), or for spawnParam 2 one of three at Gigas_AttackListsParam2, where Gigas_AttackList06 is only taken when the
C2:63AC head   (SetupObj_AccelerateInDirection, setupTemp 4, speed table Gigas_ChaseAccelByDirection), then steps
C2:63D4 head   orb its centre offset (params+6 / +8, from GigasOrb_CenterOffsets), start angles (params /
C2:63D4 head   params+2, from GigasOrb_StartAnglesX / GigasOrb_StartAnglesY) and params+10 = self.
C2:6520 head   list for targetDir at Hexas_NearIdleLists, 8 or more at Hexas_FarIdleLists, else Hexas_IdleList05.
C2:654B head   set, a random one of five lists (Hexas_RandomAttackLists) unless its number equals the low byte of
C2:6593 head Attack in mode 0: one of two lists at Hexas_AttackListsMode0.
C2:65A1 head Attack in mode 1: one of three lists at Hexas_AttackListsMode1.
C2:65AF head Attack in mode 2: one of three lists at Hexas_AttackListsMode2.
C2:65BD head Attack in mode 3: one of three lists at Hexas_AttackListsMode3.
C2:65CB head Attack in mode 4: one of three lists at Hexas_AttackListsMode4.
C2:6678 head   HexasPart_ParentOffsets; when found sets the animation from the word table at HexasPart_AnimByParentOffset for that index
C2:66EB head   targetDir at SpringBeak_IdleListsByDirection, else one of six at SpringBeak_RandomIdleLists.
C2:6713 head   (SpringBeak_IdleListsByDirection), else the list for mode bits 0-3 at SpringBeak_IdleListsByMode.
C2:673D head   (SpringBeak_IdleListsByDirection), else SpringBeak_IdleList15.
C2:6769 head   SpringBeak_SpringStatusAttackLists; else one of four at SpringBeak_SpringAttackLists. Carry clear.
C2:679E head Attack for spawnParam 1: one of seven lists at SpringBeak_AxeAttackLists. Carry clear.
C2:67F1 head Leap point for spawnParam 0: mode 0: the fixed point at SpringBeak_SpringLeapPoint0 / SpringBeak_SpringLeapPoint0+2; mode bit 5
C2:67F1 head   clear: the point for mode bits 0-3 at SpringBeak_SpringLeapPoints; set: at SpringBeak_SpringLeapPointsBit5. Out: setupScratch+8 / +12, X = self.
C2:6834 head Leap point for spawnParam 1: the same with SpringBeak_AxeLeapPoint0, SpringBeak_AxeLeapPoints and SpringBeak_AxeLeapPointsBit5.
C2:6B33 head   three the list for targetDir at Vampire_IdleListsByDirection, else Vampire_IdleList05. Mode != 0: Vampire_IdleList06
C2:6B63 head   Vampire_AttackListsByDirection, else Vampire_AttackList09. Mode != 0: one of three lists at Vampire_AttackListsParam0 (spawnParam
C2:6B63 head   0) or one of six at Vampire_AttackListsParam1 (spawnParam non-zero). Carry clear.
C2:6BAE head   targetDir (VampireShot_SpeedByDirection, x and y words), the same target slot and params = self.
C2:6CE0 head   (Vampire_AccelByDirection, 4 words: x, y as 16.16) to the speeds and moves with collision.
C2:6D2F head   target) from Vampire_SteerSpeeds; moves with collision.
C2:6DAE head   table VampireShot_SpeedByDirection) every frame (the counter in params+2 is cleared each time it is
C2:6DFB head   nearest character and takes the list for its 4-way direction at DarkLich_NearIdleLists (closer
C2:6DFB head   than 8 tiles) or DarkLich_FarIdleLists. Bit 0 set: targets the nearest character; bit 15 clear: one time in five
C2:6DFB head   DarkLich_IdleList09, else the entry for targetDir at DarkLich_IdleListsMode1 (an entry of 0 means one of two at DarkLich_IdlePairMode1); bit 15
C2:6DFB head   set: the entry at DarkLich_IdleListsMode1Bit15 (0 means one of two at DarkLich_IdlePairMode1Bit15).
C2:6E82 head   DarkLich_AttackLists1 (bit 15 now clear) or one of nine at DarkLich_AttackLists2 (now set). Bit 0 set:
C2:7003 head Sets the part's animation from the parent's currentAction (word table DarkLichPart_AnimByAction) when it
C2:712D head Attack for spawnParam 0: target 0-$1F above: list at MechRider_FirstAttackLists (target to the right) or
C2:712D head   MechRider_FirstAttackLists+2; else, when self's Actor::buffs low byte is 0, MechRider_AttackList10, otherwise MechRider_FirstAttackLists+4 / MechRider_FirstAttackLists+6 by side.
C2:7172 head Attack for spawnParam 1: target 0-$1F above: one of three lists by side (MechRider_SecondAboveRightLists target
C2:7172 head   to the right, MechRider_SecondAboveLeftLists left); else, when self's Actor::buffs low byte is 0, MechRider_AttackList10; otherwise by side
C2:7172 head   MechRider_SecondRightLists / MechRider_SecondLeftLists, choosing between two only at damage level >= 2. In: Y = target actor. Carry clear.
C2:71F3 head Attack for spawnParam 2: target 0-$1F above: one of two by side (MechRider_ThirdAboveRightLists right / MechRider_ThirdAboveLeftLists
C2:71F3 head   otherwise by side and damage level (< 2 / >= 2): right MechRider_ThirdRightLists / MechRider_ThirdRightLists+2, left MechRider_ThirdLeftLists / MechRider_ThirdLeftLists+2.
C2:7480 head MechRiderShot state 1: accelerates toward the target (setupTemp 4, table MechRiderShot_AccelByDirection);
C2:7480 head   animation and mirroring for the 8-way direction of its speed (Math_Direction8; MechRiderShot_AnimByDirection / MechRiderShot_FlipByDirection); drawn
C2:7605 head   (GreatViper_StayIdleLists); else targets the nearest character, takes its quadrant (mathQuadrant),
C2:7605 head   for the new targetDir at GreatViper_IdleListsByDirection (carry clear on this path only).
C2:7661 head   closer than 3 tiles the list for targetDir at GreatViper_CloseAttackLists; 6 tiles or more one time in
C2:7661 head   eight GreatViper_AttackList16; else the one at GreatViper_AttackListsByDirection. spawnParam non-zero: closer than 3 tiles the one at GreatViper_CloseAttackListsParam1,
C2:7661 head   else one of three at GreatViper_AttackListsParam1. Carry clear.
C2:76DB head 4 words: action-list addresses (bank C2) of the hit list per quadrant (targetDir 0-3).
```

`db/modules/object_3/data.txt` (1 lines):

```
C2:76DB +8      ptr16 bank=C2       # GreatViper_HitLists: 4 action-list addresses (bank C2) by targetDir 0-3 (read at C2:76D6)
```

`db/modules/object_3/operands.txt` (10 lines):

```
# pool: setupCallVector = DC table address for SetupObj_AccelerateInDirection (`lda #$DC00 / sta setupCallVector+1`,
# `lda #lo / sta setupCallVector`): the table is a label of the setup codec's constant pool (pooltables.py)
C2:5012 .bankbyte(TropicalloShot_AccelByDirection) << 8
C2:5017 .loword(TropicalloShot_AccelByDirection)
C2:63C1 .bankbyte(Gigas_ChaseAccelByDirection) << 8
C2:63C6 .loword(Gigas_ChaseAccelByDirection)
C2:6DCE .bankbyte(VampireShot_SpeedByDirection) << 8
C2:6DD3 .loword(VampireShot_SpeedByDirection)
C2:7492 .bankbyte(MechRiderShot_AccelByDirection) << 8
C2:7497 .loword(MechRiderShot_AccelByDirection)
```

`db/modules/object_4/comments.txt` (15 lines):

```
C2:78AA head through the word table at GreatViperSegment_FlipByDirection. In: X = self.
C2:78DC head GreatViperTail_FlipByDirection and sprite script from GreatViperTail_AnimByDirectionParam0 (end 0) or GreatViperTail_AnimByDirectionParam1 (end 1), indexed by
C2:8B3F head Dragon_IdleListsByDirection [targetDir].
C2:8BCD head Dragon_IdleListsByDirection [targetDir].
C2:8C2E head Dragon_AttackListsDir1To3 [random 0-1], else Dragon_SnowAttackLists [random 0-2]. Farther: carry set (idle).
C2:8C69 head Red Dragon: within 4: direction 1-3 -> with z below $80 the word at Dragon_AttackListsDir1To3
C2:8C69 head [random 0-1], else $F052; other directions Dragon_RedAttackLists [random 0-2]. Farther: carry set.
C2:8CB1 head Blue Dragon: as the Red Dragon's with Dragon_BlueAttackLists for the other directions.
C2:8D29 head Move routine (op $02, Dragon_Action17): accelerates along the direction table at Dragon_AccelByDirection
C2:8D29 head (passed in setupCallVector) by targetDir (SetupObj_AccelerateInDirection,
C2:9A01 head Projectile_StartAnims, start sound (Projectile_PlayStartSound), state 1, word $22 (Actor::screenY)
C2:9A2B head Plays the sound word [kind] at Projectile_StartSounds (X = $0F) if it is not 0. In: X = self;
C2:9AAF head Sprite script = word [kind] at Projectile_HitAnims, hit sound, stands on the target,
C2:9AD1 head Plays the sound word [kind] at Projectile_HitSounds (X = $0F) if it is not 0. In: X = self;
C2:9D93 head Projectile_StartAnims, start sound, state 1, word $22 (Actor::screenY) = $07FF,
```

`db/modules/object_4/operands.txt` (4 lines):

```
# pool: setupCallVector = DC table address for SetupObj_AccelerateInDirection (`lda #$DC00 / sta setupCallVector+1`,
# `lda #lo / sta setupCallVector`): the table is a label of the setup codec's constant pool (pooltables.py)
C2:8D2E .bankbyte(Dragon_AccelByDirection) << 8
C2:8D33 .loword(Dragon_AccelByDirection)
```

## After the merge with the re-laid-out main (origin/main 5f49200)

Merged; db/modules and src taken from main, then the lines above re-applied in the new files
(all addresses unchanged):

- header comments: 73 header blocks in `db/modules/bosses/comments.txt` and
  `db/modules/object/comments.txt` (71 by exact replacement of the 1bea991 block; C2:4FEB and
  C2:33BE, which main had reworded, by substituting only the pool references)
- `db/modules/bosses/data.txt`: `C2:76DB +8      ptr16 bank=C2       # GreatViper_HitLists: 4 action-list addresses (bank C2) by targetDir 0-3 (read at C2:76D6)`
- `db/modules/bosses/operands.txt`: the 2 comment lines and 12 operand lines listed above
  (C2:3F32/3F37, 5012/5017, 63C1/63C6, 6DCE/6DD3, 7492/7497, 8D2E/8D33), appended at the end

Gates on the merged tree: all ten codecs `verify` exit 0; `codeclabels.py check` up to date
(setup 1,430, anim 347, misc 193); `trace.py` exit 1 (usual seed warnings, code map unchanged);
`reloc.py` (adds the DC:E47B/E47F/E483/E683 pointer fields to main's data.auto.txt);
`build.py --build-dir build/pool/full --strict-assets --write-src` MATCH (377 codec ranges, 0
fell back); `lint.py` 0 errors, 0 warnings, 14013 of 14013 labels named; `--shift rotate` SHIFTED
BUILD OK; `--mod` identical to baserom; `relayout.py --check` nothing moved; `layoutdoc.py
--check` up to date. The one `ScriptedObj_ConstPool,x` left is `src/object/bosses/mantis_ant.s`
(offset 0).
