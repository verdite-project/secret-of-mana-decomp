"""Names of the action lists and shared script tails of the scripted objects (bank C2
bosses, assets/setup/actions_v2.txt), address in the original layout -> name.

The setup codec writes these names as the text labels of the lists and of the `goto` targets
that no action-table entry reaches, and every reference to them (record words, `goto`, the
list-address runs of the constant pool DC:E000, boss_pool_v2.txt) uses them.  A list or target
not in the table gets `objN_list_<address>` / `act_<address>`.  Texts written before these
names existed carry those address labels; tools/formats/codeclabels.py translates them through
this table (the address in the label is the original one).

How the names were derived (codecnames hand-off, docs/handoff/codecnames.md): the owner is
the boss whose block holds the list (prefix = the name of the record's init routine, as for
`<Boss>_Record` and `<Boss>_ActionNN`); the role comes from the routines that hand the list
to ScriptedObj_PickList, found from every reference in the generated source: an immediate
(`lda #list`) in a routine, or a word of a constant-pool table that a routine reads
(`lda f:ScriptedObj_ConstPool+N,x`; the table runs from N to the next table read):

    <Boss>_StartList / _HitList   record words 6 / 7 (BossObject::startList / hitList)
    <Boss>_IdleListNN             returned by the idle routine (record word 3, *ChooseIdle*,
                                  *IdleListMode*)
    <Boss>_AttackListNN           returned by the decide routine (record word 4,
                                  *ChooseAttack*, *AttackMode*)
    <Boss>_HitList...             returned by the hit routine (record word 5, *ChooseHitList*);
                                  the suffix says when (HalfHp, ModeN, DirN)
    Aegagropilon_WalkListNN       entries of Aegagropilon_WalkLists (C2:DAD2)
    Dragon_TurnList               Dragon_TestTurn, when the target changed sides
    Unused_<Boss>_ListNN          no reference: no immediate, no pool or table word, no raw word
                                  in the code, no read in the emulator coverage
    <Boss>_ActionTailNN           a script tail that actions jump to with `goto`; NN = the
                                  lowest action number that jumps there

NN numbers the lists of one owner and role in ROM order (systematic: most lists are entries
of pool tables indexed by targetDir, mode or a random number, so the index in the table, not
a behaviour, is what tells them apart; the comment gives the readers).  The first reader
listed decided the role.
"""

LIST_NAMES = {
    0xC2D09A: "Mantis_StartList",                  # record word 6
    0xC2D09C: "Mantis_HitList",                    # record word 7
    0xC2D09E: "Mantis_IdleList01",                 # Mantis_ChooseIdleList
    0xC2D0A0: "Mantis_IdleList02",                 # Mantis_ChooseIdleList
    0xC2D0A2: "Mantis_IdleList03",                 # Mantis_ChooseIdleList
    0xC2D0A4: "Mantis_IdleList04",                 # Mantis_ChooseIdleList
    0xC2D0A6: "Mantis_IdleList05",                 # Mantis_ChooseIdleList
    0xC2D0AA: "Mantis_IdleList06",                 # Mantis_ChooseIdleList
    0xC2D0AC: "Mantis_IdleList07",                 # Mantis_ChooseIdleList
    0xC2D0B0: "Mantis_IdleList08",                 # Mantis_ChooseIdleList
    0xC2D0B4: "Mantis_AttackList01",               # Mantis_ChooseAttackAnt, Mantis_ChooseAttackMetal
    0xC2D0B6: "Mantis_AttackList02",               # Mantis_ChooseAttackAnt, Mantis_ChooseAttackMetal
    0xC2D0B8: "Mantis_AttackList03",               # Mantis_ChooseAttackAnt, Mantis_ChooseAttackMetal
    0xC2D0BA: "Mantis_AttackList04",               # Mantis_ChooseAttackAnt, Mantis_ChooseAttackMetal
    0xC2D0BD: "Mantis_AttackList05",               # Mantis_ChooseAttackAnt
    0xC2D0BF: "Mantis_AttackList06",               # Mantis_ChooseAttackAnt
    0xC2D0C1: "Unused_Mantis_List01",              # no reader
    0xC2D0C3: "Mantis_AttackList07",               # Mantis_ChooseAttackMetal
    0xC2D0C5: "Mantis_AttackList08",               # Mantis_ChooseAttackMetal
    0xC2D0C7: "Mantis_AttackList09",               # Mantis_ChooseAttackMetal
    0xC2D1BA: "Mantis_ActionTail0C",               # goto from actions 0C 11
    0xC2D224: "Kilroy_StartList",                  # record word 6
    0xC2D226: "Kilroy_HitList",                    # record word 7
    0xC2D228: "Kilroy_HitListHalfHp",              # Kilroy_ChooseHitList
    0xC2D22A: "Unused_Kilroy_List01",              # no reader
    0xC2D22C: "Unused_Kilroy_List02",              # no reader
    0xC2D22E: "Unused_Kilroy_List03",              # no reader
    0xC2D230: "Unused_Kilroy_List04",              # no reader
    0xC2D232: "Kilroy_IdleList01",                 # Kilroy_ChooseIdleList
    0xC2D234: "Kilroy_IdleList02",                 # Kilroy_ChooseIdleList
    0xC2D236: "Kilroy_IdleList03",                 # Kilroy_ChooseIdleList
    0xC2D238: "Kilroy_IdleList04",                 # Kilroy_ChooseIdleList
    0xC2D23A: "Unused_Kilroy_List05",              # no reader
    0xC2D23C: "Unused_Kilroy_List06",              # no reader
    0xC2D23E: "Unused_Kilroy_List07",              # no reader
    0xC2D240: "Unused_Kilroy_List08",              # no reader
    0xC2D242: "Kilroy_IdleList05",                 # Kilroy_ChooseIdleList
    0xC2D244: "Kilroy_IdleList06",                 # Kilroy_ChooseIdleList
    0xC2D246: "Kilroy_IdleList07",                 # Kilroy_ChooseIdleList
    0xC2D248: "Kilroy_IdleList08",                 # Kilroy_ChooseIdleList
    0xC2D24A: "Kilroy_AttackList01",               # Kilroy_ChooseAttack
    0xC2D24C: "Kilroy_AttackList02",               # Kilroy_ChooseAttack
    0xC2D24E: "Kilroy_AttackList03",               # Kilroy_ChooseAttack
    0xC2D250: "Kilroy_AttackList04",               # Kilroy_ChooseAttack
    0xC2D252: "Kilroy_AttackList05",               # Kilroy_ChooseAttack
    0xC2D254: "Kilroy_AttackList06",               # Kilroy_ChooseAttack
    0xC2D256: "Kilroy_AttackList07",               # Kilroy_ChooseAttack
    0xC2D258: "Kilroy_AttackList08",               # Kilroy_ChooseAttack
    0xC2D25A: "Kilroy_AttackList09",               # Kilroy_ChooseAttack
    0xC2D25C: "Kilroy_AttackList10",               # Kilroy_ChooseAttack
    0xC2D25E: "Kilroy_AttackList11",               # Kilroy_ChooseAttack
    0xC2D260: "Kilroy_AttackList12",               # Kilroy_ChooseAttack
    0xC2D262: "Kilroy_AttackList13",               # Kilroy_ChooseAttack
    0xC2D264: "Kilroy_AttackList14",               # Kilroy_ChooseAttack
    0xC2D266: "Kilroy_AttackList15",               # Kilroy_ChooseAttack
    0xC2D268: "Kilroy_AttackList16",               # Kilroy_ChooseAttack
    0xC2D26A: "Kilroy_AttackList17",               # Kilroy_ChooseAttack
    0xC2D26C: "Kilroy_AttackList18",               # Kilroy_ChooseAttack
    0xC2D26E: "Kilroy_AttackList19",               # Kilroy_ChooseAttack
    0xC2D270: "Kilroy_AttackList20",               # Kilroy_ChooseAttack
    0xC2D46B: "KettleKin_StartList",               # record word 6
    0xC2D46D: "KettleKin_HitList",                 # record word 7
    0xC2D46F: "KettleKin_HitListHalfHp",           # KettleKin_ChooseHitList
    0xC2D471: "Unused_KettleKin_List01",           # no reader
    0xC2D473: "Unused_KettleKin_List02",           # no reader
    0xC2D475: "Unused_KettleKin_List03",           # no reader
    0xC2D477: "Unused_KettleKin_List04",           # no reader
    0xC2D479: "KettleKin_IdleList01",              # KettleKin_ChooseIdleList
    0xC2D47B: "KettleKin_IdleList02",              # KettleKin_ChooseIdleList
    0xC2D47D: "KettleKin_IdleList03",              # KettleKin_ChooseIdleList
    0xC2D47F: "KettleKin_IdleList04",              # KettleKin_ChooseIdleList
    0xC2D481: "Unused_KettleKin_List05",           # no reader
    0xC2D483: "Unused_KettleKin_List06",           # no reader
    0xC2D485: "Unused_KettleKin_List07",           # no reader
    0xC2D487: "Unused_KettleKin_List08",           # no reader
    0xC2D489: "KettleKin_IdleList05",              # KettleKin_ChooseIdleList
    0xC2D48B: "KettleKin_IdleList06",              # KettleKin_ChooseIdleList
    0xC2D48D: "KettleKin_IdleList07",              # KettleKin_ChooseIdleList
    0xC2D48F: "KettleKin_IdleList08",              # KettleKin_ChooseIdleList
    0xC2D491: "Unused_KettleKin_List09",           # no reader
    0xC2D493: "Unused_KettleKin_List10",           # no reader
    0xC2D495: "Unused_KettleKin_List11",           # no reader
    0xC2D497: "Unused_KettleKin_List12",           # no reader
    0xC2D499: "Unused_KettleKin_List13",           # no reader
    0xC2D49B: "Unused_KettleKin_List14",           # no reader
    0xC2D49D: "Unused_KettleKin_List15",           # no reader
    0xC2D49F: "Unused_KettleKin_List16",           # no reader
    0xC2D4A1: "KettleKin_AttackList01",            # KettleKin_ChooseAttack
    0xC2D4A3: "KettleKin_AttackList02",            # KettleKin_ChooseAttack
    0xC2D4A5: "KettleKin_AttackList03",            # KettleKin_ChooseAttack
    0xC2D4A7: "KettleKin_AttackList04",            # KettleKin_ChooseAttack
    0xC2D4A9: "Unused_KettleKin_List17",           # no reader
    0xC2D4AB: "Unused_KettleKin_List18",           # no reader
    0xC2D4AD: "Unused_KettleKin_List19",           # no reader
    0xC2D4AF: "Unused_KettleKin_List20",           # no reader
    0xC2D4B1: "KettleKin_AttackList05",            # KettleKin_ChooseAttack
    0xC2D4B3: "KettleKin_AttackList06",            # KettleKin_ChooseAttack
    0xC2D4B5: "KettleKin_AttackList07",            # KettleKin_ChooseAttack
    0xC2D4B7: "Unused_KettleKin_List21",           # no reader
    0xC2D4B9: "KettleKin_AttackList08",            # KettleKin_ChooseAttack
    0xC2D4BB: "KettleKin_AttackList09",            # KettleKin_ChooseAttack
    0xC2D4BD: "KettleKin_AttackList10",            # KettleKin_ChooseAttack
    0xC2D4BF: "KettleKin_AttackList11",            # KettleKin_ChooseAttack
    0xC2D4C1: "Unused_KettleKin_List22",           # no reader
    0xC2D4C3: "Unused_KettleKin_List23",           # no reader
    0xC2D4C5: "Unused_KettleKin_List24",           # no reader
    0xC2D4C7: "Unused_KettleKin_List25",           # no reader
    0xC2D4C9: "KettleKin_AttackList12",            # KettleKin_ChooseAttack
    0xC2D4CB: "KettleKin_AttackList13",            # KettleKin_ChooseAttack
    0xC2D4CD: "KettleKin_AttackList14",            # KettleKin_ChooseAttack
    0xC2D672: "Minotaur_HitList",                  # record word 7
    0xC2D674: "Minotaur_IdleList01",               # Minotaur_ChooseIdleList
    0xC2D676: "Minotaur_IdleList02",               # Minotaur_ChooseIdleList
    0xC2D678: "Minotaur_IdleList03",               # Minotaur_ChooseIdleList
    0xC2D67A: "Minotaur_IdleList04",               # Minotaur_ChooseIdleList
    0xC2D67C: "Minotaur_IdleList05",               # Minotaur_ChooseIdleList
    0xC2D67E: "Minotaur_IdleList06",               # Minotaur_ChooseIdleList
    0xC2D680: "Minotaur_IdleList07",               # Minotaur_ChooseIdleList
    0xC2D682: "Minotaur_IdleList08",               # Minotaur_ChooseIdleList
    0xC2D684: "Minotaur_IdleList09",               # Minotaur_ChooseIdleList
    0xC2D686: "Minotaur_IdleList10",               # Minotaur_ChooseIdleList
    0xC2D688: "Minotaur_IdleList11",               # Minotaur_ChooseIdleList
    0xC2D68A: "Minotaur_IdleList12",               # Minotaur_ChooseIdleList
    0xC2D68C: "Minotaur_AttackList01",             # Minotaur_ChooseAttack
    0xC2D68E: "Minotaur_AttackList02",             # Minotaur_ChooseAttack
    0xC2D690: "Minotaur_StartList",                # record word 6
    0xC2D693: "Minotaur_AttackList03",             # Minotaur_ChooseAttack
    0xC2D695: "Minotaur_AttackList04",             # Minotaur_ChooseAttack
    0xC2D697: "Minotaur_AttackList05",             # Minotaur_ChooseAttack
    0xC2D699: "Minotaur_AttackList06",             # Minotaur_ChooseAttack
    0xC2D69B: "Minotaur_AttackList07",             # Minotaur_ChooseAttack
    0xC2D69D: "Minotaur_AttackList08",             # Minotaur_ChooseAttack
    0xC2D69F: "Minotaur_AttackList09",             # Minotaur_ChooseAttack
    0xC2D6A1: "Minotaur_AttackList10",             # Minotaur_ChooseAttack
    0xC2D6A3: "Minotaur_AttackList11",             # Minotaur_ChooseAttack
    0xC2D6A5: "Minotaur_AttackList12",             # Minotaur_ChooseAttack
    0xC2D6A7: "Minotaur_AttackList13",             # Minotaur_ChooseAttack
    0xC2D6A9: "Minotaur_AttackList14",             # Minotaur_ChooseAttack
    0xC2D6AB: "Minotaur_AttackList15",             # Minotaur_ChooseAttack
    0xC2D6AD: "Minotaur_AttackList16",             # Minotaur_ChooseAttack
    0xC2D6AF: "Minotaur_AttackList17",             # Minotaur_ChooseAttack
    0xC2D6B1: "Minotaur_AttackList18",             # Minotaur_ChooseAttack
    0xC2D6B3: "Minotaur_AttackList19",             # Minotaur_ChooseAttack
    0xC2D6B5: "Minotaur_AttackList20",             # Minotaur_ChooseAttack
    0xC2D6B7: "Minotaur_AttackList21",             # Minotaur_ChooseAttack
    0xC2D6BA: "Minotaur_AttackList22",             # Minotaur_ChooseAttack
    0xC2D6BD: "Minotaur_AttackList23",             # Minotaur_ChooseAttack
    0xC2D6C0: "Minotaur_AttackList24",             # Minotaur_ChooseAttack
    0xC2D6C3: "Minotaur_AttackList25",             # Minotaur_ChooseAttack
    0xC2D6C5: "Minotaur_AttackList26",             # Minotaur_ChooseAttack
    0xC2D6C8: "Minotaur_AttackList27",             # Minotaur_ChooseAttack
    0xC2D815: "Minotaur_ActionTail1C",             # goto from actions 1C 1D 1E
    0xC2D86E: "Minotaur_ActionTail21",             # goto from actions 21 23 25
    0xC2D8F2: "Aegagropilon_StartList",            # record word 6
    0xC2D8F4: "Aegagropilon_HitList",              # record word 7
    0xC2D8F6: "Aegagropilon_WalkList01",           # Aegagropilon_WalkLists
    0xC2D8F8: "Aegagropilon_WalkList02",           # Aegagropilon_WalkLists
    0xC2D8FA: "Aegagropilon_WalkList03",           # Aegagropilon_WalkLists
    0xC2D8FC: "Aegagropilon_WalkList04",           # Aegagropilon_WalkLists
    0xC2D8FE: "Aegagropilon_WalkList05",           # Aegagropilon_WalkLists
    0xC2D900: "Aegagropilon_IdleList01",           # Aegagropilon_IdleListMode1
    0xC2D902: "Aegagropilon_IdleList02",           # Aegagropilon_IdleListMode0, Aegagropilon_AttackMode0, Aegagropilon_WalkLists
    0xC2D904: "Aegagropilon_WalkList06",           # Aegagropilon_WalkLists
    0xC2D906: "Aegagropilon_AttackList01",         # Aegagropilon_AttackMode0
    0xC2D908: "Aegagropilon_AttackList02",         # Aegagropilon_AttackMode0
    0xC2D90D: "Aegagropilon_WalkList07",           # Aegagropilon_WalkLists
    0xC2D90F: "Aegagropilon_WalkList08",           # Aegagropilon_WalkLists
    0xC2D911: "Aegagropilon_AttackList03",         # Aegagropilon_AttackMode1, Aegagropilon_WalkLists
    0xC2D916: "Aegagropilon_AttackList04",         # Aegagropilon_AttackMode0
    0xC2D997: "Aegagropilon_ActionTail05",         # goto from actions 05 06
    0xC2DB04: "SpikeyTiger_StartList",             # record word 6
    0xC2DB08: "SpikeyTiger_HitList",               # SpikeyTiger_ChooseHitList
    0xC2DB0A: "SpikeyTiger_IdleList01",            # SpikeyTiger_ChooseIdleList
    0xC2DB0C: "SpikeyTiger_IdleList02",            # SpikeyTiger_ChooseIdleList
    0xC2DB0E: "SpikeyTiger_IdleList03",            # SpikeyTiger_ChooseIdleList
    0xC2DB10: "SpikeyTiger_IdleList04",            # SpikeyTiger_ChooseIdleList
    0xC2DB12: "SpikeyTiger_AttackList01",          # SpikeyTiger_ChooseAttackTiger
    0xC2DB14: "SpikeyTiger_AttackList02",          # SpikeyTiger_ChooseAttackBlueSpike
    0xC2DB16: "SpikeyTiger_AttackList03",          # SpikeyTiger_ChooseAttackTiger
    0xC2DB19: "SpikeyTiger_AttackList04",          # SpikeyTiger_ChooseAttackBlueSpike
    0xC2DB1C: "SpikeyTiger_AttackList05",          # SpikeyTiger_ChooseAttackTiger, SpikeyTiger_ChooseAttackBlueSpike
    0xC2DB22: "SpikeyTiger_AttackList06",          # SpikeyTiger_ChooseAttackTiger, SpikeyTiger_ChooseAttackBlueSpike
    0xC2DB26: "SpikeyTiger_AttackList07",          # SpikeyTiger_ChooseAttackTiger, SpikeyTiger_ChooseAttackBlueSpike
    0xC2DB29: "SpikeyTiger_AttackList08",          # SpikeyTiger_ChooseAttackTiger
    0xC2DB2E: "SpikeyTiger_AttackList09",          # SpikeyTiger_ChooseAttackTiger
    0xC2DB33: "SpikeyTiger_AttackList10",          # SpikeyTiger_ChooseAttackTiger
    0xC2DB38: "SpikeyTiger_AttackList11",          # SpikeyTiger_ChooseAttackBlueSpike
    0xC2DB3B: "SpikeyTiger_AttackList12",          # SpikeyTiger_ChooseAttackBlueSpike
    0xC2DB3E: "SpikeyTiger_AttackList13",          # SpikeyTiger_ChooseAttackBlueSpike
    0xC2DB43: "SpikeyTiger_AttackList14",          # SpikeyTiger_ChooseAttackBlueSpike
    0xC2DB48: "SpikeyTiger_AttackList15",          # SpikeyTiger_ChooseAttackBlueSpike
    0xC2DD57: "BitingLizard_StartList",            # record word 6
    0xC2DD5A: "BitingLizard_HitList",              # record word 7
    0xC2DD5C: "BitingLizard_HitListMode1",         # BitingLizard_ChooseHitList
    0xC2DD5E: "BitingLizard_HitListMode2",         # BitingLizard_ChooseHitList
    0xC2DD60: "BitingLizard_IdleList01",           # BitingLizard_IdleListMode0, BitingLizard_AttackMode2
    0xC2DD63: "BitingLizard_IdleList02",           # BitingLizard_IdleListMode0
    0xC2DD67: "BitingLizard_IdleList03",           # BitingLizard_IdleListMode1
    0xC2DD69: "BitingLizard_IdleList04",           # BitingLizard_IdleListMode1
    0xC2DD6B: "BitingLizard_IdleList05",           # BitingLizard_IdleListMode1
    0xC2DD6D: "BitingLizard_IdleList06",           # BitingLizard_IdleListMode1
    0xC2DD6F: "BitingLizard_IdleList07",           # BitingLizard_IdleListMode1
    0xC2DD71: "BitingLizard_IdleList08",           # BitingLizard_IdleListMode1
    0xC2DD73: "BitingLizard_IdleList09",           # BitingLizard_IdleListMode1
    0xC2DD75: "BitingLizard_IdleList10",           # BitingLizard_IdleListMode1
    0xC2DD77: "BitingLizard_IdleList11",           # BitingLizard_IdleListMode2, Unused_BitingLizard_IdleListByDir
    0xC2DD7A: "BitingLizard_AttackList01",         # BitingLizard_AttackMode1, BitingLizard_IdleListMode1
    0xC2DD7C: "BitingLizard_AttackList02",         # BitingLizard_AttackMode1, BitingLizard_IdleListMode1
    0xC2DD7E: "BitingLizard_AttackList03",         # BitingLizard_AttackMode1, BitingLizard_IdleListMode1
    0xC2DD80: "BitingLizard_AttackList04",         # BitingLizard_AttackMode1, BitingLizard_IdleListMode1
    0xC2DD82: "BitingLizard_AttackList05",         # BitingLizard_AttackMode0
    0xC2DD84: "BitingLizard_AttackList06",         # BitingLizard_AttackMode1
    0xC2DD86: "BitingLizard_AttackList07",         # BitingLizard_AttackMode1
    0xC2DD89: "BitingLizard_AttackList08",         # BitingLizard_AttackMode1
    0xC2DD8C: "BitingLizard_AttackList09",         # BitingLizard_AttackMode1
    0xC2DD8F: "BitingLizard_AttackList10",         # BitingLizard_AttackMode1
    0xC2DD92: "BitingLizard_AttackList11",         # BitingLizard_AttackMode1
    0xC2DF71: "BitingLizard_ActionTail26",         # goto from actions 26 27 28
    0xC2DFB8: "Gigas_StartList",                   # record word 6
    0xC2DFBA: "Gigas_HitList",                     # record word 7
    0xC2DFBC: "Gigas_IdleList01",                  # Gigas_ChooseIdleList
    0xC2DFBE: "Gigas_IdleList02",                  # Gigas_ChooseIdleList
    0xC2DFC0: "Gigas_IdleList03",                  # Gigas_ChooseIdleList
    0xC2DFC2: "Gigas_IdleList04",                  # Gigas_ChooseIdleList
    0xC2DFC8: "Unused_Gigas_List01",               # no reader
    0xC2DFCA: "Gigas_AttackList01",                # Gigas_ChooseAttack
    0xC2DFCC: "Gigas_AttackList02",                # Gigas_ChooseAttack
    0xC2DFCE: "Gigas_AttackList03",                # Gigas_ChooseAttack
    0xC2DFD0: "Gigas_AttackList04",                # Gigas_ChooseAttack
    0xC2DFD2: "Gigas_AttackList05",                # Gigas_ChooseAttack
    0xC2DFD4: "Gigas_AttackList06",                # Gigas_ChooseAttack
    0xC2DFD6: "Gigas_AttackList07",                # Gigas_ChooseAttack
    0xC2DFD9: "Gigas_AttackList08",                # Gigas_ChooseAttack
    0xC2DFDC: "Gigas_AttackList09",                # Gigas_ChooseAttack
    0xC2DFDF: "Gigas_AttackList10",                # Gigas_ChooseAttack
    0xC2DFE1: "Gigas_AttackList11",                # Gigas_ChooseAttack
    0xC2DFE3: "Gigas_AttackList12",                # Gigas_ChooseAttack
    0xC2DFE5: "Gigas_AttackList13",                # Gigas_ChooseAttack
    0xC2E04C: "Gigas_ActionTail14",                # goto from actions 14
    0xC2E058: "Gigas_ActionTail01",                # goto from actions 01
    0xC2E111: "Gigas_ActionTail1A",                # goto from actions 1A 1B
    0xC2E13A: "Hexas_StartList",                   # record word 6
    0xC2E13C: "Hexas_HitList",                     # record word 7
    0xC2E13E: "Hexas_IdleList01",                  # Hexas_ChooseIdleList
    0xC2E140: "Hexas_IdleList02",                  # Hexas_ChooseIdleList
    0xC2E142: "Hexas_IdleList03",                  # Hexas_ChooseIdleList
    0xC2E144: "Hexas_IdleList04",                  # Hexas_ChooseIdleList
    0xC2E146: "Hexas_IdleList05",                  # Hexas_ChooseIdleList
    0xC2E148: "Hexas_AttackList01",                # Hexas_ChooseAttack
    0xC2E14A: "Hexas_AttackList02",                # Hexas_ChooseAttack
    0xC2E14C: "Hexas_AttackList03",                # Hexas_ChooseAttack
    0xC2E14E: "Hexas_AttackList04",                # Hexas_ChooseAttack
    0xC2E150: "Hexas_AttackList05",                # Hexas_ChooseAttack
    0xC2E152: "Hexas_AttackList06",                # Hexas_AttackMode0
    0xC2E154: "Hexas_AttackList07",                # Hexas_AttackMode3
    0xC2E156: "Hexas_AttackList08",                # Hexas_AttackMode2
    0xC2E158: "Hexas_AttackList09",                # Hexas_AttackMode1
    0xC2E15A: "Hexas_AttackList10",                # Hexas_AttackMode4
    0xC2E15C: "Hexas_AttackList11",                # Hexas_AttackMode3
    0xC2E15E: "Hexas_AttackList12",                # Hexas_AttackMode2
    0xC2E160: "Hexas_AttackList13",                # Hexas_AttackMode1
    0xC2E162: "Hexas_AttackList14",                # Hexas_AttackMode4
    0xC2E164: "Hexas_AttackList15",                # Hexas_AttackMode3
    0xC2E167: "Hexas_AttackList16",                # Hexas_AttackMode2
    0xC2E16A: "Hexas_AttackList17",                # Hexas_AttackMode1
    0xC2E16D: "Hexas_AttackList18",                # Hexas_AttackMode4
    0xC2E170: "Hexas_AttackList19",                # Hexas_AttackMode0
    0xC2E21C: "Hexas_ActionTail01",                # goto from actions 01 02 03
    0xC2E26B: "Hexas_ActionTail06",                # goto from actions 06 07 08 09
    0xC2E28D: "Hexas_ActionTail0B",                # goto from actions 0B 0C 0D 0E
    0xC2E2A6: "Hexas_ActionTail10",                # goto from actions 10 11 12
    0xC2E2BF: "Hexas_ActionTail14",                # goto from actions 14 15 16
    0xC2E2D8: "Hexas_ActionTail18",                # goto from actions 18 19 1A
    0xC2E30F: "SpringBeak_StartList",              # record word 6
    0xC2E311: "SpringBeak_HitList",                # record word 7
    0xC2E313: "SpringBeak_IdleList01",             # SpringBeak_IdleListMode0, SpringBeak_IdleListMode1, SpringBeak_IdleListMode2
    0xC2E315: "SpringBeak_IdleList02",             # SpringBeak_IdleListMode0, SpringBeak_IdleListMode1, SpringBeak_IdleListMode2
    0xC2E317: "SpringBeak_IdleList03",             # SpringBeak_IdleListMode0
    0xC2E31B: "SpringBeak_IdleList04",             # SpringBeak_IdleListMode0
    0xC2E31F: "SpringBeak_IdleList05",             # SpringBeak_IdleListMode0
    0xC2E323: "SpringBeak_IdleList06",             # SpringBeak_IdleListMode0
    0xC2E327: "SpringBeak_IdleList07",             # SpringBeak_IdleListMode0
    0xC2E32B: "SpringBeak_IdleList08",             # SpringBeak_IdleListMode0
    0xC2E32F: "SpringBeak_IdleList09",             # SpringBeak_IdleListMode1
    0xC2E333: "SpringBeak_IdleList10",             # SpringBeak_IdleListMode1
    0xC2E337: "SpringBeak_IdleList11",             # SpringBeak_IdleListMode1
    0xC2E33B: "SpringBeak_IdleList12",             # SpringBeak_IdleListMode1
    0xC2E33F: "SpringBeak_IdleList13",             # SpringBeak_IdleListMode1
    0xC2E343: "SpringBeak_IdleList14",             # SpringBeak_IdleListMode1
    0xC2E347: "SpringBeak_IdleList15",             # SpringBeak_IdleListMode2
    0xC2E34B: "SpringBeak_AttackList01",           # SpringBeak_ChooseAttackSpring
    0xC2E34D: "SpringBeak_AttackList02",           # SpringBeak_ChooseAttackSpring
    0xC2E34F: "SpringBeak_AttackList03",           # SpringBeak_ChooseAttackSpring
    0xC2E351: "SpringBeak_AttackList04",           # SpringBeak_ChooseAttackSpring
    0xC2E353: "SpringBeak_AttackList05",           # SpringBeak_ChooseAttackAxe
    0xC2E355: "SpringBeak_AttackList06",           # SpringBeak_ChooseAttackAxe
    0xC2E357: "SpringBeak_AttackList07",           # SpringBeak_ChooseAttackAxe
    0xC2E359: "SpringBeak_AttackList08",           # SpringBeak_ChooseAttackAxe
    0xC2E35B: "SpringBeak_AttackList09",           # SpringBeak_ChooseAttackAxe
    0xC2E35D: "SpringBeak_AttackList10",           # SpringBeak_ChooseAttackSpring
    0xC2E365: "SpringBeak_AttackList11",           # SpringBeak_ChooseAttackSpring
    0xC2E36D: "SpringBeak_AttackList12",           # SpringBeak_ChooseAttackAxe
    0xC2E375: "SpringBeak_AttackList13",           # SpringBeak_ChooseAttackAxe
    0xC2E430: "SpringBeak_ActionTail07",           # goto from actions 07
    0xC2E43D: "SpringBeak_ActionTail04",           # goto from actions 04 05 06 08 09
    0xC2E458: "SpringBeak_ActionTail0B",           # goto from actions 0B
    0xC2E496: "SpringBeak_ActionTail0E",           # goto from actions 0E 0F 10 11 12 22 23
    0xC2E5C7: "Vampire_StartList",                 # record word 6
    0xC2E5C8: "Vampire_HitList",                   # record word 7
    0xC2E5CA: "Vampire_IdleList01",                # Vampire_ChooseIdleList
    0xC2E5CD: "Vampire_IdleList02",                # Vampire_ChooseIdleList
    0xC2E5D0: "Vampire_IdleList03",                # Vampire_ChooseIdleList
    0xC2E5D3: "Vampire_IdleList04",                # Vampire_ChooseIdleList
    0xC2E5D6: "Vampire_IdleList05",                # Vampire_ChooseIdleList
    0xC2E5D9: "Vampire_IdleList06",                # Vampire_ChooseIdleList
    0xC2E5DC: "Vampire_IdleList07",                # Vampire_ChooseIdleList
    0xC2E5DE: "Vampire_AttackList01",              # Vampire_ChooseAttack
    0xC2E5E0: "Vampire_AttackList02",              # Vampire_ChooseAttack
    0xC2E5E2: "Vampire_AttackList03",              # Vampire_ChooseAttack
    0xC2E5E4: "Vampire_AttackList04",              # Vampire_ChooseAttack
    0xC2E5E6: "Vampire_AttackList05",              # Vampire_ChooseAttack
    0xC2E5E8: "Vampire_AttackList06",              # Vampire_ChooseAttack
    0xC2E5EA: "Vampire_AttackList07",              # Vampire_ChooseAttack
    0xC2E5EC: "Vampire_AttackList08",              # Vampire_ChooseAttack
    0xC2E5F0: "Vampire_AttackList09",              # Vampire_ChooseAttack
    0xC2E5F5: "Vampire_AttackList10",              # Vampire_ChooseAttack
    0xC2E5F7: "Vampire_AttackList11",              # Vampire_ChooseAttack
    0xC2E5F9: "Vampire_AttackList12",              # Vampire_ChooseAttack
    0xC2E692: "Vampire_ActionTail00",              # goto from actions 00 01
    0xC2E712: "Vampire_ActionTail07",              # goto from actions 07
    0xC2E848: "DarkLich_StartList",                # record word 6
    0xC2E84A: "DarkLich_HitList",                  # record word 7
    0xC2E84C: "DarkLich_HitListMode1",             # DarkLich_ChooseHitList
    0xC2E84E: "DarkLich_IdleList01",               # DarkLich_ChooseIdleList
    0xC2E850: "DarkLich_IdleList02",               # DarkLich_ChooseIdleList
    0xC2E852: "DarkLich_IdleList03",               # DarkLich_ChooseIdleList
    0xC2E854: "DarkLich_IdleList04",               # DarkLich_ChooseIdleList
    0xC2E856: "DarkLich_IdleList05",               # DarkLich_ChooseIdleList
    0xC2E858: "DarkLich_IdleList06",               # DarkLich_ChooseIdleList
    0xC2E85A: "DarkLich_IdleList07",               # DarkLich_ChooseIdleList
    0xC2E85C: "DarkLich_IdleList08",               # DarkLich_ChooseIdleList
    0xC2E860: "DarkLich_IdleList09",               # DarkLich_ChooseIdleList
    0xC2E864: "DarkLich_IdleList10",               # DarkLich_ChooseIdleList
    0xC2E866: "DarkLich_IdleList15",               # DarkLich_IdleListsMode1 (pool, pool agent)
    0xC2E868: "DarkLich_IdleList11",               # DarkLich_ChooseIdleList
    0xC2E86A: "DarkLich_IdleList12",               # DarkLich_ChooseIdleList
    0xC2E86C: "DarkLich_IdleList16",               # DarkLich_IdleListsMode1Bit15 (pool, pool agent)
    0xC2E86E: "DarkLich_IdleList13",               # DarkLich_ChooseIdleList
    0xC2E870: "DarkLich_IdleList17",               # DarkLich_IdleListsMode1 (pool, pool agent)
    0xC2E872: "DarkLich_IdleList14",               # DarkLich_ChooseIdleList
    0xC2E874: "DarkLich_AttackList01",             # DarkLich_ChooseAttack
    0xC2E876: "DarkLich_AttackList02",             # DarkLich_ChooseAttack
    0xC2E878: "DarkLich_AttackList03",             # DarkLich_ChooseAttack
    0xC2E87A: "DarkLich_AttackList04",             # DarkLich_ChooseAttack
    0xC2E87C: "DarkLich_AttackList05",             # DarkLich_ChooseAttack
    0xC2E87E: "DarkLich_AttackList06",             # DarkLich_ChooseAttack
    0xC2E880: "DarkLich_AttackList07",             # DarkLich_ChooseAttack
    0xC2E882: "DarkLich_AttackList08",             # DarkLich_ChooseAttack
    0xC2E884: "DarkLich_AttackList09",             # DarkLich_ChooseAttack
    0xC2E886: "DarkLich_AttackList10",             # DarkLich_ChooseAttack
    0xC2E888: "DarkLich_AttackList11",             # DarkLich_ChooseAttack
    0xC2E88A: "DarkLich_AttackList12",             # DarkLich_ChooseAttack
    0xC2E88C: "DarkLich_AttackList13",             # DarkLich_ChooseAttack
    0xC2E88E: "DarkLich_AttackList14",             # DarkLich_ChooseAttack
    0xC2E890: "DarkLich_AttackList15",             # DarkLich_ChooseAttack
    0xC2E892: "DarkLich_AttackList16",             # DarkLich_ChooseAttack
    0xC2E894: "DarkLich_AttackList17",             # DarkLich_ChooseAttack
    0xC2EB6B: "MechRider_HitList",                 # record word 7
    0xC2EB6D: "MechRider_IdleList01",              # MechRider_ChooseIdleList
    0xC2EB6F: "MechRider_IdleList02",              # MechRider_ChooseIdleList
    0xC2EB71: "MechRider_IdleList03",              # MechRider_ChooseIdleList
    0xC2EB73: "MechRider_IdleList04",              # MechRider_ChooseIdleList
    0xC2EB75: "MechRider_AttackList01",            # MechRider_ChooseAttackSecond, MechRider_ChooseAttackThird
    0xC2EB78: "MechRider_AttackList02",            # MechRider_ChooseAttackThird
    0xC2EB7B: "MechRider_StartList",               # record word 6
    0xC2EB7E: "MechRider_AttackList03",            # MechRider_ChooseAttackFirst, MechRider_ChooseAttackSecond
    0xC2EB81: "MechRider_AttackList04",            # MechRider_ChooseAttackFirst, MechRider_ChooseAttackSecond
    0xC2EB88: "MechRider_AttackList05",            # MechRider_ChooseAttackFirst, MechRider_ChooseAttackSecond
    0xC2EB8F: "MechRider_AttackList06",            # MechRider_ChooseAttackSecond, MechRider_ChooseAttackThird
    0xC2EB91: "MechRider_AttackList07",            # MechRider_ChooseAttackSecond, MechRider_ChooseAttackThird
    0xC2EB93: "MechRider_AttackList08",            # MechRider_ChooseAttackSecond, MechRider_ChooseAttackThird
    0xC2EB96: "MechRider_AttackList09",            # MechRider_ChooseAttackSecond, MechRider_ChooseAttackThird
    0xC2EB99: "MechRider_AttackList10",            # MechRider_ChooseAttackFirst, MechRider_ChooseAttackSecond, MechRider_ChooseAttackThird
    0xC2EB9B: "MechRider_AttackList11",            # MechRider_ChooseAttackThird
    0xC2EC02: "MechRider_ActionTail00",            # goto from actions 00
    0xC2EC22: "MechRider_ActionTail02",            # goto from actions 02
    0xC2EC48: "MechRider_ActionTail06",            # goto from actions 06
    0xC2EC5E: "MechRider_ActionTail08",            # goto from actions 08
    0xC2EC7B: "MechRider_ActionTail0A",            # goto from actions 0A
    0xC2EC8E: "MechRider_ActionTail0E",            # goto from actions 0E
    0xC2ECBC: "MechRider_ActionTail13",            # goto from actions 13
    0xC2ECE5: "MechRider_ActionTail15",            # goto from actions 15
    0xC2ED23: "GreatViper_StartList",              # record word 6
    0xC2ED25: "GreatViper_HitList",                # record word 7
    0xC2ED27: "GreatViper_HitListDir1",            # GreatViper_ChooseHitList via GreatViper_HitLists C2:76DB
    0xC2ED29: "GreatViper_HitListDir3",            # GreatViper_ChooseHitList via GreatViper_HitLists C2:76DB
    0xC2ED2B: "GreatViper_HitListDir2",            # GreatViper_ChooseHitList via GreatViper_HitLists C2:76DB
    0xC2ED2D: "GreatViper_IdleList01",             # GreatViper_ChooseIdleList
    0xC2ED2F: "GreatViper_IdleList02",             # GreatViper_ChooseIdleList
    0xC2ED31: "GreatViper_IdleList03",             # GreatViper_ChooseIdleList
    0xC2ED33: "GreatViper_IdleList04",             # GreatViper_ChooseIdleList
    0xC2ED35: "GreatViper_IdleList05",             # GreatViper_ChooseIdleList
    0xC2ED37: "GreatViper_IdleList06",             # GreatViper_ChooseIdleList
    0xC2ED39: "GreatViper_IdleList07",             # GreatViper_ChooseIdleList
    0xC2ED3B: "GreatViper_IdleList08",             # GreatViper_ChooseIdleList
    0xC2ED3D: "GreatViper_AttackList01",           # GreatViper_ChooseAttack
    0xC2ED3F: "GreatViper_AttackList02",           # GreatViper_ChooseAttack
    0xC2ED41: "GreatViper_AttackList03",           # GreatViper_ChooseAttack
    0xC2ED43: "GreatViper_AttackList04",           # GreatViper_ChooseAttack
    0xC2ED45: "GreatViper_AttackList05",           # GreatViper_ChooseAttack
    0xC2ED47: "GreatViper_AttackList06",           # GreatViper_ChooseAttack
    0xC2ED49: "GreatViper_AttackList07",           # GreatViper_ChooseAttack
    0xC2ED4B: "GreatViper_AttackList08",           # GreatViper_ChooseAttack
    0xC2ED4E: "GreatViper_AttackList09",           # GreatViper_ChooseAttack
    0xC2ED51: "GreatViper_AttackList10",           # GreatViper_ChooseAttack
    0xC2ED54: "GreatViper_AttackList11",           # GreatViper_ChooseAttack
    0xC2ED57: "GreatViper_AttackList12",           # GreatViper_ChooseAttack
    0xC2ED5A: "GreatViper_AttackList13",           # GreatViper_ChooseAttack
    0xC2ED5D: "GreatViper_AttackList14",           # GreatViper_ChooseAttack
    0xC2ED60: "GreatViper_AttackList15",           # GreatViper_ChooseAttack
    0xC2ED63: "GreatViper_AttackList16",           # GreatViper_ChooseAttack
    0xC2EE5E: "GreatViper_ActionTail04",           # goto from actions 04 05 07
    0xC2EF08: "GreatViper_ActionTail19",           # goto from actions 19
    0xC2EF2B: "GreatViper_ActionTail1A",           # goto from actions 1A
    0xC2EF4E: "GreatViper_ActionTail1B",           # goto from actions 1B
    0xC2EF71: "GreatViper_ActionTail1C",           # goto from actions 1C
    0xC2F026: "Unused_Dragon_List01",              # no reader
    0xC2F028: "Dragon_StartList",                  # record word 6
    0xC2F02A: "Dragon_HitList",                    # record word 7
    0xC2F02C: "Dragon_IdleList01",                 # Dragon_ChooseIdleBlue, Dragon_ChooseIdleRed, Dragon_ChooseIdleSnow
    0xC2F02E: "Dragon_IdleList02",                 # Dragon_ChooseIdleBlue, Dragon_ChooseIdleRed, Dragon_ChooseIdleSnow
    0xC2F030: "Dragon_TurnList",                   # Dragon_TestTurn
    0xC2F032: "Dragon_IdleList03",                 # Dragon_ChooseIdleSnow, Dragon_ChooseIdleRed, Dragon_ChooseIdleBlue
    0xC2F034: "Dragon_IdleList04",                 # Dragon_ChooseIdleSnow
    0xC2F036: "Dragon_IdleList05",                 # Dragon_ChooseIdleRed
    0xC2F038: "Dragon_IdleList06",                 # Dragon_ChooseIdleBlue
    0xC2F03A: "Dragon_AttackList01",               # Dragon_ChooseAttackSnow
    0xC2F03D: "Dragon_AttackList02",               # Dragon_ChooseAttackRed
    0xC2F040: "Dragon_AttackList03",               # Dragon_ChooseAttackBlue
    0xC2F043: "Dragon_AttackList04",               # Dragon_ChooseAttackSnow
    0xC2F046: "Dragon_AttackList05",               # Dragon_ChooseAttackRed
    0xC2F049: "Dragon_AttackList06",               # Dragon_ChooseAttackBlue
    0xC2F04C: "Dragon_AttackList07",               # Dragon_ChooseAttackSnow
    0xC2F04E: "Dragon_AttackList08",               # Dragon_ChooseAttackRed
    0xC2F050: "Dragon_AttackList09",               # Dragon_ChooseAttackBlue
    0xC2F052: "Dragon_AttackList10",               # Dragon_ChooseAttackRed, Dragon_ChooseAttackBlue, Dragon_ChooseAttackSnow
    0xC2F054: "Dragon_AttackList11",               # Dragon_ChooseAttackBlue, Dragon_ChooseAttackRed, Dragon_ChooseAttackSnow
    0xC2F0C1: "Dragon_ActionTail00",               # goto from actions 00
    0xC2F115: "Dragon_ActionTail04",               # goto from actions 04 06 08 0A 0B
    0xC2F130: "Dragon_ActionTail0D",               # goto from actions 0D 0E
}

# Names given out earlier and replaced (old -> new).  A text written with the old name is
# translated by tools/formats/codeclabels.py.  The three Dark Lich lists were taken for unused
# because the pool tables that hold them (DC:E479 / E481, DarkLich_ChooseIdleList) mix list
# words with zeros, which the old run detection of the pool did not see as a list table; they
# keep their place in ROM order but are numbered after the existing idle lists.
LIST_RENAMES = {
    "Unused_DarkLich_List01": "DarkLich_IdleList15",
    "Unused_DarkLich_List02": "DarkLich_IdleList16",
    "Unused_DarkLich_List03": "DarkLich_IdleList17",
}
