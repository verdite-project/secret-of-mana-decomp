; object/object_c2d057.s
; C2:D057-C2:D3F9  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Field_FlashTileGraphics, ScriptedObj_Data

Field_FlashTileGraphics:
    .incbin "assets/gfx/ui/field_flash_tiles.bin"
    .incbin "rom/C2D077.bin"

ScriptedObj_Data:
    .incbin "assets/setup/actions_a.bin", $0, $4
    .addr .loword(Mantis_Init)
    .addr .loword(Mantis_ChooseIdleList)
    .addr .loword(Mantis_ChooseAttack)
    .incbin "assets/setup/actions_a.bin", $A, $2
    .addr .loword(ScriptedObj_Data+26)
    .addr .loword(ScriptedObj_Data+28)
    .addr .loword(ScriptedObj_Data+73)
    .incbin "assets/setup/actions_a.bin", $12, $37
    .addr .loword(ScriptedObj_Data+137)
    .addr .loword(ScriptedObj_Data+145)
    .addr .loword(ScriptedObj_Data+153)
    .addr .loword(ScriptedObj_Data+161)
    .addr .loword(ScriptedObj_Data+169)
    .addr .loword(ScriptedObj_Data+177)
    .addr .loword(ScriptedObj_Data+185)
    .addr .loword(ScriptedObj_Data+192)
    .addr .loword(ScriptedObj_Data+200)
    .addr .loword(ScriptedObj_Data+210)
    .addr .loword(ScriptedObj_Data+217)
    .addr .loword(ScriptedObj_Data+218)
    .addr .loword(ScriptedObj_Data+225)
    .addr .loword(ScriptedObj_Data+244)
    .addr .loword(ScriptedObj_Data+251)
    .addr .loword(ScriptedObj_Data+255)
    .addr .loword(ScriptedObj_Data+269)
    .addr .loword(ScriptedObj_Data+279)
    .addr .loword(ScriptedObj_Data+298)
    .addr .loword(ScriptedObj_Data+331)
    .addr .loword(ScriptedObj_Data+345)
    .addr .loword(ScriptedObj_Data+359)
    .addr .loword(ScriptedObj_Data+373)
    .addr .loword(ScriptedObj_Data+383)
    .addr .loword(ScriptedObj_Data+393)
    .addr .loword(ScriptedObj_Data+393)
    .addr .loword(ScriptedObj_Data+393)
    .addr .loword(ScriptedObj_Data+393)
    .addr .loword(ScriptedObj_Data+393)
    .addr .loword(ScriptedObj_Data+393)
    .addr .loword(ScriptedObj_Data+393)
    .addr .loword(ScriptedObj_Data+393)
    .incbin "assets/setup/actions_a.bin", $89, $1D
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_a.bin", $A8, $4A
    .addr .loword(ScriptedObj_Data+314)
    .incbin "assets/setup/actions_a.bin", $F4, $1A
    .addr .loword(Mantis_SpawnHomingShot)
    .incbin "assets/setup/actions_a.bin", $110, $18
    .addr .loword(ScriptedObj_Data+314)
    .incbin "assets/setup/actions_a.bin", $12A, $1B
    .addr .loword(SetupObj_MoveWithCollision)
    .incbin "assets/setup/actions_a.bin", $147, $1
    .addr .loword(SetupObj_TestLanded)
    .incbin "assets/setup/actions_a.bin", $14A, $44
    .addr .loword(Kilroy_Init)
    .addr .loword(Kilroy_ChooseIdleList)
    .addr .loword(Kilroy_ChooseAttack)
    .addr .loword(Kilroy_ChooseHitList)
    .addr .loword(ScriptedObj_Data+420)
    .addr .loword(ScriptedObj_Data+422)
    .addr .loword(ScriptedObj_Data+498)
    .incbin "assets/setup/actions_a.bin", $19C, $2
    .addr .loword(Kilroy_OnDeath)
    .incbin "assets/setup/actions_a.bin", $1A0, $52
    .addr .loword(ScriptedObj_Data+594)
    .addr .loword(ScriptedObj_Data+601)
    .addr .loword(ScriptedObj_Data+608)
    .addr .loword(ScriptedObj_Data+616)
    .addr .loword(ScriptedObj_Data+624)
    .addr .loword(ScriptedObj_Data+631)
    .addr .loword(ScriptedObj_Data+638)
    .addr .loword(ScriptedObj_Data+646)
    .addr .loword(ScriptedObj_Data+654)
    .addr .loword(ScriptedObj_Data+661)
    .addr .loword(ScriptedObj_Data+668)
    .addr .loword(ScriptedObj_Data+676)
    .addr .loword(ScriptedObj_Data+684)
    .addr .loword(ScriptedObj_Data+691)
    .addr .loword(ScriptedObj_Data+698)
    .addr .loword(ScriptedObj_Data+706)
    .addr .loword(ScriptedObj_Data+714)
    .addr .loword(ScriptedObj_Data+721)
    .addr .loword(ScriptedObj_Data+728)
    .addr .loword(ScriptedObj_Data+736)
    .addr .loword(ScriptedObj_Data+744)
    .addr .loword(ScriptedObj_Data+751)
    .addr .loword(ScriptedObj_Data+758)
    .addr .loword(ScriptedObj_Data+766)
    .addr .loword(ScriptedObj_Data+774)
    .addr .loword(ScriptedObj_Data+781)
    .addr .loword(ScriptedObj_Data+788)
    .addr .loword(ScriptedObj_Data+796)
    .addr .loword(ScriptedObj_Data+804)
    .addr .loword(ScriptedObj_Data+811)
    .addr .loword(ScriptedObj_Data+818)
    .addr .loword(ScriptedObj_Data+826)
    .addr .loword(ScriptedObj_Data+834)
    .addr .loword(ScriptedObj_Data+844)
    .addr .loword(ScriptedObj_Data+854)
    .addr .loword(ScriptedObj_Data+861)
    .addr .loword(ScriptedObj_Data+868)
    .addr .loword(ScriptedObj_Data+868)
    .addr .loword(ScriptedObj_Data+868)
    .addr .loword(ScriptedObj_Data+878)
    .addr .loword(ScriptedObj_Data+888)
    .addr .loword(ScriptedObj_Data+888)
    .addr .loword(ScriptedObj_Data+888)
    .addr .loword(ScriptedObj_Data+888)
    .addr .loword(ScriptedObj_Data+888)
    .addr .loword(ScriptedObj_Data+888)
    .addr .loword(ScriptedObj_Data+888)
    .addr .loword(ScriptedObj_Data+888)
    .incbin "assets/setup/actions_a.bin", $252, $108
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_a.bin", $35C, $5
    .addr .loword(SetupObj_TestHitDisplayDone)
    .incbin "assets/setup/actions_a.bin", $363, $16
