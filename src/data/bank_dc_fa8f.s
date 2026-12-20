; data/bank_dc_fa8f.s
; DC:FA8F-DD:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC"

.export Fx_BurstData, Fx_EffectData2, Fx_FieldSpawnIntervals, Gfx_CreditsTiles

    .incbin "rom/DCFA8F.bin"

Fx_BurstData:
    .incbin "assets/misc/fx_effects_fa91.bin"
    .res 36, $FF

Fx_EffectData2:
    .incbin "assets/misc/fx_effects_fc05.bin"

Fx_FieldSpawnIntervals:
    .incbin "assets/misc/fx_tables.bin"
    .incbin "rom/DCFF2A.bin"

Gfx_CreditsTiles:
    .incbin "assets/gfx/ui/credits_tiles_DCFF80.bin"
