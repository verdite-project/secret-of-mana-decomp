; data/bank_d4_0000.s
; D4:0000-D5:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D4"

.export Gfx_WeaponTiles, Pieces_Weapons, data_D4C002

Gfx_WeaponTiles:
    .incbin "assets/gfx/sprites/weapons_D40000.bin"
    .res 48, $FF

Pieces_WeaponTables:
    .incbin "assets/anim/pieces_d4_tables.bin"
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
    .incbin "rom/D4BE19.bin"

Pieces_Weapons:
    .incbin "assets/anim/pieces_d4.bin", $0, $2

data_D4C002:
    .incbin "assets/anim/pieces_d4.bin", $2, $3DB4
    .res 532, $FF
    .incbin "rom/D4FFCA.bin"
