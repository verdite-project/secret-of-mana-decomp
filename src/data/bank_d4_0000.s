; data/bank_d4_0000.s
; D4:0000-D5:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D4"

.export Gfx_WeaponTiles, data_D4C000, data_D4C002

Gfx_WeaponTiles:
    .incbin "assets/gfx/sprites/weapons_D40000.bin"
    .res 48, $FF
    .incbin "rom/D43000.bin"
    .res 394, $FF
    .incbin "rom/D44D1C.bin"
    .res 34, $FF
    .incbin "rom/D462F7.bin"
    .res 55, $FF
    .incbin "rom/D4834D.bin"
    .res 36, $FF
    .incbin "rom/D49D02.bin"
    .res 32, $FF
    .incbin "rom/D4B34D.bin"
    .res 37, $FF
    .incbin "rom/D4B7EE.bin"
    .res 36, $FF
    .incbin "rom/D4BE19.bin", $0, $1E7

data_D4C000:
    .incbin "rom/D4BE19.bin", $1E7, $2

data_D4C002:
    .incbin "rom/D4BE19.bin", $1E9, $3DB4
    .res 532, $FF
    .incbin "rom/D4FFCA.bin"
