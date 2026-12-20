; data/bank_d4_0000.s
; D4:0000-D5:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D4"

.export Gfx_WeaponTiles, Gfx_WeaponTiles2, Pieces_Weapons

Gfx_WeaponTiles:
    .incbin "assets/gfx/sprites/weapons_D40000.bin"
    .res 48, $FF

Pieces_WeaponTables:
    .incbin "assets/anim/pieces_d4_tables.bin"
    .incbin "rom/D44D1C.bin"

Gfx_WeaponTiles2:
    .incbin "assets/gfx/sprites/weapons_D44D28.bin"

Pieces_Weapons:
    .incbin "assets/anim/pieces_d4.bin"
    .res 530, $FF

WeaponTrail_TileRows:
    .incbin "assets/misc/weapon_trail_rows.bin"
