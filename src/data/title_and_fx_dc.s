; data/title_and_fx_dc.s
; DC:E800-DC:F927
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC_3"

.export TitleLogo_Lz, TitleFoliage_Lz, Fx_EffectData, Fx_DarkForceEffect, Fx_DarkForceFrames
.export Fx_DmaKindDmap, Fx_DmaKindVmain, Fx_DmaKindBbad, Fx_FireballTrailFrames
.export Fx_FireballTrailFrameBases, Fx_FireballTrailHistory, Fx_FireballEffect, Fx_EvilGateEffect
.export Fx_EvilGateFrames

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
    .incbin "assets/misc/fx_effects_f800.bin", $24, $2
    .addr .loword(Anim_ColorSets+1550)
    .incbin "assets/misc/fx_effects_f800.bin", $28, $2
    .addr .loword(Pal_Sprites+4290)
    .incbin "assets/misc/fx_effects_f800.bin", $2C, $2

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
    .incbin "assets/misc/fx_effects_f800.bin", $A9, $2
    .addr .loword(Anim_ColorSets+1920)
    .incbin "assets/misc/fx_effects_f800.bin", $AD, $2
    .addr .loword(Pal_Sprites+3960)
    .incbin "assets/misc/fx_effects_f800.bin", $B1, $2

Fx_EvilGateBlocks:
    .incbin "assets/misc/fx_effects_f800.bin", $B3, $24

Fx_EvilGateEffect:
    .incbin "assets/misc/fx_effects_f800.bin", $D7, $4
    .addr .loword(Fx_EvilGateBlocks)
    .incbin "assets/misc/fx_effects_f800.bin", $DD, $2
    .addr .loword(Anim_ColorSets+1510)
    .incbin "assets/misc/fx_effects_f800.bin", $E1, $2
    .addr .loword(Pal_Sprites+4290)
    .incbin "assets/misc/fx_effects_f800.bin", $E5, $2

Fx_EvilGateFrames:
    .incbin "assets/misc/fx_effects_f800.bin", $E7, $20
    .res 32, $FF
