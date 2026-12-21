; fx/effect_data.s
; DC:FA8B-DD:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC_3"

.export Fx_BurstEffects, Fx_BurstFrames, Fx_FireBouquetEffect, Fx_BouquetFlowerFrames
.export Fx_VramSaveBlocks, Fx_VramRestoreBlocks, Fx_RegisterHighTargets, Fx_RegisterInitTable
.export Fx_LucentBeamEffect, Fx_BeamSegmentFrames, Fx_BeamEndFramesA, Fx_BeamEndFramesB
.export Fx_StreakEffect, Fx_StreakFrames, Fx_FieldSpawnIntervals, Fx_SineTable, Gfx_CreditsTiles

Fx_BurstBlocks:
    .incbin "rom/DCFA8B.bin"

Fx_BurstData:
    .incbin "assets/misc/fx_effects_fa91.bin", $0, $6C

Fx_BurstEffects:
    .incbin "assets/misc/fx_effects_fa91.bin", $6C, $4
    .addr .loword(Fx_BurstBlocks)
    .incbin "assets/misc/fx_effects_fa91.bin", $72, $2
    .addr .loword(Anim_ColorSets+1500)
    .incbin "assets/misc/fx_effects_fa91.bin", $76, $2
    .addr .loword(Pal_Sprites+3960)
    .incbin "assets/misc/fx_effects_fa91.bin", $7A, $6
    .addr .loword(Fx_BurstBlocks)
    .incbin "assets/misc/fx_effects_fa91.bin", $82, $2
    .addr .loword(Anim_ColorSets+1310)
    .incbin "assets/misc/fx_effects_fa91.bin", $86, $2
    .addr .loword(Pal_Sprites+4290)
    .incbin "assets/misc/fx_effects_fa91.bin", $8A, $6
    .addr .loword(Fx_BurstBlocks)
    .incbin "assets/misc/fx_effects_fa91.bin", $92, $2
    .addr .loword(Anim_ColorSets+1740)
    .incbin "assets/misc/fx_effects_fa91.bin", $96, $2
    .addr .loword(Map_ScrollPresets)
    .incbin "assets/misc/fx_effects_fa91.bin", $9A, $6
    .addr .loword(Fx_BurstBlocks)
    .incbin "assets/misc/fx_effects_fa91.bin", $A2, $2
    .addr .loword(Anim_ColorSets+1740)
    .incbin "assets/misc/fx_effects_fa91.bin", $A6, $2
    .addr .loword(Pal_Sprites+3960)
    .incbin "assets/misc/fx_effects_fa91.bin", $AA, $2

Fx_BurstFrames:
    .incbin "assets/misc/fx_effects_fa91.bin", $AC, $A4
    .res 36, $FF

Fx_EffectData2:
    .incbin "assets/misc/fx_effects_fc05.bin", $0, $2D

Fx_FireBouquetEffect:
    .incbin "assets/misc/fx_effects_fc05.bin", $2D, $4
    .addr .loword(Fx_EffectData2)
    .incbin "assets/misc/fx_effects_fc05.bin", $33, $2
    .addr .loword(Anim_ColorSets+1360)
    .incbin "assets/misc/fx_effects_fc05.bin", $37, $2
    .addr .loword(Pal_Sprites+3960)
    .incbin "assets/misc/fx_effects_fc05.bin", $3B, $2

Fx_BouquetFlowerFrames:
    .incbin "assets/misc/fx_effects_fc05.bin", $3D, $28

Fx_VramSaveBlocks:
    .incbin "assets/misc/fx_effects_fc05.bin", $65, $12

Fx_VramRestoreBlocks:
    .incbin "assets/misc/fx_effects_fc05.bin", $77, $12

Fx_RegisterHighTargets:
    .incbin "assets/misc/fx_effects_fc05.bin", $89, $34

Fx_RegisterInitTable:
    .incbin "assets/misc/fx_effects_fc05.bin", $BD, $4C

Fx_LucentBeamBlocks:
    .incbin "assets/misc/fx_effects_fc05.bin", $109, $3C

Fx_LucentBeamEffect:
    .incbin "assets/misc/fx_effects_fc05.bin", $145, $4
    .addr .loword(Fx_LucentBeamBlocks)
    .incbin "assets/misc/fx_effects_fc05.bin", $14B, $2
    .addr .loword(Anim_ColorSets+1680)
    .incbin "assets/misc/fx_effects_fc05.bin", $14F, $2
    .addr .loword(Pal_Sprites+4260)
    .incbin "assets/misc/fx_effects_fc05.bin", $153, $2

Fx_BeamSegmentFrames:
    .incbin "assets/misc/fx_effects_fc05.bin", $155, $C0

Fx_BeamEndFramesA:
    .incbin "assets/misc/fx_effects_fc05.bin", $215, $20

Fx_BeamEndFramesB:
    .incbin "assets/misc/fx_effects_fc05.bin", $235, $20

Fx_StreakBlocks:
    .incbin "assets/misc/fx_effects_fc05.bin", $255, $18

Fx_StreakEffect:
    .incbin "assets/misc/fx_effects_fc05.bin", $26D, $4
    .addr .loword(Fx_StreakBlocks)
    .incbin "assets/misc/fx_effects_fc05.bin", $273, $2
    .addr .loword(Anim_ColorSets+1840)
    .incbin "assets/misc/fx_effects_fc05.bin", $277, $2
    .addr .loword(Pal_Sprites+4290)
    .incbin "assets/misc/fx_effects_fc05.bin", $27B, $2

Fx_StreakFrames:
    .incbin "assets/misc/fx_effects_fc05.bin", $27D, $8

Fx_FieldSpawnIntervals:
    .incbin "assets/misc/fx_tables.bin", $0, $1E

Fx_SineTable:
    .incbin "assets/misc/fx_tables.bin", $1E, $82
    .incbin "rom/DCFF2A.bin"

Gfx_CreditsTiles:
    .incbin "assets/gfx/ui/credits_tiles_DCFF80.bin"
