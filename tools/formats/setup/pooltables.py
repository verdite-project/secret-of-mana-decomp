"""The tables of the scripted objects' constant pool (`ScriptedObj_ConstPool`, DC:E000-E7FF).

The boss and projectile routines (module bosses, src/object/bosses/) read the pool as
`lda f:$DCxxxx[,x]` (the generated source wrote `ScriptedObj_ConstPool+N`), and six move
routines pass the address of a direction table to SetupObj_AccelerateInDirection in
setupCallVector (`lda #$DC00 / sta setupCallVector+1 / lda #lo / sta setupCallVector`).  Each table starts where its reader reads it
and runs to the next table; the name comes from the reader (`python tools/show.py <routine>`):
owner = the routine's object, what = what the routine does with the entry, index = what the
routine indexes it by (targetDir, mode, spawnParam = `ParamN`, a random number, an action number).

Entries: (offset in the pool, name, kind, reader).  Kinds:

    lists   words: action-list addresses in bank C2 (written as list labels, pointer fields)
    code    words: routine addresses in bank C2 (written `NAME@XXXX`, pointer fields)
    words   plain words (speeds, offsets, sprite-script numbers, sounds, flip bits)
    bytes   plain bytes
    unread  no reader found: no label, written as bytes

A few tables overlap their neighbour in the original (an index range that runs past the next
label: Hexas_NearIdleLists is read for 8 directions, so its second half is Hexas_FarIdleLists);
the label still marks where the second reader starts.  Evidence per table: its reader, the
last column of POOL_TABLES.
"""

POOL = 0xDCE000
POOL_END = 0xDCE800

POOL_TABLES = [
    # ---- Mantis Ant / Metal Mantis (record 0; routines in object/bosses/mantis_ant.s)
    (0x000, "Mantis_IdleListsByDirection", "lists", "Mantis_ChooseIdleList [targetDir 0-7]"),
    (0x010, "Mantis_AttackListsByDirection", "lists", "Mantis_ChooseAttackAnt / Mantis_ChooseAttackMetal [targetDir], near"),
    (0x020, "Mantis_MetalFarAttackLists", "lists", "Mantis_ChooseAttackMetal [random 0-1], distance class >= 3"),
    (0x024, "Mantis_MetalMidAttackLists", "lists", "Mantis_ChooseAttackMetal [random 0-1], distance class 2"),
    (0x028, "Mantis_HomingShotSpeeds", "words", "Mantis_SpawnHomingShot: (x, y) speed [targetDir]"),
    (0x048, "HomingShot_AccelByDirection", "words", "HomingShot_Home: setupCallVector table of SetupObj_AccelerateInDirection [dir 8]"),
    # ---- Kilroy (record 2)
    (0x068, "Kilroy_IdleListsByDirection", "lists", "Kilroy_ChooseIdleList [targetDir * 2 + mode]"),
    (0x078, "Kilroy_AttackLists1", "lists", "Kilroy_ChooseAttack, first of three random tables [targetDir]"),
    (0x080, "Kilroy_AttackLists2", "lists", "Kilroy_ChooseAttack, second of three [targetDir]"),
    (0x088, "Kilroy_AttackLists3", "lists", "Kilroy_ChooseAttack, third of three [targetDir]"),
    (0x090, "Kilroy_HalfHpAttackLists1", "lists", "Kilroy_ChooseAttack at half HP, first of three [targetDir]"),
    (0x098, "Kilroy_HalfHpAttackLists2", "lists", "Kilroy_ChooseAttack at half HP, second of three [targetDir]"),
    (0x0A0, "Kilroy_HalfHpAttackLists3", "lists", "Kilroy_ChooseAttack at half HP, third of three [targetDir]"),
    (0x0A8, "KilroyTop_AnimByActionParam0", "bytes", "KilroyTop_MatchAction: sprite script (0 keep, $FF hide) [parent's currentAction], parent spawnParam 0"),
    (0x0D0, "KilroyTop_AnimByActionParam1", "bytes", "KilroyTop_MatchAction: the same for parent spawnParam 1"),
    (0x103, "KilroyTop_FlipByAction", "bytes", "KilroyTop_MatchAction: flip bits (& $C0) [parent's currentAction]"),
    # ---- Kettle Kin (record 6)
    (0x136, "KettleKin_IdleListsByDirection", "lists", "KettleKin_ChooseIdleList [targetDir * 2 + mode]"),
    (0x146, "KettleKin_AttackLists1", "lists", "KettleKin_ChooseAttack, first of two random tables [targetDir]"),
    (0x14E, "KettleKin_AttackLists2", "lists", "KettleKin_ChooseAttack, second of two [targetDir]"),
    (0x156, "KettleKin_HalfHpAttackLists1", "lists", "KettleKin_ChooseAttack at half HP, first of two [targetDir]"),
    (0x15E, "KettleKin_HalfHpAttackLists2", "lists", "KettleKin_ChooseAttack at half HP, second of two [targetDir]"),
    # ---- Minotaur / Gorgon Bull (record 1)
    (0x166, "Minotaur_NearIdleLists1", "lists", "Minotaur_ChooseIdleList, distance class < 2, 2 in 3 [targetDir]"),
    (0x16E, "Minotaur_NearIdleLists2", "lists", "Minotaur_ChooseIdleList, distance class < 2, 1 in 3 [targetDir]"),
    (0x176, "Minotaur_FarIdleLists", "lists", "Minotaur_ChooseIdleList, farther [targetDir]"),
    (0x17E, "Minotaur_HalfHpAttackLists", "lists", "Minotaur_ChooseAttack, first reaching half HP [spawnParam]"),
    (0x182, "Minotaur_CloseAttackLists", "lists", "Minotaur_ChooseAttack, distance class 0 [spawnParam * 2 + random 0-1]"),
    (0x18A, "Minotaur_NearAttackLists1", "lists", "Minotaur_ChooseAttack, class 0-1, coin flip [targetDir + (spawnParam * 16 + mode) / 2]"),
    (0x1AA, "Minotaur_NearAttackLists2", "lists", "Minotaur_ChooseAttack, class 0-1, other coin side [same index]"),
    (0x1CA, "Minotaur_AlignedAttackLists", "lists", "Minotaur_ChooseAttack, class 2+, lined up (0 = none) [same index]"),
    # ---- Aegagropilon parts (record 14)
    (0x1EA, "AegagropilonPart_AnimByActionPart0", "words", "AegagropilonPart_MatchParentAction: sprite script [parent's currentAction], part 0"),
    (0x21C, "AegagropilonPart_AnimByActionPart1", "words", "AegagropilonPart_MatchParentAction: the same for part 1"),
    # ---- Spikey Tiger / Blue Spike (record 12)
    (0x24E, "SpikeyTiger_NearIdleLists", "lists", "SpikeyTiger_ChooseIdleList, closer than 3 tiles [targetDir]"),
    (0x256, "SpikeyTiger_FarIdleLists", "lists", "SpikeyTiger_ChooseIdleList, farther [targetDir]"),
    (0x25E, "SpikeyTiger_TigerAttackLists", "lists", "SpikeyTiger_ChooseAttackTiger, mode 0 [random 0-1]"),
    (0x262, "SpikeyTiger_TigerChanceAttackLists", "lists", "SpikeyTiger_ChooseAttackTiger, mode 0, 1 in 4 [random 0-1]"),
    (0x266, "SpikeyTiger_TigerModeAttackLists", "lists", "SpikeyTiger_ChooseAttackTiger, mode non-zero [random 0-2]"),
    (0x26C, "SpikeyTiger_BlueSpikeAttackLists", "lists", "SpikeyTiger_ChooseAttackBlueSpike, as +$25E"),
    (0x270, "SpikeyTiger_BlueSpikeChanceAttackLists", "lists", "SpikeyTiger_ChooseAttackBlueSpike, as +$262"),
    (0x274, "SpikeyTiger_BlueSpikeModeAttackLists", "lists", "SpikeyTiger_ChooseAttackBlueSpike, as +$266"),
    # ---- Biting Lizard (record 5)
    (0x27A, "BitingLizard_NearLists", "lists", "BitingLizard_IdleListMode1 / BitingLizard_AttackMode1, near [targetDir]"),
    (0x282, "BitingLizard_IdleLists", "lists", "BitingLizard_IdleListMode1, 3 tiles or repeated near list [targetDir]"),
    (0x28A, "BitingLizard_FarIdleLists", "lists", "BitingLizard_IdleListMode1, farther [targetDir]"),
    (0x292, "Unused_BitingLizard_IdleLists", "lists", "Unused_BitingLizard_IdleListByDir [targetDir] (the routine is unreferenced)"),
    (0x29A, "BitingLizard_GrabLists", "lists", "BitingLizard_AttackMode1, grab (sets mode 2) [targetDir]"),
    (0x2A2, "BitingLizard_HitListsByMode", "lists", "BitingLizard_ChooseHitList [mode]"),
    (0x2A8, None, "unread", "no reader"),
    # ---- Gigas (record 3)
    (0x2A9, "Gigas_AttackListsParam0", "lists", "Gigas_ChooseAttack, spawnParam 0 [random 0-1]"),
    (0x2AD, "Gigas_AttackListsParam1", "lists", "Gigas_ChooseAttack, spawnParam 1 [random 0-1]"),
    (0x2B1, "Gigas_AttackListsParam2", "lists", "Gigas_ChooseAttack, spawnParam 2 [random 0-2]"),
    (0x2B7, "Gigas_ChanceAttackLists", "lists", "Gigas_ChooseAttack, 1 in 3 [spawnParam]"),
    (0x2BD, "Gigas_CloseAttackLists", "lists", "Gigas_ChooseAttack, direction 1 and distance class < 3 [spawnParam]"),
    (0x2C3, "GigasOrb_CenterOffsets", "words", "Gigas_SpawnOrbs: (x, y) centre offset [orb 0-5] -> params+6 / +8"),
    (0x2DB, "GigasOrb_StartAnglesX", "words", "Gigas_SpawnOrbs: start angle of the sine (x) [orb] -> params"),
    (0x2E7, "GigasOrb_StartAnglesY", "words", "Gigas_SpawnOrbs: start angle of the cosine (y) [orb] -> params+2"),
    (0x2F3, "Gigas_ChaseAccelByDirection", "words", "Gigas_ChaseTarget: setupCallVector table of SetupObj_AccelerateInDirection [dir 8]"),
    (0x313, None, "unread", "no reader"),
    # ---- Hexas (record 9)
    (0x314, "Hexas_NearIdleLists", "lists", "Hexas_ChooseIdleList, closer than 6 tiles [targetDir 0-7: runs through +$31C]"),
    (0x31C, "Hexas_FarIdleLists", "lists", "Hexas_ChooseIdleList, 8 tiles or more [targetDir 0-7]"),
    (0x324, "Hexas_RandomAttackLists", "lists", "Hexas_ChooseAttack, mode bit 15 [random 0-4]"),
    (0x32E, "Hexas_AttackListsMode0", "lists", "Hexas_AttackMode0 [random 0-1]"),
    (0x332, "Hexas_AttackListsMode1", "lists", "Hexas_AttackMode1 [random 0-2]"),
    (0x338, "Hexas_AttackListsMode2", "lists", "Hexas_AttackMode2 [random 0-2]"),
    (0x33E, "Hexas_AttackListsMode3", "lists", "Hexas_AttackMode3 [random 0-2]"),
    (0x344, "Hexas_AttackListsMode4", "lists", "Hexas_AttackMode4 [random 0-2]"),
    (0x34A, "HexasPart_ParentOffsets", "bytes", "HexasPart_MatchParentFrame: parent's pieceXOffset low byte to look up (4)"),
    (0x34E, "HexasPart_AnimByParentOffset", "words", "HexasPart_MatchParentFrame: sprite script [index found]"),
    # ---- Spring Beak / Axe Beak (record 13)
    (0x356, "SpringBeak_IdleListsByDirection", "lists", "SpringBeak_IdleListMode0/1/2, 1 in 2 [targetDir 0-7]"),
    (0x366, "SpringBeak_RandomIdleLists", "lists", "SpringBeak_IdleListMode0 [random 0-5]"),
    (0x372, "SpringBeak_IdleListsByMode", "lists", "SpringBeak_IdleListMode1 [mode bits 0-3]"),
    (0x37E, "SpringBeak_SpringAttackLists", "lists", "SpringBeak_ChooseAttackSpring [random 0-3]"),
    (0x386, "SpringBeak_SpringStatusAttackLists", "lists", "SpringBeak_ChooseAttackSpring, 1 in 3 when the target's status is clear [random 0-1]"),
    (0x38A, "SpringBeak_AxeAttackLists", "lists", "SpringBeak_ChooseAttackAxe [random 0-6]"),
    (0x398, "SpringBeak_SpringLeapPoint0", "words", "SpringBeak_GetLeapPointSpring / SnapToLeapPointSpring: (x, y) in mode 0"),
    (0x39C, "SpringBeak_AxeLeapPoint0", "words", "SpringBeak_GetLeapPointAxe / SnapToLeapPointAxe: (x, y) in mode 0"),
    (0x3A0, "SpringBeak_SpringLeapPoints", "words", "SpringBeak_GetLeapPointSpring: (x, y) [mode bits 0-3], mode bit 5 clear"),
    (0x3B8, "SpringBeak_AxeLeapPoints", "words", "SpringBeak_GetLeapPointAxe: (x, y) [mode bits 0-3], mode bit 5 clear"),
    (0x3D0, "SpringBeak_SpringLeapPointsBit5", "words", "SpringBeak_GetLeapPointSpring: (x, y) [mode bits 0-3], mode bit 5 set"),
    (0x3D8, "SpringBeak_AxeLeapPointsBit5", "words", "SpringBeak_GetLeapPointAxe: (x, y) [mode bits 0-3], mode bit 5 set"),
    # ---- Vampire (record 4)
    (0x3E0, "Vampire_IdleListsByDirection", "lists", "Vampire_ChooseIdleList, mode 0 [targetDir]"),
    (0x3E8, "Vampire_AttackListsByDirection", "lists", "Vampire_ChooseAttack, mode 0, near, targetDir not 3 [targetDir 0-2]"),
    (0x3EE, "Vampire_AttackListsParam0", "lists", "Vampire_ChooseAttack, mode non-zero, spawnParam 0 [random 0-2]"),
    (0x3F4, "Vampire_AttackListsParam1", "lists", "Vampire_ChooseAttack, mode non-zero, spawnParam non-zero [random 0-5]"),
    (0x400, "Vampire_AccelByDirection", "words", "Vampire_AccelerateTowardTarget: x, y acceleration as 16.16 (4 words) [dir 4]"),
    (0x420, "Vampire_SteerSpeeds", "words", "Vampire_SteerTowardTarget: (x, y) speed [dir 8]"),
    (0x440, "VampireShot_SpeedByDirection", "words", "Vampire_SpawnShot (x, y) start speed [targetDir]; VampireShot_Home: setupCallVector table [dir 8]"),
    (0x460, None, "unread", "no reader"),
    # ---- Dark Lich (record 8)
    (0x461, "DarkLich_NearIdleLists", "lists", "DarkLich_ChooseIdleList, mode bit 0 clear, closer than 8 tiles [targetDir]"),
    (0x469, "DarkLich_FarIdleLists", "lists", "DarkLich_ChooseIdleList, mode bit 0 clear, farther [targetDir]"),
    (0x471, "DarkLich_IdlePairMode1", "lists", "DarkLich_ChooseIdleList, mode bit 0 set, bit 15 clear, entry 0 below [random 0-1]"),
    (0x475, "DarkLich_IdlePairMode1Bit15", "lists", "DarkLich_ChooseIdleList, mode bits 0 and 15 set, entry 0 below [random 0-1]"),
    (0x479, "DarkLich_IdleListsMode1", "lists", "DarkLich_ChooseIdleList, mode bit 0 set, bit 15 clear [targetDir] (0 = the pair)"),
    (0x481, "DarkLich_IdleListsMode1Bit15", "lists", "DarkLich_ChooseIdleList, mode bits 0 and 15 set [targetDir] (0 = the pair)"),
    (0x489, "DarkLich_AttackLists1", "lists", "DarkLich_ChooseAttack, bit 15 cleared by the toggle [random 0-6]"),
    (0x497, "DarkLich_AttackLists2", "lists", "DarkLich_ChooseAttack, bit 15 set by the toggle [random 0-8]"),
    (0x4A9, "DarkLichPart_AnimByAction", "words", "DarkLichPart_MatchParentAction: sprite script [parent's currentAction]"),
    # ---- Mech Rider (record 7): spawnParam 0/1/2 = MechRider_ChooseAttackFirst/Second/Third
    (0x4F9, "MechRider_FirstAttackLists", "lists", "MechRider_ChooseAttackFirst: above right, above left, right, left"),
    (0x501, "MechRider_SecondAboveRightLists", "lists", "MechRider_ChooseAttackSecond, target above, to the right [random 0-2]"),
    (0x507, "MechRider_SecondAboveLeftLists", "lists", "MechRider_ChooseAttackSecond, target above, to the left [random 0-2]"),
    (0x50D, "MechRider_SecondRightLists", "lists", "MechRider_ChooseAttackSecond, to the right [random 0-1 at damage level >= 2]"),
    (0x511, "MechRider_SecondLeftLists", "lists", "MechRider_ChooseAttackSecond, to the left [the same]"),
    (0x515, "MechRider_ThirdAboveRightLists", "lists", "MechRider_ChooseAttackThird, target above, to the right [random 0-1]"),
    (0x519, "MechRider_ThirdAboveLeftLists", "lists", "MechRider_ChooseAttackThird, target above, to the left [random 0-1]"),
    (0x51D, "MechRider_ThirdRightLists", "lists", "MechRider_ChooseAttackThird, to the right: damage level < 2, >= 2"),
    (0x521, "MechRider_ThirdLeftLists", "lists", "MechRider_ChooseAttackThird, to the left: damage level < 2, >= 2"),
    (0x525, "MechRiderShot_AnimByDirection", "words", "MechRiderShot_Home: sprite script [dir 8 of its speed]"),
    (0x535, "MechRiderShot_FlipByDirection", "words", "MechRiderShot_Home: flip bits [dir 8 of its speed]"),
    (0x545, "MechRiderShot_AccelByDirection", "words", "MechRiderShot_Home: setupCallVector table of SetupObj_AccelerateInDirection [dir 8]"),
    (0x565, None, "unread", "no reader"),
    # ---- Great Viper (record 10)
    (0x567, "GreatViper_IdleListsByDirection", "lists", "GreatViper_ChooseIdleList, after aiming [new targetDir]"),
    (0x56F, "GreatViper_StayIdleLists", "lists", "GreatViper_ChooseIdleList, 1 in 4, no new aim [current targetDir]"),
    (0x577, "GreatViper_AttackListsByDirection", "lists", "GreatViper_ChooseAttack, spawnParam 0 [targetDir]"),
    (0x57F, "GreatViper_AttackListsParam1", "lists", "GreatViper_ChooseAttack, spawnParam non-zero [random 0-2]"),
    (0x585, "GreatViper_CloseAttackLists", "lists", "GreatViper_ChooseAttack, spawnParam 0, closer than 3 tiles [targetDir]"),
    (0x58D, "GreatViper_CloseAttackListsParam1", "lists", "GreatViper_ChooseAttack, spawnParam non-zero, closer than 3 tiles [targetDir]"),
    (0x595, "GreatViperSegment_FlipByDirection", "words", "GreatViperSegment_FaceLeader: flip bits [dir 4 to the leader]"),
    (0x59D, "GreatViperTail_FlipByDirection", "words", "GreatViperTail_FaceLeader: flip bits [faceDir]"),
    (0x5A5, "GreatViperTail_AnimByDirectionParam0", "words", "GreatViperTail_FaceLeader: sprite script [faceDir], spawnParam 0"),
    (0x5AD, "GreatViperTail_AnimByDirectionParam1", "words", "GreatViperTail_FaceLeader: sprite script [faceDir], spawnParam 1"),
    # ---- Dragons (record 11)
    (0x5B5, "Dragon_IdleListsByDirection", "lists", "Dragon_ChooseIdleSnow / Red / Blue [targetDir 0-7]"),
    (0x5C5, "Dragon_SnowAttackLists", "lists", "Dragon_ChooseAttackSnow, other directions [random 0-2]"),
    (0x5CB, "Dragon_RedAttackLists", "lists", "Dragon_ChooseAttackRed, other directions [random 0-2]"),
    (0x5D1, "Dragon_BlueAttackLists", "lists", "Dragon_ChooseAttackBlue, other directions [random 0-2]"),
    (0x5D7, "Dragon_AttackListsDir1To3", "lists", "Dragon_ChooseAttackSnow / Red / Blue, targetDir 1-3 [random 0-1]"),
    (0x5DB, "Dragon_AccelByDirection", "words", "Dragon_MoveAccelerating: setupCallVector table of SetupObj_AccelerateInDirection [targetDir]"),
    # ---- Tropicallo and its Bramblers (object/bosses/tropicallo.s, brambler.s)
    (0x5FB, "Tropicallo_FlipByDirection", "words", "Tropicallo_Ready: flip bits [dir 8 to the nearest character]"),
    (0x60B, None, "unread", "no reader"),
    (0x62B, "Brambler_VineTileByDirection", "bytes", "Brambler_AimVineSegment: tile byte [direction]"),
    (0x633, "Brambler_BentVineTiles", "bytes", "Brambler_BendLastSegment: bent tile byte [direction nibble / 2]"),
    (0x637, "Brambler_StraightVineTiles", "bytes", "Brambler_RetractVine: straight tile byte [direction nibble / 2]"),
    (0x63B, "Brambler_VineAttrByDirection", "bytes", "Brambler_AimVineSegment: tile high byte with flip bits [direction]"),
    (0x643, "Brambler_VineSteps", "words", "Brambler_StepVineEnd: (x, y) step of the vine end [tile nibble * 2]"),
    (0x653, "Brambler_VinePieceOffsets", "words", "Brambler_AimVineSegment: (x, y) offset of the piece [tile nibble * 2]"),
    (0x663, "TropicalloShot_AccelByDirection", "words", "TropicalloShot_Chase: setupCallVector table of SetupObj_AccelerateInDirection [dir 8]"),
    # ---- projectiles (SetupObj_SpawnProjectile, action op $0F), one entry per kind 0-30
    (0x683, "Projectile_HandlersByKind", "code", "SetupObj_SpawnProjectile: record handler [kind]"),
    (0x6C1, "Projectile_PaletteIds", "words", "SetupObj_SpawnProjectile: paletteId [kind]"),
    (0x6FF, "Projectile_StartAnims", "words", "Projectile_Start / ProjectilePull_Start / ProjectileNoCellTiles_Start: sprite script [kind]"),
    (0x73D, "Projectile_HitAnims", "words", "Projectile_ShowOnTarget: sprite script [kind]"),
    (0x77B, "Projectile_StartSounds", "words", "Projectile_PlayStartSound: sound effect, 0 = none [kind]"),
    (0x7B9, "Projectile_HitSounds", "words", "Projectile_PlayHitSound: sound effect, 0 = none [kind]"),
    (0x7F7, None, "unread", "no reader ($FF and one $00 to the end of the pool)"),
]

# Action-list tables inside a boss block of bank C2 (the trailing word tables after the action
# scripts, actions.py `list_table_XXXX`) that their readers enter in the middle: (address, name,
# reader). The codec text puts these labels inside the table, so the generated source names them.
LIST_TABLE_SPLITS = [
    (0xC2DADA, "Aegagropilon_WallAttackLists",
     "Aegagropilon_AttackMode0 C2:5235: combatFlags bit 6 (COMBAT_FLAG_WALL) set, target status clear [random 0-1]"),
    (0xC2DADE, "Aegagropilon_FirstAttackListsMode1",
     "Aegagropilon_AttackMode1 C2:5264: the first time (sets mode bit 15) [random 0-3]"),
    (0xC2DAE6, "Aegagropilon_HitListsByMode", "Aegagropilon_ChooseHitList C2:5272 [low byte of mode]"),
]
LIST_TABLE_SPLIT_NAMES = {a: name for a, name, _ in LIST_TABLE_SPLITS}

POOL_NAMES = {name for _, name, _, _ in POOL_TABLES if name} | set(LIST_TABLE_SPLIT_NAMES.values())


def spans():
    """[(start address, end address, name, kind, reader)] in address order."""
    out = []
    for k, (o, name, kind, note) in enumerate(POOL_TABLES):
        end = POOL_TABLES[k + 1][0] if k + 1 < len(POOL_TABLES) else POOL_END - POOL
        out.append((POOL + o, POOL + end, name, kind, note))
    return out
