# Hand-off: reloc5 (relocation gaps: unreferenced ranges)

Base: main da6cdfd; the tree moved on while I worked (main 0249a54 at hand-back). Details and
the repeatable method are in `docs/relocation.md`, section "Unreferenced labels and
forced-state runs (reloc5)" and "Open".

**Note on commits.** I committed nothing. Other agents' commits on the shared tree picked up my
edits: ad04d91 (seeds block, field/operands, fx label, pooltables.py, tools/unrefcheck.py,
data.auto.txt), 5e141fe (setup/actions.py entry labels, object/data.auto.txt), c5cdb28 (the
`Ai_TypeTable` seed split, object/data.auto.txt). They are on main through PRs #74, #76, #77.
Still uncommitted: `docs/relocation.md` and this file.

## 1. The four probable gaps

| Range | Reference it had | Now |
| --- | --- | --- |
| `Setup_CellTables` C1:651A | the only writer of `setupCellTableSource` (7E:02CB) is the set-up script op `poke $02CB, value` (C2:2269 `sta ($33)`); readers C2:0E7D/0E85 | 9 `ptrfield` seeds on the poke values (C1:61BE, 6277, 629A, 634F, 636D, 6439, 645D, 6481, 64F8, bank C1); operand C2:0E6A `^Setup_CellTables` (object/operands.txt) |
| `Anim_WeaponOffsets` D1:1040 | `adc #$1040` at C0:EAEF (Actor_LoadAttackRecord), read at C0:F62D through `animWeaponOffsetPtr` with bank D1 | `ptrimm C0:EAEF bank=D1`; AttackAnim_Choose C1:E4A1 reads past `AttackAnim_ByMonsterType` (coverage reads D1:1720-1721), so `unit D1:05C0-D1:2040` |
| `Pal_Maps` CC:93B0 | C1:F657 `lda f:$CC8000,x`, X = (mapHeaderByte1 & $7F) * 210, index always >= 24 | operand `Pal_Maps-24*210` (field/operands.txt); index $7F reads `Map_TileGraphicsLists` up to CC:E8FE, so `unit CC:93B0-CC:F000` |
| `Map_SpotsD00Tail` C6:7D40 | never addressed: C1:E849 indexes `Map_SpotsD00` by (id & $7F) * 4 and runs on | `unit C6:7C80-C6:7D80` (the pair moves as one) |

## 2. Whole-tree unreferenced labels

Command: `python tools/unrefcheck.py` (new). Method and exclusions in relocation.md: global
labels in non-`fixed` files with no reference into their span from outside it (operands, pointer
fields, operand overrides); excluded: code reached only by fall-through (own class), labels
inside a referenced `unit`, interior labels of a referenced codec/typed range. Evidence columns:
CDL data/code bytes and the instructions that read the bytes (merged + forced romread).

Result now: 103 unreferenced, all dead (no code label executes, no data label is read by an
instruction in either coverage set); 1 fall-through (`Controller_TakeCharacterFinish`,
executed); 2 unlabelled insertion points (C1:0000 fill, C1:000C stub bytes: never read).

- Data (24): `Unused_OldStatusNames`, `WorldMap_UnusedRts1`, `WorldMap_UnusedBytes1`,
  `Screen_UnusedRts`, `WorldMap_UnusedRts3`, `WorldMap_UnusedBytes2`, `Map_UnreachedRts`,
  `Unused_DirectionVectors`, `Unused_GreyRampColours`, `Sound_TablePointers` (symbolic list, no
  reader), `Unused_WorldMap_Sky2ExtraColumns`, `Unused_WorldMap_SkyExtraColumns`,
  `Window_Tables` (first 12 bytes; readers start at C7:7135), `SetupFrames_CA_Unused`,
  `Unused_OldNamingHelp`, `Multitap_Signature0-2`, `Unused_Stats_FlagWords`,
  `Unused_Stats_RisingWords`, `Unused_SpriteFrameRecords`, `Unused_OldRingEntries`,
  `Unused_Glyphs12Kanji`, `Pieces_Effects`.
- Code (79): `Unused_*` routines and old AI copies, `Stub_*`, `Combat_NoOpEntry*`,
  `Fx_Free*`/`Fx_*` helpers, `Math_*Signed*`, `SetupObj_*` helpers, unreached boss branches
  (`Tropicallo_SpawnBlink`, `ManaBeast_ChooseSpellByBuffs`, `LimeSlime_*Unused`,
  `Dragon_ReturnUnused`, ...), `CreditsDup_Update`. Full list: `python tools/unrefcheck.py`.
  `Stub_Combat_NoOpB/C` carry 3 CDL data bytes each with no instruction reading them and never
  execute. The immediate/word values equal to these addresses found in the tree
  (build/reloc5/evid2.txt) are coincidences (other banks, counts).
- The hand-off's 13 "dead" ranges: 12 confirmed dead (coverage plus no reference).
  `Unused_Glyphs12` is not dead: D0:CBA2 reads D2:E182-E198 and C7:6117 reads D2:E380 out of
  bounds; now inside `unit D2:C900-D2:E536`.

Gaps the check (and the forced runs) found and closed, beyond the four:
- tables codec pointer columns written as numbers: `Stats_Spells` (cast script D1, piece tables
  D3, missile and target scripts D1), `Items` (D3, D1), `Spell_SpiritCasterTable` (D0):
  `ptrfield` runs. This is why the D3 piece tables and D0 caster/spirit labels looked unreferenced.
- Fx definitions: frameColours (D1) and colours (C8) words of 7 definitions + 4-row runs, and
  `list=$FA8B`: `ptrfield`s, label `Fx_BurstBlocks`, `unit DC:FA8B-DC:FBE1`.
- `unit` for the jml trampolines C0:835E, BC93, A646, AC22 and for `RingMenu_DisableRules`
  D9:FD10-FD2C (a data pad could split them).
- `BitingLizard_ExtraStates` state 5 (C2:DD51) was the number `$5FF1`: the set-up codec named
  only `routine` labels and `BitingLizard_DeathWaitKill` is an `entry`.
  `tools/formats/setup/actions.py` `code_symbols()` now takes `entry` labels (routine wins);
  `cli.py report` shows 0 "routine words without a name". Found by the spells job.
- `Ai_TypeTable` records $83 and $F9-$FF: their +2 frame-table words were declared bank D2 (type
  >= $80) but monsters keep frameBank $D3 when frozen ($83) and when defeated ($F9 +
  (deathInfo & $1E) / 2). `ptrfield D0:0802` split into D2 ($80-$82, $84-$F8) and D3 ($83,
  $F9-$FF). Found by the Aegagropilon job (a defeated monster as $FE read D3:067A).

## 3. The 59 immediates

58 hits on the current tree (59 on the audit's tree): 58 numbers, 0 missed pointers, 0
symbolic in another form. Counts, VRAM addresses, DMA parameters, RAM destinations, offsets
into symbolic bases, field values. Raw bank immediates beside some of them (`lda #$C2` in
World_LoadMarkerGraphics, `ldx #$C6`, `lda #$C8`) matter only for a move to another bank.

## 4. Set-up codec labels

C2:DADA `Aegagropilon_WallAttackLists` (reader C2:5235), C2:DADE
`Aegagropilon_FirstAttackListsMode1` (C2:5264), C2:DAE6 `Aegagropilon_HitListsByMode` (C2:5272):
`LIST_TABLE_SPLITS` in `tools/formats/setup/pooltables.py`, emitted by `actions.py`;
`db/assets/labels/setup/labels.txt` regenerated (`codeclabels.py write`); the manifest is
unchanged; the three comment lines in `db/modules/object/comments.txt` use the names.

## 5. Proof

Builds (final tree): `--strict-assets` MATCH (SHA-1 8133041a..., 376 codec ranges, 0 fell
back); lint 0 errors, 0 warnings, 14016/14016 named; `--shift rotate` SHIFTED BUILD OK
(build/reloc5/rot, 848,591 bytes moved; copy rot5.sfc); rotate minus `BANK_C7` SHIFTED BUILD OK
(build/reloc5/rot7, 803,535 bytes moved); `--mod` MOD BUILD OK, identical to baserom.sfc.
Every touched range moved in the rotate layout map (C1 setup -256, D1 -576, CC -603, C6 -1770,
D0 tables +45950, D3 +5600, DC:FA8B -356, C8:1000 +8016, D2 -32012, D9 +461, C2:DAD2 +4162,
C0 -56).

Recorded inputs, `compare.py --channels video,apu,spc`, B = rot5 (full rotate), as printed:

    play_sword  25592 frames: video identical for 25592, apu identical for 25592, spc FIRST DIFFERENCE at frame 1875
    attract     12000 frames: video, apu, spc identical for 12000 frames (RESULT: no difference)
    newgame      7649 frames: video identical, apu identical, spc FIRST DIFFERENCE at frame 1875
    sword       13592 frames: video identical, apu identical, spc FIRST DIFFERENCE at frame 1875
    play_blind  19649 frames: video identical, apu identical, spc FIRST DIFFERENCE at frame 1875
    play_sword on rot7: video identical for 25592, apu identical, spc FIRST DIFFERENCE at frame 1875

The SPC frames are exactly the documented 19 CC timing frames on every input (1875, 1881, 1883,
1887, 1897-1899, 1904, 1907, 1908, 1911, 1915, 1916, 1919, 2935, 2940, 2943, 2945, 2946).

Forced jobs (build/reloc5/xjob.py, base vs rot7, per-frame hashes):

    boss  warp 50   9312 frames: video 0 differing, apu 0, apu writes 0, spc 56 isolated frames 1862-2265
    spells warp 706 14312 frames: video 0, apu 0, apu writes 0, spc 6 (5939, 7178, 7836-7838, 14220)
    aeg   warp 644  12812 frames: video 4 (8841, 8846, 8858, 8876), apu 0, apu writes 0, spc 0

The 4 video frames are CGRAM bytes that equal the event VM's script pointers (traced: no
instruction divergence in 8838-8842). On rot5 (C7 rotated by 553) the boss job crashes at frame
1877: the set-up frame parity hazard (Open).

Proven by execution (read by a compared run): Setup scripts + Setup_CellTables, Anim_WeaponOffsets,
Pal_Maps, Map_SpotsD00Tail, Stats_Spells, Spell_SpiritCasterTable, Fx definitions +
Fx_BurstBlocks, trampolines C0:835E/BC93, RingMenu_DisableRules, BitingLizard_ExtraStates,
SetupFrames_C7, Ai_TypeTable $FE (a defeated monster). Static only: Items columns, trampolines
C0:A646/AC22, the out-of-bounds D2 bytes, the three Aegagropilon tables, records $83/$F9-$FD/$FF.

## Files changed

- `db/seeds.txt` (`# (reloc5)` block; the `ptrfield D0:0802` split)
- `db/modules/field/operands.txt` (C1:F657), `db/modules/object/operands.txt` (C2:0E6A)
- `db/modules/fx/labels.txt` (`Fx_BurstBlocks`), `db/modules/object/comments.txt` (3 lines)
- `tools/formats/setup/pooltables.py`, `tools/formats/setup/actions.py`
- `db/assets/labels/setup/labels.txt` (generated)
- generated by `tools/dis/reloc.py`: `db/modules/*/data.auto.txt`, `actor/operands.auto.txt`
- `tools/unrefcheck.py` (new), `docs/relocation.md`, `docs/handoff/reloc5.md`
- scratch tools (not tracked): `build/reloc5/xjob.py` (one jobs.py job on one ROM, per-frame
  video/apu/spc hashes; `--nmi` for a shifted field NMI address, `--dump`, `--trace`, `--fb`,
  `--cdl`), `tralign.py` (aligns two instruction traces through shift-map.tsv), `wdiff.py`,
  `touched.py`, `rr.py`, job files `job_boss.json`, `job_spells.json`, `job_aeg.json`.

## Not checked / open

- **Set-up frame parity (new, open):** sprite scripts tell frames from commands by bit 0, so
  `SetupFrames_*` addresses must stay even. The full rotate moves `BANK_C7` by 553: the boss job
  crashes at frame 1,877 on rot5 while `SHIFTED BUILD OK` passes. Needs an alignment rule in the
  layout planner (tools/dis/gen.py, not my lane) and a parity check in shiftcheck. The forced
  jobs were therefore compared on rotate-minus-`BANK_C7`.
- Not wired into lint: 103 standing warnings for known-dead labels would be noise; a lint class
  needs an allow list first.
- C7:6117's reads into D3 (0780, 8D80, 9B80, A180, D180): index high byte left in B, not pinned.
- Run-on reads beyond the units (`Map_SpotsD00` ids >= $D40, `AttackAnim_ByMonsterType` types
  above about $B3): none seen.
- AI spawn/transform types >= $80 on a D3 monster: not checked against the AI scripts.
- Ranges proven only statically: `Items` columns, trampolines C0:A646/AC22, the out-of-bounds D2
  bytes, the Aegagropilon tables (no run of mine triggered their readers).
- The CGRAM bytes in the Aegagropilon job's 4 video frames: I matched them to the event script
  pointers but did not find the DMA that copies that RAM.
- `tools/formats/codeclabels.py` OVERRIDES comment "12 list addresses" is stale
  (`Aegagropilon_WalkLists` is 4 entries now): not my file.
- The vm and tables codecs have no pointer feed: the new `ptrfield` seeds inside their ranges
  are correct for the ROM layout, but a `--mod` edit that changes the size of those ranges
  would leave them at stale offsets.
