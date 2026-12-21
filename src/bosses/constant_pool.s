; bosses/constant_pool.s
; DC:E000-DC:E800
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC_2"

.export ScriptedObj_ConstPool, Mantis_AttackListsByDirection, Mantis_MetalFarAttackLists
.export Mantis_MetalMidAttackLists, Mantis_HomingShotSpeeds, HomingShot_AccelByDirection
.export Kilroy_IdleListsByDirection, Kilroy_AttackLists1, Kilroy_AttackLists2, Kilroy_AttackLists3
.export Kilroy_HalfHpAttackLists1, Kilroy_HalfHpAttackLists2, Kilroy_HalfHpAttackLists3
.export KilroyTop_AnimByActionParam0, KilroyTop_AnimByActionParam1, KilroyTop_FlipByAction
.export KettleKin_IdleListsByDirection, KettleKin_AttackLists1, KettleKin_AttackLists2
.export KettleKin_HalfHpAttackLists1, KettleKin_HalfHpAttackLists2, Minotaur_NearIdleLists1
.export Minotaur_NearIdleLists2, Minotaur_FarIdleLists, Minotaur_HalfHpAttackLists
.export Minotaur_CloseAttackLists, Minotaur_NearAttackLists1, Minotaur_NearAttackLists2
.export Minotaur_AlignedAttackLists, AegagropilonPart_AnimByActionPart0
.export AegagropilonPart_AnimByActionPart1, SpikeyTiger_NearIdleLists, SpikeyTiger_FarIdleLists
.export SpikeyTiger_TigerAttackLists, SpikeyTiger_TigerChanceAttackLists
.export SpikeyTiger_TigerModeAttackLists, SpikeyTiger_BlueSpikeAttackLists
.export SpikeyTiger_BlueSpikeChanceAttackLists, SpikeyTiger_BlueSpikeModeAttackLists
.export BitingLizard_NearLists, BitingLizard_IdleLists, BitingLizard_FarIdleLists
.export Unused_BitingLizard_IdleLists, BitingLizard_GrabLists, BitingLizard_HitListsByMode
.export Gigas_AttackListsParam0, Gigas_AttackListsParam1, Gigas_AttackListsParam2
.export Gigas_ChanceAttackLists, Gigas_CloseAttackLists, GigasOrb_CenterOffsets
.export GigasOrb_StartAnglesX, GigasOrb_StartAnglesY, Gigas_ChaseAccelByDirection
.export Hexas_NearIdleLists, Hexas_FarIdleLists, Hexas_RandomAttackLists, Hexas_AttackListsMode0
.export Hexas_AttackListsMode1, Hexas_AttackListsMode2, Hexas_AttackListsMode3
.export Hexas_AttackListsMode4, HexasPart_ParentOffsets, HexasPart_AnimByParentOffset
.export SpringBeak_IdleListsByDirection, SpringBeak_RandomIdleLists, SpringBeak_IdleListsByMode
.export SpringBeak_SpringAttackLists, SpringBeak_SpringStatusAttackLists, SpringBeak_AxeAttackLists
.export SpringBeak_SpringLeapPoint0, SpringBeak_AxeLeapPoint0, SpringBeak_SpringLeapPoints
.export SpringBeak_AxeLeapPoints, SpringBeak_SpringLeapPointsBit5, SpringBeak_AxeLeapPointsBit5
.export Vampire_IdleListsByDirection, Vampire_AttackListsByDirection, Vampire_AttackListsParam0
.export Vampire_AttackListsParam1, Vampire_AccelByDirection, Vampire_SteerSpeeds
.export VampireShot_SpeedByDirection, DarkLich_NearIdleLists, DarkLich_FarIdleLists
.export DarkLich_IdlePairMode1, DarkLich_IdlePairMode1Bit15, DarkLich_IdleListsMode1
.export DarkLich_IdleListsMode1Bit15, DarkLich_AttackLists1, DarkLich_AttackLists2
.export DarkLichPart_AnimByAction, MechRider_FirstAttackLists, MechRider_SecondAboveRightLists
.export MechRider_SecondAboveLeftLists, MechRider_SecondRightLists, MechRider_SecondLeftLists
.export MechRider_ThirdAboveRightLists, MechRider_ThirdAboveLeftLists, MechRider_ThirdRightLists
.export MechRider_ThirdLeftLists, MechRiderShot_AnimByDirection, MechRiderShot_FlipByDirection
.export MechRiderShot_AccelByDirection, GreatViper_IdleListsByDirection, GreatViper_StayIdleLists
.export GreatViper_AttackListsByDirection, GreatViper_AttackListsParam1, GreatViper_CloseAttackLists
.export GreatViper_CloseAttackListsParam1, GreatViperSegment_FlipByDirection
.export GreatViperTail_FlipByDirection, GreatViperTail_AnimByDirectionParam0
.export GreatViperTail_AnimByDirectionParam1, Dragon_IdleListsByDirection, Dragon_SnowAttackLists
.export Dragon_RedAttackLists, Dragon_BlueAttackLists, Dragon_AttackListsDir1To3
.export Dragon_AccelByDirection, Tropicallo_FlipByDirection, Brambler_VineTileByDirection
.export Brambler_BentVineTiles, Brambler_StraightVineTiles, Brambler_VineAttrByDirection
.export Brambler_VineSteps, Brambler_VinePieceOffsets, TropicalloShot_AccelByDirection
.export Projectile_HandlersByKind, Projectile_PaletteIds, Projectile_StartAnims, Projectile_HitAnims
.export Projectile_StartSounds, Projectile_HitSounds

ScriptedObj_ConstPool:
    .addr .loword(Mantis_IdleList03)
    .addr .loword(Mantis_IdleList03)
    .addr .loword(Mantis_IdleList04)
    .addr .loword(Mantis_IdleList02)
    .addr .loword(Mantis_IdleList02)
    .addr .loword(Mantis_IdleList07)
    .addr .loword(Mantis_IdleList05)
    .addr .loword(Mantis_IdleList08)

Mantis_AttackListsByDirection:
    .addr .loword(Mantis_AttackList02)
    .addr .loword(Mantis_AttackList02)
    .addr .loword(Mantis_AttackList01)
    .addr .loword(Mantis_AttackList03)
    .addr .loword(Mantis_AttackList03)
    .addr .loword(Mantis_AttackList01)
    .addr .loword(Mantis_AttackList01)
    .addr .loword(Mantis_AttackList01)

Mantis_MetalFarAttackLists:
    .addr .loword(Mantis_AttackList09)
    .addr .loword(Mantis_AttackList08)

Mantis_MetalMidAttackLists:
    .addr .loword(Mantis_AttackList07)
    .addr .loword(Mantis_AttackList07)

Mantis_HomingShotSpeeds:
    .incbin "assets/setup/boss_pool.bin", $28, $20

HomingShot_AccelByDirection:
    .incbin "assets/setup/boss_pool.bin", $48, $20

Kilroy_IdleListsByDirection:
    .addr .loword(Kilroy_IdleList04)
    .addr .loword(Kilroy_IdleList01)
    .addr .loword(Kilroy_IdleList03)
    .addr .loword(Kilroy_IdleList02)
    .addr .loword(Kilroy_IdleList08)
    .addr .loword(Kilroy_IdleList05)
    .addr .loword(Kilroy_IdleList07)
    .addr .loword(Kilroy_IdleList06)

Kilroy_AttackLists1:
    .addr .loword(Kilroy_AttackList04)
    .addr .loword(Kilroy_AttackList01)
    .addr .loword(Kilroy_AttackList03)
    .addr .loword(Kilroy_AttackList02)

Kilroy_AttackLists2:
    .addr .loword(Kilroy_AttackList08)
    .addr .loword(Kilroy_AttackList05)
    .addr .loword(Kilroy_AttackList07)
    .addr .loword(Kilroy_AttackList06)

Kilroy_AttackLists3:
    .addr .loword(Kilroy_AttackList09)
    .addr .loword(Kilroy_AttackList09)
    .addr .loword(Kilroy_AttackList09)
    .addr .loword(Kilroy_AttackList09)

Kilroy_HalfHpAttackLists1:
    .addr .loword(Kilroy_AttackList14)
    .addr .loword(Kilroy_AttackList11)
    .addr .loword(Kilroy_AttackList13)
    .addr .loword(Kilroy_AttackList12)

Kilroy_HalfHpAttackLists2:
    .addr .loword(Kilroy_AttackList18)
    .addr .loword(Kilroy_AttackList15)
    .addr .loword(Kilroy_AttackList17)
    .addr .loword(Kilroy_AttackList16)

Kilroy_HalfHpAttackLists3:
    .addr .loword(Kilroy_AttackList19)
    .addr .loword(Kilroy_AttackList19)
    .addr .loword(Kilroy_AttackList19)
    .addr .loword(Kilroy_AttackList19)

KilroyTop_AnimByActionParam0:
    .incbin "assets/setup/boss_pool.bin", $A8, $28

KilroyTop_AnimByActionParam1:
    .incbin "assets/setup/boss_pool.bin", $D0, $33

KilroyTop_FlipByAction:
    .incbin "assets/setup/boss_pool.bin", $103, $33

KettleKin_IdleListsByDirection:
    .addr .loword(KettleKin_IdleList04)
    .addr .loword(KettleKin_IdleList01)
    .addr .loword(KettleKin_IdleList03)
    .addr .loword(KettleKin_IdleList02)
    .addr .loword(KettleKin_IdleList08)
    .addr .loword(KettleKin_IdleList05)
    .addr .loword(KettleKin_IdleList07)
    .addr .loword(KettleKin_IdleList06)

KettleKin_AttackLists1:
    .addr .loword(KettleKin_AttackList04)
    .addr .loword(KettleKin_AttackList01)
    .addr .loword(KettleKin_AttackList03)
    .addr .loword(KettleKin_AttackList02)

KettleKin_AttackLists2:
    .addr .loword(KettleKin_AttackList05)
    .addr .loword(KettleKin_AttackList05)
    .addr .loword(KettleKin_AttackList05)
    .addr .loword(KettleKin_AttackList05)

KettleKin_HalfHpAttackLists1:
    .addr .loword(KettleKin_AttackList11)
    .addr .loword(KettleKin_AttackList08)
    .addr .loword(KettleKin_AttackList10)
    .addr .loword(KettleKin_AttackList09)

KettleKin_HalfHpAttackLists2:
    .addr .loword(KettleKin_AttackList12)
    .addr .loword(KettleKin_AttackList12)
    .addr .loword(KettleKin_AttackList12)
    .addr .loword(KettleKin_AttackList12)

Minotaur_NearIdleLists1:
    .addr .loword(Minotaur_IdleList12)
    .addr .loword(Minotaur_IdleList09)
    .addr .loword(Minotaur_IdleList11)
    .addr .loword(Minotaur_IdleList10)

Minotaur_NearIdleLists2:
    .addr .loword(Minotaur_IdleList04)
    .addr .loword(Minotaur_IdleList01)
    .addr .loword(Minotaur_IdleList03)
    .addr .loword(Minotaur_IdleList02)

Minotaur_FarIdleLists:
    .addr .loword(Minotaur_IdleList08)
    .addr .loword(Minotaur_IdleList05)
    .addr .loword(Minotaur_IdleList07)
    .addr .loword(Minotaur_IdleList06)

Minotaur_HalfHpAttackLists:
    .addr .loword(Minotaur_AttackList02)
    .addr .loword(Minotaur_AttackList01)

Minotaur_CloseAttackLists:
    .addr .loword(Minotaur_AttackList25)
    .addr .loword(Minotaur_AttackList25)
    .addr .loword(Minotaur_AttackList25)
    .addr .loword(Minotaur_AttackList26)

Minotaur_NearAttackLists1:
    .addr .loword(Minotaur_AttackList16)
    .addr .loword(Minotaur_AttackList13)
    .addr .loword(Minotaur_AttackList15)
    .addr .loword(Minotaur_AttackList14)
    .addr .loword(Minotaur_AttackList10)
    .addr .loword(Minotaur_AttackList07)
    .addr .loword(Minotaur_AttackList09)
    .addr .loword(Minotaur_AttackList08)
    .addr .loword(Minotaur_AttackList16)
    .addr .loword(Minotaur_AttackList13)
    .addr .loword(Minotaur_AttackList15)
    .addr .loword(Minotaur_AttackList14)
    .addr .loword(Minotaur_AttackList20)
    .addr .loword(Minotaur_AttackList17)
    .addr .loword(Minotaur_AttackList19)
    .addr .loword(Minotaur_AttackList18)

Minotaur_NearAttackLists2:
    .addr .loword(Minotaur_AttackList06)
    .addr .loword(Minotaur_AttackList03)
    .addr .loword(Minotaur_AttackList05)
    .addr .loword(Minotaur_AttackList04)
    .addr .loword(Minotaur_AttackList10)
    .addr .loword(Minotaur_AttackList07)
    .addr .loword(Minotaur_AttackList09)
    .addr .loword(Minotaur_AttackList08)
    .addr .loword(Minotaur_AttackList06)
    .addr .loword(Minotaur_AttackList03)
    .addr .loword(Minotaur_AttackList05)
    .addr .loword(Minotaur_AttackList04)
    .addr .loword(Minotaur_AttackList10)
    .addr .loword(Minotaur_AttackList07)
    .addr .loword(Minotaur_AttackList09)
    .addr .loword(Minotaur_AttackList08)

Minotaur_AlignedAttackLists:
    .incbin "assets/setup/boss_pool.bin", $1CA, $8
    .addr .loword(Minotaur_AttackList10)
    .addr .loword(Minotaur_AttackList07)
    .addr .loword(Minotaur_AttackList09)
    .addr .loword(Minotaur_AttackList08)
    .addr .loword(Minotaur_AttackList10)
    .addr .loword(Minotaur_AttackList07)
    .addr .loword(Minotaur_AttackList09)
    .addr .loword(Minotaur_AttackList08)
    .addr .loword(Minotaur_AttackList24)
    .addr .loword(Minotaur_AttackList21)
    .addr .loword(Minotaur_AttackList23)
    .addr .loword(Minotaur_AttackList22)

AegagropilonPart_AnimByActionPart0:
    .incbin "assets/setup/boss_pool.bin", $1EA, $32

AegagropilonPart_AnimByActionPart1:
    .incbin "assets/setup/boss_pool.bin", $21C, $32

SpikeyTiger_NearIdleLists:
    .addr .loword(SpikeyTiger_IdleList03)
    .addr .loword(SpikeyTiger_IdleList01)
    .addr .loword(SpikeyTiger_IdleList04)
    .addr .loword(SpikeyTiger_IdleList02)

SpikeyTiger_FarIdleLists:
    .addr .loword(SpikeyTiger_IdleList04)
    .addr .loword(SpikeyTiger_IdleList01)
    .addr .loword(SpikeyTiger_IdleList03)
    .addr .loword(SpikeyTiger_IdleList02)

SpikeyTiger_TigerAttackLists:
    .addr .loword(SpikeyTiger_AttackList05)
    .addr .loword(SpikeyTiger_AttackList06)

SpikeyTiger_TigerChanceAttackLists:
    .addr .loword(SpikeyTiger_AttackList09)
    .addr .loword(SpikeyTiger_AttackList10)

SpikeyTiger_TigerModeAttackLists:
    .addr .loword(SpikeyTiger_AttackList03)
    .addr .loword(SpikeyTiger_AttackList01)
    .addr .loword(SpikeyTiger_AttackList03)

SpikeyTiger_BlueSpikeAttackLists:
    .addr .loword(SpikeyTiger_AttackList05)
    .addr .loword(SpikeyTiger_AttackList06)

SpikeyTiger_BlueSpikeChanceAttackLists:
    .addr .loword(SpikeyTiger_AttackList13)
    .addr .loword(SpikeyTiger_AttackList14)

SpikeyTiger_BlueSpikeModeAttackLists:
    .addr .loword(SpikeyTiger_AttackList02)
    .addr .loword(SpikeyTiger_AttackList04)
    .addr .loword(SpikeyTiger_AttackList12)

BitingLizard_NearLists:
    .addr .loword(BitingLizard_AttackList03)
    .addr .loword(BitingLizard_AttackList02)
    .addr .loword(BitingLizard_AttackList04)
    .addr .loword(BitingLizard_AttackList01)

BitingLizard_IdleLists:
    .addr .loword(BitingLizard_IdleList06)
    .addr .loword(BitingLizard_IdleList03)
    .addr .loword(BitingLizard_IdleList05)
    .addr .loword(BitingLizard_IdleList04)

BitingLizard_FarIdleLists:
    .addr .loword(BitingLizard_IdleList10)
    .addr .loword(BitingLizard_IdleList07)
    .addr .loword(BitingLizard_IdleList09)
    .addr .loword(BitingLizard_IdleList08)

Unused_BitingLizard_IdleLists:
    .addr .loword(BitingLizard_IdleList11)
    .addr .loword(BitingLizard_IdleList11)
    .addr .loword(BitingLizard_IdleList11)
    .addr .loword(BitingLizard_IdleList11)

BitingLizard_GrabLists:
    .addr .loword(BitingLizard_AttackList10)
    .addr .loword(BitingLizard_AttackList07)
    .addr .loword(BitingLizard_AttackList09)
    .addr .loword(BitingLizard_AttackList08)

BitingLizard_HitListsByMode:
    .addr .loword(BitingLizard_HitList)
    .addr .loword(BitingLizard_HitListMode1)
    .addr .loword(BitingLizard_HitListMode2)
    .incbin "assets/setup/boss_pool.bin", $2A8, $1

Gigas_AttackListsParam0:
    .addr .loword(Gigas_AttackList03)
    .addr .loword(Gigas_AttackList04)

Gigas_AttackListsParam1:
    .addr .loword(Gigas_AttackList01)
    .addr .loword(Gigas_AttackList02)

Gigas_AttackListsParam2:
    .addr .loword(Gigas_AttackList05)
    .addr .loword(Gigas_AttackList06)
    .addr .loword(Gigas_AttackList13)

Gigas_ChanceAttackLists:
    .addr .loword(Gigas_AttackList09)
    .addr .loword(Gigas_AttackList08)
    .addr .loword(Gigas_AttackList07)

Gigas_CloseAttackLists:
    .addr .loword(Gigas_AttackList10)
    .addr .loword(Gigas_AttackList11)
    .addr .loword(Gigas_AttackList12)

GigasOrb_CenterOffsets:
    .incbin "assets/setup/boss_pool.bin", $2C3, $18

GigasOrb_StartAnglesX:
    .incbin "assets/setup/boss_pool.bin", $2DB, $C

GigasOrb_StartAnglesY:
    .incbin "assets/setup/boss_pool.bin", $2E7, $C

Gigas_ChaseAccelByDirection:
    .incbin "assets/setup/boss_pool.bin", $2F3, $21

Hexas_NearIdleLists:
    .addr .loword(Hexas_IdleList03)
    .addr .loword(Hexas_IdleList01)
    .addr .loword(Hexas_IdleList04)
    .addr .loword(Hexas_IdleList02)

Hexas_FarIdleLists:
    .addr .loword(Hexas_IdleList04)
    .addr .loword(Hexas_IdleList02)
    .addr .loword(Hexas_IdleList03)
    .addr .loword(Hexas_IdleList01)

Hexas_RandomAttackLists:
    .addr .loword(Hexas_AttackList01)
    .addr .loword(Hexas_AttackList02)
    .addr .loword(Hexas_AttackList03)
    .addr .loword(Hexas_AttackList04)
    .addr .loword(Hexas_AttackList05)

Hexas_AttackListsMode0:
    .addr .loword(Hexas_AttackList06)
    .addr .loword(Hexas_AttackList19)

Hexas_AttackListsMode1:
    .addr .loword(Hexas_AttackList09)
    .addr .loword(Hexas_AttackList13)
    .addr .loword(Hexas_AttackList17)

Hexas_AttackListsMode2:
    .addr .loword(Hexas_AttackList08)
    .addr .loword(Hexas_AttackList12)
    .addr .loword(Hexas_AttackList16)

Hexas_AttackListsMode3:
    .addr .loword(Hexas_AttackList07)
    .addr .loword(Hexas_AttackList11)
    .addr .loword(Hexas_AttackList15)

Hexas_AttackListsMode4:
    .addr .loword(Hexas_AttackList10)
    .addr .loword(Hexas_AttackList14)
    .addr .loword(Hexas_AttackList18)

HexasPart_ParentOffsets:
    .incbin "assets/setup/boss_pool.bin", $34A, $4

HexasPart_AnimByParentOffset:
    .incbin "assets/setup/boss_pool.bin", $34E, $8

SpringBeak_IdleListsByDirection:
    .addr .loword(SpringBeak_IdleList02)
    .addr .loword(SpringBeak_IdleList02)
    .addr .loword(SpringBeak_IdleList02)
    .addr .loword(SpringBeak_IdleList01)
    .addr .loword(SpringBeak_IdleList01)
    .addr .loword(SpringBeak_IdleList01)
    .addr .loword(SpringBeak_IdleList01)
    .addr .loword(SpringBeak_IdleList02)

SpringBeak_RandomIdleLists:
    .addr .loword(SpringBeak_IdleList03)
    .addr .loword(SpringBeak_IdleList04)
    .addr .loword(SpringBeak_IdleList05)
    .addr .loword(SpringBeak_IdleList06)
    .addr .loword(SpringBeak_IdleList07)
    .addr .loword(SpringBeak_IdleList08)

SpringBeak_IdleListsByMode:
    .addr .loword(SpringBeak_IdleList09)
    .addr .loword(SpringBeak_IdleList10)
    .addr .loword(SpringBeak_IdleList11)
    .addr .loword(SpringBeak_IdleList12)
    .addr .loword(SpringBeak_IdleList13)
    .addr .loword(SpringBeak_IdleList14)

SpringBeak_SpringAttackLists:
    .addr .loword(SpringBeak_AttackList01)
    .addr .loword(SpringBeak_AttackList04)
    .addr .loword(SpringBeak_AttackList10)
    .addr .loword(SpringBeak_AttackList11)

SpringBeak_SpringStatusAttackLists:
    .addr .loword(SpringBeak_AttackList02)
    .addr .loword(SpringBeak_AttackList03)

SpringBeak_AxeAttackLists:
    .addr .loword(SpringBeak_AttackList05)
    .addr .loword(SpringBeak_AttackList06)
    .addr .loword(SpringBeak_AttackList07)
    .addr .loword(SpringBeak_AttackList08)
    .addr .loword(SpringBeak_AttackList09)
    .addr .loword(SpringBeak_AttackList12)
    .addr .loword(SpringBeak_AttackList13)

SpringBeak_SpringLeapPoint0:
    .incbin "assets/setup/boss_pool.bin", $398, $4

SpringBeak_AxeLeapPoint0:
    .incbin "assets/setup/boss_pool.bin", $39C, $4

SpringBeak_SpringLeapPoints:
    .incbin "assets/setup/boss_pool.bin", $3A0, $18

SpringBeak_AxeLeapPoints:
    .incbin "assets/setup/boss_pool.bin", $3B8, $18

SpringBeak_SpringLeapPointsBit5:
    .incbin "assets/setup/boss_pool.bin", $3D0, $8

SpringBeak_AxeLeapPointsBit5:
    .incbin "assets/setup/boss_pool.bin", $3D8, $8

Vampire_IdleListsByDirection:
    .addr .loword(Vampire_IdleList03)
    .addr .loword(Vampire_IdleList01)
    .addr .loword(Vampire_IdleList02)
    .addr .loword(Vampire_IdleList04)

Vampire_AttackListsByDirection:
    .addr .loword(Vampire_AttackList02)
    .addr .loword(Vampire_AttackList08)
    .addr .loword(Vampire_AttackList01)

Vampire_AttackListsParam0:
    .addr .loword(Vampire_AttackList03)
    .addr .loword(Vampire_AttackList04)
    .addr .loword(Vampire_AttackList10)

Vampire_AttackListsParam1:
    .addr .loword(Vampire_AttackList04)
    .addr .loword(Vampire_AttackList05)
    .addr .loword(Vampire_AttackList12)
    .addr .loword(Vampire_AttackList06)
    .addr .loword(Vampire_AttackList11)
    .addr .loword(Vampire_AttackList07)

Vampire_AccelByDirection:
    .incbin "assets/setup/boss_pool.bin", $400, $20

Vampire_SteerSpeeds:
    .incbin "assets/setup/boss_pool.bin", $420, $20

VampireShot_SpeedByDirection:
    .incbin "assets/setup/boss_pool.bin", $440, $21

DarkLich_NearIdleLists:
    .addr .loword(DarkLich_IdleList03)
    .addr .loword(DarkLich_IdleList01)
    .addr .loword(DarkLich_IdleList02)
    .addr .loword(DarkLich_IdleList01)

DarkLich_FarIdleLists:
    .addr .loword(DarkLich_IdleList07)
    .addr .loword(DarkLich_IdleList04)
    .addr .loword(DarkLich_IdleList06)
    .addr .loword(DarkLich_IdleList05)

DarkLich_IdlePairMode1:
    .addr .loword(DarkLich_IdleList10)
    .addr .loword(DarkLich_IdleList11)

DarkLich_IdlePairMode1Bit15:
    .addr .loword(DarkLich_IdleList12)
    .addr .loword(DarkLich_IdleList13)

DarkLich_IdleListsMode1:
    .incbin "assets/setup/boss_pool.bin", $479, $2
    .addr .loword(DarkLich_IdleList15)
    .incbin "assets/setup/boss_pool.bin", $47D, $2
    .addr .loword(DarkLich_IdleList17)

DarkLich_IdleListsMode1Bit15:
    .incbin "assets/setup/boss_pool.bin", $481, $2
    .addr .loword(DarkLich_IdleList16)
    .incbin "assets/setup/boss_pool.bin", $485, $2
    .addr .loword(DarkLich_IdleList14)

DarkLich_AttackLists1:
    .addr .loword(DarkLich_AttackList01)
    .addr .loword(DarkLich_AttackList02)
    .addr .loword(DarkLich_AttackList03)
    .addr .loword(DarkLich_AttackList04)
    .addr .loword(DarkLich_AttackList05)
    .addr .loword(DarkLich_AttackList06)
    .addr .loword(DarkLich_AttackList07)

DarkLich_AttackLists2:
    .addr .loword(DarkLich_AttackList08)
    .addr .loword(DarkLich_AttackList09)
    .addr .loword(DarkLich_AttackList10)
    .addr .loword(DarkLich_AttackList11)
    .addr .loword(DarkLich_AttackList12)
    .addr .loword(DarkLich_AttackList13)
    .addr .loword(DarkLich_AttackList14)
    .addr .loword(DarkLich_AttackList15)
    .addr .loword(DarkLich_AttackList16)

DarkLichPart_AnimByAction:
    .incbin "assets/setup/boss_pool.bin", $4A9, $50

MechRider_FirstAttackLists:
    .addr .loword(MechRider_StartList)
    .addr .loword(MechRider_AttackList03)
    .addr .loword(MechRider_AttackList04)
    .addr .loword(MechRider_AttackList05)

MechRider_SecondAboveRightLists:
    .addr .loword(MechRider_StartList)
    .addr .loword(MechRider_AttackList06)
    .addr .loword(MechRider_AttackList08)

MechRider_SecondAboveLeftLists:
    .addr .loword(MechRider_AttackList03)
    .addr .loword(MechRider_AttackList07)
    .addr .loword(MechRider_AttackList09)

MechRider_SecondRightLists:
    .addr .loword(MechRider_AttackList04)
    .addr .loword(MechRider_AttackList01)

MechRider_SecondLeftLists:
    .addr .loword(MechRider_AttackList05)
    .addr .loword(MechRider_AttackList01)

MechRider_ThirdAboveRightLists:
    .addr .loword(MechRider_AttackList06)
    .addr .loword(MechRider_AttackList08)

MechRider_ThirdAboveLeftLists:
    .addr .loword(MechRider_AttackList07)
    .addr .loword(MechRider_AttackList09)

MechRider_ThirdRightLists:
    .addr .loword(MechRider_AttackList01)
    .addr .loword(MechRider_AttackList02)

MechRider_ThirdLeftLists:
    .addr .loword(MechRider_AttackList01)
    .addr .loword(MechRider_AttackList02)

MechRiderShot_AnimByDirection:
    .incbin "assets/setup/boss_pool.bin", $525, $10

MechRiderShot_FlipByDirection:
    .incbin "assets/setup/boss_pool.bin", $535, $10

MechRiderShot_AccelByDirection:
    .incbin "assets/setup/boss_pool.bin", $545, $22

GreatViper_IdleListsByDirection:
    .addr .loword(GreatViper_IdleList01)
    .addr .loword(GreatViper_IdleList02)
    .addr .loword(GreatViper_IdleList03)
    .addr .loword(GreatViper_IdleList04)

GreatViper_StayIdleLists:
    .addr .loword(GreatViper_IdleList05)
    .addr .loword(GreatViper_IdleList06)
    .addr .loword(GreatViper_IdleList07)
    .addr .loword(GreatViper_IdleList08)

GreatViper_AttackListsByDirection:
    .addr .loword(GreatViper_AttackList01)
    .addr .loword(GreatViper_AttackList02)
    .addr .loword(GreatViper_AttackList03)
    .addr .loword(GreatViper_AttackList04)

GreatViper_AttackListsParam1:
    .addr .loword(GreatViper_AttackList05)
    .addr .loword(GreatViper_AttackList06)
    .addr .loword(GreatViper_AttackList07)

GreatViper_CloseAttackLists:
    .addr .loword(GreatViper_AttackList08)
    .addr .loword(GreatViper_AttackList09)
    .addr .loword(GreatViper_AttackList10)
    .addr .loword(GreatViper_AttackList11)

GreatViper_CloseAttackListsParam1:
    .addr .loword(GreatViper_AttackList12)
    .addr .loword(GreatViper_AttackList13)
    .addr .loword(GreatViper_AttackList14)
    .addr .loword(GreatViper_AttackList15)

GreatViperSegment_FlipByDirection:
    .incbin "assets/setup/boss_pool.bin", $595, $8

GreatViperTail_FlipByDirection:
    .incbin "assets/setup/boss_pool.bin", $59D, $8

GreatViperTail_AnimByDirectionParam0:
    .incbin "assets/setup/boss_pool.bin", $5A5, $8

GreatViperTail_AnimByDirectionParam1:
    .incbin "assets/setup/boss_pool.bin", $5AD, $8

Dragon_IdleListsByDirection:
    .addr .loword(Dragon_IdleList01)
    .addr .loword(Dragon_IdleList01)
    .addr .loword(Dragon_IdleList02)
    .addr .loword(Dragon_IdleList02)
    .addr .loword(Dragon_IdleList02)
    .addr .loword(Dragon_IdleList02)
    .addr .loword(Dragon_IdleList01)
    .addr .loword(Dragon_IdleList01)

Dragon_SnowAttackLists:
    .addr .loword(Dragon_AttackList01)
    .addr .loword(Dragon_AttackList04)
    .addr .loword(Dragon_AttackList07)

Dragon_RedAttackLists:
    .addr .loword(Dragon_AttackList02)
    .addr .loword(Dragon_AttackList05)
    .addr .loword(Dragon_AttackList08)

Dragon_BlueAttackLists:
    .addr .loword(Dragon_AttackList03)
    .addr .loword(Dragon_AttackList06)
    .addr .loword(Dragon_AttackList09)

Dragon_AttackListsDir1To3:
    .addr .loword(Dragon_AttackList10)
    .addr .loword(Dragon_AttackList11)

Dragon_AccelByDirection:
    .incbin "assets/setup/boss_pool.bin", $5DB, $20

Tropicallo_FlipByDirection:
    .incbin "assets/setup/boss_pool.bin", $5FB, $30

Brambler_VineTileByDirection:
    .incbin "assets/setup/boss_pool.bin", $62B, $8

Brambler_BentVineTiles:
    .incbin "assets/setup/boss_pool.bin", $633, $4

Brambler_StraightVineTiles:
    .incbin "assets/setup/boss_pool.bin", $637, $4

Brambler_VineAttrByDirection:
    .incbin "assets/setup/boss_pool.bin", $63B, $8

Brambler_VineSteps:
    .incbin "assets/setup/boss_pool.bin", $643, $10

Brambler_VinePieceOffsets:
    .incbin "assets/setup/boss_pool.bin", $653, $10

TropicalloShot_AccelByDirection:
    .incbin "assets/setup/boss_pool.bin", $663, $20

Projectile_HandlersByKind:
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileFlash_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileShot_Update)
    .addr .loword(ProjectileShot_Update)
    .addr .loword(ProjectileShot_Update)
    .addr .loword(ProjectileShot_Update)
    .addr .loword(ProjectileShot_Update)
    .addr .loword(ProjectileShot_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileAllEffect_Update)
    .addr .loword(ProjectileAllEffect_Update)
    .addr .loword(ProjectileAllEffect_Update)
    .addr .loword(ProjectileAllEffect_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileEffect_Update)
    .addr .loword(ProjectileColorCycle_Update)
    .addr .loword(ProjectilePull_Update)
    .addr .loword(ProjectileNoCellTiles_Update)
    .addr .loword(ProjectileDrop_Update)

Projectile_PaletteIds:
    .incbin "assets/setup/boss_pool.bin", $6C1, $3E

Projectile_StartAnims:
    .incbin "assets/setup/boss_pool.bin", $6FF, $3E

Projectile_HitAnims:
    .incbin "assets/setup/boss_pool.bin", $73D, $3E

Projectile_StartSounds:
    .incbin "assets/setup/boss_pool.bin", $77B, $3E

Projectile_HitSounds:
    .incbin "assets/setup/boss_pool.bin", $7B9, $47
