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
    .addr .loword(data_C2D0A2)
    .addr .loword(data_C2D0A2)
    .addr .loword(data_C2D0A4)
    .addr .loword(data_C2D0A0)
    .addr .loword(data_C2D0A0)
    .addr .loword(data_C2D0AC)
    .addr .loword(data_C2D0A6)
    .addr .loword(data_C2D0B0)
    .addr .loword(data_C2D0B6)
    .addr .loword(data_C2D0B6)
    .addr .loword(data_C2D0B4)
    .addr .loword(data_C2D0B8)
    .addr .loword(data_C2D0B8)
    .addr .loword(data_C2D0B4)
    .addr .loword(data_C2D0B4)
    .addr .loword(data_C2D0B4)
    .addr .loword(data_C2D0C7)
    .addr .loword(data_C2D0C5)
    .addr .loword(data_C2D0C3)
    .addr .loword(data_C2D0C3)
    .incbin "assets/setup/boss_pool.bin", $28, $40
    .addr .loword(data_C2D238)
    .addr .loword(data_C2D232)
    .addr .loword(data_C2D236)
    .addr .loword(data_C2D234)
    .addr .loword(data_C2D248)
    .addr .loword(data_C2D242)
    .addr .loword(data_C2D246)
    .addr .loword(data_C2D244)
    .addr .loword(data_C2D250)
    .addr .loword(data_C2D24A)
    .addr .loword(data_C2D24E)
    .addr .loword(data_C2D24C)
    .addr .loword(data_C2D258)
    .addr .loword(data_C2D252)
    .addr .loword(data_C2D256)
    .addr .loword(data_C2D254)
    .addr .loword(data_C2D25A)
    .addr .loword(data_C2D25A)
    .addr .loword(data_C2D25A)
    .addr .loword(data_C2D25A)
    .addr .loword(data_C2D264)
    .addr .loword(data_C2D25E)
    .addr .loword(data_C2D262)
    .addr .loword(data_C2D260)
    .addr .loword(data_C2D26C)
    .addr .loword(data_C2D266)
    .addr .loword(data_C2D26A)
    .addr .loword(data_C2D268)
    .addr .loword(data_C2D26E)
    .addr .loword(data_C2D26E)
    .addr .loword(data_C2D26E)
    .addr .loword(data_C2D26E)
    .incbin "assets/setup/boss_pool.bin", $A8, $8E
    .addr .loword(data_C2D47F)
    .addr .loword(data_C2D479)
    .addr .loword(data_C2D47D)
    .addr .loword(data_C2D47B)
    .addr .loword(data_C2D48F)
    .addr .loword(data_C2D489)
    .addr .loword(data_C2D48D)
    .addr .loword(data_C2D48B)
    .addr .loword(data_C2D4A7)
    .addr .loword(data_C2D4A1)
    .addr .loword(data_C2D4A5)
    .addr .loword(data_C2D4A3)
    .addr .loword(data_C2D4B1)
    .addr .loword(data_C2D4B1)
    .addr .loword(data_C2D4B1)
    .addr .loword(data_C2D4B1)
    .addr .loword(data_C2D4BF)
    .addr .loword(data_C2D4B9)
    .addr .loword(data_C2D4BD)
    .addr .loword(data_C2D4BB)
    .addr .loword(data_C2D4C9)
    .addr .loword(data_C2D4C9)
    .addr .loword(data_C2D4C9)
    .addr .loword(data_C2D4C9)
    .addr .loword(data_C2D68A)
    .addr .loword(data_C2D684)
    .addr .loword(data_C2D688)
    .addr .loword(data_C2D686)
    .addr .loword(data_C2D67A)
    .addr .loword(data_C2D674)
    .addr .loword(data_C2D678)
    .addr .loword(data_C2D676)
    .addr .loword(data_C2D682)
    .addr .loword(data_C2D67C)
    .addr .loword(data_C2D680)
    .addr .loword(data_C2D67E)
    .addr .loword(data_C2D68E)
    .addr .loword(data_C2D68C)
    .addr .loword(data_C2D6C3)
    .addr .loword(data_C2D6C3)
    .addr .loword(data_C2D6C3)
    .addr .loword(data_C2D6C5)
    .addr .loword(data_C2D6AD)
    .addr .loword(data_C2D6A7)
    .addr .loword(data_C2D6AB)
    .addr .loword(data_C2D6A9)
    .addr .loword(data_C2D6A1)
    .addr .loword(data_C2D69B)
    .addr .loword(data_C2D69F)
    .addr .loword(data_C2D69D)
    .addr .loword(data_C2D6AD)
    .addr .loword(data_C2D6A7)
    .addr .loword(data_C2D6AB)
    .addr .loword(data_C2D6A9)
    .addr .loword(data_C2D6B5)
    .addr .loword(data_C2D6AF)
    .addr .loword(data_C2D6B3)
    .addr .loword(data_C2D6B1)
    .addr .loword(data_C2D699)
    .addr .loword(data_C2D693)
    .addr .loword(data_C2D697)
    .addr .loword(data_C2D695)
    .addr .loword(data_C2D6A1)
    .addr .loword(data_C2D69B)
    .addr .loword(data_C2D69F)
    .addr .loword(data_C2D69D)
    .addr .loword(data_C2D699)
    .addr .loword(data_C2D693)
    .addr .loword(data_C2D697)
    .addr .loword(data_C2D695)
    .addr .loword(data_C2D6A1)
    .addr .loword(data_C2D69B)
    .addr .loword(data_C2D69F)
    .addr .loword(data_C2D69D)
    .incbin "assets/setup/boss_pool.bin", $1CA, $8
    .addr .loword(data_C2D6A1)
    .addr .loword(data_C2D69B)
    .addr .loword(data_C2D69F)
    .addr .loword(data_C2D69D)
    .addr .loword(data_C2D6A1)
    .addr .loword(data_C2D69B)
    .addr .loword(data_C2D69F)
    .addr .loword(data_C2D69D)
    .addr .loword(data_C2D6C0)
    .addr .loword(data_C2D6B7)
    .addr .loword(data_C2D6BD)
    .addr .loword(data_C2D6BA)
    .incbin "assets/setup/boss_pool.bin", $1EA, $64
    .addr .loword(data_C2DB0E)
    .addr .loword(data_C2DB0A)
    .addr .loword(data_C2DB10)
    .addr .loword(data_C2DB0C)
    .addr .loword(data_C2DB10)
    .addr .loword(data_C2DB0A)
    .addr .loword(data_C2DB0E)
    .addr .loword(data_C2DB0C)
    .addr .loword(data_C2DB1C)
    .addr .loword(data_C2DB22)
    .addr .loword(data_C2DB2E)
    .addr .loword(data_C2DB33)
    .addr .loword(data_C2DB16)
    .addr .loword(data_C2DB12)
    .addr .loword(data_C2DB16)
    .addr .loword(data_C2DB1C)
    .addr .loword(data_C2DB22)
    .addr .loword(data_C2DB3E)
    .addr .loword(data_C2DB43)
    .addr .loword(data_C2DB14)
    .addr .loword(data_C2DB19)
    .addr .loword(data_C2DB3B)
    .addr .loword(data_C2DD7E)
    .addr .loword(data_C2DD7C)
    .addr .loword(data_C2DD80)
    .addr .loword(data_C2DD7A)
    .addr .loword(data_C2DD6D)
    .addr .loword(data_C2DD67)
    .addr .loword(data_C2DD6B)
    .addr .loword(data_C2DD69)
    .addr .loword(data_C2DD75)
    .addr .loword(data_C2DD6F)
    .addr .loword(data_C2DD73)
    .addr .loword(data_C2DD71)
    .addr .loword(data_C2DD77)
    .addr .loword(data_C2DD77)
    .addr .loword(data_C2DD77)
    .addr .loword(data_C2DD77)
    .addr .loword(data_C2DD8F)
    .addr .loword(data_C2DD86)
    .addr .loword(data_C2DD8C)
    .addr .loword(data_C2DD89)
    .addr .loword(BitingLizard_HitList)
    .addr .loword(data_C2DD5C)
    .addr .loword(data_C2DD5E)
    .incbin "assets/setup/boss_pool.bin", $2A8, $1
    .addr .loword(data_C2DFCE)
    .addr .loword(data_C2DFD0)
    .addr .loword(data_C2DFCA)
    .addr .loword(data_C2DFCC)
    .addr .loword(data_C2DFD2)
    .addr .loword(data_C2DFD4)
    .addr .loword(data_C2DFE5)
    .addr .loword(data_C2DFDC)
    .addr .loword(data_C2DFD9)
    .addr .loword(data_C2DFD6)
    .addr .loword(data_C2DFDF)
    .addr .loword(data_C2DFE1)
    .addr .loword(data_C2DFE3)
    .incbin "assets/setup/boss_pool.bin", $2C3, $51
    .addr .loword(data_C2E142)
    .addr .loword(data_C2E13E)
    .addr .loword(data_C2E144)
    .addr .loword(data_C2E140)
    .addr .loword(data_C2E144)
    .addr .loword(data_C2E140)
    .addr .loword(data_C2E142)
    .addr .loword(data_C2E13E)
    .addr .loword(data_C2E148)
    .addr .loword(data_C2E14A)
    .addr .loword(data_C2E14C)
    .addr .loword(data_C2E14E)
    .addr .loword(data_C2E150)
    .addr .loword(data_C2E152)
    .addr .loword(data_C2E170)
    .addr .loword(data_C2E158)
    .addr .loword(data_C2E160)
    .addr .loword(data_C2E16A)
    .addr .loword(data_C2E156)
    .addr .loword(data_C2E15E)
    .addr .loword(data_C2E167)
    .addr .loword(data_C2E154)
    .addr .loword(data_C2E15C)
    .addr .loword(data_C2E164)
    .addr .loword(data_C2E15A)
    .addr .loword(data_C2E162)
    .addr .loword(data_C2E16D)
    .incbin "assets/setup/boss_pool.bin", $34A, $C
    .addr .loword(data_C2E315)
    .addr .loword(data_C2E315)
    .addr .loword(data_C2E315)
    .addr .loword(data_C2E313)
    .addr .loword(data_C2E313)
    .addr .loword(data_C2E313)
    .addr .loword(data_C2E313)
    .addr .loword(data_C2E315)
    .addr .loword(data_C2E317)
    .addr .loword(data_C2E31B)
    .addr .loword(data_C2E31F)
    .addr .loword(data_C2E323)
    .addr .loword(data_C2E327)
    .addr .loword(data_C2E32B)
    .addr .loword(data_C2E32F)
    .addr .loword(data_C2E333)
    .addr .loword(data_C2E337)
    .addr .loword(data_C2E33B)
    .addr .loword(data_C2E33F)
    .addr .loword(data_C2E343)
    .addr .loword(data_C2E34B)
    .addr .loword(data_C2E351)
    .addr .loword(data_C2E35D)
    .addr .loword(data_C2E365)
    .addr .loword(data_C2E34D)
    .addr .loword(data_C2E34F)
    .addr .loword(data_C2E353)
    .addr .loword(data_C2E355)
    .addr .loword(data_C2E357)
    .addr .loword(data_C2E359)
    .addr .loword(data_C2E35B)
    .addr .loword(data_C2E36D)
    .addr .loword(data_C2E375)
    .incbin "assets/setup/boss_pool.bin", $398, $48
    .addr .loword(data_C2E5D0)
    .addr .loword(data_C2E5CA)
    .addr .loword(data_C2E5CD)
    .addr .loword(data_C2E5D3)
    .addr .loword(data_C2E5E0)
    .addr .loword(data_C2E5EC)
    .addr .loword(data_C2E5DE)
    .addr .loword(data_C2E5E2)
    .addr .loword(data_C2E5E4)
    .addr .loword(data_C2E5F5)
    .addr .loword(data_C2E5E4)
    .addr .loword(data_C2E5E6)
    .addr .loword(data_C2E5F9)
    .addr .loword(data_C2E5E8)
    .addr .loword(data_C2E5F7)
    .addr .loword(data_C2E5EA)
    .incbin "assets/setup/boss_pool.bin", $400, $61
    .addr .loword(data_C2E852)
    .addr .loword(data_C2E84E)
    .addr .loword(data_C2E850)
    .addr .loword(data_C2E84E)
    .addr .loword(data_C2E85A)
    .addr .loword(data_C2E854)
    .addr .loword(data_C2E858)
    .addr .loword(data_C2E856)
    .addr .loword(data_C2E864)
    .addr .loword(data_C2E868)
    .addr .loword(data_C2E86A)
    .addr .loword(data_C2E86E)
    .incbin "assets/setup/boss_pool.bin", $479, $E
    .addr .loword(data_C2E872)
    .addr .loword(data_C2E874)
    .addr .loword(data_C2E876)
    .addr .loword(data_C2E878)
    .addr .loword(data_C2E87A)
    .addr .loword(data_C2E87C)
    .addr .loword(data_C2E87E)
    .addr .loword(data_C2E880)
    .addr .loword(data_C2E882)
    .addr .loword(data_C2E884)
    .addr .loword(data_C2E886)
    .addr .loword(data_C2E888)
    .addr .loword(data_C2E88A)
    .addr .loword(data_C2E88C)
    .addr .loword(data_C2E88E)
    .addr .loword(data_C2E890)
    .addr .loword(data_C2E892)
    .incbin "assets/setup/boss_pool.bin", $4A9, $50
    .addr .loword(MechRider_StartList)
    .addr .loword(data_C2EB7E)
    .addr .loword(data_C2EB81)
    .addr .loword(data_C2EB88)
    .addr .loword(MechRider_StartList)
    .addr .loword(data_C2EB8F)
    .addr .loword(data_C2EB93)
    .addr .loword(data_C2EB7E)
    .addr .loword(data_C2EB91)
    .addr .loword(data_C2EB96)
    .addr .loword(data_C2EB81)
    .addr .loword(data_C2EB75)
    .addr .loword(data_C2EB88)
    .addr .loword(data_C2EB75)
    .addr .loword(data_C2EB8F)
    .addr .loword(data_C2EB93)
    .addr .loword(data_C2EB91)
    .addr .loword(data_C2EB96)
    .addr .loword(data_C2EB75)
    .addr .loword(data_C2EB78)
    .addr .loword(data_C2EB75)
    .addr .loword(data_C2EB78)
    .incbin "assets/setup/boss_pool.bin", $525, $42
    .addr .loword(data_C2ED2D)
    .addr .loword(data_C2ED2F)
    .addr .loword(data_C2ED31)
    .addr .loword(data_C2ED33)
    .addr .loword(data_C2ED35)
    .addr .loword(data_C2ED37)
    .addr .loword(data_C2ED39)
    .addr .loword(data_C2ED3B)
    .addr .loword(data_C2ED3D)
    .addr .loword(data_C2ED3F)
    .addr .loword(data_C2ED41)
    .addr .loword(data_C2ED43)
    .addr .loword(data_C2ED45)
    .addr .loword(data_C2ED47)
    .addr .loword(data_C2ED49)
    .addr .loword(data_C2ED4B)
    .addr .loword(data_C2ED4E)
    .addr .loword(data_C2ED51)
    .addr .loword(data_C2ED54)
    .addr .loword(data_C2ED57)
    .addr .loword(data_C2ED5A)
    .addr .loword(data_C2ED5D)
    .addr .loword(data_C2ED60)
    .incbin "assets/setup/boss_pool.bin", $595, $20
    .addr .loword(data_C2F02C)
    .addr .loword(data_C2F02C)
    .addr .loword(data_C2F02E)
    .addr .loword(data_C2F02E)
    .addr .loword(data_C2F02E)
    .addr .loword(data_C2F02E)
    .addr .loword(data_C2F02C)
    .addr .loword(data_C2F02C)
    .addr .loword(data_C2F03A)
    .addr .loword(data_C2F043)
    .addr .loword(data_C2F04C)
    .addr .loword(data_C2F03D)
    .addr .loword(data_C2F046)
    .addr .loword(data_C2F04E)
    .addr .loword(data_C2F040)
    .addr .loword(data_C2F049)
    .addr .loword(data_C2F050)
    .addr .loword(data_C2F052)
    .addr .loword(data_C2F054)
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
