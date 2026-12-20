; data/bank_d1_0000.s
; D1:0000-D2:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D1"

.export AttackAnim_CharChoice, AttackAnim_MonsterChoice, AttackAnim_ByWeaponType
.export AttackAnim_ByMonsterType, data_D1F100, Gfx_MirroredObjectTiles, Anim_ColorSets

AttackAnim_CharChoice:
    .incbin "assets/anim/select_char.bin"

AttackAnim_MonsterChoice:
    .incbin "assets/anim/select_monster.bin"

AttackAnim_ByWeaponType:
    .incbin "assets/anim/by_weapon.bin"

AttackAnim_ByMonsterType:
    .incbin "assets/anim/by_monster.bin"

Anim_WeaponOffsets:
    .incbin "assets/anim/weapon_offsets.bin"

Anim_CharFrameLists:
    .incbin "assets/anim/frame_lists_char.bin"

Anim_CharAttackTables:
    .incbin "assets/anim/tables_a.bin"

Anim_FrameLists:
    .incbin "assets/anim/frame_lists.bin"

Anim_MonsterTables:
    .incbin "assets/anim/tables_b.bin"

Anim_Scripts:
    .incbin "assets/anim/scripts.bin", $0, $9500

data_D1F100:
    .incbin "assets/anim/scripts.bin", $9500, $1
    .incbin "rom/D1F101.bin"

Gfx_MirroredObjectTiles:
    .incbin "assets/gfx/sprites/D1F5B0.bin"

Anim_ColorSets:
    .incbin "assets/gfx/sprites/colorsets_D1F600.bin"
