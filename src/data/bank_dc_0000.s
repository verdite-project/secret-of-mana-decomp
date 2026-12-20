; data/bank_dc_0000.s
; DC:0000-DC:F927
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC"

.export Gfx_ObjTiles_TypeDB, ScriptedObj_ConstPool, TitleLogo_Lz, TitleFoliage_Lz, Fx_EffectData
.export Fx_DarkForceEffect, Fx_DarkForceFrames, Fx_DmaKindDmap, Fx_DmaKindVmain, Fx_DmaKindBbad
.export Fx_FireballTrailFrames, Fx_FireballTrailFrameBases, Fx_FireballTrailHistory
.export Fx_FireballEffect, Fx_EvilGateEffect, Fx_EvilGateFrames

Gfx_ObjTiles_TypeDB:
    .incbin "assets/gfx/sprites/DC0000.bin"
    .res 128, $FF

Gfx_ObjTiles_TypeD3:
    .incbin "assets/gfx/sprites/DC01C0.bin"

Gfx_ObjTiles_TypeD2:
    .incbin "assets/gfx/sprites/DC04C0.bin"
    .res 960, $FF

Gfx_ObjTiles_TypeB9:
    .incbin "assets/gfx/sprites/DC0900.bin"

Gfx_ObjTiles_TypeBA:
    .incbin "assets/gfx/sprites/DC1280.bin"

Gfx_ObjTiles_TypeBC:
    .incbin "assets/gfx/sprites/DC1880.bin"

Gfx_ObjTiles_TypeBD:
    .incbin "assets/gfx/sprites/DC2200.bin"

Gfx_ObjTiles_TypeBE:
    .incbin "assets/gfx/sprites/DC2C80.bin"
    .res 1120, $00

Gfx_ObjTiles_TypeB4:
    .incbin "assets/gfx/sprites/DC3580.bin"

Gfx_ObjTiles_TypeE0:
    .incbin "assets/gfx/sprites/DC4700.bin"

Gfx_ObjTiles_TypeE1:
    .incbin "assets/gfx/sprites/DC4BC0.bin"

Gfx_ObjTiles_TypeE2:
    .incbin "assets/gfx/sprites/DC5240.bin"

Gfx_ObjTiles_Type88:
    .incbin "assets/gfx/sprites/DC5900.bin"

Gfx_ObjTiles_TypeEC:
    .incbin "assets/gfx/sprites/DC6100.bin"

Gfx_ObjTiles_Type54:
    .incbin "assets/gfx/sprites/DC6280.bin"

Gfx_ObjTiles_TypeCC:
    .incbin "assets/gfx/sprites/DC6640.bin"

Gfx_ObjTiles_TypeDF:
    .incbin "assets/gfx/sprites/DC69C0.bin"

Gfx_ObjTiles_TypeD4:
    .incbin "assets/gfx/sprites/DC6BC0.bin"

Gfx_ObjTiles_Type89:
    .incbin "assets/gfx/sprites/DC7880.bin"
    .res 416, $FF

Gfx_MapTiles4bpp:
    .incbin "assets/gfx/bg/DC7E60.bin"

ScriptedObj_ConstPool:
    .addr .loword(Mantis_IdleList03)
    .addr .loword(Mantis_IdleList03)
    .addr .loword(Mantis_IdleList04)
    .addr .loword(Mantis_IdleList02)
    .addr .loword(Mantis_IdleList02)
    .addr .loword(Mantis_IdleList07)
    .addr .loword(Mantis_IdleList05)
    .addr .loword(Mantis_IdleList08)
    .addr .loword(Mantis_AttackList02)
    .addr .loword(Mantis_AttackList02)
    .addr .loword(Mantis_AttackList01)
    .addr .loword(Mantis_AttackList03)
    .addr .loword(Mantis_AttackList03)
    .addr .loword(Mantis_AttackList01)
    .addr .loword(Mantis_AttackList01)
    .addr .loword(Mantis_AttackList01)
    .addr .loword(Mantis_AttackList09)
    .addr .loword(Mantis_AttackList08)
    .addr .loword(Mantis_AttackList07)
    .addr .loword(Mantis_AttackList07)
    .incbin "assets/setup/boss_pool.bin", $28, $40
    .addr .loword(Kilroy_IdleList04)
    .addr .loword(Kilroy_IdleList01)
    .addr .loword(Kilroy_IdleList03)
    .addr .loword(Kilroy_IdleList02)
    .addr .loword(Kilroy_IdleList08)
    .addr .loword(Kilroy_IdleList05)
    .addr .loword(Kilroy_IdleList07)
    .addr .loword(Kilroy_IdleList06)
    .addr .loword(Kilroy_AttackList04)
    .addr .loword(Kilroy_AttackList01)
    .addr .loword(Kilroy_AttackList03)
    .addr .loword(Kilroy_AttackList02)
    .addr .loword(Kilroy_AttackList08)
    .addr .loword(Kilroy_AttackList05)
    .addr .loword(Kilroy_AttackList07)
    .addr .loword(Kilroy_AttackList06)
    .addr .loword(Kilroy_AttackList09)
    .addr .loword(Kilroy_AttackList09)
    .addr .loword(Kilroy_AttackList09)
    .addr .loword(Kilroy_AttackList09)
    .addr .loword(Kilroy_AttackList14)
    .addr .loword(Kilroy_AttackList11)
    .addr .loword(Kilroy_AttackList13)
    .addr .loword(Kilroy_AttackList12)
    .addr .loword(Kilroy_AttackList18)
    .addr .loword(Kilroy_AttackList15)
    .addr .loword(Kilroy_AttackList17)
    .addr .loword(Kilroy_AttackList16)
    .addr .loword(Kilroy_AttackList19)
    .addr .loword(Kilroy_AttackList19)
    .addr .loword(Kilroy_AttackList19)
    .addr .loword(Kilroy_AttackList19)
    .incbin "assets/setup/boss_pool.bin", $A8, $8E
    .addr .loword(KettleKin_IdleList04)
    .addr .loword(KettleKin_IdleList01)
    .addr .loword(KettleKin_IdleList03)
    .addr .loword(KettleKin_IdleList02)
    .addr .loword(KettleKin_IdleList08)
    .addr .loword(KettleKin_IdleList05)
    .addr .loword(KettleKin_IdleList07)
    .addr .loword(KettleKin_IdleList06)
    .addr .loword(KettleKin_AttackList04)
    .addr .loword(KettleKin_AttackList01)
    .addr .loword(KettleKin_AttackList03)
    .addr .loword(KettleKin_AttackList02)
    .addr .loword(KettleKin_AttackList05)
    .addr .loword(KettleKin_AttackList05)
    .addr .loword(KettleKin_AttackList05)
    .addr .loword(KettleKin_AttackList05)
    .addr .loword(KettleKin_AttackList11)
    .addr .loword(KettleKin_AttackList08)
    .addr .loword(KettleKin_AttackList10)
    .addr .loword(KettleKin_AttackList09)
    .addr .loword(KettleKin_AttackList12)
    .addr .loword(KettleKin_AttackList12)
    .addr .loword(KettleKin_AttackList12)
    .addr .loword(KettleKin_AttackList12)
    .addr .loword(Minotaur_IdleList12)
    .addr .loword(Minotaur_IdleList09)
    .addr .loword(Minotaur_IdleList11)
    .addr .loword(Minotaur_IdleList10)
    .addr .loword(Minotaur_IdleList04)
    .addr .loword(Minotaur_IdleList01)
    .addr .loword(Minotaur_IdleList03)
    .addr .loword(Minotaur_IdleList02)
    .addr .loword(Minotaur_IdleList08)
    .addr .loword(Minotaur_IdleList05)
    .addr .loword(Minotaur_IdleList07)
    .addr .loword(Minotaur_IdleList06)
    .addr .loword(Minotaur_AttackList02)
    .addr .loword(Minotaur_AttackList01)
    .addr .loword(Minotaur_AttackList25)
    .addr .loword(Minotaur_AttackList25)
    .addr .loword(Minotaur_AttackList25)
    .addr .loword(Minotaur_AttackList26)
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
    .incbin "assets/setup/boss_pool.bin", $1EA, $64
    .addr .loword(SpikeyTiger_IdleList03)
    .addr .loword(SpikeyTiger_IdleList01)
    .addr .loword(SpikeyTiger_IdleList04)
    .addr .loword(SpikeyTiger_IdleList02)
    .addr .loword(SpikeyTiger_IdleList04)
    .addr .loword(SpikeyTiger_IdleList01)
    .addr .loword(SpikeyTiger_IdleList03)
    .addr .loword(SpikeyTiger_IdleList02)
    .addr .loword(SpikeyTiger_AttackList05)
    .addr .loword(SpikeyTiger_AttackList06)
    .addr .loword(SpikeyTiger_AttackList09)
    .addr .loword(SpikeyTiger_AttackList10)
    .addr .loword(SpikeyTiger_AttackList03)
    .addr .loword(SpikeyTiger_AttackList01)
    .addr .loword(SpikeyTiger_AttackList03)
    .addr .loword(SpikeyTiger_AttackList05)
    .addr .loword(SpikeyTiger_AttackList06)
    .addr .loword(SpikeyTiger_AttackList13)
    .addr .loword(SpikeyTiger_AttackList14)
    .addr .loword(SpikeyTiger_AttackList02)
    .addr .loword(SpikeyTiger_AttackList04)
    .addr .loword(SpikeyTiger_AttackList12)
    .addr .loword(BitingLizard_AttackList03)
    .addr .loword(BitingLizard_AttackList02)
    .addr .loword(BitingLizard_AttackList04)
    .addr .loword(BitingLizard_AttackList01)
    .addr .loword(BitingLizard_IdleList06)
    .addr .loword(BitingLizard_IdleList03)
    .addr .loword(BitingLizard_IdleList05)
    .addr .loword(BitingLizard_IdleList04)
    .addr .loword(BitingLizard_IdleList10)
    .addr .loword(BitingLizard_IdleList07)
    .addr .loword(BitingLizard_IdleList09)
    .addr .loword(BitingLizard_IdleList08)
    .addr .loword(BitingLizard_IdleList11)
    .addr .loword(BitingLizard_IdleList11)
    .addr .loword(BitingLizard_IdleList11)
    .addr .loword(BitingLizard_IdleList11)
    .addr .loword(BitingLizard_AttackList10)
    .addr .loword(BitingLizard_AttackList07)
    .addr .loword(BitingLizard_AttackList09)
    .addr .loword(BitingLizard_AttackList08)
    .addr .loword(BitingLizard_HitList)
    .addr .loword(BitingLizard_HitListMode1)
    .addr .loword(BitingLizard_HitListMode2)
    .incbin "assets/setup/boss_pool.bin", $2A8, $1
    .addr .loword(Gigas_AttackList03)
    .addr .loword(Gigas_AttackList04)
    .addr .loword(Gigas_AttackList01)
    .addr .loword(Gigas_AttackList02)
    .addr .loword(Gigas_AttackList05)
    .addr .loword(Gigas_AttackList06)
    .addr .loword(Gigas_AttackList13)
    .addr .loword(Gigas_AttackList09)
    .addr .loword(Gigas_AttackList08)
    .addr .loword(Gigas_AttackList07)
    .addr .loword(Gigas_AttackList10)
    .addr .loword(Gigas_AttackList11)
    .addr .loword(Gigas_AttackList12)
    .incbin "assets/setup/boss_pool.bin", $2C3, $51
    .addr .loword(Hexas_IdleList03)
    .addr .loword(Hexas_IdleList01)
    .addr .loword(Hexas_IdleList04)
    .addr .loword(Hexas_IdleList02)
    .addr .loword(Hexas_IdleList04)
    .addr .loword(Hexas_IdleList02)
    .addr .loword(Hexas_IdleList03)
    .addr .loword(Hexas_IdleList01)
    .addr .loword(Hexas_AttackList01)
    .addr .loword(Hexas_AttackList02)
    .addr .loword(Hexas_AttackList03)
    .addr .loword(Hexas_AttackList04)
    .addr .loword(Hexas_AttackList05)
    .addr .loword(Hexas_AttackList06)
    .addr .loword(Hexas_AttackList19)
    .addr .loword(Hexas_AttackList09)
    .addr .loword(Hexas_AttackList13)
    .addr .loword(Hexas_AttackList17)
    .addr .loword(Hexas_AttackList08)
    .addr .loword(Hexas_AttackList12)
    .addr .loword(Hexas_AttackList16)
    .addr .loword(Hexas_AttackList07)
    .addr .loword(Hexas_AttackList11)
    .addr .loword(Hexas_AttackList15)
    .addr .loword(Hexas_AttackList10)
    .addr .loword(Hexas_AttackList14)
    .addr .loword(Hexas_AttackList18)
    .incbin "assets/setup/boss_pool.bin", $34A, $C
    .addr .loword(SpringBeak_IdleList02)
    .addr .loword(SpringBeak_IdleList02)
    .addr .loword(SpringBeak_IdleList02)
    .addr .loword(SpringBeak_IdleList01)
    .addr .loword(SpringBeak_IdleList01)
    .addr .loword(SpringBeak_IdleList01)
    .addr .loword(SpringBeak_IdleList01)
    .addr .loword(SpringBeak_IdleList02)
    .addr .loword(SpringBeak_IdleList03)
    .addr .loword(SpringBeak_IdleList04)
    .addr .loword(SpringBeak_IdleList05)
    .addr .loword(SpringBeak_IdleList06)
    .addr .loword(SpringBeak_IdleList07)
    .addr .loword(SpringBeak_IdleList08)
    .addr .loword(SpringBeak_IdleList09)
    .addr .loword(SpringBeak_IdleList10)
    .addr .loword(SpringBeak_IdleList11)
    .addr .loword(SpringBeak_IdleList12)
    .addr .loword(SpringBeak_IdleList13)
    .addr .loword(SpringBeak_IdleList14)
    .addr .loword(SpringBeak_AttackList01)
    .addr .loword(SpringBeak_AttackList04)
    .addr .loword(SpringBeak_AttackList10)
    .addr .loword(SpringBeak_AttackList11)
    .addr .loword(SpringBeak_AttackList02)
    .addr .loword(SpringBeak_AttackList03)
    .addr .loword(SpringBeak_AttackList05)
    .addr .loword(SpringBeak_AttackList06)
    .addr .loword(SpringBeak_AttackList07)
    .addr .loword(SpringBeak_AttackList08)
    .addr .loword(SpringBeak_AttackList09)
    .addr .loword(SpringBeak_AttackList12)
    .addr .loword(SpringBeak_AttackList13)
    .incbin "assets/setup/boss_pool.bin", $398, $48
    .addr .loword(Vampire_IdleList03)
    .addr .loword(Vampire_IdleList01)
    .addr .loword(Vampire_IdleList02)
    .addr .loword(Vampire_IdleList04)
    .addr .loword(Vampire_AttackList02)
    .addr .loword(Vampire_AttackList08)
    .addr .loword(Vampire_AttackList01)
    .addr .loword(Vampire_AttackList03)
    .addr .loword(Vampire_AttackList04)
    .addr .loword(Vampire_AttackList10)
    .addr .loword(Vampire_AttackList04)
    .addr .loword(Vampire_AttackList05)
    .addr .loword(Vampire_AttackList12)
    .addr .loword(Vampire_AttackList06)
    .addr .loword(Vampire_AttackList11)
    .addr .loword(Vampire_AttackList07)
    .incbin "assets/setup/boss_pool.bin", $400, $61
    .addr .loword(DarkLich_IdleList03)
    .addr .loword(DarkLich_IdleList01)
    .addr .loword(DarkLich_IdleList02)
    .addr .loword(DarkLich_IdleList01)
    .addr .loword(DarkLich_IdleList07)
    .addr .loword(DarkLich_IdleList04)
    .addr .loword(DarkLich_IdleList06)
    .addr .loword(DarkLich_IdleList05)
    .addr .loword(DarkLich_IdleList10)
    .addr .loword(DarkLich_IdleList11)
    .addr .loword(DarkLich_IdleList12)
    .addr .loword(DarkLich_IdleList13)
    .incbin "assets/setup/boss_pool.bin", $479, $E
    .addr .loword(DarkLich_IdleList14)
    .addr .loword(DarkLich_AttackList01)
    .addr .loword(DarkLich_AttackList02)
    .addr .loword(DarkLich_AttackList03)
    .addr .loword(DarkLich_AttackList04)
    .addr .loword(DarkLich_AttackList05)
    .addr .loword(DarkLich_AttackList06)
    .addr .loword(DarkLich_AttackList07)
    .addr .loword(DarkLich_AttackList08)
    .addr .loword(DarkLich_AttackList09)
    .addr .loword(DarkLich_AttackList10)
    .addr .loword(DarkLich_AttackList11)
    .addr .loword(DarkLich_AttackList12)
    .addr .loword(DarkLich_AttackList13)
    .addr .loword(DarkLich_AttackList14)
    .addr .loword(DarkLich_AttackList15)
    .addr .loword(DarkLich_AttackList16)
    .incbin "assets/setup/boss_pool.bin", $4A9, $50
    .addr .loword(MechRider_StartList)
    .addr .loword(MechRider_AttackList03)
    .addr .loword(MechRider_AttackList04)
    .addr .loword(MechRider_AttackList05)
    .addr .loword(MechRider_StartList)
    .addr .loword(MechRider_AttackList06)
    .addr .loword(MechRider_AttackList08)
    .addr .loword(MechRider_AttackList03)
    .addr .loword(MechRider_AttackList07)
    .addr .loword(MechRider_AttackList09)
    .addr .loword(MechRider_AttackList04)
    .addr .loword(MechRider_AttackList01)
    .addr .loword(MechRider_AttackList05)
    .addr .loword(MechRider_AttackList01)
    .addr .loword(MechRider_AttackList06)
    .addr .loword(MechRider_AttackList08)
    .addr .loword(MechRider_AttackList07)
    .addr .loword(MechRider_AttackList09)
    .addr .loword(MechRider_AttackList01)
    .addr .loword(MechRider_AttackList02)
    .addr .loword(MechRider_AttackList01)
    .addr .loword(MechRider_AttackList02)
    .incbin "assets/setup/boss_pool.bin", $525, $42
    .addr .loword(GreatViper_IdleList01)
    .addr .loword(GreatViper_IdleList02)
    .addr .loword(GreatViper_IdleList03)
    .addr .loword(GreatViper_IdleList04)
    .addr .loword(GreatViper_IdleList05)
    .addr .loword(GreatViper_IdleList06)
    .addr .loword(GreatViper_IdleList07)
    .addr .loword(GreatViper_IdleList08)
    .addr .loword(GreatViper_AttackList01)
    .addr .loword(GreatViper_AttackList02)
    .addr .loword(GreatViper_AttackList03)
    .addr .loword(GreatViper_AttackList04)
    .addr .loword(GreatViper_AttackList05)
    .addr .loword(GreatViper_AttackList06)
    .addr .loword(GreatViper_AttackList07)
    .addr .loword(GreatViper_AttackList08)
    .addr .loword(GreatViper_AttackList09)
    .addr .loword(GreatViper_AttackList10)
    .addr .loword(GreatViper_AttackList11)
    .addr .loword(GreatViper_AttackList12)
    .addr .loword(GreatViper_AttackList13)
    .addr .loword(GreatViper_AttackList14)
    .addr .loword(GreatViper_AttackList15)
    .incbin "assets/setup/boss_pool.bin", $595, $20
    .addr .loword(Dragon_IdleList01)
    .addr .loword(Dragon_IdleList01)
    .addr .loword(Dragon_IdleList02)
    .addr .loword(Dragon_IdleList02)
    .addr .loword(Dragon_IdleList02)
    .addr .loword(Dragon_IdleList02)
    .addr .loword(Dragon_IdleList01)
    .addr .loword(Dragon_IdleList01)
    .addr .loword(Dragon_AttackList01)
    .addr .loword(Dragon_AttackList04)
    .addr .loword(Dragon_AttackList07)
    .addr .loword(Dragon_AttackList02)
    .addr .loword(Dragon_AttackList05)
    .addr .loword(Dragon_AttackList08)
    .addr .loword(Dragon_AttackList03)
    .addr .loword(Dragon_AttackList06)
    .addr .loword(Dragon_AttackList09)
    .addr .loword(Dragon_AttackList10)
    .addr .loword(Dragon_AttackList11)
    .incbin "assets/setup/boss_pool.bin", $5DB, $225

; LZ blob: 96 4bpp tiles of the title logo (title program).
TitleLogo_Lz:
    .incbin "assets/lz/lz_DCE800.lz"
    .incbin "rom/DCF02F.bin"

; LZ blob: 512 2bpp tiles of the title foliage overlay (title program).
TitleFoliage_Lz:
    .incbin "assets/lz/lz_DCF240.lz"
    .incbin "rom/DCF7FA.bin"

Fx_EffectData:
    .incbin "assets/misc/fx_effects_f800.bin", $0, $1E

Fx_DarkForceEffect:
    .incbin "assets/misc/fx_effects_f800.bin", $1E, $4
    .addr .loword(Fx_EffectData)
    .incbin "assets/misc/fx_effects_f800.bin", $24, $A

Fx_DarkForceFrames:
    .incbin "assets/misc/fx_effects_f800.bin", $2E, $A

Fx_DmaKindDmap:
    .incbin "assets/misc/fx_effects_f800.bin", $38, $5

Fx_DmaKindVmain:
    .incbin "assets/misc/fx_effects_f800.bin", $3D, $5

Fx_DmaKindBbad:
    .incbin "assets/misc/fx_effects_f800.bin", $42, $5

Fx_FireballBlocks:
    .incbin "assets/misc/fx_effects_f800.bin", $47, $12

Fx_FireballTrailFrames:
    .incbin "assets/misc/fx_effects_f800.bin", $59, $36

Fx_FireballTrailFrameBases:
    .incbin "assets/misc/fx_effects_f800.bin", $8F, $A

Fx_FireballTrailHistory:
    .incbin "assets/misc/fx_effects_f800.bin", $99, $A

Fx_FireballEffect:
    .incbin "assets/misc/fx_effects_f800.bin", $A3, $4
    .addr .loword(Fx_FireballBlocks)
    .incbin "assets/misc/fx_effects_f800.bin", $A9, $A

Fx_EvilGateBlocks:
    .incbin "assets/misc/fx_effects_f800.bin", $B3, $24

Fx_EvilGateEffect:
    .incbin "assets/misc/fx_effects_f800.bin", $D7, $4
    .addr .loword(Fx_EvilGateBlocks)
    .incbin "assets/misc/fx_effects_f800.bin", $DD, $A

Fx_EvilGateFrames:
    .incbin "assets/misc/fx_effects_f800.bin", $E7, $20
    .res 32, $FF
