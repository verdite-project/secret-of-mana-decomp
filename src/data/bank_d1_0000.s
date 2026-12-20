; data/bank_d1_0000.s
; D1:0000-D2:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D1"

.export AttackAnim_CharChoice, AttackAnim_MonsterChoice, AttackAnim_ByWeaponType
.export AttackAnim_ByMonsterType, Gfx_MirroredObjectTiles, Anim_ColorSets, data_D1F602, data_D1F604
.export data_D1F606, data_D1F608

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
    .incbin "assets/anim/scripts.bin"
    .incbin "rom/D1F101.bin"

Gfx_MirroredObjectTiles:
    .incbin "assets/gfx/sprites/D1F5B0.bin"

Anim_ColorSets:
    .incbin "assets/gfx/sprites/colorsets_D1F600.bin", $0, $2

data_D1F602:
    .incbin "assets/gfx/sprites/colorsets_D1F600.bin", $2, $2

data_D1F604:
    .incbin "assets/gfx/sprites/colorsets_D1F600.bin", $4, $2

data_D1F606:
    .incbin "assets/gfx/sprites/colorsets_D1F600.bin", $6, $2

data_D1F608:
    .incbin "assets/gfx/sprites/colorsets_D1F600.bin", $8, $9F8
