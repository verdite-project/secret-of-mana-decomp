; data/animation.s
; D1:0000-D2:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D1"

.export AttackAnim_CharChoice, AttackAnim_MonsterChoice, AttackAnim_ByWeaponType
.export AttackAnim_ByMonsterType, Anim_WeaponOffsets, Anim_CharFrameLists, FrameList_Set1
.export FrameList_Set2, FrameList_Set3, FrameList_Set4, FrameList_Set5, FrameList_Set6
.export FrameList_Set7, Anim_CharAttackTables, AttackTable_Sword, AttackTable_Boomerang
.export AttackTable_TypeE0, AnimTable_ShadowX3, AnimTable_TypeE0, AnimTable_Type90, AnimTable_Type91
.export AnimTable_Type92, AnimTable_Type93, AnimTable_Type94, AnimTable_Type95, AnimTable_Type96
.export AnimTable_Type97, AnimTable_TypeD8, AnimTable_TypeDB, AnimTable_TypeDF, AnimTable_CrystalOrb
.export AnimTable_TypeD0, AnimTable_Type54, AnimTable_TypeBE, AnimTable_TypeD9, AnimTable_TypeDA
.export AnimTable_TypeD4, AnimTable_TypeD5, AnimTable_TypeD6, AnimTable_TypeD3, AnimTable_Type98
.export AnimTable_TypeF0, AnimTable_Type88, AnimTable_TypeF3, AnimTable_Type84, AnimTable_Type9B
.export AnimTable_TypeA8, AnimTable_TypeB0, AnimTable_TypeA7, AnimTable_TypeB1
.export AnimTable_ShopkeeperDoublePrice, AnimTable_Type9D, AnimTable_TypeA2, AnimTable_TypeA3
.export AnimTable_TypeCE, AnimTable_Shopkeeper, AnimTable_TypeAD, AnimTable_TypeB4, AnimTable_TypeBA
.export AnimTable_TypeCC, AnimTable_TypeB5, AnimTable_TypeA4, AnimTable_TypeC4, AnimTable_Type9E
.export AnimTable_Type89, Anim_FrameLists, FrameList_Lullabud, FrameList_WeepyEye
.export FrameList_Basilisk, FrameList_Blat, FrameList_BuzzBee, FrameList_Eggatrice
.export FrameList_MadMallard, FrameList_SteamedCrab, FrameList_FierceHead, FrameList_TomatoMan
.export FrameList_EvilSword, FrameList_EyeSpy, FrameList_KimonoBird, FrameList_DarkFunk
.export FrameList_Iffish, FrameList_Specter, FrameList_GreenDrop, FrameList_KidGoblin
.export FrameList_Marmablue, FrameList_GriffinHand, FrameList_Emberman, FrameList_ArmoredMan
.export FrameList_Crawler, FrameList_MysticBook, FrameList_PolterChair, FrameList_Mushboom
.export FrameList_MimicBox, FrameList_Pebbler, FrameList_DarkNinja, FrameList_ChobinHood
.export FrameList_PumpkinBomb, FrameList_Rabite, FrameList_WaterThug, FrameList_SandStinger
.export FrameList_SpiderLegs, FrameList_Imp, FrameList_Shellblast, FrameList_ChessKnight
.export FrameList_Werewolf, FrameList_Howler, FrameList_Zombie, FrameList_MagicLock
.export FrameList_TypeF9, Anim_MonsterTables, AnimTable_Mushboom, AnimTable_Lullabud, AnimTable_Blat
.export AnimTable_Marmablue, AnimTable_Iffish, AnimTable_Rabite, AnimTable_SandStinger
.export AnimTable_Emberman, AnimTable_EvilSword, AnimTable_DarkFunk, AnimTable_PumpkinBomb
.export AnimTable_SteamedCrab, AnimTable_Crawler, AnimTable_EyeSpy, AnimTable_BuzzBee
.export AnimTable_Specter, AnimTable_Howler, AnimTable_PolterChair, AnimTable_Imp, AnimTable_Pebbler
.export AttackTable_Rabite, AttackTable_Mushboom, AttackTable_GreenDrop, AttackTable_GriffinHand
.export AttackTable_ChobinHood, AttackTable_WaterThug, AttackTable_EvilSword, AttackTable_Shellblast
.export AttackTable_Lullabud, AttackTable_Crawler, AttackTable_Basilisk, AttackTable_Zombie
.export AttackTable_ChessKnight, AttackTable_Emberman, AttackTable_MysticBook, AttackTable_BuzzBee
.export AttackTable_NemesisOwl, AttackTable_Blat, AttackTable_SteamedCrab, AttackTable_Howler
.export AttackTable_PumpkinBomb, AttackTable_FierceHead, AttackTable_TomatoMan
.export AttackTable_KimonoBird, AttackTable_Specter, AttackTable_Marmablue, AttackTable_Pebbler
.export AttackTable_Eggatrice, AttackTable_MadMallard, AttackTable_DarkFunk, AttackTable_KidGoblin
.export AttackTable_SandStinger, AttackTable_Imp, AttackTable_Werewolf, AttackTable_EyeSpy
.export AttackTable_Iffish, AttackTable_PolterChair, AttackTable_MimicBox, AttackTable_DarkNinja
.export AttackTable_SpiderLegs, AttackTable_WeepyEye, AttackTable_ArmoredMan, AnimTable_MagicLock
.export AnimTable_TypeF9, AnimTable_TypeFA, AnimTable_TypeFB, AnimTable_TypeFC, AnimTable_TypeFD
.export AnimTable_TypeFE, AnimTable_TypeFF, Anim_Scripts, Gfx_EffectDigitTiles
.export Gfx_MirroredObjectTiles, Anim_ColorSets

AttackAnim_CharChoice:
    .incbin "assets/anim/select_char.bin"

AttackAnim_MonsterChoice:
    .incbin "assets/anim/select_monster.bin"

AttackAnim_ByWeaponType:
    .incbin "assets/anim/by_weapon.bin"

AttackAnim_ByMonsterType:
    .incbin "assets/anim/by_monster.bin"

Anim_WeaponOffsets:
    .incbin "assets/anim/weapon_offsets.bin", $0, $100

Anim_WeaponOffsets_C1_Set1:
    .incbin "assets/anim/weapon_offsets.bin", $100, $100

Anim_WeaponOffsets_C1_Set2:
    .incbin "assets/anim/weapon_offsets.bin", $200, $100

Anim_WeaponOffsets_C1_Set3:
    .incbin "assets/anim/weapon_offsets.bin", $300, $100

Anim_WeaponOffsets_C1_Set4:
    .incbin "assets/anim/weapon_offsets.bin", $400, $100

Anim_WeaponOffsets_C1_Set5:
    .incbin "assets/anim/weapon_offsets.bin", $500, $100

Anim_WeaponOffsets_C1_Set6:
    .incbin "assets/anim/weapon_offsets.bin", $600, $100

Anim_WeaponOffsets_C1_Set7:
    .incbin "assets/anim/weapon_offsets.bin", $700, $100

Anim_WeaponOffsets_C2_Set0:
    .incbin "assets/anim/weapon_offsets.bin", $800, $100

Anim_WeaponOffsets_C2_Set1:
    .incbin "assets/anim/weapon_offsets.bin", $900, $100

Anim_WeaponOffsets_C2_Set2:
    .incbin "assets/anim/weapon_offsets.bin", $A00, $100

Anim_WeaponOffsets_C2_Set3:
    .incbin "assets/anim/weapon_offsets.bin", $B00, $100

Anim_WeaponOffsets_C2_Set4:
    .incbin "assets/anim/weapon_offsets.bin", $C00, $100

Anim_WeaponOffsets_C2_Set5:
    .incbin "assets/anim/weapon_offsets.bin", $D00, $100

Anim_WeaponOffsets_C2_Set6:
    .incbin "assets/anim/weapon_offsets.bin", $E00, $100

Anim_WeaponOffsets_C2_Set7:
    .incbin "assets/anim/weapon_offsets.bin", $F00, $100

Anim_CharFrameLists:
    .incbin "assets/anim/frame_lists_char.bin", $0, $200

FrameList_Set1:
    .incbin "assets/anim/frame_lists_char.bin", $200, $200

FrameList_Set2:
    .incbin "assets/anim/frame_lists_char.bin", $400, $200

FrameList_Set3:
    .incbin "assets/anim/frame_lists_char.bin", $600, $200

FrameList_Set4:
    .incbin "assets/anim/frame_lists_char.bin", $800, $200

FrameList_Set5:
    .incbin "assets/anim/frame_lists_char.bin", $A00, $200

FrameList_Set6:
    .incbin "assets/anim/frame_lists_char.bin", $C00, $200

FrameList_Set7:
    .incbin "assets/anim/frame_lists_char.bin", $E00, $200

Anim_CharAttackTables:
    .addr .loword(Anim_Scripts+1761)
    .addr .loword(Anim_Scripts+1749)
    .addr .loword(Anim_Scripts+1737)
    .addr .loword(Anim_Scripts+1801)
    .addr .loword(Anim_Scripts+1787)
    .addr .loword(Anim_Scripts+1773)
    .addr .loword(Anim_Scripts+1835)
    .addr .loword(Anim_Scripts+1825)
    .addr .loword(Anim_Scripts+1815)
    .addr .loword(Anim_Scripts+1873)
    .addr .loword(Anim_Scripts+1859)
    .addr .loword(Anim_Scripts+1845)
    .addr .loword(Anim_Scripts+1907)
    .addr .loword(Anim_Scripts+1897)
    .addr .loword(Anim_Scripts+1887)
    .addr .loword(Anim_Scripts+1967)
    .addr .loword(Anim_Scripts+1954)
    .addr .loword(Anim_Scripts+1941)
    .addr .loword(Anim_Scripts+2036)
    .addr .loword(Anim_Scripts+2023)
    .addr .loword(Anim_Scripts+2010)
    .addr .loword(Anim_Scripts+1907)
    .addr .loword(Anim_Scripts+1897)
    .addr .loword(Anim_Scripts+1887)
    .addr .loword(Anim_Scripts+2129)
    .addr .loword(Anim_Scripts+2119)
    .addr .loword(Anim_Scripts+2109)
    .addr .loword(Anim_Scripts+2165)
    .addr .loword(Anim_Scripts+2152)
    .addr .loword(Anim_Scripts+2139)
    .addr .loword(Anim_Scripts+2204)
    .addr .loword(Anim_Scripts+2191)
    .addr .loword(Anim_Scripts+2178)
    .addr .loword(Anim_Scripts+2129)
    .addr .loword(Anim_Scripts+2119)
    .addr .loword(Anim_Scripts+2109)
    .addr .loword(Anim_Scripts+2310)
    .addr .loword(Anim_Scripts+2297)
    .addr .loword(Anim_Scripts+2284)
    .addr .loword(Anim_Scripts+2355)
    .addr .loword(Anim_Scripts+2339)
    .addr .loword(Anim_Scripts+2323)
    .addr .loword(Anim_Scripts+2403)
    .addr .loword(Anim_Scripts+2387)
    .addr .loword(Anim_Scripts+2371)
    .addr .loword(Anim_Scripts+2310)
    .addr .loword(Anim_Scripts+2297)
    .addr .loword(Anim_Scripts+2284)
    .addr .loword(Anim_Scripts+2556)
    .addr .loword(Anim_Scripts+2543)
    .addr .loword(Anim_Scripts+2530)
    .addr .loword(Anim_Scripts+2601)
    .addr .loword(Anim_Scripts+2585)
    .addr .loword(Anim_Scripts+2569)
    .addr .loword(Anim_Scripts+2649)
    .addr .loword(Anim_Scripts+2633)
    .addr .loword(Anim_Scripts+2617)
    .addr .loword(Anim_Scripts+2556)
    .addr .loword(Anim_Scripts+2543)
    .addr .loword(Anim_Scripts+2530)
    .addr .loword(Anim_Scripts+2827)
    .addr .loword(Anim_Scripts+2800)
    .addr .loword(Anim_Scripts+2773)
    .addr .loword(Anim_Scripts+2914)
    .addr .loword(Anim_Scripts+2884)
    .addr .loword(Anim_Scripts+2854)
    .addr .loword(Anim_Scripts+3004)
    .addr .loword(Anim_Scripts+2974)
    .addr .loword(Anim_Scripts+2944)
    .addr .loword(Anim_Scripts+2827)
    .addr .loword(Anim_Scripts+2800)
    .addr .loword(Anim_Scripts+2773)
    .addr .loword(Anim_Scripts+3034)
    .addr .loword(Anim_Scripts+3034)
    .addr .loword(Anim_Scripts+3034)
    .addr .loword(Anim_Scripts+3034)
    .addr .loword(Anim_Scripts+3034)
    .addr .loword(Anim_Scripts+3034)
    .addr .loword(Anim_Scripts+3034)
    .addr .loword(Anim_Scripts+3034)
    .addr .loword(Anim_Scripts+3034)
    .addr .loword(Anim_Scripts+3034)
    .addr .loword(Anim_Scripts+3034)
    .addr .loword(Anim_Scripts+3034)
    .addr .loword(Anim_Scripts+3279)
    .addr .loword(Anim_Scripts+3244)
    .addr .loword(Anim_Scripts+3209)
    .addr .loword(Anim_Scripts+3279)
    .addr .loword(Anim_Scripts+3244)
    .addr .loword(Anim_Scripts+3209)
    .addr .loword(Anim_Scripts+3279)
    .addr .loword(Anim_Scripts+3244)
    .addr .loword(Anim_Scripts+3209)
    .addr .loword(Anim_Scripts+3279)
    .addr .loword(Anim_Scripts+3244)
    .addr .loword(Anim_Scripts+3209)
    .addr .loword(Anim_Scripts+3503)
    .addr .loword(Anim_Scripts+3488)
    .addr .loword(Anim_Scripts+3473)
    .addr .loword(Anim_Scripts+3503)
    .addr .loword(Anim_Scripts+3488)
    .addr .loword(Anim_Scripts+3473)
    .addr .loword(Anim_Scripts+3503)
    .addr .loword(Anim_Scripts+3488)
    .addr .loword(Anim_Scripts+3473)
    .addr .loword(Anim_Scripts+3503)
    .addr .loword(Anim_Scripts+3488)
    .addr .loword(Anim_Scripts+3473)
    .addr .loword(Anim_Scripts+3518)
    .addr .loword(Anim_Scripts+3518)
    .addr .loword(Anim_Scripts+3518)
    .addr .loword(Anim_Scripts+3538)
    .addr .loword(Anim_Scripts+3538)
    .addr .loword(Anim_Scripts+3538)
    .addr .loword(Anim_Scripts+3558)
    .addr .loword(Anim_Scripts+3558)
    .addr .loword(Anim_Scripts+3558)
    .addr .loword(Anim_Scripts+3602)
    .addr .loword(Anim_Scripts+3602)
    .addr .loword(Anim_Scripts+3602)

AttackTable_Sword:
    .addr .loword(Anim_Scripts+3686)
    .addr .loword(Anim_Scripts+3674)
    .addr .loword(Anim_Scripts+3662)
    .addr .loword(Anim_Scripts+3722)
    .addr .loword(Anim_Scripts+3710)
    .addr .loword(Anim_Scripts+3698)
    .addr .loword(Anim_Scripts+3758)
    .addr .loword(Anim_Scripts+3746)
    .addr .loword(Anim_Scripts+3734)
    .addr .loword(Anim_Scripts+3758)
    .addr .loword(Anim_Scripts+3746)
    .addr .loword(Anim_Scripts+3734)
    .addr .loword(Anim_Scripts+3824)
    .addr .loword(Anim_Scripts+3797)
    .addr .loword(Anim_Scripts+3770)
    .addr .loword(Anim_Scripts+3889)
    .addr .loword(Anim_Scripts+3882)
    .addr .loword(Anim_Scripts+3875)
    .addr .loword(Anim_Scripts+3940)
    .addr .loword(Anim_Scripts+3933)
    .addr .loword(Anim_Scripts+3926)
    .addr .loword(Anim_Scripts+3824)
    .addr .loword(Anim_Scripts+3797)
    .addr .loword(Anim_Scripts+3770)
    .addr .loword(Anim_Scripts+4024)
    .addr .loword(Anim_Scripts+4017)
    .addr .loword(Anim_Scripts+4010)
    .addr .loword(Anim_Scripts+4051)
    .addr .loword(Anim_Scripts+4041)
    .addr .loword(Anim_Scripts+4031)
    .addr .loword(Anim_Scripts+4081)
    .addr .loword(Anim_Scripts+4071)
    .addr .loword(Anim_Scripts+4061)
    .addr .loword(Anim_Scripts+4024)
    .addr .loword(Anim_Scripts+4017)
    .addr .loword(Anim_Scripts+4010)
    .addr .loword(Anim_Scripts+4111)
    .addr .loword(Anim_Scripts+4101)
    .addr .loword(Anim_Scripts+4091)
    .addr .loword(Anim_Scripts+4147)
    .addr .loword(Anim_Scripts+4134)
    .addr .loword(Anim_Scripts+4121)
    .addr .loword(Anim_Scripts+4186)
    .addr .loword(Anim_Scripts+4173)
    .addr .loword(Anim_Scripts+4160)
    .addr .loword(Anim_Scripts+4111)
    .addr .loword(Anim_Scripts+4101)
    .addr .loword(Anim_Scripts+4091)
    .addr .loword(Anim_Scripts+4309)
    .addr .loword(Anim_Scripts+4302)
    .addr .loword(Anim_Scripts+4295)
    .addr .loword(Anim_Scripts+4336)
    .addr .loword(Anim_Scripts+4326)
    .addr .loword(Anim_Scripts+4316)
    .addr .loword(Anim_Scripts+4366)
    .addr .loword(Anim_Scripts+4356)
    .addr .loword(Anim_Scripts+4346)
    .addr .loword(Anim_Scripts+4309)
    .addr .loword(Anim_Scripts+4302)
    .addr .loword(Anim_Scripts+4295)
    .addr .loword(Anim_Scripts+4436)
    .addr .loword(Anim_Scripts+4406)
    .addr .loword(Anim_Scripts+4376)
    .addr .loword(Anim_Scripts+4480)
    .addr .loword(Anim_Scripts+4473)
    .addr .loword(Anim_Scripts+4466)
    .addr .loword(Anim_Scripts+4501)
    .addr .loword(Anim_Scripts+4494)
    .addr .loword(Anim_Scripts+4487)
    .addr .loword(Anim_Scripts+4436)
    .addr .loword(Anim_Scripts+4406)
    .addr .loword(Anim_Scripts+4376)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4655)
    .addr .loword(Anim_Scripts+4636)
    .addr .loword(Anim_Scripts+4617)
    .addr .loword(Anim_Scripts+4655)
    .addr .loword(Anim_Scripts+4636)
    .addr .loword(Anim_Scripts+4617)
    .addr .loword(Anim_Scripts+4655)
    .addr .loword(Anim_Scripts+4636)
    .addr .loword(Anim_Scripts+4617)
    .addr .loword(Anim_Scripts+4655)
    .addr .loword(Anim_Scripts+4636)
    .addr .loword(Anim_Scripts+4617)
    .addr .loword(Anim_Scripts+4734)
    .addr .loword(Anim_Scripts+4704)
    .addr .loword(Anim_Scripts+4674)
    .addr .loword(Anim_Scripts+4734)
    .addr .loword(Anim_Scripts+4704)
    .addr .loword(Anim_Scripts+4674)
    .addr .loword(Anim_Scripts+4734)
    .addr .loword(Anim_Scripts+4704)
    .addr .loword(Anim_Scripts+4674)
    .addr .loword(Anim_Scripts+4734)
    .addr .loword(Anim_Scripts+4704)
    .addr .loword(Anim_Scripts+4674)
    .addr .loword(Anim_Scripts+4436)
    .addr .loword(Anim_Scripts+4406)
    .addr .loword(Anim_Scripts+4376)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4508)
    .addr .loword(Anim_Scripts+4655)
    .addr .loword(Anim_Scripts+4636)
    .addr .loword(Anim_Scripts+4617)
    .addr .loword(Anim_Scripts+4734)
    .addr .loword(Anim_Scripts+4704)
    .addr .loword(Anim_Scripts+4674)

AttackTable_Axe:
    .addr .loword(Anim_Scripts+4792)
    .addr .loword(Anim_Scripts+4778)
    .addr .loword(Anim_Scripts+4764)
    .addr .loword(Anim_Scripts+4822)
    .addr .loword(Anim_Scripts+4814)
    .addr .loword(Anim_Scripts+4806)
    .addr .loword(Anim_Scripts+4858)
    .addr .loword(Anim_Scripts+4844)
    .addr .loword(Anim_Scripts+4830)
    .addr .loword(Anim_Scripts+4858)
    .addr .loword(Anim_Scripts+4844)
    .addr .loword(Anim_Scripts+4830)
    .addr .loword(Anim_Scripts+4924)
    .addr .loword(Anim_Scripts+4898)
    .addr .loword(Anim_Scripts+4872)
    .addr .loword(Anim_Scripts+4988)
    .addr .loword(Anim_Scripts+4981)
    .addr .loword(Anim_Scripts+4974)
    .addr .loword(Anim_Scripts+5039)
    .addr .loword(Anim_Scripts+5032)
    .addr .loword(Anim_Scripts+5025)
    .addr .loword(Anim_Scripts+4924)
    .addr .loword(Anim_Scripts+4898)
    .addr .loword(Anim_Scripts+4872)
    .addr .loword(Anim_Scripts+5060)
    .addr .loword(Anim_Scripts+5053)
    .addr .loword(Anim_Scripts+5046)
    .addr .loword(Anim_Scripts+5087)
    .addr .loword(Anim_Scripts+5077)
    .addr .loword(Anim_Scripts+5067)
    .addr .loword(Anim_Scripts+5117)
    .addr .loword(Anim_Scripts+5107)
    .addr .loword(Anim_Scripts+5097)
    .addr .loword(Anim_Scripts+5060)
    .addr .loword(Anim_Scripts+5053)
    .addr .loword(Anim_Scripts+5046)
    .addr .loword(Anim_Scripts+5228)
    .addr .loword(Anim_Scripts+5218)
    .addr .loword(Anim_Scripts+5208)
    .addr .loword(Anim_Scripts+5264)
    .addr .loword(Anim_Scripts+5251)
    .addr .loword(Anim_Scripts+5238)
    .addr .loword(Anim_Scripts+5303)
    .addr .loword(Anim_Scripts+5290)
    .addr .loword(Anim_Scripts+5277)
    .addr .loword(Anim_Scripts+5228)
    .addr .loword(Anim_Scripts+5218)
    .addr .loword(Anim_Scripts+5208)
    .addr .loword(Anim_Scripts+5356)
    .addr .loword(Anim_Scripts+5336)
    .addr .loword(Anim_Scripts+5316)
    .addr .loword(Anim_Scripts+5390)
    .addr .loword(Anim_Scripts+5383)
    .addr .loword(Anim_Scripts+5376)
    .addr .loword(Anim_Scripts+5411)
    .addr .loword(Anim_Scripts+5404)
    .addr .loword(Anim_Scripts+5397)
    .addr .loword(Anim_Scripts+5356)
    .addr .loword(Anim_Scripts+5336)
    .addr .loword(Anim_Scripts+5316)
    .addr .loword(Anim_Scripts+5472)
    .addr .loword(Anim_Scripts+5445)
    .addr .loword(Anim_Scripts+5418)
    .addr .loword(Anim_Scripts+5513)
    .addr .loword(Anim_Scripts+5506)
    .addr .loword(Anim_Scripts+5499)
    .addr .loword(Anim_Scripts+5534)
    .addr .loword(Anim_Scripts+5527)
    .addr .loword(Anim_Scripts+5520)
    .addr .loword(Anim_Scripts+5472)
    .addr .loword(Anim_Scripts+5445)
    .addr .loword(Anim_Scripts+5418)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5750)
    .addr .loword(Anim_Scripts+5727)
    .addr .loword(Anim_Scripts+5704)
    .addr .loword(Anim_Scripts+5750)
    .addr .loword(Anim_Scripts+5727)
    .addr .loword(Anim_Scripts+5704)
    .addr .loword(Anim_Scripts+5750)
    .addr .loword(Anim_Scripts+5727)
    .addr .loword(Anim_Scripts+5704)
    .addr .loword(Anim_Scripts+5750)
    .addr .loword(Anim_Scripts+5727)
    .addr .loword(Anim_Scripts+5704)
    .addr .loword(Anim_Scripts+5797)
    .addr .loword(Anim_Scripts+5785)
    .addr .loword(Anim_Scripts+5773)
    .addr .loword(Anim_Scripts+5797)
    .addr .loword(Anim_Scripts+5785)
    .addr .loword(Anim_Scripts+5773)
    .addr .loword(Anim_Scripts+5797)
    .addr .loword(Anim_Scripts+5785)
    .addr .loword(Anim_Scripts+5773)
    .addr .loword(Anim_Scripts+5797)
    .addr .loword(Anim_Scripts+5785)
    .addr .loword(Anim_Scripts+5773)
    .addr .loword(Anim_Scripts+5472)
    .addr .loword(Anim_Scripts+5445)
    .addr .loword(Anim_Scripts+5418)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5541)
    .addr .loword(Anim_Scripts+5750)
    .addr .loword(Anim_Scripts+5727)
    .addr .loword(Anim_Scripts+5704)
    .addr .loword(Anim_Scripts+5797)
    .addr .loword(Anim_Scripts+5785)
    .addr .loword(Anim_Scripts+5773)

AttackTable_Spear:
    .addr .loword(Anim_Scripts+5833)
    .addr .loword(Anim_Scripts+5821)
    .addr .loword(Anim_Scripts+5809)
    .addr .loword(Anim_Scripts+5869)
    .addr .loword(Anim_Scripts+5857)
    .addr .loword(Anim_Scripts+5845)
    .addr .loword(Anim_Scripts+5901)
    .addr .loword(Anim_Scripts+5891)
    .addr .loword(Anim_Scripts+5881)
    .addr .loword(Anim_Scripts+5901)
    .addr .loword(Anim_Scripts+5891)
    .addr .loword(Anim_Scripts+5881)
    .addr .loword(Anim_Scripts+5982)
    .addr .loword(Anim_Scripts+5975)
    .addr .loword(Anim_Scripts+5968)
    .addr .loword(Anim_Scripts+6033)
    .addr .loword(Anim_Scripts+6023)
    .addr .loword(Anim_Scripts+6013)
    .addr .loword(Anim_Scripts+6093)
    .addr .loword(Anim_Scripts+6083)
    .addr .loword(Anim_Scripts+6073)
    .addr .loword(Anim_Scripts+5982)
    .addr .loword(Anim_Scripts+5975)
    .addr .loword(Anim_Scripts+5968)
    .addr .loword(Anim_Scripts+6180)
    .addr .loword(Anim_Scripts+6170)
    .addr .loword(Anim_Scripts+6160)
    .addr .loword(Anim_Scripts+6216)
    .addr .loword(Anim_Scripts+6203)
    .addr .loword(Anim_Scripts+6190)
    .addr .loword(Anim_Scripts+6255)
    .addr .loword(Anim_Scripts+6242)
    .addr .loword(Anim_Scripts+6229)
    .addr .loword(Anim_Scripts+6180)
    .addr .loword(Anim_Scripts+6170)
    .addr .loword(Anim_Scripts+6160)
    .addr .loword(Anim_Scripts+6369)
    .addr .loword(Anim_Scripts+6356)
    .addr .loword(Anim_Scripts+6343)
    .addr .loword(Anim_Scripts+6414)
    .addr .loword(Anim_Scripts+6398)
    .addr .loword(Anim_Scripts+6382)
    .addr .loword(Anim_Scripts+6462)
    .addr .loword(Anim_Scripts+6446)
    .addr .loword(Anim_Scripts+6430)
    .addr .loword(Anim_Scripts+6369)
    .addr .loword(Anim_Scripts+6356)
    .addr .loword(Anim_Scripts+6343)
    .addr .loword(Anim_Scripts+6582)
    .addr .loword(Anim_Scripts+6566)
    .addr .loword(Anim_Scripts+6550)
    .addr .loword(Anim_Scripts+6636)
    .addr .loword(Anim_Scripts+6617)
    .addr .loword(Anim_Scripts+6598)
    .addr .loword(Anim_Scripts+6693)
    .addr .loword(Anim_Scripts+6674)
    .addr .loword(Anim_Scripts+6655)
    .addr .loword(Anim_Scripts+6582)
    .addr .loword(Anim_Scripts+6566)
    .addr .loword(Anim_Scripts+6550)
    .addr .loword(Anim_Scripts+6774)
    .addr .loword(Anim_Scripts+6743)
    .addr .loword(Anim_Scripts+6712)
    .addr .loword(Anim_Scripts+6819)
    .addr .loword(Anim_Scripts+6812)
    .addr .loword(Anim_Scripts+6805)
    .addr .loword(Anim_Scripts+6840)
    .addr .loword(Anim_Scripts+6833)
    .addr .loword(Anim_Scripts+6826)
    .addr .loword(Anim_Scripts+6774)
    .addr .loword(Anim_Scripts+6743)
    .addr .loword(Anim_Scripts+6712)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+7025)
    .addr .loword(Anim_Scripts+6992)
    .addr .loword(Anim_Scripts+6959)
    .addr .loword(Anim_Scripts+7025)
    .addr .loword(Anim_Scripts+6992)
    .addr .loword(Anim_Scripts+6959)
    .addr .loword(Anim_Scripts+7025)
    .addr .loword(Anim_Scripts+6992)
    .addr .loword(Anim_Scripts+6959)
    .addr .loword(Anim_Scripts+7025)
    .addr .loword(Anim_Scripts+6992)
    .addr .loword(Anim_Scripts+6959)
    .addr .loword(Anim_Scripts+7096)
    .addr .loword(Anim_Scripts+7077)
    .addr .loword(Anim_Scripts+7058)
    .addr .loword(Anim_Scripts+7096)
    .addr .loword(Anim_Scripts+7077)
    .addr .loword(Anim_Scripts+7058)
    .addr .loword(Anim_Scripts+7096)
    .addr .loword(Anim_Scripts+7077)
    .addr .loword(Anim_Scripts+7058)
    .addr .loword(Anim_Scripts+7096)
    .addr .loword(Anim_Scripts+7077)
    .addr .loword(Anim_Scripts+7058)
    .addr .loword(Anim_Scripts+6774)
    .addr .loword(Anim_Scripts+6743)
    .addr .loword(Anim_Scripts+6712)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+6847)
    .addr .loword(Anim_Scripts+7025)
    .addr .loword(Anim_Scripts+6992)
    .addr .loword(Anim_Scripts+6959)
    .addr .loword(Anim_Scripts+7096)
    .addr .loword(Anim_Scripts+7077)
    .addr .loword(Anim_Scripts+7058)

AttackTable_Whip:
    .addr .loword(Anim_Scripts+7293)
    .addr .loword(Anim_Scripts+7279)
    .addr .loword(Anim_Scripts+7265)
    .addr .loword(Anim_Scripts+7293)
    .addr .loword(Anim_Scripts+7279)
    .addr .loword(Anim_Scripts+7265)
    .addr .loword(Anim_Scripts+7335)
    .addr .loword(Anim_Scripts+7321)
    .addr .loword(Anim_Scripts+7307)
    .addr .loword(Anim_Scripts+7335)
    .addr .loword(Anim_Scripts+7321)
    .addr .loword(Anim_Scripts+7307)
    .addr .loword(Anim_Scripts+7393)
    .addr .loword(Anim_Scripts+7386)
    .addr .loword(Anim_Scripts+7379)
    .addr .loword(Anim_Scripts+7393)
    .addr .loword(Anim_Scripts+7386)
    .addr .loword(Anim_Scripts+7379)
    .addr .loword(Anim_Scripts+7393)
    .addr .loword(Anim_Scripts+7386)
    .addr .loword(Anim_Scripts+7379)
    .addr .loword(Anim_Scripts+7393)
    .addr .loword(Anim_Scripts+7386)
    .addr .loword(Anim_Scripts+7379)
    .addr .loword(Anim_Scripts+7424)
    .addr .loword(Anim_Scripts+7412)
    .addr .loword(Anim_Scripts+7400)
    .addr .loword(Anim_Scripts+7424)
    .addr .loword(Anim_Scripts+7412)
    .addr .loword(Anim_Scripts+7400)
    .addr .loword(Anim_Scripts+7424)
    .addr .loword(Anim_Scripts+7412)
    .addr .loword(Anim_Scripts+7400)
    .addr .loword(Anim_Scripts+7424)
    .addr .loword(Anim_Scripts+7412)
    .addr .loword(Anim_Scripts+7400)
    .addr .loword(Anim_Scripts+7558)
    .addr .loword(Anim_Scripts+7551)
    .addr .loword(Anim_Scripts+7544)
    .addr .loword(Anim_Scripts+7558)
    .addr .loword(Anim_Scripts+7551)
    .addr .loword(Anim_Scripts+7544)
    .addr .loword(Anim_Scripts+7558)
    .addr .loword(Anim_Scripts+7551)
    .addr .loword(Anim_Scripts+7544)
    .addr .loword(Anim_Scripts+7558)
    .addr .loword(Anim_Scripts+7551)
    .addr .loword(Anim_Scripts+7544)
    .addr .loword(Anim_Scripts+7585)
    .addr .loword(Anim_Scripts+7575)
    .addr .loword(Anim_Scripts+7565)
    .addr .loword(Anim_Scripts+7585)
    .addr .loword(Anim_Scripts+7575)
    .addr .loword(Anim_Scripts+7565)
    .addr .loword(Anim_Scripts+7585)
    .addr .loword(Anim_Scripts+7575)
    .addr .loword(Anim_Scripts+7565)
    .addr .loword(Anim_Scripts+7585)
    .addr .loword(Anim_Scripts+7575)
    .addr .loword(Anim_Scripts+7565)
    .addr .loword(Anim_Scripts+7641)
    .addr .loword(Anim_Scripts+7618)
    .addr .loword(Anim_Scripts+7595)
    .addr .loword(Anim_Scripts+7641)
    .addr .loword(Anim_Scripts+7618)
    .addr .loword(Anim_Scripts+7595)
    .addr .loword(Anim_Scripts+7641)
    .addr .loword(Anim_Scripts+7618)
    .addr .loword(Anim_Scripts+7595)
    .addr .loword(Anim_Scripts+7641)
    .addr .loword(Anim_Scripts+7618)
    .addr .loword(Anim_Scripts+7595)
    .addr .loword(Anim_Scripts+7708)
    .addr .loword(Anim_Scripts+7686)
    .addr .loword(Anim_Scripts+7664)
    .addr .loword(Anim_Scripts+7708)
    .addr .loword(Anim_Scripts+7686)
    .addr .loword(Anim_Scripts+7664)
    .addr .loword(Anim_Scripts+7708)
    .addr .loword(Anim_Scripts+7686)
    .addr .loword(Anim_Scripts+7664)
    .addr .loword(Anim_Scripts+7708)
    .addr .loword(Anim_Scripts+7686)
    .addr .loword(Anim_Scripts+7664)
    .addr .loword(Anim_Scripts+7786)
    .addr .loword(Anim_Scripts+7758)
    .addr .loword(Anim_Scripts+7730)
    .addr .loword(Anim_Scripts+7786)
    .addr .loword(Anim_Scripts+7758)
    .addr .loword(Anim_Scripts+7730)
    .addr .loword(Anim_Scripts+7786)
    .addr .loword(Anim_Scripts+7758)
    .addr .loword(Anim_Scripts+7730)
    .addr .loword(Anim_Scripts+7786)
    .addr .loword(Anim_Scripts+7758)
    .addr .loword(Anim_Scripts+7730)
    .addr .loword(Anim_Scripts+7867)
    .addr .loword(Anim_Scripts+7840)
    .addr .loword(Anim_Scripts+7813)
    .addr .loword(Anim_Scripts+7867)
    .addr .loword(Anim_Scripts+7840)
    .addr .loword(Anim_Scripts+7813)
    .addr .loword(Anim_Scripts+7867)
    .addr .loword(Anim_Scripts+7840)
    .addr .loword(Anim_Scripts+7813)
    .addr .loword(Anim_Scripts+7867)
    .addr .loword(Anim_Scripts+7840)
    .addr .loword(Anim_Scripts+7813)
    .addr .loword(Anim_Scripts+7641)
    .addr .loword(Anim_Scripts+7618)
    .addr .loword(Anim_Scripts+7595)
    .addr .loword(Anim_Scripts+7708)
    .addr .loword(Anim_Scripts+7686)
    .addr .loword(Anim_Scripts+7664)
    .addr .loword(Anim_Scripts+7786)
    .addr .loword(Anim_Scripts+7758)
    .addr .loword(Anim_Scripts+7730)
    .addr .loword(Anim_Scripts+7867)
    .addr .loword(Anim_Scripts+7840)
    .addr .loword(Anim_Scripts+7813)

AttackTable_Bow:
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)
    .addr .loword(Anim_Scripts+7895)
    .addr .loword(Anim_Scripts+7914)
    .addr .loword(Anim_Scripts+7933)

AttackTable_Boomerang:
    .addr .loword(Anim_Scripts+7984)
    .addr .loword(Anim_Scripts+7968)
    .addr .loword(Anim_Scripts+7952)
    .addr .loword(Anim_Scripts+7984)
    .addr .loword(Anim_Scripts+7968)
    .addr .loword(Anim_Scripts+7952)
    .addr .loword(Anim_Scripts+7984)
    .addr .loword(Anim_Scripts+7968)
    .addr .loword(Anim_Scripts+7952)
    .addr .loword(Anim_Scripts+7984)
    .addr .loword(Anim_Scripts+7968)
    .addr .loword(Anim_Scripts+7952)
    .addr .loword(Anim_Scripts+8074)
    .addr .loword(Anim_Scripts+8067)
    .addr .loword(Anim_Scripts+8060)
    .addr .loword(Anim_Scripts+8074)
    .addr .loword(Anim_Scripts+8067)
    .addr .loword(Anim_Scripts+8060)
    .addr .loword(Anim_Scripts+8074)
    .addr .loword(Anim_Scripts+8067)
    .addr .loword(Anim_Scripts+8060)
    .addr .loword(Anim_Scripts+8074)
    .addr .loword(Anim_Scripts+8067)
    .addr .loword(Anim_Scripts+8060)
    .addr .loword(Anim_Scripts+8109)
    .addr .loword(Anim_Scripts+8095)
    .addr .loword(Anim_Scripts+8081)
    .addr .loword(Anim_Scripts+8109)
    .addr .loword(Anim_Scripts+8095)
    .addr .loword(Anim_Scripts+8081)
    .addr .loword(Anim_Scripts+8109)
    .addr .loword(Anim_Scripts+8095)
    .addr .loword(Anim_Scripts+8081)
    .addr .loword(Anim_Scripts+8109)
    .addr .loword(Anim_Scripts+8095)
    .addr .loword(Anim_Scripts+8081)
    .addr .loword(Anim_Scripts+8187)
    .addr .loword(Anim_Scripts+8155)
    .addr .loword(Anim_Scripts+8123)
    .addr .loword(Anim_Scripts+8187)
    .addr .loword(Anim_Scripts+8155)
    .addr .loword(Anim_Scripts+8123)
    .addr .loword(Anim_Scripts+8187)
    .addr .loword(Anim_Scripts+8155)
    .addr .loword(Anim_Scripts+8123)
    .addr .loword(Anim_Scripts+8187)
    .addr .loword(Anim_Scripts+8155)
    .addr .loword(Anim_Scripts+8123)
    .addr .loword(Anim_Scripts+8281)
    .addr .loword(Anim_Scripts+8250)
    .addr .loword(Anim_Scripts+8219)
    .addr .loword(Anim_Scripts+8281)
    .addr .loword(Anim_Scripts+8250)
    .addr .loword(Anim_Scripts+8219)
    .addr .loword(Anim_Scripts+8281)
    .addr .loword(Anim_Scripts+8250)
    .addr .loword(Anim_Scripts+8219)
    .addr .loword(Anim_Scripts+8281)
    .addr .loword(Anim_Scripts+8250)
    .addr .loword(Anim_Scripts+8219)
    .addr .loword(Anim_Scripts+8346)
    .addr .loword(Anim_Scripts+8329)
    .addr .loword(Anim_Scripts+8312)
    .addr .loword(Anim_Scripts+8346)
    .addr .loword(Anim_Scripts+8329)
    .addr .loword(Anim_Scripts+8312)
    .addr .loword(Anim_Scripts+8346)
    .addr .loword(Anim_Scripts+8329)
    .addr .loword(Anim_Scripts+8312)
    .addr .loword(Anim_Scripts+8346)
    .addr .loword(Anim_Scripts+8329)
    .addr .loword(Anim_Scripts+8312)
    .addr .loword(Anim_Scripts+8407)
    .addr .loword(Anim_Scripts+8385)
    .addr .loword(Anim_Scripts+8363)
    .addr .loword(Anim_Scripts+8407)
    .addr .loword(Anim_Scripts+8385)
    .addr .loword(Anim_Scripts+8363)
    .addr .loword(Anim_Scripts+8407)
    .addr .loword(Anim_Scripts+8385)
    .addr .loword(Anim_Scripts+8363)
    .addr .loword(Anim_Scripts+8407)
    .addr .loword(Anim_Scripts+8385)
    .addr .loword(Anim_Scripts+8363)
    .addr .loword(Anim_Scripts+8497)
    .addr .loword(Anim_Scripts+8463)
    .addr .loword(Anim_Scripts+8429)
    .addr .loword(Anim_Scripts+8497)
    .addr .loword(Anim_Scripts+8463)
    .addr .loword(Anim_Scripts+8429)
    .addr .loword(Anim_Scripts+8497)
    .addr .loword(Anim_Scripts+8463)
    .addr .loword(Anim_Scripts+8429)
    .addr .loword(Anim_Scripts+8497)
    .addr .loword(Anim_Scripts+8463)
    .addr .loword(Anim_Scripts+8429)
    .addr .loword(Anim_Scripts+8573)
    .addr .loword(Anim_Scripts+8552)
    .addr .loword(Anim_Scripts+8531)
    .addr .loword(Anim_Scripts+8573)
    .addr .loword(Anim_Scripts+8552)
    .addr .loword(Anim_Scripts+8531)
    .addr .loword(Anim_Scripts+8573)
    .addr .loword(Anim_Scripts+8552)
    .addr .loword(Anim_Scripts+8531)
    .addr .loword(Anim_Scripts+8573)
    .addr .loword(Anim_Scripts+8552)
    .addr .loword(Anim_Scripts+8531)
    .addr .loword(Anim_Scripts+8346)
    .addr .loword(Anim_Scripts+8329)
    .addr .loword(Anim_Scripts+8312)
    .addr .loword(Anim_Scripts+8407)
    .addr .loword(Anim_Scripts+8385)
    .addr .loword(Anim_Scripts+8363)
    .addr .loword(Anim_Scripts+8497)
    .addr .loword(Anim_Scripts+8463)
    .addr .loword(Anim_Scripts+8429)
    .addr .loword(Anim_Scripts+8573)
    .addr .loword(Anim_Scripts+8552)
    .addr .loword(Anim_Scripts+8531)

AttackTable_Javelin:
    .addr .loword(Anim_Scripts+8616)
    .addr .loword(Anim_Scripts+8605)
    .addr .loword(Anim_Scripts+8594)
    .addr .loword(Anim_Scripts+8616)
    .addr .loword(Anim_Scripts+8605)
    .addr .loword(Anim_Scripts+8594)
    .addr .loword(Anim_Scripts+8616)
    .addr .loword(Anim_Scripts+8605)
    .addr .loword(Anim_Scripts+8594)
    .addr .loword(Anim_Scripts+8616)
    .addr .loword(Anim_Scripts+8605)
    .addr .loword(Anim_Scripts+8594)
    .addr .loword(Anim_Scripts+8692)
    .addr .loword(Anim_Scripts+8685)
    .addr .loword(Anim_Scripts+8678)
    .addr .loword(Anim_Scripts+8692)
    .addr .loword(Anim_Scripts+8685)
    .addr .loword(Anim_Scripts+8678)
    .addr .loword(Anim_Scripts+8692)
    .addr .loword(Anim_Scripts+8685)
    .addr .loword(Anim_Scripts+8678)
    .addr .loword(Anim_Scripts+8692)
    .addr .loword(Anim_Scripts+8685)
    .addr .loword(Anim_Scripts+8678)
    .addr .loword(Anim_Scripts+8749)
    .addr .loword(Anim_Scripts+8742)
    .addr .loword(Anim_Scripts+8735)
    .addr .loword(Anim_Scripts+8749)
    .addr .loword(Anim_Scripts+8742)
    .addr .loword(Anim_Scripts+8735)
    .addr .loword(Anim_Scripts+8749)
    .addr .loword(Anim_Scripts+8742)
    .addr .loword(Anim_Scripts+8735)
    .addr .loword(Anim_Scripts+8749)
    .addr .loword(Anim_Scripts+8742)
    .addr .loword(Anim_Scripts+8735)
    .addr .loword(Anim_Scripts+8780)
    .addr .loword(Anim_Scripts+8768)
    .addr .loword(Anim_Scripts+8756)
    .addr .loword(Anim_Scripts+8780)
    .addr .loword(Anim_Scripts+8768)
    .addr .loword(Anim_Scripts+8756)
    .addr .loword(Anim_Scripts+8780)
    .addr .loword(Anim_Scripts+8768)
    .addr .loword(Anim_Scripts+8756)
    .addr .loword(Anim_Scripts+8780)
    .addr .loword(Anim_Scripts+8768)
    .addr .loword(Anim_Scripts+8756)
    .addr .loword(Anim_Scripts+8899)
    .addr .loword(Anim_Scripts+8892)
    .addr .loword(Anim_Scripts+8885)
    .addr .loword(Anim_Scripts+8899)
    .addr .loword(Anim_Scripts+8892)
    .addr .loword(Anim_Scripts+8885)
    .addr .loword(Anim_Scripts+8899)
    .addr .loword(Anim_Scripts+8892)
    .addr .loword(Anim_Scripts+8885)
    .addr .loword(Anim_Scripts+8899)
    .addr .loword(Anim_Scripts+8892)
    .addr .loword(Anim_Scripts+8885)
    .addr .loword(Anim_Scripts+8971)
    .addr .loword(Anim_Scripts+8964)
    .addr .loword(Anim_Scripts+8957)
    .addr .loword(Anim_Scripts+8971)
    .addr .loword(Anim_Scripts+8964)
    .addr .loword(Anim_Scripts+8957)
    .addr .loword(Anim_Scripts+8971)
    .addr .loword(Anim_Scripts+8964)
    .addr .loword(Anim_Scripts+8957)
    .addr .loword(Anim_Scripts+8971)
    .addr .loword(Anim_Scripts+8964)
    .addr .loword(Anim_Scripts+8957)
    .addr .loword(Anim_Scripts+9040)
    .addr .loword(Anim_Scripts+9009)
    .addr .loword(Anim_Scripts+8978)
    .addr .loword(Anim_Scripts+9040)
    .addr .loword(Anim_Scripts+9009)
    .addr .loword(Anim_Scripts+8978)
    .addr .loword(Anim_Scripts+9040)
    .addr .loword(Anim_Scripts+9009)
    .addr .loword(Anim_Scripts+8978)
    .addr .loword(Anim_Scripts+9040)
    .addr .loword(Anim_Scripts+9009)
    .addr .loword(Anim_Scripts+8978)
    .addr .loword(Anim_Scripts+9178)
    .addr .loword(Anim_Scripts+9171)
    .addr .loword(Anim_Scripts+9164)
    .addr .loword(Anim_Scripts+9178)
    .addr .loword(Anim_Scripts+9171)
    .addr .loword(Anim_Scripts+9164)
    .addr .loword(Anim_Scripts+9178)
    .addr .loword(Anim_Scripts+9171)
    .addr .loword(Anim_Scripts+9164)
    .addr .loword(Anim_Scripts+9178)
    .addr .loword(Anim_Scripts+9171)
    .addr .loword(Anim_Scripts+9164)
    .addr .loword(Anim_Scripts+9281)
    .addr .loword(Anim_Scripts+9233)
    .addr .loword(Anim_Scripts+9185)
    .addr .loword(Anim_Scripts+9281)
    .addr .loword(Anim_Scripts+9233)
    .addr .loword(Anim_Scripts+9185)
    .addr .loword(Anim_Scripts+9281)
    .addr .loword(Anim_Scripts+9233)
    .addr .loword(Anim_Scripts+9185)
    .addr .loword(Anim_Scripts+9281)
    .addr .loword(Anim_Scripts+9233)
    .addr .loword(Anim_Scripts+9185)
    .addr .loword(Anim_Scripts+8971)
    .addr .loword(Anim_Scripts+8964)
    .addr .loword(Anim_Scripts+8957)
    .addr .loword(Anim_Scripts+9040)
    .addr .loword(Anim_Scripts+9009)
    .addr .loword(Anim_Scripts+8978)
    .addr .loword(Anim_Scripts+9178)
    .addr .loword(Anim_Scripts+9171)
    .addr .loword(Anim_Scripts+9164)
    .addr .loword(Anim_Scripts+9281)
    .addr .loword(Anim_Scripts+9233)
    .addr .loword(Anim_Scripts+9185)

AttackTable_TypeE0:
    .addr .loword(Anim_Scripts+1502)
    .addr .loword(Anim_Scripts+1511)
    .addr .loword(Anim_Scripts+1520)
    .addr .loword(Anim_Scripts+1529)
    .addr .loword(Anim_Scripts+1538)
    .addr .loword(Anim_Scripts+1547)

AnimTable_ShadowX3:
    .addr .loword(Anim_Scripts+2)
    .addr .loword(Anim_Scripts+15)
    .addr .loword(Anim_Scripts+28)
    .addr .loword(Anim_Scripts+92)
    .addr .loword(Anim_Scripts+114)
    .addr .loword(Anim_Scripts+136)
    .addr .loword(Anim_Scripts+158)
    .addr .loword(Anim_Scripts+188)
    .addr .loword(Anim_Scripts+218)
    .addr .loword(Anim_Scripts+250)
    .addr .loword(Anim_Scripts+256)
    .addr .loword(Anim_Scripts+262)
    .addr .loword(Anim_Scripts+268)
    .addr .loword(Anim_Scripts+290)
    .addr .loword(Anim_Scripts+312)
    .addr .loword(Anim_Scripts+463)
    .addr .loword(Anim_Scripts+463)
    .addr .loword(Anim_Scripts+463)
    .addr .loword(Anim_Scripts+510)
    .addr .loword(Anim_Scripts+554)
    .addr .loword(Anim_Scripts+598)
    .addr .loword(Anim_Scripts+675)
    .addr .loword(Anim_Scripts+675)
    .addr .loword(Anim_Scripts+675)
    .addr .loword(Anim_Scripts+475)
    .addr .loword(Anim_Scripts+485)
    .addr .loword(Anim_Scripts+495)
    .addr .loword(Anim_Scripts+108)
    .addr .loword(Anim_Scripts+130)
    .addr .loword(Anim_Scripts+152)
    .addr .loword(Anim_Scripts+182)
    .addr .loword(Anim_Scripts+212)
    .addr .loword(Anim_Scripts+244)
    .addr .loword(Anim_Scripts+278)
    .addr .loword(Anim_Scripts+300)
    .addr .loword(Anim_Scripts+322)
    .addr .loword(Anim_Scripts+284)
    .addr .loword(Anim_Scripts+306)
    .addr .loword(Anim_Scripts+328)
    .addr .loword(Anim_Scripts+510)
    .addr .loword(Anim_Scripts+554)
    .addr .loword(Anim_Scripts+598)
    .addr .loword(Anim_Scripts+684)
    .addr .loword(Anim_Scripts+684)
    .addr .loword(Anim_Scripts+684)
    .addr .loword(Anim_Scripts+748)
    .addr .loword(Anim_Scripts+748)
    .addr .loword(Anim_Scripts+748)
    .addr .loword(Anim_Scripts+692)
    .addr .loword(Anim_Scripts+692)
    .addr .loword(Anim_Scripts+692)
    .addr .loword(Anim_Scripts+779)
    .addr .loword(Anim_Scripts+789)
    .addr .loword(Anim_Scripts+799)
    .addr .loword(Anim_Scripts+772)
    .addr .loword(Anim_Scripts+772)
    .addr .loword(Anim_Scripts+772)
    .addr .loword(Anim_Scripts+809)
    .addr .loword(Anim_Scripts+809)
    .addr .loword(Anim_Scripts+809)
    .addr .loword(Anim_Scripts+334)
    .addr .loword(Anim_Scripts+368)
    .addr .loword(Anim_Scripts+402)
    .addr .loword(Anim_Scripts+7244)
    .addr .loword(Anim_Scripts+7251)
    .addr .loword(Anim_Scripts+7258)
    .addr .loword(Anim_Scripts+57)
    .addr .loword(Anim_Scripts+57)
    .addr .loword(Anim_Scripts+57)
    .addr .loword(Anim_Scripts+668)
    .addr .loword(Anim_Scripts+668)
    .addr .loword(Anim_Scripts+668)
    .addr .loword(Anim_Scripts+668)
    .addr .loword(Anim_Scripts+668)
    .addr .loword(Anim_Scripts+668)
    .addr .loword(Anim_Scripts+668)
    .addr .loword(Anim_Scripts+668)
    .addr .loword(Anim_Scripts+668)
    .addr .loword(Anim_Scripts+668)
    .addr .loword(Anim_Scripts+668)
    .addr .loword(Anim_Scripts+668)
    .addr .loword(Anim_Scripts+952)
    .addr .loword(Anim_Scripts+952)
    .addr .loword(Anim_Scripts+952)
    .addr .loword(Anim_Scripts+947)
    .addr .loword(Anim_Scripts+947)
    .addr .loword(Anim_Scripts+947)
    .addr .loword(Anim_Scripts+938)
    .addr .loword(Anim_Scripts+941)
    .addr .loword(Anim_Scripts+944)
    .addr .loword(Anim_Scripts+824)
    .addr .loword(Anim_Scripts+862)
    .addr .loword(Anim_Scripts+900)
    .addr .loword(Anim_Scripts+1011)
    .addr .loword(Anim_Scripts+1011)
    .addr .loword(Anim_Scripts+1028)
    .addr .loword(Anim_Scripts+1062)
    .addr .loword(Anim_Scripts+1062)
    .addr .loword(Anim_Scripts+1062)
    .addr .loword(Anim_Scripts+1088)
    .addr .loword(Anim_Scripts+1088)
    .addr .loword(Anim_Scripts+1102)
    .addr .loword(Anim_Scripts+642)
    .addr .loword(Anim_Scripts+642)
    .addr .loword(Anim_Scripts+642)
    .addr .loword(Anim_Scripts+1116)
    .addr .loword(Anim_Scripts+1116)
    .addr .loword(Anim_Scripts+1116)
    .addr .loword(Anim_Scripts+765)
    .addr .loword(Anim_Scripts+765)
    .addr .loword(Anim_Scripts+765)
    .addr .loword(Anim_Scripts+1151)
    .addr .loword(Anim_Scripts+1151)
    .addr .loword(Anim_Scripts+1151)
    .addr .loword(Anim_Scripts+1148)
    .addr .loword(Anim_Scripts+1148)
    .addr .loword(Anim_Scripts+1148)
    .addr .loword(Anim_Scripts+1162)
    .addr .loword(Anim_Scripts+1162)
    .addr .loword(Anim_Scripts+1162)
    .addr .loword(Anim_Scripts+1178)
    .addr .loword(Anim_Scripts+1169)
    .addr .loword(Anim_Scripts+1187)
    .addr .loword(Anim_Scripts+1213)
    .addr .loword(Anim_Scripts+1196)
    .addr .loword(Anim_Scripts+1230)
    .addr .loword(Anim_Scripts+436)
    .addr .loword(Anim_Scripts+445)
    .addr .loword(Anim_Scripts+454)
    .addr .loword(Anim_Scripts+71)
    .addr .loword(Anim_Scripts+78)
    .addr .loword(Anim_Scripts+85)
    .addr .loword(Anim_Scripts+711)
    .addr .loword(Anim_Scripts+711)
    .addr .loword(Anim_Scripts+711)
    .addr .loword(Anim_Scripts+1247)
    .addr .loword(Anim_Scripts+1247)
    .addr .loword(Anim_Scripts+1247)
    .addr .loword(Anim_Scripts+1045)
    .addr .loword(Anim_Scripts+1045)
    .addr .loword(Anim_Scripts+1045)
    .addr .loword(Anim_Scripts+39)
    .addr .loword(Anim_Scripts+44)
    .addr .loword(Anim_Scripts+49)
    .addr .loword(Anim_Scripts+104)
    .addr .loword(Anim_Scripts+104)
    .addr .loword(Anim_Scripts+104)
    .addr .loword(Anim_Scripts+54)
    .addr .loword(Anim_Scripts+54)
    .addr .loword(Anim_Scripts+54)
    .addr .loword(Anim_Scripts)
    .addr .loword(Anim_Scripts+13)
    .addr .loword(Anim_Scripts+26)

AnimTable_TypeE0:
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1318)
    .addr .loword(Anim_Scripts+1335)
    .addr .loword(Anim_Scripts+1352)
    .addr .loword(Anim_Scripts+1367)
    .addr .loword(Anim_Scripts+1384)
    .addr .loword(Anim_Scripts+1401)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1318)
    .addr .loword(Anim_Scripts+1335)
    .addr .loword(Anim_Scripts+1352)
    .addr .loword(Anim_Scripts+1592)
    .addr .loword(Anim_Scripts+1592)
    .addr .loword(Anim_Scripts+1592)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1318)
    .addr .loword(Anim_Scripts+1335)
    .addr .loword(Anim_Scripts+1352)
    .addr .loword(Anim_Scripts+1312)
    .addr .loword(Anim_Scripts+1329)
    .addr .loword(Anim_Scripts+1346)
    .addr .loword(Anim_Scripts+1361)
    .addr .loword(Anim_Scripts+1378)
    .addr .loword(Anim_Scripts+1395)
    .addr .loword(Anim_Scripts+1412)
    .addr .loword(Anim_Scripts+1424)
    .addr .loword(Anim_Scripts+1436)
    .addr .loword(Anim_Scripts+1418)
    .addr .loword(Anim_Scripts+1430)
    .addr .loword(Anim_Scripts+1442)
    .addr .loword(Anim_Scripts+1448)
    .addr .loword(Anim_Scripts+1466)
    .addr .loword(Anim_Scripts+1484)
    .addr .loword(Anim_Scripts+1448)
    .addr .loword(Anim_Scripts+1466)
    .addr .loword(Anim_Scripts+1484)
    .addr .loword(Anim_Scripts+1448)
    .addr .loword(Anim_Scripts+1466)
    .addr .loword(Anim_Scripts+1484)
    .addr .loword(Anim_Scripts+1502)
    .addr .loword(Anim_Scripts+1511)
    .addr .loword(Anim_Scripts+1520)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1568)
    .addr .loword(Anim_Scripts+1568)
    .addr .loword(Anim_Scripts+1568)
    .addr .loword(Anim_Scripts+1448)
    .addr .loword(Anim_Scripts+1466)
    .addr .loword(Anim_Scripts+1484)
    .addr .loword(Anim_Scripts+1448)
    .addr .loword(Anim_Scripts+1466)
    .addr .loword(Anim_Scripts+1484)
    .addr .loword(Anim_Scripts+1448)
    .addr .loword(Anim_Scripts+1466)
    .addr .loword(Anim_Scripts+1484)
    .addr .loword(Anim_Scripts+1448)
    .addr .loword(Anim_Scripts+1466)
    .addr .loword(Anim_Scripts+1484)
    .addr .loword(Anim_Scripts+1448)
    .addr .loword(Anim_Scripts+1466)
    .addr .loword(Anim_Scripts+1484)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1592)
    .addr .loword(Anim_Scripts+1592)
    .addr .loword(Anim_Scripts+1592)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1623)
    .addr .loword(Anim_Scripts+1661)
    .addr .loword(Anim_Scripts+1699)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1592)
    .addr .loword(Anim_Scripts+1592)
    .addr .loword(Anim_Scripts+1592)
    .addr .loword(Anim_Scripts+1605)
    .addr .loword(Anim_Scripts+1611)
    .addr .loword(Anim_Scripts+1617)
    .addr .loword(Anim_Scripts+1448)
    .addr .loword(Anim_Scripts+1466)
    .addr .loword(Anim_Scripts+1484)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1291)
    .addr .loword(Anim_Scripts+1299)
    .addr .loword(Anim_Scripts+1307)
    .addr .loword(Anim_Scripts+1288)
    .addr .loword(Anim_Scripts+1296)
    .addr .loword(Anim_Scripts+1304)

AnimTable_Type90:
    .addr .loword(Anim_Scripts+9915)
    .addr .loword(Anim_Scripts+9915)
    .addr .loword(Anim_Scripts+9915)

AnimTable_Type91:
    .addr .loword(Anim_Scripts+9937)
    .addr .loword(Anim_Scripts+9937)
    .addr .loword(Anim_Scripts+9937)

AnimTable_Type92:
    .addr .loword(Anim_Scripts+9937)
    .addr .loword(Anim_Scripts+9937)
    .addr .loword(Anim_Scripts+9937)

AnimTable_Type93:
    .addr .loword(Anim_Scripts+9952)
    .addr .loword(Anim_Scripts+9952)
    .addr .loword(Anim_Scripts+9952)

AnimTable_Type94:
    .addr .loword(Anim_Scripts+9959)
    .addr .loword(Anim_Scripts+9959)
    .addr .loword(Anim_Scripts+9959)

AnimTable_Type95:
    .addr .loword(Anim_Scripts+9952)
    .addr .loword(Anim_Scripts+9952)
    .addr .loword(Anim_Scripts+9952)

AnimTable_Type96:
    .addr .loword(Anim_Scripts+9952)
    .addr .loword(Anim_Scripts+9952)
    .addr .loword(Anim_Scripts+9952)

AnimTable_Type97:
    .addr .loword(Anim_Scripts+9926)
    .addr .loword(Anim_Scripts+9926)
    .addr .loword(Anim_Scripts+9926)

AnimTable_TypeD8:
    .addr .loword(Anim_Scripts+9989)
    .addr .loword(Anim_Scripts+9337)

AnimTable_TypeDB:
    .addr .loword(Anim_Scripts+10002)
    .addr .loword(Anim_Scripts+10002)
    .addr .loword(Anim_Scripts+10005)

AnimTable_TypeDF:
    .addr .loword(Anim_Scripts+10061)
    .addr .loword(Anim_Scripts+10061)
    .addr .loword(Anim_Scripts+10064)
    .addr .loword(Anim_Scripts+10079)
    .addr .loword(Anim_Scripts+10073)
    .addr .loword(Anim_Scripts+10064)

AnimTable_CrystalOrb:
    .addr .loword(Anim_Scripts+10129)
    .addr .loword(Anim_Scripts+10129)
    .addr .loword(Anim_Scripts+10129)
    .addr .loword(Anim_Scripts+10121)
    .addr .loword(Anim_Scripts+10121)
    .addr .loword(Anim_Scripts+10121)
    .addr .loword(Anim_Scripts+10097)
    .addr .loword(Anim_Scripts+10097)
    .addr .loword(Anim_Scripts+10097)
    .addr .loword(Anim_Scripts+10091)
    .addr .loword(Anim_Scripts+10091)
    .addr .loword(Anim_Scripts+10091)
    .addr .loword(Anim_Scripts+10115)
    .addr .loword(Anim_Scripts+10115)
    .addr .loword(Anim_Scripts+10115)
    .addr .loword(Anim_Scripts+10103)
    .addr .loword(Anim_Scripts+10103)
    .addr .loword(Anim_Scripts+10103)
    .addr .loword(Anim_Scripts+10109)
    .addr .loword(Anim_Scripts+10109)
    .addr .loword(Anim_Scripts+10109)
    .addr .loword(Anim_Scripts+10127)
    .addr .loword(Anim_Scripts+10127)
    .addr .loword(Anim_Scripts+10127)
    .addr .loword(Anim_Scripts+10085)
    .addr .loword(Anim_Scripts+10085)
    .addr .loword(Anim_Scripts+10085)

AnimTable_TypeD0:
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)

AnimTable_Type54:
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10135)
    .addr .loword(Anim_Scripts+10135)
    .addr .loword(Anim_Scripts+10135)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)
    .addr .loword(Anim_Scripts+10131)

AnimTable_TypeBE:
    .addr .loword(Anim_Scripts+10025)
    .addr .loword(Anim_Scripts+10025)
    .addr .loword(Anim_Scripts+10043)

AnimTable_TypeD9:
    .addr .loword(Anim_Scripts+10139)

AnimTable_TypeDA:
    .addr .loword(Anim_Scripts+10142)

AnimTable_TypeD4:
    .addr .loword(Anim_Scripts+10145)
    .addr .loword(Anim_Scripts+10145)
    .addr .loword(Anim_Scripts+10145)
    .addr .loword(Anim_Scripts+10148)
    .addr .loword(Anim_Scripts+10148)
    .addr .loword(Anim_Scripts+10148)

AnimTable_TypeD5:
    .addr .loword(Anim_Scripts+10160)

AnimTable_TypeD6:
    .addr .loword(Anim_Scripts+10176)

AnimTable_TypeD3:
    .addr .loword(Anim_Scripts+9959)
    .addr .loword(Anim_Scripts+9959)
    .addr .loword(Anim_Scripts+9959)
    .addr .loword(Anim_Scripts+9970)
    .addr .loword(Anim_Scripts+9970)
    .addr .loword(Anim_Scripts+9970)

AnimTable_Type98:
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10625)
    .addr .loword(Anim_Scripts+10644)
    .addr .loword(Anim_Scripts+10663)

AnimTable_TypeF0:
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10238)
    .addr .loword(Anim_Scripts+10260)
    .addr .loword(Anim_Scripts+10282)
    .addr .loword(Anim_Scripts+10318)
    .addr .loword(Anim_Scripts+10343)
    .addr .loword(Anim_Scripts+10365)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10626)
    .addr .loword(Anim_Scripts+10645)
    .addr .loword(Anim_Scripts+10664)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10238)
    .addr .loword(Anim_Scripts+10260)
    .addr .loword(Anim_Scripts+10282)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10238)
    .addr .loword(Anim_Scripts+10260)
    .addr .loword(Anim_Scripts+10282)
    .addr .loword(Anim_Scripts+10254)
    .addr .loword(Anim_Scripts+10276)
    .addr .loword(Anim_Scripts+10296)
    .addr .loword(Anim_Scripts+10334)
    .addr .loword(Anim_Scripts+10359)
    .addr .loword(Anim_Scripts+10377)
    .addr .loword(Anim_Scripts+10625)
    .addr .loword(Anim_Scripts+10644)
    .addr .loword(Anim_Scripts+10663)
    .addr .loword(Anim_Scripts+10638)
    .addr .loword(Anim_Scripts+10657)
    .addr .loword(Anim_Scripts+10676)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10437)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10437)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10437)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10437)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10437)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10437)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10437)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10437)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10318)
    .addr .loword(Anim_Scripts+10343)
    .addr .loword(Anim_Scripts+10365)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10473)
    .addr .loword(Anim_Scripts+10511)
    .addr .loword(Anim_Scripts+10549)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10220)
    .addr .loword(Anim_Scripts+10220)
    .addr .loword(Anim_Scripts+10220)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10437)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10190)
    .addr .loword(Anim_Scripts+10198)
    .addr .loword(Anim_Scripts+10206)

AnimTable_Type88:
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10625)
    .addr .loword(Anim_Scripts+10644)
    .addr .loword(Anim_Scripts+10682)

AnimTable_TypeF3:
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10238)
    .addr .loword(Anim_Scripts+10260)
    .addr .loword(Anim_Scripts+10302)
    .addr .loword(Anim_Scripts+10318)
    .addr .loword(Anim_Scripts+10343)
    .addr .loword(Anim_Scripts+10383)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10626)
    .addr .loword(Anim_Scripts+10645)
    .addr .loword(Anim_Scripts+10302)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10238)
    .addr .loword(Anim_Scripts+10260)
    .addr .loword(Anim_Scripts+10302)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10238)
    .addr .loword(Anim_Scripts+10260)
    .addr .loword(Anim_Scripts+10302)
    .addr .loword(Anim_Scripts+10254)
    .addr .loword(Anim_Scripts+10276)
    .addr .loword(Anim_Scripts+10312)
    .addr .loword(Anim_Scripts+10334)
    .addr .loword(Anim_Scripts+10359)
    .addr .loword(Anim_Scripts+10395)
    .addr .loword(Anim_Scripts+10625)
    .addr .loword(Anim_Scripts+10644)
    .addr .loword(Anim_Scripts+10682)
    .addr .loword(Anim_Scripts+10638)
    .addr .loword(Anim_Scripts+10657)
    .addr .loword(Anim_Scripts+10688)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10455)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10455)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10455)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10455)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10455)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10455)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10455)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10455)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10318)
    .addr .loword(Anim_Scripts+10343)
    .addr .loword(Anim_Scripts+10383)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10473)
    .addr .loword(Anim_Scripts+10511)
    .addr .loword(Anim_Scripts+10587)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10340)
    .addr .loword(Anim_Scripts+10214)
    .addr .loword(Anim_Scripts+10220)
    .addr .loword(Anim_Scripts+10226)
    .addr .loword(Anim_Scripts+10401)
    .addr .loword(Anim_Scripts+10419)
    .addr .loword(Anim_Scripts+10455)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10192)
    .addr .loword(Anim_Scripts+10200)
    .addr .loword(Anim_Scripts+10208)
    .addr .loword(Anim_Scripts+10190)
    .addr .loword(Anim_Scripts+10198)
    .addr .loword(Anim_Scripts+10206)

AnimTable_Type84:
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9337)
    .addr .loword(Anim_Scripts+9342)
    .addr .loword(Anim_Scripts+9347)
    .addr .loword(Anim_Scripts+9360)
    .addr .loword(Anim_Scripts+9373)
    .addr .loword(Anim_Scripts+9390)
    .addr .loword(Anim_Scripts+9401)
    .addr .loword(Anim_Scripts+9412)

AnimTable_Type9B:
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9337)
    .addr .loword(Anim_Scripts+9342)
    .addr .loword(Anim_Scripts+9510)
    .addr .loword(Anim_Scripts+9542)
    .addr .loword(Anim_Scripts+9559)
    .addr .loword(Anim_Scripts+9495)
    .addr .loword(Anim_Scripts+9527)
    .addr .loword(Anim_Scripts+9576)

AnimTable_TypeA8:
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9337)
    .addr .loword(Anim_Scripts+9342)
    .addr .loword(Anim_Scripts+9591)
    .addr .loword(Anim_Scripts+9608)
    .addr .loword(Anim_Scripts+9625)
    .addr .loword(Anim_Scripts+9591)
    .addr .loword(Anim_Scripts+9608)
    .addr .loword(Anim_Scripts+9625)

AnimTable_TypeB0:
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9337)
    .addr .loword(Anim_Scripts+9342)
    .addr .loword(Anim_Scripts+9642)
    .addr .loword(Anim_Scripts+9542)
    .addr .loword(Anim_Scripts+9659)
    .addr .loword(Anim_Scripts+9642)
    .addr .loword(Anim_Scripts+9542)
    .addr .loword(Anim_Scripts+9659)

AnimTable_TypeA7:
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9337)
    .addr .loword(Anim_Scripts+9342)
    .addr .loword(Anim_Scripts+9591)
    .addr .loword(Anim_Scripts+9608)
    .addr .loword(Anim_Scripts+9765)
    .addr .loword(Anim_Scripts+9591)
    .addr .loword(Anim_Scripts+9608)
    .addr .loword(Anim_Scripts+9765)

AnimTable_TypeB1:
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9337)
    .addr .loword(Anim_Scripts+9342)
    .addr .loword(Anim_Scripts+9745)
    .addr .loword(Anim_Scripts+9608)
    .addr .loword(Anim_Scripts+9748)
    .addr .loword(Anim_Scripts+9745)
    .addr .loword(Anim_Scripts+9608)
    .addr .loword(Anim_Scripts+9748)

AnimTable_ShopkeeperDoublePrice:
    .addr .loword(Anim_Scripts+9427)
    .addr .loword(Anim_Scripts+9427)
    .addr .loword(Anim_Scripts+9427)
    .addr .loword(Anim_Scripts+9510)
    .addr .loword(Anim_Scripts+9542)
    .addr .loword(Anim_Scripts+9542)
    .addr .loword(Anim_Scripts+9510)
    .addr .loword(Anim_Scripts+9542)
    .addr .loword(Anim_Scripts+9542)

AnimTable_Type9D:
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9467)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9467)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9467)
    .addr .loword(Anim_Scripts+9460)

AnimTable_TypeA2:
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)

AnimTable_TypeA3:
    .addr .loword(Anim_Scripts+9470)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9470)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9470)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)

AnimTable_TypeCE:
    .addr .loword(Anim_Scripts+9488)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9488)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9488)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)

AnimTable_Shopkeeper:
    .addr .loword(Anim_Scripts+9488)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9488)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9488)
    .addr .loword(Anim_Scripts+9460)
    .addr .loword(Anim_Scripts+9460)

AnimTable_TypeAD:
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9337)
    .addr .loword(Anim_Scripts+9342)
    .addr .loword(Anim_Scripts+9510)
    .addr .loword(Anim_Scripts+9542)
    .addr .loword(Anim_Scripts+9694)
    .addr .loword(Anim_Scripts+9510)
    .addr .loword(Anim_Scripts+9542)
    .addr .loword(Anim_Scripts+9694)

AnimTable_TypeB4:
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9337)
    .addr .loword(Anim_Scripts+9342)
    .addr .loword(Anim_Scripts+9711)
    .addr .loword(Anim_Scripts+9608)
    .addr .loword(Anim_Scripts+9728)
    .addr .loword(Anim_Scripts+9711)
    .addr .loword(Anim_Scripts+9608)
    .addr .loword(Anim_Scripts+9728)

AnimTable_TypeBA:
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9337)
    .addr .loword(Anim_Scripts+9342)
    .addr .loword(Anim_Scripts+9782)
    .addr .loword(Anim_Scripts+9797)
    .addr .loword(Anim_Scripts+9800)
    .addr .loword(Anim_Scripts+9805)
    .addr .loword(Anim_Scripts+9782)
    .addr .loword(Anim_Scripts+9782)

AnimTable_TypeCC:
    .addr .loword(Anim_Scripts+9812)
    .addr .loword(Anim_Scripts+9812)
    .addr .loword(Anim_Scripts+9812)
    .addr .loword(Anim_Scripts+9812)
    .addr .loword(Anim_Scripts+9812)
    .addr .loword(Anim_Scripts+9812)
    .addr .loword(Anim_Scripts+9812)
    .addr .loword(Anim_Scripts+9812)
    .addr .loword(Anim_Scripts+9812)

AnimTable_TypeB5:
    .addr .loword(Anim_Scripts+9821)
    .addr .loword(Anim_Scripts+9821)
    .addr .loword(Anim_Scripts+9821)
    .addr .loword(Anim_Scripts+9821)
    .addr .loword(Anim_Scripts+9821)
    .addr .loword(Anim_Scripts+9821)

AnimTable_TypeA4:
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9337)
    .addr .loword(Anim_Scripts+9342)
    .addr .loword(Anim_Scripts+9828)
    .addr .loword(Anim_Scripts+9608)
    .addr .loword(Anim_Scripts+9728)
    .addr .loword(Anim_Scripts+9828)
    .addr .loword(Anim_Scripts+9608)
    .addr .loword(Anim_Scripts+9728)

AnimTable_TypeC4:
    .addr .loword(Anim_Scripts+9330)
    .addr .loword(Anim_Scripts+9337)
    .addr .loword(Anim_Scripts+9342)
    .addr .loword(Anim_Scripts+9845)
    .addr .loword(Anim_Scripts+9862)
    .addr .loword(Anim_Scripts+9728)
    .addr .loword(Anim_Scripts+9845)
    .addr .loword(Anim_Scripts+9862)
    .addr .loword(Anim_Scripts+9728)

AnimTable_Type9E:
    .addr .loword(Anim_Scripts+9800)
    .addr .loword(Anim_Scripts+9337)
    .addr .loword(Anim_Scripts+9342)
    .addr .loword(Anim_Scripts+9891)
    .addr .loword(Anim_Scripts+9879)
    .addr .loword(Anim_Scripts+9903)

AnimTable_Type89:
    .addr .loword(Anim_Scripts+9335)
    .addr .loword(Anim_Scripts+9335)
    .addr .loword(Anim_Scripts+9329)
    .incbin "assets/anim/tables_a.bin", $E76, $4A

Anim_FrameLists:
    .incbin "assets/anim/frame_lists.bin", $0, $1C

FrameList_Lullabud:
    .incbin "assets/anim/frame_lists.bin", $1C, $32

FrameList_WeepyEye:
    .incbin "assets/anim/frame_lists.bin", $4E, $66

FrameList_Basilisk:
    .incbin "assets/anim/frame_lists.bin", $B4, $22

FrameList_Blat:
    .incbin "assets/anim/frame_lists.bin", $D6, $1A

FrameList_BuzzBee:
    .incbin "assets/anim/frame_lists.bin", $F0, $34

FrameList_Eggatrice:
    .incbin "assets/anim/frame_lists.bin", $124, $22

FrameList_MadMallard:
    .incbin "assets/anim/frame_lists.bin", $146, $76

FrameList_SteamedCrab:
    .incbin "assets/anim/frame_lists.bin", $1BC, $58

FrameList_FierceHead:
    .incbin "assets/anim/frame_lists.bin", $214, $46

FrameList_TomatoMan:
    .incbin "assets/anim/frame_lists.bin", $25A, $24

FrameList_EvilSword:
    .incbin "assets/anim/frame_lists.bin", $27E, $1A

FrameList_EyeSpy:
    .incbin "assets/anim/frame_lists.bin", $298, $58

FrameList_KimonoBird:
    .incbin "assets/anim/frame_lists.bin", $2F0, $24

FrameList_DarkFunk:
    .incbin "assets/anim/frame_lists.bin", $314, $3E

FrameList_Iffish:
    .incbin "assets/anim/frame_lists.bin", $352, $9C

FrameList_Specter:
    .incbin "assets/anim/frame_lists.bin", $3EE, $1C

FrameList_GreenDrop:
    .incbin "assets/anim/frame_lists.bin", $40A, $40

FrameList_KidGoblin:
    .incbin "assets/anim/frame_lists.bin", $44A, $5C

FrameList_Marmablue:
    .incbin "assets/anim/frame_lists.bin", $4A6, $24

FrameList_GriffinHand:
    .incbin "assets/anim/frame_lists.bin", $4CA, $1C

FrameList_Emberman:
    .incbin "assets/anim/frame_lists.bin", $4E6, $2E

FrameList_ArmoredMan:
    .incbin "assets/anim/frame_lists.bin", $514, $56

FrameList_Crawler:
    .incbin "assets/anim/frame_lists.bin", $56A, $5C

FrameList_MysticBook:
    .incbin "assets/anim/frame_lists.bin", $5C6, $30

FrameList_PolterChair:
    .incbin "assets/anim/frame_lists.bin", $5F6, $26

FrameList_Mushboom:
    .incbin "assets/anim/frame_lists.bin", $61C, $4A

FrameList_MimicBox:
    .incbin "assets/anim/frame_lists.bin", $666, $26

FrameList_Pebbler:
    .incbin "assets/anim/frame_lists.bin", $68C, $70

FrameList_DarkNinja:
    .incbin "assets/anim/frame_lists.bin", $6FC, $5C

FrameList_ChobinHood:
    .incbin "assets/anim/frame_lists.bin", $758, $3A

FrameList_PumpkinBomb:
    .incbin "assets/anim/frame_lists.bin", $792, $1A

FrameList_Rabite:
    .incbin "assets/anim/frame_lists.bin", $7AC, $24

FrameList_WaterThug:
    .incbin "assets/anim/frame_lists.bin", $7D0, $4C

FrameList_SandStinger:
    .incbin "assets/anim/frame_lists.bin", $81C, $46

FrameList_SpiderLegs:
    .incbin "assets/anim/frame_lists.bin", $862, $1E

FrameList_Imp:
    .incbin "assets/anim/frame_lists.bin", $880, $40

FrameList_Shellblast:
    .incbin "assets/anim/frame_lists.bin", $8C0, $4C

FrameList_ChessKnight:
    .incbin "assets/anim/frame_lists.bin", $90C, $28

FrameList_Werewolf:
    .incbin "assets/anim/frame_lists.bin", $934, $5E

FrameList_Howler:
    .incbin "assets/anim/frame_lists.bin", $992, $34

FrameList_Zombie:
    .incbin "assets/anim/frame_lists.bin", $9C6, $58

FrameList_MagicLock:
    .incbin "assets/anim/frame_lists.bin", $A1E, $6E

FrameList_TypeF9:
    .incbin "assets/anim/frame_lists.bin", $A8C, $2A

Anim_MonsterTables:
    .addr .loword(Anim_Scripts+15360)
    .addr .loword(Anim_Scripts+15367)
    .addr .loword(Anim_Scripts+15374)
    .addr .loword(Anim_Scripts+15381)
    .addr .loword(Anim_Scripts+15398)
    .addr .loword(Anim_Scripts+15415)
    .addr .loword(Anim_Scripts+15432)
    .addr .loword(Anim_Scripts+15465)
    .addr .loword(Anim_Scripts+15498)
    .addr .loword(Anim_Scripts+15360)
    .addr .loword(Anim_Scripts+15367)
    .addr .loword(Anim_Scripts+15374)
    .addr .loword(Anim_Scripts+15531)
    .addr .loword(Anim_Scripts+15548)
    .addr .loword(Anim_Scripts+15565)
    .addr .loword(Anim_Scripts+15582)
    .addr .loword(Anim_Scripts+15599)
    .addr .loword(Anim_Scripts+15616)
    .addr .loword(Anim_Scripts+15633)
    .addr .loword(Anim_Scripts+15652)
    .addr .loword(Anim_Scripts+15671)
    .addr .loword(Anim_Scripts+15682)
    .addr .loword(Anim_Scripts+15701)
    .addr .loword(Anim_Scripts+15720)
    .addr .loword(Anim_Scripts+15739)
    .addr .loword(Anim_Scripts+15758)
    .addr .loword(Anim_Scripts+15777)
    .addr .loword(Anim_Scripts+15796)
    .addr .loword(Anim_Scripts+15837)
    .addr .loword(Anim_Scripts+15878)
    .addr .loword(Anim_Scripts+15919)
    .addr .loword(Anim_Scripts+15919)
    .addr .loword(Anim_Scripts+15919)
    .addr .loword(Anim_Scripts+15933)
    .addr .loword(Anim_Scripts+15948)
    .addr .loword(Anim_Scripts+15957)
    .addr .loword(Anim_Scripts+15970)
    .addr .loword(Anim_Scripts+15982)
    .addr .loword(Anim_Scripts+15994)
    .addr .loword(Anim_Scripts+16006)
    .addr .loword(Anim_Scripts+16038)
    .addr .loword(Anim_Scripts+16070)
    .addr .loword(Anim_Scripts+16006)
    .addr .loword(Anim_Scripts+16038)
    .addr .loword(Anim_Scripts+16070)
    .addr .loword(Anim_Scripts+16102)
    .addr .loword(Anim_Scripts+16102)
    .addr .loword(Anim_Scripts+16102)
    .addr .loword(Anim_Scripts+16140)
    .addr .loword(Anim_Scripts+16140)
    .addr .loword(Anim_Scripts+16140)
    .addr .loword(Anim_Scripts+16180)
    .addr .loword(Anim_Scripts+16180)
    .addr .loword(Anim_Scripts+16180)
    .addr .loword(Anim_Scripts+16212)
    .addr .loword(Anim_Scripts+16217)
    .addr .loword(Anim_Scripts+16222)
    .addr .loword(Anim_Scripts+16227)
    .addr .loword(Anim_Scripts+16233)
    .addr .loword(Anim_Scripts+16239)
    .addr .loword(Anim_Scripts+16245)
    .addr .loword(Anim_Scripts+16249)
    .addr .loword(Anim_Scripts+16253)

; Shared animation table: 15 Ai_TypeTable records point their byte-5 word here (named after the lowest
; type, Mushboom); each of those records keeps its own attack table (byte 7) and frame lists.
AnimTable_Mushboom:
    .addr .loword(Anim_Scripts+16257)
    .addr .loword(Anim_Scripts+16264)
    .addr .loword(Anim_Scripts+16271)
    .addr .loword(Anim_Scripts+16278)
    .addr .loword(Anim_Scripts+16293)
    .addr .loword(Anim_Scripts+16308)
    .addr .loword(Anim_Scripts+16323)
    .addr .loword(Anim_Scripts+16338)
    .addr .loword(Anim_Scripts+16353)
    .addr .loword(Anim_Scripts+16257)
    .addr .loword(Anim_Scripts+16264)
    .addr .loword(Anim_Scripts+16271)
    .addr .loword(Anim_Scripts+16368)
    .addr .loword(Anim_Scripts+16385)
    .addr .loword(Anim_Scripts+16402)
    .addr .loword(Anim_Scripts+16419)
    .addr .loword(Anim_Scripts+16436)
    .addr .loword(Anim_Scripts+16453)
    .addr .loword(Anim_Scripts+16470)
    .addr .loword(Anim_Scripts+16470)
    .addr .loword(Anim_Scripts+16470)
    .addr .loword(Anim_Scripts+16488)
    .addr .loword(Anim_Scripts+16507)
    .addr .loword(Anim_Scripts+16526)
    .addr .loword(Anim_Scripts+16545)
    .addr .loword(Anim_Scripts+16545)
    .addr .loword(Anim_Scripts+16545)
    .addr .loword(Anim_Scripts+16562)
    .addr .loword(Anim_Scripts+16603)
    .addr .loword(Anim_Scripts+16644)
    .addr .loword(Anim_Scripts+16685)
    .addr .loword(Anim_Scripts+16685)
    .addr .loword(Anim_Scripts+16685)
    .addr .loword(Anim_Scripts+16699)
    .addr .loword(Anim_Scripts+16718)
    .addr .loword(Anim_Scripts+16735)
    .addr .loword(Anim_Scripts+16752)
    .addr .loword(Anim_Scripts+16764)
    .addr .loword(Anim_Scripts+16776)
    .addr .loword(Anim_Scripts+16788)
    .addr .loword(Anim_Scripts+16816)
    .addr .loword(Anim_Scripts+16844)
    .addr .loword(Anim_Scripts+16788)
    .addr .loword(Anim_Scripts+16816)
    .addr .loword(Anim_Scripts+16844)
    .addr .loword(Anim_Scripts+16872)
    .addr .loword(Anim_Scripts+16872)
    .addr .loword(Anim_Scripts+16872)
    .addr .loword(Anim_Scripts+16910)
    .addr .loword(Anim_Scripts+16910)
    .addr .loword(Anim_Scripts+16910)
    .addr .loword(Anim_Scripts+16950)
    .addr .loword(Anim_Scripts+16950)
    .addr .loword(Anim_Scripts+16950)
    .addr .loword(Anim_Scripts+16982)
    .addr .loword(Anim_Scripts+16987)
    .addr .loword(Anim_Scripts+16992)
    .addr .loword(Anim_Scripts+16997)
    .addr .loword(Anim_Scripts+17003)
    .addr .loword(Anim_Scripts+17009)
    .addr .loword(Anim_Scripts+17015)
    .addr .loword(Anim_Scripts+17019)
    .addr .loword(Anim_Scripts+17023)

AnimTable_Lullabud:
    .addr .loword(Anim_Scripts+17027)
    .addr .loword(Anim_Scripts+17038)
    .addr .loword(Anim_Scripts+17049)
    .addr .loword(Anim_Scripts+17060)
    .addr .loword(Anim_Scripts+17076)
    .addr .loword(Anim_Scripts+17092)
    .addr .loword(Anim_Scripts+17108)
    .addr .loword(Anim_Scripts+17122)
    .addr .loword(Anim_Scripts+17136)
    .addr .loword(Anim_Scripts+17027)
    .addr .loword(Anim_Scripts+17038)
    .addr .loword(Anim_Scripts+17049)
    .addr .loword(Anim_Scripts+17150)
    .addr .loword(Anim_Scripts+17166)
    .addr .loword(Anim_Scripts+17182)
    .addr .loword(Anim_Scripts+17198)
    .addr .loword(Anim_Scripts+17214)
    .addr .loword(Anim_Scripts+17230)
    .addr .loword(Anim_Scripts+17246)
    .addr .loword(Anim_Scripts+17246)
    .addr .loword(Anim_Scripts+17246)
    .addr .loword(Anim_Scripts+17264)
    .addr .loword(Anim_Scripts+17275)
    .addr .loword(Anim_Scripts+17286)
    .addr .loword(Anim_Scripts+17297)
    .addr .loword(Anim_Scripts+17297)
    .addr .loword(Anim_Scripts+17297)
    .addr .loword(Anim_Scripts+17316)
    .addr .loword(Anim_Scripts+17357)
    .addr .loword(Anim_Scripts+17398)
    .addr .loword(Anim_Scripts+17439)
    .addr .loword(Anim_Scripts+17439)
    .addr .loword(Anim_Scripts+17439)
    .addr .loword(Anim_Scripts+17453)
    .addr .loword(Anim_Scripts+17472)
    .addr .loword(Anim_Scripts+17491)
    .addr .loword(Anim_Scripts+17510)
    .addr .loword(Anim_Scripts+17522)
    .addr .loword(Anim_Scripts+17534)
    .addr .loword(Anim_Scripts+17546)
    .addr .loword(Anim_Scripts+17574)
    .addr .loword(Anim_Scripts+17602)
    .addr .loword(Anim_Scripts+17546)
    .addr .loword(Anim_Scripts+17574)
    .addr .loword(Anim_Scripts+17602)
    .addr .loword(Anim_Scripts+17630)
    .addr .loword(Anim_Scripts+17630)
    .addr .loword(Anim_Scripts+17630)
    .addr .loword(Anim_Scripts+17668)
    .addr .loword(Anim_Scripts+17668)
    .addr .loword(Anim_Scripts+17668)
    .addr .loword(Anim_Scripts+17708)
    .addr .loword(Anim_Scripts+17708)
    .addr .loword(Anim_Scripts+17708)
    .addr .loword(Anim_Scripts+17740)
    .addr .loword(Anim_Scripts+17745)
    .addr .loword(Anim_Scripts+17750)
    .addr .loword(Anim_Scripts+17755)
    .addr .loword(Anim_Scripts+17764)
    .addr .loword(Anim_Scripts+17773)
    .addr .loword(Anim_Scripts+17782)
    .addr .loword(Anim_Scripts+17786)
    .addr .loword(Anim_Scripts+17790)

AnimTable_Blat:
    .addr .loword(Anim_Scripts+17794)
    .addr .loword(Anim_Scripts+17794)
    .addr .loword(Anim_Scripts+17794)
    .addr .loword(Anim_Scripts+17806)
    .addr .loword(Anim_Scripts+17814)
    .addr .loword(Anim_Scripts+17822)
    .addr .loword(Anim_Scripts+17830)
    .addr .loword(Anim_Scripts+17838)
    .addr .loword(Anim_Scripts+17846)
    .addr .loword(Anim_Scripts+17794)
    .addr .loword(Anim_Scripts+17794)
    .addr .loword(Anim_Scripts+17794)
    .addr .loword(Anim_Scripts+17854)
    .addr .loword(Anim_Scripts+17869)
    .addr .loword(Anim_Scripts+17877)
    .addr .loword(Anim_Scripts+17885)
    .addr .loword(Anim_Scripts+17893)
    .addr .loword(Anim_Scripts+17901)
    .addr .loword(Anim_Scripts+17909)
    .addr .loword(Anim_Scripts+17909)
    .addr .loword(Anim_Scripts+17909)
    .addr .loword(Anim_Scripts+17929)
    .addr .loword(Anim_Scripts+17929)
    .addr .loword(Anim_Scripts+17929)
    .addr .loword(Anim_Scripts+17948)
    .addr .loword(Anim_Scripts+17948)
    .addr .loword(Anim_Scripts+17948)
    .addr .loword(Anim_Scripts+17975)
    .addr .loword(Anim_Scripts+18012)
    .addr .loword(Anim_Scripts+18049)
    .addr .loword(Anim_Scripts+18086)
    .addr .loword(Anim_Scripts+18086)
    .addr .loword(Anim_Scripts+18086)
    .addr .loword(Anim_Scripts+18101)
    .addr .loword(Anim_Scripts+18101)
    .addr .loword(Anim_Scripts+18101)
    .addr .loword(Anim_Scripts+18131)
    .addr .loword(Anim_Scripts+18147)
    .addr .loword(Anim_Scripts+18163)
    .addr .loword(Anim_Scripts+18179)
    .addr .loword(Anim_Scripts+18194)
    .addr .loword(Anim_Scripts+18209)
    .addr .loword(Anim_Scripts+18179)
    .addr .loword(Anim_Scripts+18194)
    .addr .loword(Anim_Scripts+18209)
    .addr .loword(Anim_Scripts+18224)
    .addr .loword(Anim_Scripts+18224)
    .addr .loword(Anim_Scripts+18224)
    .addr .loword(Anim_Scripts+18262)
    .addr .loword(Anim_Scripts+18262)
    .addr .loword(Anim_Scripts+18262)
    .addr .loword(Anim_Scripts+18302)
    .addr .loword(Anim_Scripts+18302)
    .addr .loword(Anim_Scripts+18302)
    .addr .loword(Anim_Scripts+18334)
    .addr .loword(Anim_Scripts+18334)
    .addr .loword(Anim_Scripts+18334)
    .addr .loword(Anim_Scripts+18339)
    .addr .loword(Anim_Scripts+18339)
    .addr .loword(Anim_Scripts+18339)
    .addr .loword(Anim_Scripts+18355)
    .addr .loword(Anim_Scripts+18355)
    .addr .loword(Anim_Scripts+18355)

AnimTable_Marmablue:
    .addr .loword(Anim_Scripts+18360)
    .addr .loword(Anim_Scripts+18360)
    .addr .loword(Anim_Scripts+18360)
    .addr .loword(Anim_Scripts+18376)
    .addr .loword(Anim_Scripts+18384)
    .addr .loword(Anim_Scripts+18392)
    .addr .loword(Anim_Scripts+18400)
    .addr .loword(Anim_Scripts+18411)
    .addr .loword(Anim_Scripts+18422)
    .addr .loword(Anim_Scripts+18433)
    .addr .loword(Anim_Scripts+18433)
    .addr .loword(Anim_Scripts+18433)
    .addr .loword(Anim_Scripts+18441)
    .addr .loword(Anim_Scripts+18449)
    .addr .loword(Anim_Scripts+18457)
    .addr .loword(Anim_Scripts+18465)
    .addr .loword(Anim_Scripts+18473)
    .addr .loword(Anim_Scripts+18481)
    .addr .loword(Anim_Scripts+18489)
    .addr .loword(Anim_Scripts+18489)
    .addr .loword(Anim_Scripts+18489)
    .addr .loword(Anim_Scripts+18501)
    .addr .loword(Anim_Scripts+18501)
    .addr .loword(Anim_Scripts+18501)
    .addr .loword(Anim_Scripts+18520)
    .addr .loword(Anim_Scripts+18520)
    .addr .loword(Anim_Scripts+18520)
    .addr .loword(Anim_Scripts+18547)
    .addr .loword(Anim_Scripts+18584)
    .addr .loword(Anim_Scripts+18621)
    .addr .loword(Anim_Scripts+18658)
    .addr .loword(Anim_Scripts+18658)
    .addr .loword(Anim_Scripts+18658)
    .addr .loword(Anim_Scripts+18673)
    .addr .loword(Anim_Scripts+18673)
    .addr .loword(Anim_Scripts+18673)
    .addr .loword(Anim_Scripts+18699)
    .addr .loword(Anim_Scripts+18699)
    .addr .loword(Anim_Scripts+18699)
    .addr .loword(Anim_Scripts+18712)
    .addr .loword(Anim_Scripts+18728)
    .addr .loword(Anim_Scripts+18744)
    .addr .loword(Anim_Scripts+18712)
    .addr .loword(Anim_Scripts+18728)
    .addr .loword(Anim_Scripts+18744)
    .addr .loword(Anim_Scripts+18760)
    .addr .loword(Anim_Scripts+18760)
    .addr .loword(Anim_Scripts+18760)
    .addr .loword(Anim_Scripts+18760)
    .addr .loword(Anim_Scripts+18760)
    .addr .loword(Anim_Scripts+18760)
    .addr .loword(Anim_Scripts+18760)
    .addr .loword(Anim_Scripts+18760)
    .addr .loword(Anim_Scripts+18760)
    .addr .loword(Anim_Scripts+18763)
    .addr .loword(Anim_Scripts+18763)
    .addr .loword(Anim_Scripts+18763)
    .addr .loword(Anim_Scripts+18768)
    .addr .loword(Anim_Scripts+18768)
    .addr .loword(Anim_Scripts+18768)
    .addr .loword(Anim_Scripts+18784)
    .addr .loword(Anim_Scripts+18784)
    .addr .loword(Anim_Scripts+18784)

AnimTable_Iffish:
    .addr .loword(Anim_Scripts+18789)
    .addr .loword(Anim_Scripts+18800)
    .addr .loword(Anim_Scripts+18811)
    .addr .loword(Anim_Scripts+18822)
    .addr .loword(Anim_Scripts+18845)
    .addr .loword(Anim_Scripts+18868)
    .addr .loword(Anim_Scripts+18891)
    .addr .loword(Anim_Scripts+18917)
    .addr .loword(Anim_Scripts+18943)
    .addr .loword(Anim_Scripts+18789)
    .addr .loword(Anim_Scripts+18800)
    .addr .loword(Anim_Scripts+18811)
    .addr .loword(Anim_Scripts+18969)
    .addr .loword(Anim_Scripts+18992)
    .addr .loword(Anim_Scripts+19015)
    .addr .loword(Anim_Scripts+19038)
    .addr .loword(Anim_Scripts+19061)
    .addr .loword(Anim_Scripts+19084)
    .addr .loword(Anim_Scripts+19107)
    .addr .loword(Anim_Scripts+19107)
    .addr .loword(Anim_Scripts+19107)
    .addr .loword(Anim_Scripts+19131)
    .addr .loword(Anim_Scripts+19131)
    .addr .loword(Anim_Scripts+19131)
    .addr .loword(Anim_Scripts+19150)
    .addr .loword(Anim_Scripts+19150)
    .addr .loword(Anim_Scripts+19150)
    .addr .loword(Anim_Scripts+19175)
    .addr .loword(Anim_Scripts+19206)
    .addr .loword(Anim_Scripts+19237)
    .addr .loword(Anim_Scripts+19268)
    .addr .loword(Anim_Scripts+19268)
    .addr .loword(Anim_Scripts+19268)
    .addr .loword(Anim_Scripts+19283)
    .addr .loword(Anim_Scripts+19283)
    .addr .loword(Anim_Scripts+19283)
    .addr .loword(Anim_Scripts+19302)
    .addr .loword(Anim_Scripts+19315)
    .addr .loword(Anim_Scripts+19328)
    .addr .loword(Anim_Scripts+19341)
    .addr .loword(Anim_Scripts+19363)
    .addr .loword(Anim_Scripts+19385)
    .addr .loword(Anim_Scripts+19341)
    .addr .loword(Anim_Scripts+19363)
    .addr .loword(Anim_Scripts+19385)
    .addr .loword(Anim_Scripts+19407)
    .addr .loword(Anim_Scripts+19407)
    .addr .loword(Anim_Scripts+19407)
    .addr .loword(Anim_Scripts+19407)
    .addr .loword(Anim_Scripts+19407)
    .addr .loword(Anim_Scripts+19407)
    .addr .loword(Anim_Scripts+19407)
    .addr .loword(Anim_Scripts+19407)
    .addr .loword(Anim_Scripts+19407)
    .addr .loword(Anim_Scripts+19410)
    .addr .loword(Anim_Scripts+19415)
    .addr .loword(Anim_Scripts+19420)
    .addr .loword(Anim_Scripts+19425)
    .addr .loword(Anim_Scripts+19435)
    .addr .loword(Anim_Scripts+19445)
    .addr .loword(Anim_Scripts+19455)
    .addr .loword(Anim_Scripts+19455)
    .addr .loword(Anim_Scripts+19455)

AnimTable_Rabite:
    .addr .loword(Anim_Scripts+19460)
    .addr .loword(Anim_Scripts+19460)
    .addr .loword(Anim_Scripts+19460)
    .addr .loword(Anim_Scripts+19471)
    .addr .loword(Anim_Scripts+19496)
    .addr .loword(Anim_Scripts+19521)
    .addr .loword(Anim_Scripts+19546)
    .addr .loword(Anim_Scripts+19578)
    .addr .loword(Anim_Scripts+19610)
    .addr .loword(Anim_Scripts+19642)
    .addr .loword(Anim_Scripts+19642)
    .addr .loword(Anim_Scripts+19642)
    .addr .loword(Anim_Scripts+19645)
    .addr .loword(Anim_Scripts+19675)
    .addr .loword(Anim_Scripts+19705)
    .addr .loword(Anim_Scripts+19735)
    .addr .loword(Anim_Scripts+19765)
    .addr .loword(Anim_Scripts+19795)
    .addr .loword(Anim_Scripts+19825)
    .addr .loword(Anim_Scripts+19825)
    .addr .loword(Anim_Scripts+19825)
    .addr .loword(Anim_Scripts+19843)
    .addr .loword(Anim_Scripts+19843)
    .addr .loword(Anim_Scripts+19843)
    .addr .loword(Anim_Scripts+19862)
    .addr .loword(Anim_Scripts+19862)
    .addr .loword(Anim_Scripts+19862)
    .addr .loword(Anim_Scripts+19883)
    .addr .loword(Anim_Scripts+19913)
    .addr .loword(Anim_Scripts+19943)
    .addr .loword(Anim_Scripts+19973)
    .addr .loword(Anim_Scripts+19973)
    .addr .loword(Anim_Scripts+19973)
    .addr .loword(Anim_Scripts+19988)
    .addr .loword(Anim_Scripts+19988)
    .addr .loword(Anim_Scripts+19988)
    .addr .loword(Anim_Scripts+20017)
    .addr .loword(Anim_Scripts+20017)
    .addr .loword(Anim_Scripts+20017)
    .addr .loword(Anim_Scripts+20025)
    .addr .loword(Anim_Scripts+20055)
    .addr .loword(Anim_Scripts+20085)
    .addr .loword(Anim_Scripts+20025)
    .addr .loword(Anim_Scripts+20055)
    .addr .loword(Anim_Scripts+20085)
    .addr .loword(Anim_Scripts+20115)
    .addr .loword(Anim_Scripts+20115)
    .addr .loword(Anim_Scripts+20115)
    .addr .loword(Anim_Scripts+20153)
    .addr .loword(Anim_Scripts+20153)
    .addr .loword(Anim_Scripts+20153)
    .addr .loword(Anim_Scripts+20193)
    .addr .loword(Anim_Scripts+20193)
    .addr .loword(Anim_Scripts+20193)
    .addr .loword(Anim_Scripts+20225)
    .addr .loword(Anim_Scripts+20225)
    .addr .loword(Anim_Scripts+20225)
    .addr .loword(Anim_Scripts+20230)
    .addr .loword(Anim_Scripts+20230)
    .addr .loword(Anim_Scripts+20230)
    .addr .loword(Anim_Scripts+20240)
    .addr .loword(Anim_Scripts+20240)
    .addr .loword(Anim_Scripts+20240)

AnimTable_SandStinger:
    .addr .loword(Anim_Scripts+20245)
    .addr .loword(Anim_Scripts+20245)
    .addr .loword(Anim_Scripts+20245)
    .addr .loword(Anim_Scripts+20256)
    .addr .loword(Anim_Scripts+20264)
    .addr .loword(Anim_Scripts+20272)
    .addr .loword(Anim_Scripts+20280)
    .addr .loword(Anim_Scripts+20288)
    .addr .loword(Anim_Scripts+20296)
    .addr .loword(Anim_Scripts+20304)
    .addr .loword(Anim_Scripts+20304)
    .addr .loword(Anim_Scripts+20304)
    .addr .loword(Anim_Scripts+20311)
    .addr .loword(Anim_Scripts+20319)
    .addr .loword(Anim_Scripts+20327)
    .addr .loword(Anim_Scripts+20335)
    .addr .loword(Anim_Scripts+20343)
    .addr .loword(Anim_Scripts+20351)
    .addr .loword(Anim_Scripts+20359)
    .addr .loword(Anim_Scripts+20359)
    .addr .loword(Anim_Scripts+20359)
    .addr .loword(Anim_Scripts+20373)
    .addr .loword(Anim_Scripts+20373)
    .addr .loword(Anim_Scripts+20373)
    .addr .loword(Anim_Scripts+20392)
    .addr .loword(Anim_Scripts+20392)
    .addr .loword(Anim_Scripts+20392)
    .addr .loword(Anim_Scripts+20410)
    .addr .loword(Anim_Scripts+20431)
    .addr .loword(Anim_Scripts+20452)
    .addr .loword(Anim_Scripts+20473)
    .addr .loword(Anim_Scripts+20473)
    .addr .loword(Anim_Scripts+20473)
    .addr .loword(Anim_Scripts+20487)
    .addr .loword(Anim_Scripts+20487)
    .addr .loword(Anim_Scripts+20487)
    .addr .loword(Anim_Scripts+20504)
    .addr .loword(Anim_Scripts+20504)
    .addr .loword(Anim_Scripts+20504)
    .addr .loword(Anim_Scripts+20514)
    .addr .loword(Anim_Scripts+20542)
    .addr .loword(Anim_Scripts+20570)
    .addr .loword(Anim_Scripts+20514)
    .addr .loword(Anim_Scripts+20542)
    .addr .loword(Anim_Scripts+20570)
    .addr .loword(Anim_Scripts+20598)
    .addr .loword(Anim_Scripts+20598)
    .addr .loword(Anim_Scripts+20598)
    .addr .loword(Anim_Scripts+20636)
    .addr .loword(Anim_Scripts+20636)
    .addr .loword(Anim_Scripts+20636)
    .addr .loword(Anim_Scripts+20676)
    .addr .loword(Anim_Scripts+20676)
    .addr .loword(Anim_Scripts+20676)
    .addr .loword(Anim_Scripts+20708)
    .addr .loword(Anim_Scripts+20708)
    .addr .loword(Anim_Scripts+20708)
    .addr .loword(Anim_Scripts+20713)
    .addr .loword(Anim_Scripts+20713)
    .addr .loword(Anim_Scripts+20713)
    .addr .loword(Anim_Scripts+20722)
    .addr .loword(Anim_Scripts+20722)
    .addr .loword(Anim_Scripts+20722)

AnimTable_Emberman:
    .addr .loword(Anim_Scripts+20726)
    .addr .loword(Anim_Scripts+20741)
    .addr .loword(Anim_Scripts+20741)
    .addr .loword(Anim_Scripts+20756)
    .addr .loword(Anim_Scripts+20763)
    .addr .loword(Anim_Scripts+20770)
    .addr .loword(Anim_Scripts+20777)
    .addr .loword(Anim_Scripts+20790)
    .addr .loword(Anim_Scripts+20803)
    .addr .loword(Anim_Scripts+20726)
    .addr .loword(Anim_Scripts+20741)
    .addr .loword(Anim_Scripts+20741)
    .addr .loword(Anim_Scripts+20816)
    .addr .loword(Anim_Scripts+20823)
    .addr .loword(Anim_Scripts+20830)
    .addr .loword(Anim_Scripts+20837)
    .addr .loword(Anim_Scripts+20844)
    .addr .loword(Anim_Scripts+20851)
    .addr .loword(Anim_Scripts+20858)
    .addr .loword(Anim_Scripts+20858)
    .addr .loword(Anim_Scripts+20858)
    .addr .loword(Anim_Scripts+20876)
    .addr .loword(Anim_Scripts+20891)
    .addr .loword(Anim_Scripts+20891)
    .addr .loword(Anim_Scripts+20906)
    .addr .loword(Anim_Scripts+20906)
    .addr .loword(Anim_Scripts+20906)
    .addr .loword(Anim_Scripts+20930)
    .addr .loword(Anim_Scripts+20948)
    .addr .loword(Anim_Scripts+20966)
    .addr .loword(Anim_Scripts+20984)
    .addr .loword(Anim_Scripts+20984)
    .addr .loword(Anim_Scripts+20984)
    .addr .loword(Anim_Scripts+20998)
    .addr .loword(Anim_Scripts+21031)
    .addr .loword(Anim_Scripts+21031)
    .addr .loword(Anim_Scripts+21064)
    .addr .loword(Anim_Scripts+21073)
    .addr .loword(Anim_Scripts+21073)
    .addr .loword(Anim_Scripts+21082)
    .addr .loword(Anim_Scripts+21099)
    .addr .loword(Anim_Scripts+21116)
    .addr .loword(Anim_Scripts+21082)
    .addr .loword(Anim_Scripts+21099)
    .addr .loword(Anim_Scripts+21116)
    .addr .loword(Anim_Scripts+21133)
    .addr .loword(Anim_Scripts+21133)
    .addr .loword(Anim_Scripts+21133)
    .addr .loword(Anim_Scripts+21133)
    .addr .loword(Anim_Scripts+21133)
    .addr .loword(Anim_Scripts+21133)
    .addr .loword(Anim_Scripts+21133)
    .addr .loword(Anim_Scripts+21133)
    .addr .loword(Anim_Scripts+21133)
    .addr .loword(Anim_Scripts+21136)
    .addr .loword(Anim_Scripts+21141)
    .addr .loword(Anim_Scripts+21141)
    .addr .loword(Anim_Scripts+21146)
    .addr .loword(Anim_Scripts+21155)
    .addr .loword(Anim_Scripts+21155)
    .addr .loword(Anim_Scripts+21164)
    .addr .loword(Anim_Scripts+21168)
    .addr .loword(Anim_Scripts+21168)

AnimTable_EvilSword:
    .addr .loword(Anim_Scripts+21172)
    .addr .loword(Anim_Scripts+21176)
    .addr .loword(Anim_Scripts+21180)
    .addr .loword(Anim_Scripts+21184)
    .addr .loword(Anim_Scripts+21191)
    .addr .loword(Anim_Scripts+21198)
    .addr .loword(Anim_Scripts+21205)
    .addr .loword(Anim_Scripts+21212)
    .addr .loword(Anim_Scripts+21219)
    .addr .loword(Anim_Scripts+21172)
    .addr .loword(Anim_Scripts+21176)
    .addr .loword(Anim_Scripts+21180)
    .addr .loword(Anim_Scripts+21226)
    .addr .loword(Anim_Scripts+21233)
    .addr .loword(Anim_Scripts+21240)
    .addr .loword(Anim_Scripts+21247)
    .addr .loword(Anim_Scripts+21254)
    .addr .loword(Anim_Scripts+21261)
    .addr .loword(Anim_Scripts+21268)
    .addr .loword(Anim_Scripts+21268)
    .addr .loword(Anim_Scripts+21268)
    .addr .loword(Anim_Scripts+21287)
    .addr .loword(Anim_Scripts+21287)
    .addr .loword(Anim_Scripts+21287)
    .addr .loword(Anim_Scripts+21306)
    .addr .loword(Anim_Scripts+21332)
    .addr .loword(Anim_Scripts+21306)
    .addr .loword(Anim_Scripts+21358)
    .addr .loword(Anim_Scripts+21387)
    .addr .loword(Anim_Scripts+21416)
    .addr .loword(Anim_Scripts+21445)
    .addr .loword(Anim_Scripts+21445)
    .addr .loword(Anim_Scripts+21445)
    .addr .loword(Anim_Scripts+21460)
    .addr .loword(Anim_Scripts+21460)
    .addr .loword(Anim_Scripts+21460)
    .addr .loword(Anim_Scripts+21488)
    .addr .loword(Anim_Scripts+21496)
    .addr .loword(Anim_Scripts+21504)
    .addr .loword(Anim_Scripts+21512)
    .addr .loword(Anim_Scripts+21521)
    .addr .loword(Anim_Scripts+21530)
    .addr .loword(Anim_Scripts+21512)
    .addr .loword(Anim_Scripts+21521)
    .addr .loword(Anim_Scripts+21530)
    .addr .loword(Anim_Scripts+21539)
    .addr .loword(Anim_Scripts+21539)
    .addr .loword(Anim_Scripts+21539)
    .addr .loword(Anim_Scripts+21539)
    .addr .loword(Anim_Scripts+21539)
    .addr .loword(Anim_Scripts+21539)
    .addr .loword(Anim_Scripts+21539)
    .addr .loword(Anim_Scripts+21539)
    .addr .loword(Anim_Scripts+21539)
    .addr .loword(Anim_Scripts+21542)
    .addr .loword(Anim_Scripts+21547)
    .addr .loword(Anim_Scripts+21552)
    .addr .loword(Anim_Scripts+21557)
    .addr .loword(Anim_Scripts+21573)
    .addr .loword(Anim_Scripts+21589)
    .addr .loword(Anim_Scripts+21605)
    .addr .loword(Anim_Scripts+21605)
    .addr .loword(Anim_Scripts+21605)

AnimTable_DarkFunk:
    .addr .loword(Anim_Scripts+21610)
    .addr .loword(Anim_Scripts+21610)
    .addr .loword(Anim_Scripts+21622)
    .addr .loword(Anim_Scripts+21634)
    .addr .loword(Anim_Scripts+21641)
    .addr .loword(Anim_Scripts+21648)
    .addr .loword(Anim_Scripts+21655)
    .addr .loword(Anim_Scripts+21662)
    .addr .loword(Anim_Scripts+21669)
    .addr .loword(Anim_Scripts+21610)
    .addr .loword(Anim_Scripts+21610)
    .addr .loword(Anim_Scripts+21622)
    .addr .loword(Anim_Scripts+21677)
    .addr .loword(Anim_Scripts+21685)
    .addr .loword(Anim_Scripts+21693)
    .addr .loword(Anim_Scripts+21701)
    .addr .loword(Anim_Scripts+21709)
    .addr .loword(Anim_Scripts+21717)
    .addr .loword(Anim_Scripts+21725)
    .addr .loword(Anim_Scripts+21725)
    .addr .loword(Anim_Scripts+21725)
    .addr .loword(Anim_Scripts+21744)
    .addr .loword(Anim_Scripts+21744)
    .addr .loword(Anim_Scripts+21744)
    .addr .loword(Anim_Scripts+21763)
    .addr .loword(Anim_Scripts+21763)
    .addr .loword(Anim_Scripts+21763)
    .addr .loword(Anim_Scripts+21795)
    .addr .loword(Anim_Scripts+21836)
    .addr .loword(Anim_Scripts+21877)
    .addr .loword(Anim_Scripts+21918)
    .addr .loword(Anim_Scripts+21918)
    .addr .loword(Anim_Scripts+21918)
    .addr .loword(Anim_Scripts+21933)
    .addr .loword(Anim_Scripts+21933)
    .addr .loword(Anim_Scripts+21933)
    .addr .loword(Anim_Scripts+21948)
    .addr .loword(Anim_Scripts+21948)
    .addr .loword(Anim_Scripts+21964)
    .addr .loword(Anim_Scripts+21980)
    .addr .loword(Anim_Scripts+21995)
    .addr .loword(Anim_Scripts+22010)
    .addr .loword(Anim_Scripts+21980)
    .addr .loword(Anim_Scripts+21995)
    .addr .loword(Anim_Scripts+22010)
    .addr .loword(Anim_Scripts+22025)
    .addr .loword(Anim_Scripts+22025)
    .addr .loword(Anim_Scripts+22025)
    .addr .loword(Anim_Scripts+22025)
    .addr .loword(Anim_Scripts+22025)
    .addr .loword(Anim_Scripts+22025)
    .addr .loword(Anim_Scripts+22025)
    .addr .loword(Anim_Scripts+22025)
    .addr .loword(Anim_Scripts+22025)
    .addr .loword(Anim_Scripts+22028)
    .addr .loword(Anim_Scripts+22028)
    .addr .loword(Anim_Scripts+22033)
    .addr .loword(Anim_Scripts+22038)
    .addr .loword(Anim_Scripts+22038)
    .addr .loword(Anim_Scripts+22038)
    .addr .loword(Anim_Scripts+22054)
    .addr .loword(Anim_Scripts+22054)
    .addr .loword(Anim_Scripts+22054)

AnimTable_PumpkinBomb:
    .addr .loword(Anim_Scripts+22059)
    .addr .loword(Anim_Scripts+22059)
    .addr .loword(Anim_Scripts+22059)
    .addr .loword(Anim_Scripts+22074)
    .addr .loword(Anim_Scripts+22081)
    .addr .loword(Anim_Scripts+22088)
    .addr .loword(Anim_Scripts+22095)
    .addr .loword(Anim_Scripts+22101)
    .addr .loword(Anim_Scripts+22107)
    .addr .loword(Anim_Scripts+22059)
    .addr .loword(Anim_Scripts+22059)
    .addr .loword(Anim_Scripts+22059)
    .addr .loword(Anim_Scripts+22113)
    .addr .loword(Anim_Scripts+22120)
    .addr .loword(Anim_Scripts+22127)
    .addr .loword(Anim_Scripts+22134)
    .addr .loword(Anim_Scripts+22141)
    .addr .loword(Anim_Scripts+22148)
    .addr .loword(Anim_Scripts+22155)
    .addr .loword(Anim_Scripts+22155)
    .addr .loword(Anim_Scripts+22155)
    .addr .loword(Anim_Scripts+22176)
    .addr .loword(Anim_Scripts+22176)
    .addr .loword(Anim_Scripts+22176)
    .addr .loword(Anim_Scripts+22195)
    .addr .loword(Anim_Scripts+22195)
    .addr .loword(Anim_Scripts+22195)
    .addr .loword(Anim_Scripts+22211)
    .addr .loword(Anim_Scripts+22251)
    .addr .loword(Anim_Scripts+22291)
    .addr .loword(Anim_Scripts+22331)
    .addr .loword(Anim_Scripts+22331)
    .addr .loword(Anim_Scripts+22331)
    .addr .loword(Anim_Scripts+22345)
    .addr .loword(Anim_Scripts+22345)
    .addr .loword(Anim_Scripts+22345)
    .addr .loword(Anim_Scripts+22356)
    .addr .loword(Anim_Scripts+22356)
    .addr .loword(Anim_Scripts+22356)
    .addr .loword(Anim_Scripts+22375)
    .addr .loword(Anim_Scripts+22375)
    .addr .loword(Anim_Scripts+22375)
    .addr .loword(Anim_Scripts+22375)
    .addr .loword(Anim_Scripts+22375)
    .addr .loword(Anim_Scripts+22375)
    .addr .loword(Anim_Scripts+22394)
    .addr .loword(Anim_Scripts+22394)
    .addr .loword(Anim_Scripts+22394)
    .addr .loword(Anim_Scripts+22432)
    .addr .loword(Anim_Scripts+22432)
    .addr .loword(Anim_Scripts+22432)
    .addr .loword(Anim_Scripts+22472)
    .addr .loword(Anim_Scripts+22472)
    .addr .loword(Anim_Scripts+22472)
    .addr .loword(Anim_Scripts+22504)
    .addr .loword(Anim_Scripts+22504)
    .addr .loword(Anim_Scripts+22504)
    .addr .loword(Anim_Scripts+22509)
    .addr .loword(Anim_Scripts+22509)
    .addr .loword(Anim_Scripts+22509)
    .addr .loword(Anim_Scripts+22518)
    .addr .loword(Anim_Scripts+22518)
    .addr .loword(Anim_Scripts+22518)

AnimTable_SteamedCrab:
    .addr .loword(Anim_Scripts+22522)
    .addr .loword(Anim_Scripts+22522)
    .addr .loword(Anim_Scripts+22522)
    .addr .loword(Anim_Scripts+22533)
    .addr .loword(Anim_Scripts+22545)
    .addr .loword(Anim_Scripts+22557)
    .addr .loword(Anim_Scripts+22569)
    .addr .loword(Anim_Scripts+22579)
    .addr .loword(Anim_Scripts+22589)
    .addr .loword(Anim_Scripts+22522)
    .addr .loword(Anim_Scripts+22522)
    .addr .loword(Anim_Scripts+22522)
    .addr .loword(Anim_Scripts+22599)
    .addr .loword(Anim_Scripts+22608)
    .addr .loword(Anim_Scripts+22617)
    .addr .loword(Anim_Scripts+22608)
    .addr .loword(Anim_Scripts+22599)
    .addr .loword(Anim_Scripts+22626)
    .addr .loword(Anim_Scripts+22635)
    .addr .loword(Anim_Scripts+22635)
    .addr .loword(Anim_Scripts+22635)
    .addr .loword(Anim_Scripts+22649)
    .addr .loword(Anim_Scripts+22649)
    .addr .loword(Anim_Scripts+22649)
    .addr .loword(Anim_Scripts+22668)
    .addr .loword(Anim_Scripts+22668)
    .addr .loword(Anim_Scripts+22668)
    .addr .loword(Anim_Scripts+22693)
    .addr .loword(Anim_Scripts+22712)
    .addr .loword(Anim_Scripts+22731)
    .addr .loword(Anim_Scripts+22750)
    .addr .loword(Anim_Scripts+22750)
    .addr .loword(Anim_Scripts+22750)
    .addr .loword(Anim_Scripts+22764)
    .addr .loword(Anim_Scripts+22764)
    .addr .loword(Anim_Scripts+22764)
    .addr .loword(Anim_Scripts+22783)
    .addr .loword(Anim_Scripts+22783)
    .addr .loword(Anim_Scripts+22783)
    .addr .loword(Anim_Scripts+22795)
    .addr .loword(Anim_Scripts+22795)
    .addr .loword(Anim_Scripts+22795)
    .addr .loword(Anim_Scripts+22795)
    .addr .loword(Anim_Scripts+22795)
    .addr .loword(Anim_Scripts+22795)
    .addr .loword(Anim_Scripts+22806)
    .addr .loword(Anim_Scripts+22806)
    .addr .loword(Anim_Scripts+22806)
    .addr .loword(Anim_Scripts+22844)
    .addr .loword(Anim_Scripts+22844)
    .addr .loword(Anim_Scripts+22844)
    .addr .loword(Anim_Scripts+22884)
    .addr .loword(Anim_Scripts+22884)
    .addr .loword(Anim_Scripts+22884)
    .addr .loword(Anim_Scripts+22916)
    .addr .loword(Anim_Scripts+22916)
    .addr .loword(Anim_Scripts+22916)
    .addr .loword(Anim_Scripts+22921)
    .addr .loword(Anim_Scripts+22921)
    .addr .loword(Anim_Scripts+22921)
    .addr .loword(Anim_Scripts+22930)
    .addr .loword(Anim_Scripts+22930)
    .addr .loword(Anim_Scripts+22930)

AnimTable_Crawler:
    .addr .loword(Anim_Scripts+22934)
    .addr .loword(Anim_Scripts+22941)
    .addr .loword(Anim_Scripts+22948)
    .addr .loword(Anim_Scripts+22955)
    .addr .loword(Anim_Scripts+22967)
    .addr .loword(Anim_Scripts+22979)
    .addr .loword(Anim_Scripts+22991)
    .addr .loword(Anim_Scripts+23001)
    .addr .loword(Anim_Scripts+23011)
    .addr .loword(Anim_Scripts+22934)
    .addr .loword(Anim_Scripts+22941)
    .addr .loword(Anim_Scripts+22948)
    .addr .loword(Anim_Scripts+23021)
    .addr .loword(Anim_Scripts+23033)
    .addr .loword(Anim_Scripts+23045)
    .addr .loword(Anim_Scripts+23057)
    .addr .loword(Anim_Scripts+23069)
    .addr .loword(Anim_Scripts+23081)
    .addr .loword(Anim_Scripts+23093)
    .addr .loword(Anim_Scripts+23093)
    .addr .loword(Anim_Scripts+23093)
    .addr .loword(Anim_Scripts+23107)
    .addr .loword(Anim_Scripts+23122)
    .addr .loword(Anim_Scripts+23137)
    .addr .loword(Anim_Scripts+23152)
    .addr .loword(Anim_Scripts+23152)
    .addr .loword(Anim_Scripts+23152)
    .addr .loword(Anim_Scripts+23169)
    .addr .loword(Anim_Scripts+23191)
    .addr .loword(Anim_Scripts+23213)
    .addr .loword(Anim_Scripts+23235)
    .addr .loword(Anim_Scripts+23235)
    .addr .loword(Anim_Scripts+23235)
    .addr .loword(Anim_Scripts+23249)
    .addr .loword(Anim_Scripts+23279)
    .addr .loword(Anim_Scripts+23309)
    .addr .loword(Anim_Scripts+23339)
    .addr .loword(Anim_Scripts+23349)
    .addr .loword(Anim_Scripts+23359)
    .addr .loword(Anim_Scripts+23369)
    .addr .loword(Anim_Scripts+23381)
    .addr .loword(Anim_Scripts+23393)
    .addr .loword(Anim_Scripts+23405)
    .addr .loword(Anim_Scripts+23420)
    .addr .loword(Anim_Scripts+23435)
    .addr .loword(Anim_Scripts+23450)
    .addr .loword(Anim_Scripts+23450)
    .addr .loword(Anim_Scripts+23450)
    .addr .loword(Anim_Scripts+23488)
    .addr .loword(Anim_Scripts+23488)
    .addr .loword(Anim_Scripts+23488)
    .addr .loword(Anim_Scripts+23528)
    .addr .loword(Anim_Scripts+23528)
    .addr .loword(Anim_Scripts+23528)
    .addr .loword(Anim_Scripts+23560)
    .addr .loword(Anim_Scripts+23565)
    .addr .loword(Anim_Scripts+23570)
    .addr .loword(Anim_Scripts+23575)
    .addr .loword(Anim_Scripts+23581)
    .addr .loword(Anim_Scripts+23587)
    .addr .loword(Anim_Scripts+23593)
    .addr .loword(Anim_Scripts+23597)
    .addr .loword(Anim_Scripts+23601)

AnimTable_EyeSpy:
    .addr .loword(Anim_Scripts+23605)
    .addr .loword(Anim_Scripts+23612)
    .addr .loword(Anim_Scripts+23619)
    .addr .loword(Anim_Scripts+23605)
    .addr .loword(Anim_Scripts+23612)
    .addr .loword(Anim_Scripts+23619)
    .addr .loword(Anim_Scripts+23605)
    .addr .loword(Anim_Scripts+23612)
    .addr .loword(Anim_Scripts+23619)
    .addr .loword(Anim_Scripts+23605)
    .addr .loword(Anim_Scripts+23612)
    .addr .loword(Anim_Scripts+23619)
    .addr .loword(Anim_Scripts+23605)
    .addr .loword(Anim_Scripts+23612)
    .addr .loword(Anim_Scripts+23619)
    .addr .loword(Anim_Scripts+23605)
    .addr .loword(Anim_Scripts+23612)
    .addr .loword(Anim_Scripts+23619)
    .addr .loword(Anim_Scripts+23626)
    .addr .loword(Anim_Scripts+23626)
    .addr .loword(Anim_Scripts+23626)
    .addr .loword(Anim_Scripts+23641)
    .addr .loword(Anim_Scripts+23641)
    .addr .loword(Anim_Scripts+23641)
    .addr .loword(Anim_Scripts+23660)
    .addr .loword(Anim_Scripts+23660)
    .addr .loword(Anim_Scripts+23660)
    .addr .loword(Anim_Scripts+23660)
    .addr .loword(Anim_Scripts+23660)
    .addr .loword(Anim_Scripts+23660)
    .addr .loword(Anim_Scripts+23673)
    .addr .loword(Anim_Scripts+23673)
    .addr .loword(Anim_Scripts+23673)
    .addr .loword(Anim_Scripts+23687)
    .addr .loword(Anim_Scripts+23687)
    .addr .loword(Anim_Scripts+23687)
    .addr .loword(Anim_Scripts+23718)
    .addr .loword(Anim_Scripts+23734)
    .addr .loword(Anim_Scripts+23750)
    .addr .loword(Anim_Scripts+23766)
    .addr .loword(Anim_Scripts+23782)
    .addr .loword(Anim_Scripts+23798)
    .addr .loword(Anim_Scripts+23766)
    .addr .loword(Anim_Scripts+23782)
    .addr .loword(Anim_Scripts+23798)
    .addr .loword(Anim_Scripts+23814)
    .addr .loword(Anim_Scripts+23814)
    .addr .loword(Anim_Scripts+23814)
    .addr .loword(Anim_Scripts+23814)
    .addr .loword(Anim_Scripts+23814)
    .addr .loword(Anim_Scripts+23814)
    .addr .loword(Anim_Scripts+23814)
    .addr .loword(Anim_Scripts+23814)
    .addr .loword(Anim_Scripts+23814)
    .addr .loword(Anim_Scripts+23817)
    .addr .loword(Anim_Scripts+23822)
    .addr .loword(Anim_Scripts+23827)
    .addr .loword(Anim_Scripts+23832)
    .addr .loword(Anim_Scripts+23838)
    .addr .loword(Anim_Scripts+23844)
    .addr .loword(Anim_Scripts+23850)
    .addr .loword(Anim_Scripts+23854)
    .addr .loword(Anim_Scripts+23858)

AnimTable_BuzzBee:
    .addr .loword(Anim_Scripts+23862)
    .addr .loword(Anim_Scripts+23862)
    .addr .loword(Anim_Scripts+23868)
    .addr .loword(Anim_Scripts+23874)
    .addr .loword(Anim_Scripts+23882)
    .addr .loword(Anim_Scripts+23890)
    .addr .loword(Anim_Scripts+23898)
    .addr .loword(Anim_Scripts+23906)
    .addr .loword(Anim_Scripts+23914)
    .addr .loword(Anim_Scripts+23862)
    .addr .loword(Anim_Scripts+23862)
    .addr .loword(Anim_Scripts+23868)
    .addr .loword(Anim_Scripts+23922)
    .addr .loword(Anim_Scripts+23930)
    .addr .loword(Anim_Scripts+23938)
    .addr .loword(Anim_Scripts+23946)
    .addr .loword(Anim_Scripts+23954)
    .addr .loword(Anim_Scripts+23962)
    .addr .loword(Anim_Scripts+23970)
    .addr .loword(Anim_Scripts+23970)
    .addr .loword(Anim_Scripts+23970)
    .addr .loword(Anim_Scripts+23983)
    .addr .loword(Anim_Scripts+23983)
    .addr .loword(Anim_Scripts+23983)
    .addr .loword(Anim_Scripts+23994)
    .addr .loword(Anim_Scripts+23994)
    .addr .loword(Anim_Scripts+23994)
    .addr .loword(Anim_Scripts+24022)
    .addr .loword(Anim_Scripts+24063)
    .addr .loword(Anim_Scripts+24104)
    .addr .loword(Anim_Scripts+24145)
    .addr .loword(Anim_Scripts+24145)
    .addr .loword(Anim_Scripts+24145)
    .addr .loword(Anim_Scripts+24160)
    .addr .loword(Anim_Scripts+24160)
    .addr .loword(Anim_Scripts+24160)
    .addr .loword(Anim_Scripts+24184)
    .addr .loword(Anim_Scripts+24200)
    .addr .loword(Anim_Scripts+24216)
    .addr .loword(Anim_Scripts+24232)
    .addr .loword(Anim_Scripts+24247)
    .addr .loword(Anim_Scripts+24262)
    .addr .loword(Anim_Scripts+24232)
    .addr .loword(Anim_Scripts+24247)
    .addr .loword(Anim_Scripts+24262)
    .addr .loword(Anim_Scripts+24277)
    .addr .loword(Anim_Scripts+24277)
    .addr .loword(Anim_Scripts+24277)
    .addr .loword(Anim_Scripts+24277)
    .addr .loword(Anim_Scripts+24277)
    .addr .loword(Anim_Scripts+24277)
    .addr .loword(Anim_Scripts+24277)
    .addr .loword(Anim_Scripts+24277)
    .addr .loword(Anim_Scripts+24277)
    .addr .loword(Anim_Scripts+24280)
    .addr .loword(Anim_Scripts+24280)
    .addr .loword(Anim_Scripts+24280)
    .addr .loword(Anim_Scripts+24285)
    .addr .loword(Anim_Scripts+24285)
    .addr .loword(Anim_Scripts+24285)
    .addr .loword(Anim_Scripts+24301)
    .addr .loword(Anim_Scripts+24301)
    .addr .loword(Anim_Scripts+24301)

AnimTable_Specter:
    .addr .loword(Anim_Scripts+24306)
    .addr .loword(Anim_Scripts+24306)
    .addr .loword(Anim_Scripts+24306)
    .addr .loword(Anim_Scripts+24314)
    .addr .loword(Anim_Scripts+24320)
    .addr .loword(Anim_Scripts+24326)
    .addr .loword(Anim_Scripts+24332)
    .addr .loword(Anim_Scripts+24338)
    .addr .loword(Anim_Scripts+24344)
    .addr .loword(Anim_Scripts+24306)
    .addr .loword(Anim_Scripts+24306)
    .addr .loword(Anim_Scripts+24306)
    .addr .loword(Anim_Scripts+24350)
    .addr .loword(Anim_Scripts+24357)
    .addr .loword(Anim_Scripts+24364)
    .addr .loword(Anim_Scripts+24371)
    .addr .loword(Anim_Scripts+24378)
    .addr .loword(Anim_Scripts+24385)
    .addr .loword(Anim_Scripts+24392)
    .addr .loword(Anim_Scripts+24392)
    .addr .loword(Anim_Scripts+24392)
    .addr .loword(Anim_Scripts+24403)
    .addr .loword(Anim_Scripts+24403)
    .addr .loword(Anim_Scripts+24403)
    .addr .loword(Anim_Scripts+24410)
    .addr .loword(Anim_Scripts+24410)
    .addr .loword(Anim_Scripts+24410)
    .addr .loword(Anim_Scripts+24446)
    .addr .loword(Anim_Scripts+24487)
    .addr .loword(Anim_Scripts+24528)
    .addr .loword(Anim_Scripts+24569)
    .addr .loword(Anim_Scripts+24569)
    .addr .loword(Anim_Scripts+24569)
    .addr .loword(Anim_Scripts+24583)
    .addr .loword(Anim_Scripts+24583)
    .addr .loword(Anim_Scripts+24583)
    .addr .loword(Anim_Scripts+24605)
    .addr .loword(Anim_Scripts+24620)
    .addr .loword(Anim_Scripts+24635)
    .addr .loword(Anim_Scripts+24650)
    .addr .loword(Anim_Scripts+24659)
    .addr .loword(Anim_Scripts+24668)
    .addr .loword(Anim_Scripts+24650)
    .addr .loword(Anim_Scripts+24659)
    .addr .loword(Anim_Scripts+24668)
    .addr .loword(Anim_Scripts+24677)
    .addr .loword(Anim_Scripts+24677)
    .addr .loword(Anim_Scripts+24677)
    .addr .loword(Anim_Scripts+24677)
    .addr .loword(Anim_Scripts+24677)
    .addr .loword(Anim_Scripts+24677)
    .addr .loword(Anim_Scripts+24677)
    .addr .loword(Anim_Scripts+24677)
    .addr .loword(Anim_Scripts+24677)
    .addr .loword(Anim_Scripts+24680)
    .addr .loword(Anim_Scripts+24680)
    .addr .loword(Anim_Scripts+24680)
    .addr .loword(Anim_Scripts+24685)
    .addr .loword(Anim_Scripts+24685)
    .addr .loword(Anim_Scripts+24685)
    .addr .loword(Anim_Scripts+24701)
    .addr .loword(Anim_Scripts+24701)
    .addr .loword(Anim_Scripts+24701)

AnimTable_Howler:
    .addr .loword(Anim_Scripts+24706)
    .addr .loword(Anim_Scripts+24713)
    .addr .loword(Anim_Scripts+24720)
    .addr .loword(Anim_Scripts+24727)
    .addr .loword(Anim_Scripts+24741)
    .addr .loword(Anim_Scripts+24755)
    .addr .loword(Anim_Scripts+24769)
    .addr .loword(Anim_Scripts+24781)
    .addr .loword(Anim_Scripts+24793)
    .addr .loword(Anim_Scripts+24706)
    .addr .loword(Anim_Scripts+24713)
    .addr .loword(Anim_Scripts+24720)
    .addr .loword(Anim_Scripts+24805)
    .addr .loword(Anim_Scripts+24819)
    .addr .loword(Anim_Scripts+24833)
    .addr .loword(Anim_Scripts+24847)
    .addr .loword(Anim_Scripts+24861)
    .addr .loword(Anim_Scripts+24875)
    .addr .loword(Anim_Scripts+24889)
    .addr .loword(Anim_Scripts+24907)
    .addr .loword(Anim_Scripts+24927)
    .addr .loword(Anim_Scripts+24945)
    .addr .loword(Anim_Scripts+24963)
    .addr .loword(Anim_Scripts+24981)
    .addr .loword(Anim_Scripts+24999)
    .addr .loword(Anim_Scripts+24999)
    .addr .loword(Anim_Scripts+24999)
    .addr .loword(Anim_Scripts+25015)
    .addr .loword(Anim_Scripts+25036)
    .addr .loword(Anim_Scripts+25057)
    .addr .loword(Anim_Scripts+25078)
    .addr .loword(Anim_Scripts+25078)
    .addr .loword(Anim_Scripts+25078)
    .addr .loword(Anim_Scripts+25092)
    .addr .loword(Anim_Scripts+25103)
    .addr .loword(Anim_Scripts+25114)
    .addr .loword(Anim_Scripts+25126)
    .addr .loword(Anim_Scripts+25136)
    .addr .loword(Anim_Scripts+25146)
    .addr .loword(Anim_Scripts+25156)
    .addr .loword(Anim_Scripts+25188)
    .addr .loword(Anim_Scripts+25220)
    .addr .loword(Anim_Scripts+25156)
    .addr .loword(Anim_Scripts+25188)
    .addr .loword(Anim_Scripts+25220)
    .addr .loword(Anim_Scripts+25252)
    .addr .loword(Anim_Scripts+25252)
    .addr .loword(Anim_Scripts+25252)
    .addr .loword(Anim_Scripts+25290)
    .addr .loword(Anim_Scripts+25290)
    .addr .loword(Anim_Scripts+25290)
    .addr .loword(Anim_Scripts+25330)
    .addr .loword(Anim_Scripts+25330)
    .addr .loword(Anim_Scripts+25330)
    .addr .loword(Anim_Scripts+25362)
    .addr .loword(Anim_Scripts+25367)
    .addr .loword(Anim_Scripts+25372)
    .addr .loword(Anim_Scripts+25377)
    .addr .loword(Anim_Scripts+25383)
    .addr .loword(Anim_Scripts+25389)
    .addr .loword(Anim_Scripts+25395)
    .addr .loword(Anim_Scripts+25399)
    .addr .loword(Anim_Scripts+25403)

AnimTable_PolterChair:
    .addr .loword(Anim_Scripts+25407)
    .addr .loword(Anim_Scripts+25414)
    .addr .loword(Anim_Scripts+25421)
    .addr .loword(Anim_Scripts+25428)
    .addr .loword(Anim_Scripts+25451)
    .addr .loword(Anim_Scripts+25474)
    .addr .loword(Anim_Scripts+25497)
    .addr .loword(Anim_Scripts+25523)
    .addr .loword(Anim_Scripts+25549)
    .addr .loword(Anim_Scripts+25407)
    .addr .loword(Anim_Scripts+25414)
    .addr .loword(Anim_Scripts+25421)
    .addr .loword(Anim_Scripts+25575)
    .addr .loword(Anim_Scripts+25601)
    .addr .loword(Anim_Scripts+25627)
    .addr .loword(Anim_Scripts+25653)
    .addr .loword(Anim_Scripts+25679)
    .addr .loword(Anim_Scripts+25705)
    .addr .loword(Anim_Scripts+25731)
    .addr .loword(Anim_Scripts+25731)
    .addr .loword(Anim_Scripts+25731)
    .addr .loword(Anim_Scripts+25741)
    .addr .loword(Anim_Scripts+25741)
    .addr .loword(Anim_Scripts+25741)
    .addr .loword(Anim_Scripts+25760)
    .addr .loword(Anim_Scripts+25760)
    .addr .loword(Anim_Scripts+25760)
    .addr .loword(Anim_Scripts+25781)
    .addr .loword(Anim_Scripts+25818)
    .addr .loword(Anim_Scripts+25855)
    .addr .loword(Anim_Scripts+25892)
    .addr .loword(Anim_Scripts+25892)
    .addr .loword(Anim_Scripts+25892)
    .addr .loword(Anim_Scripts+25906)
    .addr .loword(Anim_Scripts+25906)
    .addr .loword(Anim_Scripts+25906)
    .addr .loword(Anim_Scripts+25927)
    .addr .loword(Anim_Scripts+25935)
    .addr .loword(Anim_Scripts+25943)
    .addr .loword(Anim_Scripts+25951)
    .addr .loword(Anim_Scripts+25983)
    .addr .loword(Anim_Scripts+26015)
    .addr .loword(Anim_Scripts+25951)
    .addr .loword(Anim_Scripts+25983)
    .addr .loword(Anim_Scripts+26015)
    .addr .loword(Anim_Scripts+26047)
    .addr .loword(Anim_Scripts+26047)
    .addr .loword(Anim_Scripts+26047)
    .addr .loword(Anim_Scripts+26085)
    .addr .loword(Anim_Scripts+26085)
    .addr .loword(Anim_Scripts+26085)
    .addr .loword(Anim_Scripts+26125)
    .addr .loword(Anim_Scripts+26125)
    .addr .loword(Anim_Scripts+26125)
    .addr .loword(Anim_Scripts+26157)
    .addr .loword(Anim_Scripts+26162)
    .addr .loword(Anim_Scripts+26167)
    .addr .loword(Anim_Scripts+26172)
    .addr .loword(Anim_Scripts+26178)
    .addr .loword(Anim_Scripts+26184)
    .addr .loword(Anim_Scripts+26190)
    .addr .loword(Anim_Scripts+26194)
    .addr .loword(Anim_Scripts+26198)

AnimTable_Imp:
    .addr .loword(Anim_Scripts+26202)
    .addr .loword(Anim_Scripts+26202)
    .addr .loword(Anim_Scripts+26202)
    .addr .loword(Anim_Scripts+26210)
    .addr .loword(Anim_Scripts+26218)
    .addr .loword(Anim_Scripts+26226)
    .addr .loword(Anim_Scripts+26234)
    .addr .loword(Anim_Scripts+26243)
    .addr .loword(Anim_Scripts+26252)
    .addr .loword(Anim_Scripts+26261)
    .addr .loword(Anim_Scripts+26261)
    .addr .loword(Anim_Scripts+26261)
    .addr .loword(Anim_Scripts+26269)
    .addr .loword(Anim_Scripts+26277)
    .addr .loword(Anim_Scripts+26285)
    .addr .loword(Anim_Scripts+26293)
    .addr .loword(Anim_Scripts+26301)
    .addr .loword(Anim_Scripts+26309)
    .addr .loword(Anim_Scripts+26317)
    .addr .loword(Anim_Scripts+26317)
    .addr .loword(Anim_Scripts+26317)
    .addr .loword(Anim_Scripts+26328)
    .addr .loword(Anim_Scripts+26328)
    .addr .loword(Anim_Scripts+26328)
    .addr .loword(Anim_Scripts+26347)
    .addr .loword(Anim_Scripts+26347)
    .addr .loword(Anim_Scripts+26347)
    .addr .loword(Anim_Scripts+26375)
    .addr .loword(Anim_Scripts+26416)
    .addr .loword(Anim_Scripts+26457)
    .addr .loword(Anim_Scripts+26498)
    .addr .loword(Anim_Scripts+26498)
    .addr .loword(Anim_Scripts+26498)
    .addr .loword(Anim_Scripts+26513)
    .addr .loword(Anim_Scripts+26513)
    .addr .loword(Anim_Scripts+26513)
    .addr .loword(Anim_Scripts+26536)
    .addr .loword(Anim_Scripts+26552)
    .addr .loword(Anim_Scripts+26568)
    .addr .loword(Anim_Scripts+26584)
    .addr .loword(Anim_Scripts+26604)
    .addr .loword(Anim_Scripts+26624)
    .addr .loword(Anim_Scripts+26584)
    .addr .loword(Anim_Scripts+26604)
    .addr .loword(Anim_Scripts+26624)
    .addr .loword(Anim_Scripts+26644)
    .addr .loword(Anim_Scripts+26644)
    .addr .loword(Anim_Scripts+26644)
    .addr .loword(Anim_Scripts+26644)
    .addr .loword(Anim_Scripts+26644)
    .addr .loword(Anim_Scripts+26644)
    .addr .loword(Anim_Scripts+26644)
    .addr .loword(Anim_Scripts+26644)
    .addr .loword(Anim_Scripts+26644)
    .addr .loword(Anim_Scripts+26647)
    .addr .loword(Anim_Scripts+26647)
    .addr .loword(Anim_Scripts+26647)
    .addr .loword(Anim_Scripts+26652)
    .addr .loword(Anim_Scripts+26652)
    .addr .loword(Anim_Scripts+26652)
    .addr .loword(Anim_Scripts+26668)
    .addr .loword(Anim_Scripts+26668)
    .addr .loword(Anim_Scripts+26668)

AnimTable_Pebbler:
    .addr .loword(Anim_Scripts+26673)
    .addr .loword(Anim_Scripts+26680)
    .addr .loword(Anim_Scripts+26687)
    .addr .loword(Anim_Scripts+26694)
    .addr .loword(Anim_Scripts+26710)
    .addr .loword(Anim_Scripts+26726)
    .addr .loword(Anim_Scripts+26742)
    .addr .loword(Anim_Scripts+26763)
    .addr .loword(Anim_Scripts+26784)
    .addr .loword(Anim_Scripts+26673)
    .addr .loword(Anim_Scripts+26680)
    .addr .loword(Anim_Scripts+26687)
    .addr .loword(Anim_Scripts+26805)
    .addr .loword(Anim_Scripts+26821)
    .addr .loword(Anim_Scripts+26837)
    .addr .loword(Anim_Scripts+26853)
    .addr .loword(Anim_Scripts+26869)
    .addr .loword(Anim_Scripts+26885)
    .addr .loword(Anim_Scripts+26901)
    .addr .loword(Anim_Scripts+26901)
    .addr .loword(Anim_Scripts+26901)
    .addr .loword(Anim_Scripts+26915)
    .addr .loword(Anim_Scripts+26915)
    .addr .loword(Anim_Scripts+26915)
    .addr .loword(Anim_Scripts+26934)
    .addr .loword(Anim_Scripts+26934)
    .addr .loword(Anim_Scripts+26934)
    .addr .loword(Anim_Scripts+26950)
    .addr .loword(Anim_Scripts+26990)
    .addr .loword(Anim_Scripts+27030)
    .addr .loword(Anim_Scripts+27070)
    .addr .loword(Anim_Scripts+27070)
    .addr .loword(Anim_Scripts+27070)
    .addr .loword(Anim_Scripts+27084)
    .addr .loword(Anim_Scripts+27084)
    .addr .loword(Anim_Scripts+27084)
    .addr .loword(Anim_Scripts+27101)
    .addr .loword(Anim_Scripts+27117)
    .addr .loword(Anim_Scripts+27133)
    .addr .loword(Anim_Scripts+27149)
    .addr .loword(Anim_Scripts+27167)
    .addr .loword(Anim_Scripts+27185)
    .addr .loword(Anim_Scripts+27149)
    .addr .loword(Anim_Scripts+27167)
    .addr .loword(Anim_Scripts+27185)
    .addr .loword(Anim_Scripts+27203)
    .addr .loword(Anim_Scripts+27203)
    .addr .loword(Anim_Scripts+27203)
    .addr .loword(Anim_Scripts+27241)
    .addr .loword(Anim_Scripts+27241)
    .addr .loword(Anim_Scripts+27241)
    .addr .loword(Anim_Scripts+27281)
    .addr .loword(Anim_Scripts+27281)
    .addr .loword(Anim_Scripts+27281)
    .addr .loword(Anim_Scripts+27313)
    .addr .loword(Anim_Scripts+27318)
    .addr .loword(Anim_Scripts+27323)
    .addr .loword(Anim_Scripts+27328)
    .addr .loword(Anim_Scripts+27334)
    .addr .loword(Anim_Scripts+27340)
    .addr .loword(Anim_Scripts+27346)
    .addr .loword(Anim_Scripts+27350)
    .addr .loword(Anim_Scripts+27354)

AttackTable_Rabite:
    .addr .loword(Anim_Scripts+27358)
    .addr .loword(Anim_Scripts+27358)
    .addr .loword(Anim_Scripts+27358)
    .addr .loword(Anim_Scripts+27381)
    .addr .loword(Anim_Scripts+27392)
    .addr .loword(Anim_Scripts+27403)
    .addr .loword(Anim_Scripts+27414)
    .addr .loword(Anim_Scripts+27454)
    .addr .loword(Anim_Scripts+27494)
    .addr .loword(Anim_Scripts+27534)
    .addr .loword(Anim_Scripts+27534)
    .addr .loword(Anim_Scripts+27534)
    .addr .loword(Anim_Scripts+27547)
    .addr .loword(Anim_Scripts+27547)
    .addr .loword(Anim_Scripts+27547)
    .addr .loword(Anim_Scripts+27580)
    .addr .loword(Anim_Scripts+27580)
    .addr .loword(Anim_Scripts+27580)
    .addr .loword(Anim_Scripts+27583)
    .addr .loword(Anim_Scripts+27583)
    .addr .loword(Anim_Scripts+27583)
    .addr .loword(Anim_Scripts+27588)
    .addr .loword(Anim_Scripts+27588)
    .addr .loword(Anim_Scripts+27588)

AttackTable_Mushboom:
    .addr .loword(Anim_Scripts+27603)
    .addr .loword(Anim_Scripts+27603)
    .addr .loword(Anim_Scripts+27603)
    .addr .loword(Anim_Scripts+27626)
    .addr .loword(Anim_Scripts+27626)
    .addr .loword(Anim_Scripts+27626)
    .addr .loword(Anim_Scripts+27652)
    .addr .loword(Anim_Scripts+27682)
    .addr .loword(Anim_Scripts+27712)
    .addr .loword(Anim_Scripts+27742)
    .addr .loword(Anim_Scripts+27771)
    .addr .loword(Anim_Scripts+27800)
    .addr .loword(Anim_Scripts+27829)
    .addr .loword(Anim_Scripts+27829)
    .addr .loword(Anim_Scripts+27829)
    .addr .loword(Anim_Scripts+27946)
    .addr .loword(Anim_Scripts+27946)
    .addr .loword(Anim_Scripts+27946)
    .addr .loword(Anim_Scripts+27966)
    .addr .loword(Anim_Scripts+27966)
    .addr .loword(Anim_Scripts+27966)
    .addr .loword(Anim_Scripts+27634)
    .addr .loword(Anim_Scripts+27634)
    .addr .loword(Anim_Scripts+27634)

AttackTable_GreenDrop:
    .addr .loword(Anim_Scripts+27999)
    .addr .loword(Anim_Scripts+27999)
    .addr .loword(Anim_Scripts+27999)
    .addr .loword(Anim_Scripts+28016)
    .addr .loword(Anim_Scripts+28016)
    .addr .loword(Anim_Scripts+28016)
    .addr .loword(Anim_Scripts+28027)
    .addr .loword(Anim_Scripts+28027)
    .addr .loword(Anim_Scripts+28027)
    .addr .loword(Anim_Scripts+28038)
    .addr .loword(Anim_Scripts+28038)
    .addr .loword(Anim_Scripts+28038)
    .addr .loword(Anim_Scripts+28052)
    .addr .loword(Anim_Scripts+28052)
    .addr .loword(Anim_Scripts+28052)
    .addr .loword(Anim_Scripts+28066)
    .addr .loword(Anim_Scripts+28066)
    .addr .loword(Anim_Scripts+28066)
    .addr .loword(Anim_Scripts+28080)
    .addr .loword(Anim_Scripts+28080)
    .addr .loword(Anim_Scripts+28080)
    .addr .loword(Anim_Scripts+28094)
    .addr .loword(Anim_Scripts+28094)
    .addr .loword(Anim_Scripts+28094)
    .addr .loword(Anim_Scripts+28108)
    .addr .loword(Anim_Scripts+28108)
    .addr .loword(Anim_Scripts+28108)
    .addr .loword(Anim_Scripts+28135)
    .addr .loword(Anim_Scripts+28135)
    .addr .loword(Anim_Scripts+28135)

AttackTable_GriffinHand:
    .addr .loword(Anim_Scripts+28141)
    .addr .loword(Anim_Scripts+28141)
    .addr .loword(Anim_Scripts+28141)
    .addr .loword(Anim_Scripts+28169)
    .addr .loword(Anim_Scripts+28202)
    .addr .loword(Anim_Scripts+28235)
    .addr .loword(Anim_Scripts+28268)
    .addr .loword(Anim_Scripts+28302)
    .addr .loword(Anim_Scripts+28336)
    .addr .loword(Anim_Scripts+28370)
    .addr .loword(Anim_Scripts+28407)
    .addr .loword(Anim_Scripts+28444)
    .addr .loword(Anim_Scripts+28481)
    .addr .loword(Anim_Scripts+28481)
    .addr .loword(Anim_Scripts+28481)
    .addr .loword(Anim_Scripts+28517)
    .addr .loword(Anim_Scripts+28517)
    .addr .loword(Anim_Scripts+28517)
    .addr .loword(Anim_Scripts+28523)
    .addr .loword(Anim_Scripts+28523)
    .addr .loword(Anim_Scripts+28523)
    .addr .loword(Anim_Scripts+28542)
    .addr .loword(Anim_Scripts+28542)
    .addr .loword(Anim_Scripts+28542)

AttackTable_ChobinHood:
    .addr .loword(Anim_Scripts+28557)
    .addr .loword(Anim_Scripts+28583)
    .addr .loword(Anim_Scripts+28609)
    .addr .loword(Anim_Scripts+28635)
    .addr .loword(Anim_Scripts+28658)
    .addr .loword(Anim_Scripts+28681)
    .addr .loword(Anim_Scripts+28704)
    .addr .loword(Anim_Scripts+28704)
    .addr .loword(Anim_Scripts+28704)
    .addr .loword(Anim_Scripts+28738)
    .addr .loword(Anim_Scripts+28757)
    .addr .loword(Anim_Scripts+28771)
    .addr .loword(Anim_Scripts+28783)
    .addr .loword(Anim_Scripts+28783)
    .addr .loword(Anim_Scripts+28783)

AttackTable_WaterThug:
    .addr .loword(Anim_Scripts+28792)
    .addr .loword(Anim_Scripts+28796)
    .addr .loword(Anim_Scripts+28800)
    .addr .loword(Anim_Scripts+28804)
    .addr .loword(Anim_Scripts+28816)
    .addr .loword(Anim_Scripts+28828)
    .addr .loword(Anim_Scripts+28840)
    .addr .loword(Anim_Scripts+28851)
    .addr .loword(Anim_Scripts+28862)
    .addr .loword(Anim_Scripts+28873)
    .addr .loword(Anim_Scripts+28879)
    .addr .loword(Anim_Scripts+28885)
    .addr .loword(Anim_Scripts+28891)
    .addr .loword(Anim_Scripts+28891)
    .addr .loword(Anim_Scripts+28891)
    .addr .loword(Anim_Scripts+28923)
    .addr .loword(Anim_Scripts+28923)
    .addr .loword(Anim_Scripts+28923)
    .addr .loword(Anim_Scripts+28943)
    .addr .loword(Anim_Scripts+28943)
    .addr .loword(Anim_Scripts+28943)

AttackTable_EvilSword:
    .addr .loword(Anim_Scripts+28968)
    .addr .loword(Anim_Scripts+28979)
    .addr .loword(Anim_Scripts+28990)
    .addr .loword(Anim_Scripts+29001)
    .addr .loword(Anim_Scripts+29010)
    .addr .loword(Anim_Scripts+29019)
    .addr .loword(Anim_Scripts+29028)
    .addr .loword(Anim_Scripts+29061)
    .addr .loword(Anim_Scripts+29094)
    .addr .loword(Anim_Scripts+29127)
    .addr .loword(Anim_Scripts+29179)
    .addr .loword(Anim_Scripts+29231)
    .addr .loword(Anim_Scripts+29283)
    .addr .loword(Anim_Scripts+29325)
    .addr .loword(Anim_Scripts+29367)
    .addr .loword(Anim_Scripts+29409)
    .addr .loword(Anim_Scripts+29409)
    .addr .loword(Anim_Scripts+29409)
    .addr .loword(Anim_Scripts+29420)
    .addr .loword(Anim_Scripts+29420)
    .addr .loword(Anim_Scripts+29420)
    .addr .loword(Anim_Scripts+29427)
    .addr .loword(Anim_Scripts+29433)
    .addr .loword(Anim_Scripts+29439)
    .addr .loword(Anim_Scripts+29445)
    .addr .loword(Anim_Scripts+29451)
    .addr .loword(Anim_Scripts+29457)
    .addr .loword(Anim_Scripts+29463)
    .addr .loword(Anim_Scripts+29469)
    .addr .loword(Anim_Scripts+29475)
    .addr .loword(Anim_Scripts+29481)
    .addr .loword(Anim_Scripts+29487)
    .addr .loword(Anim_Scripts+29493)
    .addr .loword(Anim_Scripts+29499)
    .addr .loword(Anim_Scripts+29505)
    .addr .loword(Anim_Scripts+29511)
    .addr .loword(Anim_Scripts+29517)
    .addr .loword(Anim_Scripts+29522)
    .addr .loword(Anim_Scripts+29527)

AttackTable_Shellblast:
    .addr .loword(Anim_Scripts+29532)
    .addr .loword(Anim_Scripts+29549)
    .addr .loword(Anim_Scripts+29566)
    .addr .loword(Anim_Scripts+29583)
    .addr .loword(Anim_Scripts+29607)
    .addr .loword(Anim_Scripts+29630)
    .addr .loword(Anim_Scripts+29654)
    .addr .loword(Anim_Scripts+29654)
    .addr .loword(Anim_Scripts+29654)
    .addr .loword(Anim_Scripts+29726)
    .addr .loword(Anim_Scripts+29743)
    .addr .loword(Anim_Scripts+29760)
    .addr .loword(Anim_Scripts+29777)
    .addr .loword(Anim_Scripts+29777)
    .addr .loword(Anim_Scripts+29777)
    .addr .loword(Anim_Scripts+29788)
    .addr .loword(Anim_Scripts+29788)
    .addr .loword(Anim_Scripts+29788)
    .addr .loword(Anim_Scripts+29809)
    .addr .loword(Anim_Scripts+29809)
    .addr .loword(Anim_Scripts+29809)
    .addr .loword(Anim_Scripts+29825)
    .addr .loword(Anim_Scripts+29825)
    .addr .loword(Anim_Scripts+29825)
    .addr .loword(Anim_Scripts+29832)
    .addr .loword(Anim_Scripts+29832)
    .addr .loword(Anim_Scripts+29832)

AttackTable_Lullabud:
    .addr .loword(Anim_Scripts+29869)
    .addr .loword(Anim_Scripts+29869)
    .addr .loword(Anim_Scripts+29869)
    .addr .loword(Anim_Scripts+29887)
    .addr .loword(Anim_Scripts+29887)
    .addr .loword(Anim_Scripts+29887)
    .addr .loword(Anim_Scripts+29909)
    .addr .loword(Anim_Scripts+29909)
    .addr .loword(Anim_Scripts+29909)
    .addr .loword(Anim_Scripts+29914)
    .addr .loword(Anim_Scripts+29914)
    .addr .loword(Anim_Scripts+29914)
    .addr .loword(Anim_Scripts+29951)
    .addr .loword(Anim_Scripts+29951)
    .addr .loword(Anim_Scripts+29951)
    .addr .loword(Anim_Scripts+29961)
    .addr .loword(Anim_Scripts+29961)
    .addr .loword(Anim_Scripts+29961)
    .addr .loword(Anim_Scripts+29971)
    .addr .loword(Anim_Scripts+29971)
    .addr .loword(Anim_Scripts+29971)
    .addr .loword(Anim_Scripts+29976)
    .addr .loword(Anim_Scripts+29976)
    .addr .loword(Anim_Scripts+29976)

AttackTable_Crawler:
    .addr .loword(Anim_Scripts+29981)
    .addr .loword(Anim_Scripts+29994)
    .addr .loword(Anim_Scripts+30007)
    .addr .loword(Anim_Scripts+30020)
    .addr .loword(Anim_Scripts+30034)
    .addr .loword(Anim_Scripts+30048)
    .addr .loword(Anim_Scripts+30062)
    .addr .loword(Anim_Scripts+30088)
    .addr .loword(Anim_Scripts+30104)
    .addr .loword(Anim_Scripts+30134)
    .addr .loword(Anim_Scripts+30151)
    .addr .loword(Anim_Scripts+30168)
    .addr .loword(Anim_Scripts+30185)
    .addr .loword(Anim_Scripts+30207)
    .addr .loword(Anim_Scripts+30229)
    .addr .loword(Anim_Scripts+30251)
    .addr .loword(Anim_Scripts+30251)
    .addr .loword(Anim_Scripts+30251)
    .addr .loword(Anim_Scripts+30287)
    .addr .loword(Anim_Scripts+30287)
    .addr .loword(Anim_Scripts+30287)
    .addr .loword(Anim_Scripts+30302)
    .addr .loword(Anim_Scripts+30302)
    .addr .loword(Anim_Scripts+30302)

AttackTable_Basilisk:
    .addr .loword(Anim_Scripts+30327)
    .addr .loword(Anim_Scripts+30327)
    .addr .loword(Anim_Scripts+30327)
    .addr .loword(Anim_Scripts+30364)
    .addr .loword(Anim_Scripts+30394)
    .addr .loword(Anim_Scripts+30424)
    .addr .loword(Anim_Scripts+30454)
    .addr .loword(Anim_Scripts+30454)
    .addr .loword(Anim_Scripts+30454)
    .addr .loword(Anim_Scripts+30468)
    .addr .loword(Anim_Scripts+30468)
    .addr .loword(Anim_Scripts+30468)
    .addr .loword(Anim_Scripts+30499)
    .addr .loword(Anim_Scripts+30499)
    .addr .loword(Anim_Scripts+30499)
    .addr .loword(Anim_Scripts+30514)
    .addr .loword(Anim_Scripts+30514)
    .addr .loword(Anim_Scripts+30514)

AttackTable_Zombie:
    .addr .loword(Anim_Scripts+30539)
    .addr .loword(Anim_Scripts+30549)
    .addr .loword(Anim_Scripts+30557)
    .addr .loword(Anim_Scripts+30563)
    .addr .loword(Anim_Scripts+30577)
    .addr .loword(Anim_Scripts+30591)
    .addr .loword(Anim_Scripts+30605)
    .addr .loword(Anim_Scripts+30621)
    .addr .loword(Anim_Scripts+30637)
    .addr .loword(Anim_Scripts+30653)
    .addr .loword(Anim_Scripts+30712)
    .addr .loword(Anim_Scripts+30771)
    .addr .loword(Anim_Scripts+30830)
    .addr .loword(Anim_Scripts+30845)
    .addr .loword(Anim_Scripts+30860)
    .addr .loword(Anim_Scripts+30875)
    .addr .loword(Anim_Scripts+30875)
    .addr .loword(Anim_Scripts+30875)
    .addr .loword(Anim_Scripts+30882)
    .addr .loword(Anim_Scripts+30882)
    .addr .loword(Anim_Scripts+30882)
    .addr .loword(Anim_Scripts+30904)
    .addr .loword(Anim_Scripts+30904)
    .addr .loword(Anim_Scripts+30904)

AttackTable_ChessKnight:
    .addr .loword(Anim_Scripts+30929)
    .addr .loword(Anim_Scripts+30929)
    .addr .loword(Anim_Scripts+30929)
    .addr .loword(Anim_Scripts+30946)
    .addr .loword(Anim_Scripts+30972)
    .addr .loword(Anim_Scripts+30998)
    .addr .loword(Anim_Scripts+31024)
    .addr .loword(Anim_Scripts+31035)
    .addr .loword(Anim_Scripts+31046)
    .addr .loword(Anim_Scripts+31057)
    .addr .loword(Anim_Scripts+31057)
    .addr .loword(Anim_Scripts+31057)

AttackTable_Emberman:
    .addr .loword(Anim_Scripts+31090)
    .addr .loword(Anim_Scripts+31090)
    .addr .loword(Anim_Scripts+31090)
    .addr .loword(Anim_Scripts+31103)
    .addr .loword(Anim_Scripts+31119)
    .addr .loword(Anim_Scripts+31119)
    .addr .loword(Anim_Scripts+31135)
    .addr .loword(Anim_Scripts+31158)
    .addr .loword(Anim_Scripts+31158)
    .addr .loword(Anim_Scripts+31181)
    .addr .loword(Anim_Scripts+31197)
    .addr .loword(Anim_Scripts+31197)
    .addr .loword(Anim_Scripts+31213)
    .addr .loword(Anim_Scripts+31213)
    .addr .loword(Anim_Scripts+31213)
    .addr .loword(Anim_Scripts+31246)
    .addr .loword(Anim_Scripts+31246)
    .addr .loword(Anim_Scripts+31246)
    .addr .loword(Anim_Scripts+31257)
    .addr .loword(Anim_Scripts+31257)
    .addr .loword(Anim_Scripts+31257)
    .addr .loword(Anim_Scripts+31268)
    .addr .loword(Anim_Scripts+31268)
    .addr .loword(Anim_Scripts+31268)
    .addr .loword(Anim_Scripts+31285)
    .addr .loword(Anim_Scripts+31285)
    .addr .loword(Anim_Scripts+31285)

AttackTable_MysticBook:
    .addr .loword(Anim_Scripts+31297)
    .addr .loword(Anim_Scripts+31297)
    .addr .loword(Anim_Scripts+31297)
    .addr .loword(Anim_Scripts+31322)
    .addr .loword(Anim_Scripts+31332)
    .addr .loword(Anim_Scripts+31342)
    .addr .loword(Anim_Scripts+31352)
    .addr .loword(Anim_Scripts+31352)
    .addr .loword(Anim_Scripts+31352)
    .addr .loword(Anim_Scripts+31395)
    .addr .loword(Anim_Scripts+31395)
    .addr .loword(Anim_Scripts+31395)
    .addr .loword(Anim_Scripts+31406)
    .addr .loword(Anim_Scripts+31406)
    .addr .loword(Anim_Scripts+31406)
    .addr .loword(Anim_Scripts+31410)
    .addr .loword(Anim_Scripts+31410)
    .addr .loword(Anim_Scripts+31410)
    .addr .loword(Anim_Scripts+31424)
    .addr .loword(Anim_Scripts+31424)
    .addr .loword(Anim_Scripts+31424)
    .addr .loword(Anim_Scripts+31443)
    .addr .loword(Anim_Scripts+31443)
    .addr .loword(Anim_Scripts+31443)
    .addr .loword(Anim_Scripts+31472)
    .addr .loword(Anim_Scripts+31472)
    .addr .loword(Anim_Scripts+31472)
    .addr .loword(Anim_Scripts+31490)
    .addr .loword(Anim_Scripts+31490)
    .addr .loword(Anim_Scripts+31490)
    .addr .loword(Anim_Scripts+31503)
    .addr .loword(Anim_Scripts+31503)
    .addr .loword(Anim_Scripts+31503)

AttackTable_BuzzBee:
    .addr .loword(Anim_Scripts+31528)
    .addr .loword(Anim_Scripts+31528)
    .addr .loword(Anim_Scripts+31528)
    .addr .loword(Anim_Scripts+31542)
    .addr .loword(Anim_Scripts+31554)
    .addr .loword(Anim_Scripts+31566)
    .addr .loword(Anim_Scripts+31578)
    .addr .loword(Anim_Scripts+31578)
    .addr .loword(Anim_Scripts+31592)
    .addr .loword(Anim_Scripts+31599)
    .addr .loword(Anim_Scripts+31599)
    .addr .loword(Anim_Scripts+31627)
    .addr .loword(Anim_Scripts+31634)
    .addr .loword(Anim_Scripts+31634)
    .addr .loword(Anim_Scripts+31634)

AttackTable_NemesisOwl:
    .addr .loword(Anim_Scripts+31672)
    .addr .loword(Anim_Scripts+31672)
    .addr .loword(Anim_Scripts+31672)
    .addr .loword(Anim_Scripts+31693)
    .addr .loword(Anim_Scripts+31703)
    .addr .loword(Anim_Scripts+31713)
    .addr .loword(Anim_Scripts+31723)
    .addr .loword(Anim_Scripts+31723)
    .addr .loword(Anim_Scripts+31723)
    .addr .loword(Anim_Scripts+31737)
    .addr .loword(Anim_Scripts+31737)
    .addr .loword(Anim_Scripts+31737)

AttackTable_Blat:
    .addr .loword(Anim_Scripts+31747)
    .addr .loword(Anim_Scripts+31747)
    .addr .loword(Anim_Scripts+31747)
    .addr .loword(Anim_Scripts+31758)
    .addr .loword(Anim_Scripts+31766)
    .addr .loword(Anim_Scripts+31774)
    .addr .loword(Anim_Scripts+31782)
    .addr .loword(Anim_Scripts+31807)
    .addr .loword(Anim_Scripts+31832)
    .addr .loword(Anim_Scripts+31857)
    .addr .loword(Anim_Scripts+31857)
    .addr .loword(Anim_Scripts+31857)
    .addr .loword(Anim_Scripts+31897)
    .addr .loword(Anim_Scripts+31897)
    .addr .loword(Anim_Scripts+31897)

AttackTable_SteamedCrab:
    .addr .loword(Anim_Scripts+31905)
    .addr .loword(Anim_Scripts+31905)
    .addr .loword(Anim_Scripts+31905)
    .addr .loword(Anim_Scripts+31912)
    .addr .loword(Anim_Scripts+31912)
    .addr .loword(Anim_Scripts+31912)
    .addr .loword(Anim_Scripts+31940)
    .addr .loword(Anim_Scripts+31940)
    .addr .loword(Anim_Scripts+31940)
    .addr .loword(Anim_Scripts+31986)
    .addr .loword(Anim_Scripts+31986)
    .addr .loword(Anim_Scripts+31986)
    .addr .loword(Anim_Scripts+32021)
    .addr .loword(Anim_Scripts+32021)
    .addr .loword(Anim_Scripts+32021)
    .addr .loword(Anim_Scripts+32035)
    .addr .loword(Anim_Scripts+32035)
    .addr .loword(Anim_Scripts+32035)
    .addr .loword(Anim_Scripts+32058)
    .addr .loword(Anim_Scripts+32058)
    .addr .loword(Anim_Scripts+32058)

AttackTable_Howler:
    .addr .loword(Anim_Scripts+32083)
    .addr .loword(Anim_Scripts+32089)
    .addr .loword(Anim_Scripts+32095)
    .addr .loword(Anim_Scripts+32101)
    .addr .loword(Anim_Scripts+32101)
    .addr .loword(Anim_Scripts+32101)
    .addr .loword(Anim_Scripts+32117)
    .addr .loword(Anim_Scripts+32146)
    .addr .loword(Anim_Scripts+32175)
    .addr .loword(Anim_Scripts+32204)
    .addr .loword(Anim_Scripts+32204)
    .addr .loword(Anim_Scripts+32204)
    .addr .loword(Anim_Scripts+32215)
    .addr .loword(Anim_Scripts+32215)
    .addr .loword(Anim_Scripts+32215)
    .addr .loword(Anim_Scripts+32233)
    .addr .loword(Anim_Scripts+32233)
    .addr .loword(Anim_Scripts+32233)
    .addr .loword(Anim_Scripts+32252)
    .addr .loword(Anim_Scripts+32252)
    .addr .loword(Anim_Scripts+32252)

AttackTable_PumpkinBomb:
    .addr .loword(Anim_Scripts+32277)
    .addr .loword(Anim_Scripts+32277)
    .addr .loword(Anim_Scripts+32277)
    .addr .loword(Anim_Scripts+32299)
    .addr .loword(Anim_Scripts+32299)
    .addr .loword(Anim_Scripts+32299)
    .addr .loword(Anim_Scripts+32313)
    .addr .loword(Anim_Scripts+32313)
    .addr .loword(Anim_Scripts+32313)
    .addr .loword(Anim_Scripts+32323)
    .addr .loword(Anim_Scripts+32323)
    .addr .loword(Anim_Scripts+32323)
    .addr .loword(Anim_Scripts+32351)
    .addr .loword(Anim_Scripts+32351)
    .addr .loword(Anim_Scripts+32351)
    .addr .loword(Anim_Scripts+32365)
    .addr .loword(Anim_Scripts+32365)
    .addr .loword(Anim_Scripts+32365)

AttackTable_FierceHead:
    .addr .loword(Anim_Scripts+32390)
    .addr .loword(Anim_Scripts+32390)
    .addr .loword(Anim_Scripts+32390)
    .addr .loword(Anim_Scripts+32405)
    .addr .loword(Anim_Scripts+32420)
    .addr .loword(Anim_Scripts+32435)
    .addr .loword(Anim_Scripts+32450)
    .addr .loword(Anim_Scripts+32466)
    .addr .loword(Anim_Scripts+32482)
    .addr .loword(Anim_Scripts+32498)
    .addr .loword(Anim_Scripts+32498)
    .addr .loword(Anim_Scripts+32498)
    .addr .loword(Anim_Scripts+32519)
    .addr .loword(Anim_Scripts+32519)
    .addr .loword(Anim_Scripts+32519)

AttackTable_TomatoMan:
    .addr .loword(Anim_Scripts+32537)
    .addr .loword(Anim_Scripts+32537)
    .addr .loword(Anim_Scripts+32537)
    .addr .loword(Anim_Scripts+32548)
    .addr .loword(Anim_Scripts+32548)
    .addr .loword(Anim_Scripts+32548)
    .addr .loword(Anim_Scripts+32580)
    .addr .loword(Anim_Scripts+32580)
    .addr .loword(Anim_Scripts+32580)
    .addr .loword(Anim_Scripts+32621)
    .addr .loword(Anim_Scripts+32621)
    .addr .loword(Anim_Scripts+32621)

AttackTable_KimonoBird:
    .addr .loword(Anim_Scripts+32640)
    .addr .loword(Anim_Scripts+32640)
    .addr .loword(Anim_Scripts+32640)
    .addr .loword(Anim_Scripts+32653)
    .addr .loword(Anim_Scripts+32653)
    .addr .loword(Anim_Scripts+32653)
    .addr .loword(Anim_Scripts+32686)
    .addr .loword(Anim_Scripts+32686)
    .addr .loword(Anim_Scripts+32686)
    .addr .loword(Anim_Scripts+32698)
    .addr .loword(Anim_Scripts+32698)
    .addr .loword(Anim_Scripts+32698)

AttackTable_Specter:
    .addr .loword(Anim_Scripts+32717)
    .addr .loword(Anim_Scripts+32717)
    .addr .loword(Anim_Scripts+32717)
    .addr .loword(Anim_Scripts+32745)
    .addr .loword(Anim_Scripts+32753)
    .addr .loword(Anim_Scripts+32761)
    .addr .loword(Anim_Scripts+32769)
    .addr .loword(Anim_Scripts+32769)
    .addr .loword(Anim_Scripts+32769)
    .addr .loword(Anim_Scripts+32797)
    .addr .loword(Anim_Scripts+32797)
    .addr .loword(Anim_Scripts+32797)
    .addr .loword(Anim_Scripts+32805)
    .addr .loword(Anim_Scripts+32805)
    .addr .loword(Anim_Scripts+32805)

AttackTable_Marmablue:
    .addr .loword(Anim_Scripts+32813)
    .addr .loword(Anim_Scripts+32813)
    .addr .loword(Anim_Scripts+32813)
    .addr .loword(Anim_Scripts+32854)
    .addr .loword(Anim_Scripts+32866)
    .addr .loword(Anim_Scripts+32878)
    .addr .loword(Anim_Scripts+32890)
    .addr .loword(Anim_Scripts+32890)
    .addr .loword(Anim_Scripts+32890)
    .addr .loword(Anim_Scripts+32898)
    .addr .loword(Anim_Scripts+32898)
    .addr .loword(Anim_Scripts+32898)
    .addr .loword(Anim_Scripts+32929)
    .addr .loword(Anim_Scripts+32929)
    .addr .loword(Anim_Scripts+32929)
    .addr .loword(Anim_Scripts+32944)
    .addr .loword(Anim_Scripts+32944)
    .addr .loword(Anim_Scripts+32944)

AttackTable_Pebbler:
    .addr .loword(Anim_Scripts+32960)
    .addr .loword(Anim_Scripts+32970)
    .addr .loword(Anim_Scripts+32980)
    .addr .loword(Anim_Scripts+32990)
    .addr .loword(Anim_Scripts+33073)
    .addr .loword(Anim_Scripts+33156)
    .addr .loword(Anim_Scripts+33239)
    .addr .loword(Anim_Scripts+33257)
    .addr .loword(Anim_Scripts+33269)
    .addr .loword(Anim_Scripts+33281)
    .addr .loword(Anim_Scripts+33297)
    .addr .loword(Anim_Scripts+33311)
    .addr .loword(Anim_Scripts+33325)
    .addr .loword(Anim_Scripts+33325)
    .addr .loword(Anim_Scripts+33325)
    .addr .loword(Anim_Scripts+33365)
    .addr .loword(Anim_Scripts+33365)
    .addr .loword(Anim_Scripts+33365)
    .addr .loword(Anim_Scripts+33415)
    .addr .loword(Anim_Scripts+33415)
    .addr .loword(Anim_Scripts+33415)
    .addr .loword(Anim_Scripts+33479)
    .addr .loword(Anim_Scripts+33479)
    .addr .loword(Anim_Scripts+33479)
    .addr .loword(Anim_Scripts+33500)
    .addr .loword(Anim_Scripts+33500)
    .addr .loword(Anim_Scripts+33500)
    .addr .loword(Anim_Scripts+33527)
    .addr .loword(Anim_Scripts+33527)
    .addr .loword(Anim_Scripts+33527)

AttackTable_Eggatrice:
    .addr .loword(Anim_Scripts+33552)
    .addr .loword(Anim_Scripts+33552)
    .addr .loword(Anim_Scripts+33552)
    .addr .loword(Anim_Scripts+33590)
    .addr .loword(Anim_Scripts+33590)
    .addr .loword(Anim_Scripts+33590)
    .addr .loword(Anim_Scripts+33601)
    .addr .loword(Anim_Scripts+33601)
    .addr .loword(Anim_Scripts+33601)
    .addr .loword(Anim_Scripts+33616)
    .addr .loword(Anim_Scripts+33616)
    .addr .loword(Anim_Scripts+33616)
    .addr .loword(Anim_Scripts+33627)
    .addr .loword(Anim_Scripts+33627)
    .addr .loword(Anim_Scripts+33627)
    .addr .loword(Anim_Scripts+33648)
    .addr .loword(Anim_Scripts+33648)
    .addr .loword(Anim_Scripts+33648)
    .addr .loword(Anim_Scripts+33656)
    .addr .loword(Anim_Scripts+33656)
    .addr .loword(Anim_Scripts+33656)

AttackTable_MadMallard:
    .addr .loword(Anim_Scripts+33664)
    .addr .loword(Anim_Scripts+33664)
    .addr .loword(Anim_Scripts+33664)
    .addr .loword(Anim_Scripts+33684)
    .addr .loword(Anim_Scripts+33724)
    .addr .loword(Anim_Scripts+33762)
    .addr .loword(Anim_Scripts+33800)
    .addr .loword(Anim_Scripts+33810)
    .addr .loword(Anim_Scripts+33810)
    .addr .loword(Anim_Scripts+33852)
    .addr .loword(Anim_Scripts+33827)
    .addr .loword(Anim_Scripts+33827)
    .addr .loword(Anim_Scripts+33858)
    .addr .loword(Anim_Scripts+33858)
    .addr .loword(Anim_Scripts+33858)
    .addr .loword(Anim_Scripts+33869)
    .addr .loword(Anim_Scripts+33876)
    .addr .loword(Anim_Scripts+33883)
    .addr .loword(Anim_Scripts+33890)
    .addr .loword(Anim_Scripts+33890)
    .addr .loword(Anim_Scripts+33890)
    .addr .loword(Anim_Scripts+33905)
    .addr .loword(Anim_Scripts+33905)
    .addr .loword(Anim_Scripts+33905)

AttackTable_DarkFunk:
    .addr .loword(Anim_Scripts+33919)
    .addr .loword(Anim_Scripts+33919)
    .addr .loword(Anim_Scripts+33919)
    .addr .loword(Anim_Scripts+33935)
    .addr .loword(Anim_Scripts+33935)
    .addr .loword(Anim_Scripts+33935)
    .addr .loword(Anim_Scripts+33955)
    .addr .loword(Anim_Scripts+33955)
    .addr .loword(Anim_Scripts+33955)
    .addr .loword(Anim_Scripts+33983)
    .addr .loword(Anim_Scripts+33983)
    .addr .loword(Anim_Scripts+33983)
    .addr .loword(Anim_Scripts+34011)
    .addr .loword(Anim_Scripts+34011)
    .addr .loword(Anim_Scripts+34011)
    .addr .loword(Anim_Scripts+34032)
    .addr .loword(Anim_Scripts+34032)
    .addr .loword(Anim_Scripts+34032)

AttackTable_KidGoblin:
    .addr .loword(Anim_Scripts+34051)
    .addr .loword(Anim_Scripts+34051)
    .addr .loword(Anim_Scripts+34051)
    .addr .loword(Anim_Scripts+34058)
    .addr .loword(Anim_Scripts+34074)
    .addr .loword(Anim_Scripts+34090)
    .addr .loword(Anim_Scripts+34106)
    .addr .loword(Anim_Scripts+34123)
    .addr .loword(Anim_Scripts+34140)
    .addr .loword(Anim_Scripts+34157)
    .addr .loword(Anim_Scripts+34157)
    .addr .loword(Anim_Scripts+34157)
    .addr .loword(Anim_Scripts+34184)
    .addr .loword(Anim_Scripts+34184)
    .addr .loword(Anim_Scripts+34184)
    .addr .loword(Anim_Scripts+34200)
    .addr .loword(Anim_Scripts+34200)
    .addr .loword(Anim_Scripts+34200)
    .addr .loword(Anim_Scripts+34221)
    .addr .loword(Anim_Scripts+34221)
    .addr .loword(Anim_Scripts+34221)
    .addr .loword(Anim_Scripts+34246)
    .addr .loword(Anim_Scripts+34273)
    .addr .loword(Anim_Scripts+34300)

AttackTable_SandStinger:
    .addr .loword(Anim_Scripts+34327)
    .addr .loword(Anim_Scripts+34327)
    .addr .loword(Anim_Scripts+34327)
    .addr .loword(Anim_Scripts+34349)
    .addr .loword(Anim_Scripts+34372)
    .addr .loword(Anim_Scripts+34395)
    .addr .loword(Anim_Scripts+34418)
    .addr .loword(Anim_Scripts+34441)
    .addr .loword(Anim_Scripts+34464)
    .addr .loword(Anim_Scripts+34487)
    .addr .loword(Anim_Scripts+34487)
    .addr .loword(Anim_Scripts+34487)
    .addr .loword(Anim_Scripts+34503)
    .addr .loword(Anim_Scripts+34503)
    .addr .loword(Anim_Scripts+34503)
    .addr .loword(Anim_Scripts+34534)
    .addr .loword(Anim_Scripts+34534)
    .addr .loword(Anim_Scripts+34534)
    .addr .loword(Anim_Scripts+34551)
    .addr .loword(Anim_Scripts+34551)
    .addr .loword(Anim_Scripts+34551)

AttackTable_Imp:
    .addr .loword(Anim_Scripts+34576)
    .addr .loword(Anim_Scripts+34576)
    .addr .loword(Anim_Scripts+34576)
    .addr .loword(Anim_Scripts+34600)
    .addr .loword(Anim_Scripts+34600)
    .addr .loword(Anim_Scripts+34600)
    .addr .loword(Anim_Scripts+34600)
    .addr .loword(Anim_Scripts+34600)
    .addr .loword(Anim_Scripts+34600)
    .addr .loword(Anim_Scripts+34609)
    .addr .loword(Anim_Scripts+34609)
    .addr .loword(Anim_Scripts+34609)
    .addr .loword(Anim_Scripts+34639)
    .addr .loword(Anim_Scripts+34639)
    .addr .loword(Anim_Scripts+34639)
    .addr .loword(Anim_Scripts+34669)
    .addr .loword(Anim_Scripts+34669)
    .addr .loword(Anim_Scripts+34669)

AttackTable_Werewolf:
    .addr .loword(Anim_Scripts+34709)
    .addr .loword(Anim_Scripts+34713)
    .addr .loword(Anim_Scripts+34717)
    .addr .loword(Anim_Scripts+34721)
    .addr .loword(Anim_Scripts+34735)
    .addr .loword(Anim_Scripts+34749)
    .addr .loword(Anim_Scripts+34763)
    .addr .loword(Anim_Scripts+34778)
    .addr .loword(Anim_Scripts+34793)
    .addr .loword(Anim_Scripts+34808)
    .addr .loword(Anim_Scripts+34826)
    .addr .loword(Anim_Scripts+34844)
    .addr .loword(Anim_Scripts+34862)
    .addr .loword(Anim_Scripts+34889)
    .addr .loword(Anim_Scripts+34916)
    .addr .loword(Anim_Scripts+34943)
    .addr .loword(Anim_Scripts+34969)
    .addr .loword(Anim_Scripts+34995)
    .addr .loword(Anim_Scripts+35021)
    .addr .loword(Anim_Scripts+35021)
    .addr .loword(Anim_Scripts+35021)
    .addr .loword(Anim_Scripts+35032)
    .addr .loword(Anim_Scripts+35032)
    .addr .loword(Anim_Scripts+35032)
    .addr .loword(Anim_Scripts+35046)
    .addr .loword(Anim_Scripts+35046)
    .addr .loword(Anim_Scripts+35046)

AttackTable_EyeSpy:
    .addr .loword(Anim_Scripts+35067)
    .addr .loword(Anim_Scripts+35067)
    .addr .loword(Anim_Scripts+35067)
    .addr .loword(Anim_Scripts+35091)
    .addr .loword(Anim_Scripts+35133)
    .addr .loword(Anim_Scripts+35177)
    .addr .loword(Anim_Scripts+35219)
    .addr .loword(Anim_Scripts+35219)
    .addr .loword(Anim_Scripts+35219)
    .addr .loword(Anim_Scripts+35254)
    .addr .loword(Anim_Scripts+35254)
    .addr .loword(Anim_Scripts+35254)
    .addr .loword(Anim_Scripts+35270)
    .addr .loword(Anim_Scripts+35270)
    .addr .loword(Anim_Scripts+35270)

AttackTable_Iffish:
    .addr .loword(Anim_Scripts+35278)
    .addr .loword(Anim_Scripts+35285)
    .addr .loword(Anim_Scripts+35292)
    .addr .loword(Anim_Scripts+35299)
    .addr .loword(Anim_Scripts+35325)
    .addr .loword(Anim_Scripts+35351)
    .addr .loword(Anim_Scripts+35377)
    .addr .loword(Anim_Scripts+35397)
    .addr .loword(Anim_Scripts+35417)
    .addr .loword(Anim_Scripts+35437)
    .addr .loword(Anim_Scripts+35474)
    .addr .loword(Anim_Scripts+35511)
    .addr .loword(Anim_Scripts+35548)
    .addr .loword(Anim_Scripts+35563)
    .addr .loword(Anim_Scripts+35578)
    .addr .loword(Anim_Scripts+35593)
    .addr .loword(Anim_Scripts+35603)
    .addr .loword(Anim_Scripts+35613)
    .addr .loword(Anim_Scripts+35623)
    .addr .loword(Anim_Scripts+35623)
    .addr .loword(Anim_Scripts+35623)
    .addr .loword(Anim_Scripts+35630)
    .addr .loword(Anim_Scripts+35630)
    .addr .loword(Anim_Scripts+35630)
    .addr .loword(Anim_Scripts+35664)
    .addr .loword(Anim_Scripts+35664)
    .addr .loword(Anim_Scripts+35664)

AttackTable_PolterChair:
    .addr .loword(Anim_Scripts+35673)
    .addr .loword(Anim_Scripts+35676)
    .addr .loword(Anim_Scripts+35679)
    .addr .loword(Anim_Scripts+35682)
    .addr .loword(Anim_Scripts+35714)
    .addr .loword(Anim_Scripts+35746)
    .addr .loword(Anim_Scripts+35778)
    .addr .loword(Anim_Scripts+35785)
    .addr .loword(Anim_Scripts+35792)
    .addr .loword(Anim_Scripts+35799)
    .addr .loword(Anim_Scripts+35799)
    .addr .loword(Anim_Scripts+35799)

AttackTable_MimicBox:
    .addr .loword(Anim_Scripts+35824)
    .addr .loword(Anim_Scripts+35824)
    .addr .loword(Anim_Scripts+35824)
    .addr .loword(Anim_Scripts+35833)
    .addr .loword(Anim_Scripts+35843)
    .addr .loword(Anim_Scripts+35853)
    .addr .loword(Anim_Scripts+35863)
    .addr .loword(Anim_Scripts+35863)
    .addr .loword(Anim_Scripts+35863)
    .addr .loword(Anim_Scripts+35873)
    .addr .loword(Anim_Scripts+35873)
    .addr .loword(Anim_Scripts+35873)
    .addr .loword(Anim_Scripts+35893)
    .addr .loword(Anim_Scripts+35893)
    .addr .loword(Anim_Scripts+35893)
    .addr .loword(Anim_Scripts+35920)
    .addr .loword(Anim_Scripts+35920)
    .addr .loword(Anim_Scripts+35920)
    .addr .loword(Anim_Scripts+35928)
    .addr .loword(Anim_Scripts+35928)
    .addr .loword(Anim_Scripts+35928)

AttackTable_DarkNinja:
    .addr .loword(Anim_Scripts+35943)
    .addr .loword(Anim_Scripts+35970)
    .addr .loword(Anim_Scripts+35997)
    .addr .loword(Anim_Scripts+36024)
    .addr .loword(Anim_Scripts+36042)
    .addr .loword(Anim_Scripts+36058)
    .addr .loword(Anim_Scripts+36076)
    .addr .loword(Anim_Scripts+36091)
    .addr .loword(Anim_Scripts+36106)
    .addr .loword(Anim_Scripts+36121)
    .addr .loword(Anim_Scripts+36137)
    .addr .loword(Anim_Scripts+36153)
    .addr .loword(Anim_Scripts+36169)
    .addr .loword(Anim_Scripts+36180)
    .addr .loword(Anim_Scripts+36191)
    .addr .loword(Anim_Scripts+36202)
    .addr .loword(Anim_Scripts+36202)
    .addr .loword(Anim_Scripts+36202)
    .addr .loword(Anim_Scripts+36225)
    .addr .loword(Anim_Scripts+36225)
    .addr .loword(Anim_Scripts+36225)
    .addr .loword(Anim_Scripts+36248)
    .addr .loword(Anim_Scripts+36248)
    .addr .loword(Anim_Scripts+36248)
    .addr .loword(Anim_Scripts+36251)
    .addr .loword(Anim_Scripts+36251)
    .addr .loword(Anim_Scripts+36251)
    .addr .loword(Anim_Scripts+36270)
    .addr .loword(Anim_Scripts+36270)
    .addr .loword(Anim_Scripts+36270)
    .addr .loword(Anim_Scripts+36283)
    .addr .loword(Anim_Scripts+36283)
    .addr .loword(Anim_Scripts+36283)
    .addr .loword(Anim_Scripts+36293)
    .addr .loword(Anim_Scripts+36317)
    .addr .loword(Anim_Scripts+36341)
    .addr .loword(Anim_Scripts+36365)
    .addr .loword(Anim_Scripts+36365)
    .addr .loword(Anim_Scripts+36365)

AttackTable_SpiderLegs:
    .addr .loword(Anim_Scripts+36390)
    .addr .loword(Anim_Scripts+36390)
    .addr .loword(Anim_Scripts+36390)
    .addr .loword(Anim_Scripts+36397)
    .addr .loword(Anim_Scripts+36397)
    .addr .loword(Anim_Scripts+36397)
    .addr .loword(Anim_Scripts+36427)
    .addr .loword(Anim_Scripts+36427)
    .addr .loword(Anim_Scripts+36427)

AttackTable_WeepyEye:
    .addr .loword(Anim_Scripts+36487)
    .addr .loword(Anim_Scripts+36487)
    .addr .loword(Anim_Scripts+36487)
    .addr .loword(Anim_Scripts+36507)
    .addr .loword(Anim_Scripts+36534)
    .addr .loword(Anim_Scripts+36567)
    .addr .loword(Anim_Scripts+36598)
    .addr .loword(Anim_Scripts+36610)
    .addr .loword(Anim_Scripts+36622)
    .addr .loword(Anim_Scripts+36634)
    .addr .loword(Anim_Scripts+36634)
    .addr .loword(Anim_Scripts+36634)
    .addr .loword(Anim_Scripts+36670)
    .addr .loword(Anim_Scripts+36670)
    .addr .loword(Anim_Scripts+36670)

AttackTable_ArmoredMan:
    .addr .loword(Anim_Scripts+36698)
    .addr .loword(Anim_Scripts+36702)
    .addr .loword(Anim_Scripts+36706)
    .addr .loword(Anim_Scripts+36710)
    .addr .loword(Anim_Scripts+36730)
    .addr .loword(Anim_Scripts+36750)
    .addr .loword(Anim_Scripts+36770)
    .addr .loword(Anim_Scripts+36770)
    .addr .loword(Anim_Scripts+36770)
    .addr .loword(Anim_Scripts+36787)
    .addr .loword(Anim_Scripts+36801)
    .addr .loword(Anim_Scripts+36815)
    .addr .loword(Anim_Scripts+36829)
    .addr .loword(Anim_Scripts+36869)
    .addr .loword(Anim_Scripts+36909)

AnimTable_MagicLock:
    .addr .loword(Anim_Scripts+36951)
    .addr .loword(Anim_Scripts+36951)
    .addr .loword(Anim_Scripts+36951)
    .addr .loword(Anim_Scripts+36955)
    .addr .loword(Anim_Scripts+36963)
    .addr .loword(Anim_Scripts+36951)
    .addr .loword(Anim_Scripts+36971)
    .addr .loword(Anim_Scripts+36976)
    .addr .loword(Anim_Scripts+36985)
    .addr .loword(Anim_Scripts+36996)
    .addr .loword(Anim_Scripts+36996)
    .addr .loword(Anim_Scripts+37121)
    .addr .loword(Anim_Scripts+37246)
    .addr .loword(Anim_Scripts+37299)
    .addr .loword(Anim_Scripts+37370)
    .addr .loword(Anim_Scripts+37390)
    .addr .loword(Anim_Scripts+37415)
    .addr .loword(Anim_Scripts+37436)
    .addr .loword(Anim_Scripts+37475)
    .addr .loword(Anim_Scripts+37516)
    .addr .loword(Anim_Scripts+37545)
    .addr .loword(Anim_Scripts+37551)
    .addr .loword(Anim_Scripts+37579)
    .addr .loword(Anim_Scripts+37607)

AnimTable_TypeF9:
    .addr .loword(Anim_Scripts+37635)
    .addr .loword(Anim_Scripts+37665)
    .addr .loword(Anim_Scripts+37665)

AnimTable_TypeFA:
    .addr .loword(Anim_Scripts+37670)
    .addr .loword(Anim_Scripts+37717)
    .addr .loword(Anim_Scripts+37717)

AnimTable_TypeFB:
    .addr .loword(Anim_Scripts+37722)
    .addr .loword(Anim_Scripts+37751)
    .addr .loword(Anim_Scripts+37751)

AnimTable_TypeFC:
    .addr .loword(Anim_Scripts+37756)
    .addr .loword(Anim_Scripts+37783)
    .addr .loword(Anim_Scripts+37783)

AnimTable_TypeFD:
    .addr .loword(Anim_Scripts+37788)
    .addr .loword(Anim_Scripts+37817)
    .addr .loword(Anim_Scripts+37817)

AnimTable_TypeFE:
    .addr .loword(Anim_Scripts+37822)
    .addr .loword(Anim_Scripts+37847)
    .addr .loword(Anim_Scripts+37847)

AnimTable_TypeFF:
    .addr .loword(Anim_Scripts+37852)
    .addr .loword(Anim_Scripts+37875)
    .addr .loword(Anim_Scripts+37875)
    .incbin "assets/anim/tables_b.bin", $1188, $C2

Anim_Scripts:
    .incbin "assets/anim/scripts.bin", $0, $3A
    .addr .loword(Anim_Scripts+44)
    .incbin "assets/anim/scripts.bin", $3C, $1
    .addr .loword(Anim_Scripts+1169)
    .incbin "assets/anim/scripts.bin", $3F, $1
    .addr .loword(Anim_Scripts+1169)
    .incbin "assets/anim/scripts.bin", $42, $2C
    .addr .loword(Anim_Scripts+92)
    .incbin "assets/anim/scripts.bin", $70, $14
    .addr .loword(Anim_Scripts+114)
    .incbin "assets/anim/scripts.bin", $86, $14
    .addr .loword(Anim_Scripts+136)
    .incbin "assets/anim/scripts.bin", $9C, $1C
    .addr .loword(Anim_Scripts+158)
    .incbin "assets/anim/scripts.bin", $BA, $1C
    .addr .loword(Anim_Scripts+188)
    .incbin "assets/anim/scripts.bin", $D8, $1E
    .addr .loword(Anim_Scripts+218)
    .incbin "assets/anim/scripts.bin", $F8, $20
    .addr .loword(Anim_Scripts+268)
    .incbin "assets/anim/scripts.bin", $11A, $4
    .addr .loword(Anim_Scripts+268)
    .incbin "assets/anim/scripts.bin", $120, $E
    .addr .loword(Anim_Scripts+290)
    .incbin "assets/anim/scripts.bin", $130, $4
    .addr .loword(Anim_Scripts+290)
    .incbin "assets/anim/scripts.bin", $136, $E
    .addr .loword(Anim_Scripts+312)
    .incbin "assets/anim/scripts.bin", $146, $4
    .addr .loword(Anim_Scripts+312)
    .incbin "assets/anim/scripts.bin", $14C, $14A
    .addr .loword(Anim_Scripts+718)
    .incbin "assets/anim/scripts.bin", $298, $1
    .addr .loword(Anim_Scripts+692)
    .incbin "assets/anim/scripts.bin", $29B, $E
    .addr .loword(Anim_Scripts+692)
    .incbin "assets/anim/scripts.bin", $2AB, $5
    .addr .loword(Anim_Scripts+718)
    .incbin "assets/anim/scripts.bin", $2B2, $16
    .addr .loword(Anim_Scripts+718)
    .incbin "assets/anim/scripts.bin", $2CA, $1
    .addr .loword(Anim_Scripts+692)
    .incbin "assets/anim/scripts.bin", $2CD, $2D
    .addr .loword(Anim_Scripts+692)
    .incbin "assets/anim/scripts.bin", $2FC, $FC
    .addr .loword(Anim_Scripts+989)
    .incbin "assets/anim/scripts.bin", $3FA, $1
    .addr .loword(Anim_Scripts+989)
    .incbin "assets/anim/scripts.bin", $3FD, $1
    .addr .loword(Anim_Scripts+989)
    .incbin "assets/anim/scripts.bin", $400, $1
    .addr .loword(Anim_Scripts+1088)
    .incbin "assets/anim/scripts.bin", $403, $6
    .addr .loword(Anim_Scripts+1002)
    .incbin "assets/anim/scripts.bin", $40B, $1
    .addr .loword(Anim_Scripts+1002)
    .incbin "assets/anim/scripts.bin", $40E, $1
    .addr .loword(Anim_Scripts+1002)
    .incbin "assets/anim/scripts.bin", $411, $1
    .addr .loword(Anim_Scripts+1102)
    .incbin "assets/anim/scripts.bin", $414, $6
    .addr .loword(Anim_Scripts+989)
    .incbin "assets/anim/scripts.bin", $41C, $1
    .addr .loword(Anim_Scripts+989)
    .incbin "assets/anim/scripts.bin", $41F, $1
    .addr .loword(Anim_Scripts+989)
    .incbin "assets/anim/scripts.bin", $422, $1
    .addr .loword(Anim_Scripts+989)
    .incbin "assets/anim/scripts.bin", $425, $9
    .addr .loword(Anim_Scripts+989)
    .incbin "assets/anim/scripts.bin", $430, $1
    .addr .loword(Anim_Scripts+989)
    .incbin "assets/anim/scripts.bin", $433, $1
    .addr .loword(Anim_Scripts+989)
    .incbin "assets/anim/scripts.bin", $436, $27
    .addr .loword(Anim_Scripts+1141)
    .incbin "assets/anim/scripts.bin", $45F, $1
    .addr .loword(Anim_Scripts+1141)
    .incbin "assets/anim/scripts.bin", $462, $1
    .addr .loword(Anim_Scripts+1141)
    .incbin "assets/anim/scripts.bin", $465, $1
    .addr .loword(Anim_Scripts+1141)
    .incbin "assets/anim/scripts.bin", $468, $1
    .addr .loword(Anim_Scripts+1141)
    .incbin "assets/anim/scripts.bin", $46B, $1
    .addr .loword(Anim_Scripts+1141)
    .incbin "assets/anim/scripts.bin", $46E, $1
    .addr .loword(Anim_Scripts+1141)
    .incbin "assets/anim/scripts.bin", $471, $1
    .addr .loword(Anim_Scripts+1141)
    .incbin "assets/anim/scripts.bin", $474, $AE
    .addr .loword(Anim_Scripts+1318)
    .incbin "assets/anim/scripts.bin", $524, $F
    .addr .loword(Anim_Scripts+1335)
    .incbin "assets/anim/scripts.bin", $535, $F
    .addr .loword(Anim_Scripts+1352)
    .incbin "assets/anim/scripts.bin", $546, $D
    .addr .loword(Anim_Scripts+1367)
    .incbin "assets/anim/scripts.bin", $555, $F
    .addr .loword(Anim_Scripts+1384)
    .incbin "assets/anim/scripts.bin", $566, $F
    .addr .loword(Anim_Scripts+1401)
    .incbin "assets/anim/scripts.bin", $577, $F
    .addr .loword(Anim_Scripts+1318)
    .incbin "assets/anim/scripts.bin", $588, $4
    .addr .loword(Anim_Scripts+1318)
    .incbin "assets/anim/scripts.bin", $58E, $4
    .addr .loword(Anim_Scripts+1335)
    .incbin "assets/anim/scripts.bin", $594, $4
    .addr .loword(Anim_Scripts+1335)
    .incbin "assets/anim/scripts.bin", $59A, $4
    .addr .loword(Anim_Scripts+1352)
    .incbin "assets/anim/scripts.bin", $5A0, $4
    .addr .loword(Anim_Scripts+1352)
    .incbin "assets/anim/scripts.bin", $5A6, $A1
    .addr .loword(Anim_Scripts+1291)
    .incbin "assets/anim/scripts.bin", $649, $4
    .addr .loword(Anim_Scripts+1299)
    .incbin "assets/anim/scripts.bin", $64F, $4
    .addr .loword(Anim_Scripts+1307)
    .incbin "assets/anim/scripts.bin", $655, $10B
    .addr .loword(Anim_Scripts+1845)
    .incbin "assets/anim/scripts.bin", $762, $1
    .addr .loword(Anim_Scripts+1737)
    .incbin "assets/anim/scripts.bin", $765, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $768, $2
    .addr .loword(Anim_Scripts+1859)
    .incbin "assets/anim/scripts.bin", $76C, $1
    .addr .loword(Anim_Scripts+1749)
    .incbin "assets/anim/scripts.bin", $76F, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $772, $2
    .addr .loword(Anim_Scripts+1873)
    .incbin "assets/anim/scripts.bin", $776, $1
    .addr .loword(Anim_Scripts+1761)
    .incbin "assets/anim/scripts.bin", $779, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $77C, $1A
    .addr .loword(Anim_Scripts+1917)
    .incbin "assets/anim/scripts.bin", $798, $1
    .addr .loword(Anim_Scripts+1845)
    .incbin "assets/anim/scripts.bin", $79B, $1
    .addr .loword(Anim_Scripts+1737)
    .incbin "assets/anim/scripts.bin", $79E, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $7A1, $2
    .addr .loword(Anim_Scripts+1925)
    .incbin "assets/anim/scripts.bin", $7A5, $1
    .addr .loword(Anim_Scripts+1859)
    .incbin "assets/anim/scripts.bin", $7A8, $1
    .addr .loword(Anim_Scripts+1749)
    .incbin "assets/anim/scripts.bin", $7AB, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $7AE, $2
    .addr .loword(Anim_Scripts+1933)
    .incbin "assets/anim/scripts.bin", $7B2, $1
    .addr .loword(Anim_Scripts+1873)
    .incbin "assets/anim/scripts.bin", $7B5, $1
    .addr .loword(Anim_Scripts+1761)
    .incbin "assets/anim/scripts.bin", $7B8, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $7BB, $20
    .addr .loword(Anim_Scripts+1980)
    .incbin "assets/anim/scripts.bin", $7DD, $1
    .addr .loword(Anim_Scripts+1845)
    .incbin "assets/anim/scripts.bin", $7E0, $1
    .addr .loword(Anim_Scripts+1737)
    .incbin "assets/anim/scripts.bin", $7E3, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $7E6, $2
    .addr .loword(Anim_Scripts+1990)
    .incbin "assets/anim/scripts.bin", $7EA, $1
    .addr .loword(Anim_Scripts+1859)
    .incbin "assets/anim/scripts.bin", $7ED, $1
    .addr .loword(Anim_Scripts+1749)
    .incbin "assets/anim/scripts.bin", $7F0, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $7F3, $2
    .addr .loword(Anim_Scripts+2000)
    .incbin "assets/anim/scripts.bin", $7F7, $1
    .addr .loword(Anim_Scripts+1873)
    .incbin "assets/anim/scripts.bin", $7FA, $1
    .addr .loword(Anim_Scripts+1761)
    .incbin "assets/anim/scripts.bin", $7FD, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $800, $3E
    .addr .loword(Anim_Scripts+1773)
    .incbin "assets/anim/scripts.bin", $840, $1
    .addr .loword(Anim_Scripts+1845)
    .incbin "assets/anim/scripts.bin", $843, $1
    .addr .loword(Anim_Scripts+2049)
    .incbin "assets/anim/scripts.bin", $846, $2
    .addr .loword(Anim_Scripts+1787)
    .incbin "assets/anim/scripts.bin", $84A, $1
    .addr .loword(Anim_Scripts+1859)
    .incbin "assets/anim/scripts.bin", $84D, $1
    .addr .loword(Anim_Scripts+2069)
    .incbin "assets/anim/scripts.bin", $850, $2
    .addr .loword(Anim_Scripts+1801)
    .incbin "assets/anim/scripts.bin", $854, $1
    .addr .loword(Anim_Scripts+1873)
    .incbin "assets/anim/scripts.bin", $857, $1
    .addr .loword(Anim_Scripts+2089)
    .incbin "assets/anim/scripts.bin", $85A, $2
    .addr .loword(Anim_Scripts+1917)
    .incbin "assets/anim/scripts.bin", $85E, $1
    .addr .loword(Anim_Scripts+1773)
    .incbin "assets/anim/scripts.bin", $861, $1
    .addr .loword(Anim_Scripts+1845)
    .incbin "assets/anim/scripts.bin", $864, $1
    .addr .loword(Anim_Scripts+2049)
    .incbin "assets/anim/scripts.bin", $867, $2
    .addr .loword(Anim_Scripts+1925)
    .incbin "assets/anim/scripts.bin", $86B, $1
    .addr .loword(Anim_Scripts+1787)
    .incbin "assets/anim/scripts.bin", $86E, $1
    .addr .loword(Anim_Scripts+1859)
    .incbin "assets/anim/scripts.bin", $871, $1
    .addr .loword(Anim_Scripts+2069)
    .incbin "assets/anim/scripts.bin", $874, $2
    .addr .loword(Anim_Scripts+1933)
    .incbin "assets/anim/scripts.bin", $878, $1
    .addr .loword(Anim_Scripts+1801)
    .incbin "assets/anim/scripts.bin", $87B, $1
    .addr .loword(Anim_Scripts+1873)
    .incbin "assets/anim/scripts.bin", $87E, $1
    .addr .loword(Anim_Scripts+2089)
    .incbin "assets/anim/scripts.bin", $881, $2
    .addr .loword(Anim_Scripts+1980)
    .incbin "assets/anim/scripts.bin", $885, $1
    .addr .loword(Anim_Scripts+1773)
    .incbin "assets/anim/scripts.bin", $888, $1
    .addr .loword(Anim_Scripts+1845)
    .incbin "assets/anim/scripts.bin", $88B, $1
    .addr .loword(Anim_Scripts+2049)
    .incbin "assets/anim/scripts.bin", $88E, $2
    .addr .loword(Anim_Scripts+1990)
    .incbin "assets/anim/scripts.bin", $892, $1
    .addr .loword(Anim_Scripts+1787)
    .incbin "assets/anim/scripts.bin", $895, $1
    .addr .loword(Anim_Scripts+1859)
    .incbin "assets/anim/scripts.bin", $898, $1
    .addr .loword(Anim_Scripts+2069)
    .incbin "assets/anim/scripts.bin", $89B, $2
    .addr .loword(Anim_Scripts+2000)
    .incbin "assets/anim/scripts.bin", $89F, $1
    .addr .loword(Anim_Scripts+1801)
    .incbin "assets/anim/scripts.bin", $8A2, $1
    .addr .loword(Anim_Scripts+1873)
    .incbin "assets/anim/scripts.bin", $8A5, $1
    .addr .loword(Anim_Scripts+2089)
    .incbin "assets/anim/scripts.bin", $8A8, $45
    .addr .loword(Anim_Scripts+1737)
    .incbin "assets/anim/scripts.bin", $8EF, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $8F2, $1
    .addr .loword(Anim_Scripts+1845)
    .incbin "assets/anim/scripts.bin", $8F5, $1
    .addr .loword(Anim_Scripts+2217)
    .incbin "assets/anim/scripts.bin", $8F8, $2
    .addr .loword(Anim_Scripts+1749)
    .incbin "assets/anim/scripts.bin", $8FC, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $8FF, $1
    .addr .loword(Anim_Scripts+1859)
    .incbin "assets/anim/scripts.bin", $902, $1
    .addr .loword(Anim_Scripts+2239)
    .incbin "assets/anim/scripts.bin", $905, $2
    .addr .loword(Anim_Scripts+1761)
    .incbin "assets/anim/scripts.bin", $909, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $90C, $1
    .addr .loword(Anim_Scripts+1873)
    .incbin "assets/anim/scripts.bin", $90F, $1
    .addr .loword(Anim_Scripts+2261)
    .incbin "assets/anim/scripts.bin", $912, $2
    .addr .loword(Anim_Scripts+1917)
    .incbin "assets/anim/scripts.bin", $916, $1
    .addr .loword(Anim_Scripts+1737)
    .incbin "assets/anim/scripts.bin", $919, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $91C, $1
    .addr .loword(Anim_Scripts+1845)
    .incbin "assets/anim/scripts.bin", $91F, $1
    .addr .loword(Anim_Scripts+2217)
    .incbin "assets/anim/scripts.bin", $922, $2
    .addr .loword(Anim_Scripts+1925)
    .incbin "assets/anim/scripts.bin", $926, $1
    .addr .loword(Anim_Scripts+1749)
    .incbin "assets/anim/scripts.bin", $929, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $92C, $1
    .addr .loword(Anim_Scripts+1859)
    .incbin "assets/anim/scripts.bin", $92F, $1
    .addr .loword(Anim_Scripts+2239)
    .incbin "assets/anim/scripts.bin", $932, $2
    .addr .loword(Anim_Scripts+1933)
    .incbin "assets/anim/scripts.bin", $936, $1
    .addr .loword(Anim_Scripts+1761)
    .incbin "assets/anim/scripts.bin", $939, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $93C, $1
    .addr .loword(Anim_Scripts+1873)
    .incbin "assets/anim/scripts.bin", $93F, $1
    .addr .loword(Anim_Scripts+2261)
    .incbin "assets/anim/scripts.bin", $942, $2
    .addr .loword(Anim_Scripts+1980)
    .incbin "assets/anim/scripts.bin", $946, $1
    .addr .loword(Anim_Scripts+1737)
    .incbin "assets/anim/scripts.bin", $949, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $94C, $1
    .addr .loword(Anim_Scripts+1845)
    .incbin "assets/anim/scripts.bin", $94F, $1
    .addr .loword(Anim_Scripts+2217)
    .incbin "assets/anim/scripts.bin", $952, $2
    .addr .loword(Anim_Scripts+1990)
    .incbin "assets/anim/scripts.bin", $956, $1
    .addr .loword(Anim_Scripts+1749)
    .incbin "assets/anim/scripts.bin", $959, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $95C, $1
    .addr .loword(Anim_Scripts+1859)
    .incbin "assets/anim/scripts.bin", $95F, $1
    .addr .loword(Anim_Scripts+2239)
    .incbin "assets/anim/scripts.bin", $962, $2
    .addr .loword(Anim_Scripts+2000)
    .incbin "assets/anim/scripts.bin", $966, $1
    .addr .loword(Anim_Scripts+1761)
    .incbin "assets/anim/scripts.bin", $969, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $96C, $1
    .addr .loword(Anim_Scripts+1873)
    .incbin "assets/anim/scripts.bin", $96F, $1
    .addr .loword(Anim_Scripts+2261)
    .incbin "assets/anim/scripts.bin", $972, $71
    .addr .loword(Anim_Scripts+2419)
    .incbin "assets/anim/scripts.bin", $9E5, $1
    .addr .loword(Anim_Scripts+1773)
    .incbin "assets/anim/scripts.bin", $9E8, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $9EB, $1
    .addr .loword(Anim_Scripts+1845)
    .incbin "assets/anim/scripts.bin", $9EE, $2
    .addr .loword(Anim_Scripts+2456)
    .incbin "assets/anim/scripts.bin", $9F2, $1
    .addr .loword(Anim_Scripts+1787)
    .incbin "assets/anim/scripts.bin", $9F5, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $9F8, $1
    .addr .loword(Anim_Scripts+1859)
    .incbin "assets/anim/scripts.bin", $9FB, $2
    .addr .loword(Anim_Scripts+2493)
    .incbin "assets/anim/scripts.bin", $9FF, $1
    .addr .loword(Anim_Scripts+1801)
    .incbin "assets/anim/scripts.bin", $A02, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $A05, $1
    .addr .loword(Anim_Scripts+1873)
    .incbin "assets/anim/scripts.bin", $A08, $2
    .addr .loword(Anim_Scripts+1917)
    .incbin "assets/anim/scripts.bin", $A0C, $1
    .addr .loword(Anim_Scripts+2419)
    .incbin "assets/anim/scripts.bin", $A0F, $1
    .addr .loword(Anim_Scripts+1773)
    .incbin "assets/anim/scripts.bin", $A12, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $A15, $1
    .addr .loword(Anim_Scripts+1845)
    .incbin "assets/anim/scripts.bin", $A18, $2
    .addr .loword(Anim_Scripts+1925)
    .incbin "assets/anim/scripts.bin", $A1C, $1
    .addr .loword(Anim_Scripts+2456)
    .incbin "assets/anim/scripts.bin", $A1F, $1
    .addr .loword(Anim_Scripts+1787)
    .incbin "assets/anim/scripts.bin", $A22, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $A25, $1
    .addr .loword(Anim_Scripts+1859)
    .incbin "assets/anim/scripts.bin", $A28, $2
    .addr .loword(Anim_Scripts+1933)
    .incbin "assets/anim/scripts.bin", $A2C, $1
    .addr .loword(Anim_Scripts+2493)
    .incbin "assets/anim/scripts.bin", $A2F, $1
    .addr .loword(Anim_Scripts+1801)
    .incbin "assets/anim/scripts.bin", $A32, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $A35, $1
    .addr .loword(Anim_Scripts+1873)
    .incbin "assets/anim/scripts.bin", $A38, $2
    .addr .loword(Anim_Scripts+1980)
    .incbin "assets/anim/scripts.bin", $A3C, $1
    .addr .loword(Anim_Scripts+2419)
    .incbin "assets/anim/scripts.bin", $A3F, $1
    .addr .loword(Anim_Scripts+1773)
    .incbin "assets/anim/scripts.bin", $A42, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $A45, $1
    .addr .loword(Anim_Scripts+1845)
    .incbin "assets/anim/scripts.bin", $A48, $2
    .addr .loword(Anim_Scripts+1990)
    .incbin "assets/anim/scripts.bin", $A4C, $1
    .addr .loword(Anim_Scripts+2456)
    .incbin "assets/anim/scripts.bin", $A4F, $1
    .addr .loword(Anim_Scripts+1787)
    .incbin "assets/anim/scripts.bin", $A52, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $A55, $1
    .addr .loword(Anim_Scripts+1859)
    .incbin "assets/anim/scripts.bin", $A58, $2
    .addr .loword(Anim_Scripts+2000)
    .incbin "assets/anim/scripts.bin", $A5C, $1
    .addr .loword(Anim_Scripts+2493)
    .incbin "assets/anim/scripts.bin", $A5F, $1
    .addr .loword(Anim_Scripts+1801)
    .incbin "assets/anim/scripts.bin", $A62, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $A65, $1
    .addr .loword(Anim_Scripts+1873)
    .incbin "assets/anim/scripts.bin", $A68, $6E
    .addr .loword(Anim_Scripts+2665)
    .incbin "assets/anim/scripts.bin", $AD8, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $ADB, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $ADE, $5
    .addr .loword(Anim_Scripts+2731)
    .incbin "assets/anim/scripts.bin", $AE5, $1
    .addr .loword(Anim_Scripts+2731)
    .incbin "assets/anim/scripts.bin", $AE8, $1
    .addr .loword(Anim_Scripts+2731)
    .incbin "assets/anim/scripts.bin", $AEB, $6
    .addr .loword(Anim_Scripts+2687)
    .incbin "assets/anim/scripts.bin", $AF3, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $AF6, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $AF9, $5
    .addr .loword(Anim_Scripts+2745)
    .incbin "assets/anim/scripts.bin", $B00, $1
    .addr .loword(Anim_Scripts+2745)
    .incbin "assets/anim/scripts.bin", $B03, $1
    .addr .loword(Anim_Scripts+2745)
    .incbin "assets/anim/scripts.bin", $B06, $6
    .addr .loword(Anim_Scripts+2709)
    .incbin "assets/anim/scripts.bin", $B0E, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $B11, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $B14, $5
    .addr .loword(Anim_Scripts+2759)
    .incbin "assets/anim/scripts.bin", $B1B, $1
    .addr .loword(Anim_Scripts+2759)
    .incbin "assets/anim/scripts.bin", $B1E, $1
    .addr .loword(Anim_Scripts+2759)
    .incbin "assets/anim/scripts.bin", $B21, $6
    .addr .loword(Anim_Scripts+1917)
    .incbin "assets/anim/scripts.bin", $B29, $1
    .addr .loword(Anim_Scripts+2665)
    .incbin "assets/anim/scripts.bin", $B2C, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $B2F, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $B32, $5
    .addr .loword(Anim_Scripts+2731)
    .incbin "assets/anim/scripts.bin", $B39, $1
    .addr .loword(Anim_Scripts+2731)
    .incbin "assets/anim/scripts.bin", $B3C, $1
    .addr .loword(Anim_Scripts+2731)
    .incbin "assets/anim/scripts.bin", $B3F, $6
    .addr .loword(Anim_Scripts+1925)
    .incbin "assets/anim/scripts.bin", $B47, $1
    .addr .loword(Anim_Scripts+2687)
    .incbin "assets/anim/scripts.bin", $B4A, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $B4D, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $B50, $5
    .addr .loword(Anim_Scripts+2745)
    .incbin "assets/anim/scripts.bin", $B57, $1
    .addr .loword(Anim_Scripts+2745)
    .incbin "assets/anim/scripts.bin", $B5A, $1
    .addr .loword(Anim_Scripts+2745)
    .incbin "assets/anim/scripts.bin", $B5D, $6
    .addr .loword(Anim_Scripts+1933)
    .incbin "assets/anim/scripts.bin", $B65, $1
    .addr .loword(Anim_Scripts+2709)
    .incbin "assets/anim/scripts.bin", $B68, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $B6B, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $B6E, $5
    .addr .loword(Anim_Scripts+2759)
    .incbin "assets/anim/scripts.bin", $B75, $1
    .addr .loword(Anim_Scripts+2759)
    .incbin "assets/anim/scripts.bin", $B78, $1
    .addr .loword(Anim_Scripts+2759)
    .incbin "assets/anim/scripts.bin", $B7B, $6
    .addr .loword(Anim_Scripts+1980)
    .incbin "assets/anim/scripts.bin", $B83, $1
    .addr .loword(Anim_Scripts+2665)
    .incbin "assets/anim/scripts.bin", $B86, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $B89, $1
    .addr .loword(Anim_Scripts+1815)
    .incbin "assets/anim/scripts.bin", $B8C, $5
    .addr .loword(Anim_Scripts+2731)
    .incbin "assets/anim/scripts.bin", $B93, $1
    .addr .loword(Anim_Scripts+2731)
    .incbin "assets/anim/scripts.bin", $B96, $1
    .addr .loword(Anim_Scripts+2731)
    .incbin "assets/anim/scripts.bin", $B99, $6
    .addr .loword(Anim_Scripts+1990)
    .incbin "assets/anim/scripts.bin", $BA1, $1
    .addr .loword(Anim_Scripts+2687)
    .incbin "assets/anim/scripts.bin", $BA4, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $BA7, $1
    .addr .loword(Anim_Scripts+1825)
    .incbin "assets/anim/scripts.bin", $BAA, $5
    .addr .loword(Anim_Scripts+2745)
    .incbin "assets/anim/scripts.bin", $BB1, $1
    .addr .loword(Anim_Scripts+2745)
    .incbin "assets/anim/scripts.bin", $BB4, $1
    .addr .loword(Anim_Scripts+2745)
    .incbin "assets/anim/scripts.bin", $BB7, $6
    .addr .loword(Anim_Scripts+2000)
    .incbin "assets/anim/scripts.bin", $BBF, $1
    .addr .loword(Anim_Scripts+2709)
    .incbin "assets/anim/scripts.bin", $BC2, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $BC5, $1
    .addr .loword(Anim_Scripts+1835)
    .incbin "assets/anim/scripts.bin", $BC8, $5
    .addr .loword(Anim_Scripts+2759)
    .incbin "assets/anim/scripts.bin", $BCF, $1
    .addr .loword(Anim_Scripts+2759)
    .incbin "assets/anim/scripts.bin", $BD2, $1
    .addr .loword(Anim_Scripts+2759)
    .incbin "assets/anim/scripts.bin", $BD5, $9
    .addr .loword(Anim_Scripts+3126)
    .incbin "assets/anim/scripts.bin", $BE0, $4
    .addr .loword(Anim_Scripts+3136)
    .incbin "assets/anim/scripts.bin", $BE6, $4
    .addr .loword(Anim_Scripts+3126)
    .incbin "assets/anim/scripts.bin", $BEC, $4
    .addr .loword(Anim_Scripts+3136)
    .incbin "assets/anim/scripts.bin", $BF2, $4
    .addr .loword(Anim_Scripts+3126)
    .incbin "assets/anim/scripts.bin", $BF8, $4
    .addr .loword(Anim_Scripts+3136)
    .incbin "assets/anim/scripts.bin", $BFE, $4
    .addr .loword(Anim_Scripts+3126)
    .incbin "assets/anim/scripts.bin", $C04, $4
    .addr .loword(Anim_Scripts+3136)
    .incbin "assets/anim/scripts.bin", $C0A, $4
    .addr .loword(Anim_Scripts+3126)
    .incbin "assets/anim/scripts.bin", $C10, $4
    .addr .loword(Anim_Scripts+3136)
    .incbin "assets/anim/scripts.bin", $C16, $4
    .addr .loword(Anim_Scripts+3126)
    .incbin "assets/anim/scripts.bin", $C1C, $4
    .addr .loword(Anim_Scripts+3136)
    .incbin "assets/anim/scripts.bin", $C22, $4
    .addr .loword(Anim_Scripts+3126)
    .incbin "assets/anim/scripts.bin", $C28, $4
    .addr .loword(Anim_Scripts+3136)
    .incbin "assets/anim/scripts.bin", $C2E, $4
    .addr .loword(Anim_Scripts+3126)
    .incbin "assets/anim/scripts.bin", $C34, $5B
    .addr .loword(Anim_Scripts+3232)
    .incbin "assets/anim/scripts.bin", $C91, $6
    .addr .loword(Anim_Scripts+1845)
    .incbin "assets/anim/scripts.bin", $C99, $1
    .addr .loword(Anim_Scripts+2049)
    .incbin "assets/anim/scripts.bin", $C9C, $1
    .addr .loword(Anim_Scripts+3143)
    .incbin "assets/anim/scripts.bin", $C9F, $13
    .addr .loword(Anim_Scripts+3267)
    .incbin "assets/anim/scripts.bin", $CB4, $6
    .addr .loword(Anim_Scripts+1859)
    .incbin "assets/anim/scripts.bin", $CBC, $1
    .addr .loword(Anim_Scripts+2069)
    .incbin "assets/anim/scripts.bin", $CBF, $1
    .addr .loword(Anim_Scripts+3165)
    .incbin "assets/anim/scripts.bin", $CC2, $13
    .addr .loword(Anim_Scripts+3302)
    .incbin "assets/anim/scripts.bin", $CD7, $6
    .addr .loword(Anim_Scripts+1873)
    .incbin "assets/anim/scripts.bin", $CDF, $1
    .addr .loword(Anim_Scripts+2089)
    .incbin "assets/anim/scripts.bin", $CE2, $1
    .addr .loword(Anim_Scripts+3187)
    .incbin "assets/anim/scripts.bin", $CE5, $AE
    .addr .loword(Anim_Scripts+2731)
    .incbin "assets/anim/scripts.bin", $D95, $2
    .addr .loword(Anim_Scripts+3143)
    .incbin "assets/anim/scripts.bin", $D99, $1
    .addr .loword(Anim_Scripts+2419)
    .incbin "assets/anim/scripts.bin", $D9C, $1
    .addr .loword(Anim_Scripts+3314)
    .incbin "assets/anim/scripts.bin", $D9F, $3
    .addr .loword(Anim_Scripts+2745)
    .incbin "assets/anim/scripts.bin", $DA4, $2
    .addr .loword(Anim_Scripts+3165)
    .incbin "assets/anim/scripts.bin", $DA8, $1
    .addr .loword(Anim_Scripts+2456)
    .incbin "assets/anim/scripts.bin", $DAB, $1
    .addr .loword(Anim_Scripts+3368)
    .incbin "assets/anim/scripts.bin", $DAE, $3
    .addr .loword(Anim_Scripts+2759)
    .incbin "assets/anim/scripts.bin", $DB3, $2
    .addr .loword(Anim_Scripts+3187)
    .incbin "assets/anim/scripts.bin", $DB7, $1
    .addr .loword(Anim_Scripts+2493)
    .incbin "assets/anim/scripts.bin", $DBA, $1
    .addr .loword(Anim_Scripts+3419)
    .incbin "assets/anim/scripts.bin", $DBD, $2C
    .addr .loword(Anim_Scripts+3564)
    .incbin "assets/anim/scripts.bin", $DEB, $2A
    .addr .loword(Anim_Scripts+3608)
    .incbin "assets/anim/scripts.bin", $E17, $10D
    .addr .loword(Anim_Scripts+3851)
    .incbin "assets/anim/scripts.bin", $F26, $1
    .addr .loword(Anim_Scripts+3770)
    .incbin "assets/anim/scripts.bin", $F29, $2
    .addr .loword(Anim_Scripts+3859)
    .incbin "assets/anim/scripts.bin", $F2D, $1
    .addr .loword(Anim_Scripts+3797)
    .incbin "assets/anim/scripts.bin", $F30, $2
    .addr .loword(Anim_Scripts+3867)
    .incbin "assets/anim/scripts.bin", $F34, $1
    .addr .loword(Anim_Scripts+3824)
    .incbin "assets/anim/scripts.bin", $F37, $20
    .addr .loword(Anim_Scripts+3896)
    .incbin "assets/anim/scripts.bin", $F59, $1
    .addr .loword(Anim_Scripts+3770)
    .incbin "assets/anim/scripts.bin", $F5C, $2
    .addr .loword(Anim_Scripts+3906)
    .incbin "assets/anim/scripts.bin", $F60, $1
    .addr .loword(Anim_Scripts+3797)
    .incbin "assets/anim/scripts.bin", $F63, $2
    .addr .loword(Anim_Scripts+3916)
    .incbin "assets/anim/scripts.bin", $F67, $1
    .addr .loword(Anim_Scripts+3824)
    .incbin "assets/anim/scripts.bin", $F6A, $41
    .addr .loword(Anim_Scripts+3947)
    .incbin "assets/anim/scripts.bin", $FAD, $1
    .addr .loword(Anim_Scripts+3662)
    .incbin "assets/anim/scripts.bin", $FB0, $2
    .addr .loword(Anim_Scripts+3968)
    .incbin "assets/anim/scripts.bin", $FB4, $1
    .addr .loword(Anim_Scripts+3674)
    .incbin "assets/anim/scripts.bin", $FB7, $2
    .addr .loword(Anim_Scripts+3989)
    .incbin "assets/anim/scripts.bin", $FBB, $1
    .addr .loword(Anim_Scripts+3686)
    .incbin "assets/anim/scripts.bin", $FBE, $2
    .addr .loword(Anim_Scripts+3851)
    .incbin "assets/anim/scripts.bin", $FC2, $1
    .addr .loword(Anim_Scripts+3947)
    .incbin "assets/anim/scripts.bin", $FC5, $1
    .addr .loword(Anim_Scripts+3662)
    .incbin "assets/anim/scripts.bin", $FC8, $2
    .addr .loword(Anim_Scripts+3859)
    .incbin "assets/anim/scripts.bin", $FCC, $1
    .addr .loword(Anim_Scripts+3968)
    .incbin "assets/anim/scripts.bin", $FCF, $1
    .addr .loword(Anim_Scripts+3674)
    .incbin "assets/anim/scripts.bin", $FD2, $2
    .addr .loword(Anim_Scripts+3867)
    .incbin "assets/anim/scripts.bin", $FD6, $1
    .addr .loword(Anim_Scripts+3989)
    .incbin "assets/anim/scripts.bin", $FD9, $1
    .addr .loword(Anim_Scripts+3686)
    .incbin "assets/anim/scripts.bin", $FDC, $2
    .addr .loword(Anim_Scripts+3896)
    .incbin "assets/anim/scripts.bin", $FE0, $1
    .addr .loword(Anim_Scripts+3947)
    .incbin "assets/anim/scripts.bin", $FE3, $1
    .addr .loword(Anim_Scripts+3662)
    .incbin "assets/anim/scripts.bin", $FE6, $2
    .addr .loword(Anim_Scripts+3906)
    .incbin "assets/anim/scripts.bin", $FEA, $1
    .addr .loword(Anim_Scripts+3968)
    .incbin "assets/anim/scripts.bin", $FED, $1
    .addr .loword(Anim_Scripts+3674)
    .incbin "assets/anim/scripts.bin", $FF0, $2
    .addr .loword(Anim_Scripts+3916)
    .incbin "assets/anim/scripts.bin", $FF4, $1
    .addr .loword(Anim_Scripts+3989)
    .incbin "assets/anim/scripts.bin", $FF7, $1
    .addr .loword(Anim_Scripts+3686)
    .incbin "assets/anim/scripts.bin", $FFA, $2
    .addr .loword(Anim_Scripts+3662)
    .incbin "assets/anim/scripts.bin", $FFE, $1
    .addr .loword(Anim_Scripts+3734)
    .incbin "assets/anim/scripts.bin", $1001, $1
    .addr .loword(Anim_Scripts+3770)
    .incbin "assets/anim/scripts.bin", $1004, $2
    .addr .loword(Anim_Scripts+3674)
    .incbin "assets/anim/scripts.bin", $1008, $1
    .addr .loword(Anim_Scripts+3746)
    .incbin "assets/anim/scripts.bin", $100B, $1
    .addr .loword(Anim_Scripts+3797)
    .incbin "assets/anim/scripts.bin", $100E, $2
    .addr .loword(Anim_Scripts+3686)
    .incbin "assets/anim/scripts.bin", $1012, $1
    .addr .loword(Anim_Scripts+3758)
    .incbin "assets/anim/scripts.bin", $1015, $1
    .addr .loword(Anim_Scripts+3824)
    .incbin "assets/anim/scripts.bin", $1018, $2
    .addr .loword(Anim_Scripts+3851)
    .incbin "assets/anim/scripts.bin", $101C, $1
    .addr .loword(Anim_Scripts+3662)
    .incbin "assets/anim/scripts.bin", $101F, $1
    .addr .loword(Anim_Scripts+3734)
    .incbin "assets/anim/scripts.bin", $1022, $1
    .addr .loword(Anim_Scripts+3770)
    .incbin "assets/anim/scripts.bin", $1025, $2
    .addr .loword(Anim_Scripts+3859)
    .incbin "assets/anim/scripts.bin", $1029, $1
    .addr .loword(Anim_Scripts+3674)
    .incbin "assets/anim/scripts.bin", $102C, $1
    .addr .loword(Anim_Scripts+3746)
    .incbin "assets/anim/scripts.bin", $102F, $1
    .addr .loword(Anim_Scripts+3797)
    .incbin "assets/anim/scripts.bin", $1032, $2
    .addr .loword(Anim_Scripts+3867)
    .incbin "assets/anim/scripts.bin", $1036, $1
    .addr .loword(Anim_Scripts+3686)
    .incbin "assets/anim/scripts.bin", $1039, $1
    .addr .loword(Anim_Scripts+3758)
    .incbin "assets/anim/scripts.bin", $103C, $1
    .addr .loword(Anim_Scripts+3824)
    .incbin "assets/anim/scripts.bin", $103F, $2
    .addr .loword(Anim_Scripts+3896)
    .incbin "assets/anim/scripts.bin", $1043, $1
    .addr .loword(Anim_Scripts+3662)
    .incbin "assets/anim/scripts.bin", $1046, $1
    .addr .loword(Anim_Scripts+3734)
    .incbin "assets/anim/scripts.bin", $1049, $1
    .addr .loword(Anim_Scripts+3770)
    .incbin "assets/anim/scripts.bin", $104C, $2
    .addr .loword(Anim_Scripts+3906)
    .incbin "assets/anim/scripts.bin", $1050, $1
    .addr .loword(Anim_Scripts+3674)
    .incbin "assets/anim/scripts.bin", $1053, $1
    .addr .loword(Anim_Scripts+3746)
    .incbin "assets/anim/scripts.bin", $1056, $1
    .addr .loword(Anim_Scripts+3797)
    .incbin "assets/anim/scripts.bin", $1059, $2
    .addr .loword(Anim_Scripts+3916)
    .incbin "assets/anim/scripts.bin", $105D, $1
    .addr .loword(Anim_Scripts+3686)
    .incbin "assets/anim/scripts.bin", $1060, $1
    .addr .loword(Anim_Scripts+3758)
    .incbin "assets/anim/scripts.bin", $1063, $1
    .addr .loword(Anim_Scripts+3824)
    .incbin "assets/anim/scripts.bin", $1066, $62
    .addr .loword(Anim_Scripts+4199)
    .incbin "assets/anim/scripts.bin", $10CA, $1
    .addr .loword(Anim_Scripts+4199)
    .incbin "assets/anim/scripts.bin", $10CD, $2
    .addr .loword(Anim_Scripts+4231)
    .incbin "assets/anim/scripts.bin", $10D1, $1
    .addr .loword(Anim_Scripts+4231)
    .incbin "assets/anim/scripts.bin", $10D4, $2
    .addr .loword(Anim_Scripts+4263)
    .incbin "assets/anim/scripts.bin", $10D8, $1
    .addr .loword(Anim_Scripts+4263)
    .incbin "assets/anim/scripts.bin", $10DB, $2
    .addr .loword(Anim_Scripts+3851)
    .incbin "assets/anim/scripts.bin", $10DF, $1
    .addr .loword(Anim_Scripts+4199)
    .incbin "assets/anim/scripts.bin", $10E2, $1
    .addr .loword(Anim_Scripts+4199)
    .incbin "assets/anim/scripts.bin", $10E5, $2
    .addr .loword(Anim_Scripts+3859)
    .incbin "assets/anim/scripts.bin", $10E9, $1
    .addr .loword(Anim_Scripts+4231)
    .incbin "assets/anim/scripts.bin", $10EC, $1
    .addr .loword(Anim_Scripts+4231)
    .incbin "assets/anim/scripts.bin", $10EF, $2
    .addr .loword(Anim_Scripts+3867)
    .incbin "assets/anim/scripts.bin", $10F3, $1
    .addr .loword(Anim_Scripts+4263)
    .incbin "assets/anim/scripts.bin", $10F6, $1
    .addr .loword(Anim_Scripts+4263)
    .incbin "assets/anim/scripts.bin", $10F9, $2
    .addr .loword(Anim_Scripts+3896)
    .incbin "assets/anim/scripts.bin", $10FD, $1
    .addr .loword(Anim_Scripts+4199)
    .incbin "assets/anim/scripts.bin", $1100, $1
    .addr .loword(Anim_Scripts+4199)
    .incbin "assets/anim/scripts.bin", $1103, $2
    .addr .loword(Anim_Scripts+3906)
    .incbin "assets/anim/scripts.bin", $1107, $1
    .addr .loword(Anim_Scripts+4231)
    .incbin "assets/anim/scripts.bin", $110A, $1
    .addr .loword(Anim_Scripts+4231)
    .incbin "assets/anim/scripts.bin", $110D, $2
    .addr .loword(Anim_Scripts+3916)
    .incbin "assets/anim/scripts.bin", $1111, $1
    .addr .loword(Anim_Scripts+4263)
    .incbin "assets/anim/scripts.bin", $1114, $1
    .addr .loword(Anim_Scripts+4263)
    .incbin "assets/anim/scripts.bin", $1117, $8
    .addr .loword(Anim_Scripts+4392)
    .incbin "assets/anim/scripts.bin", $1121, $1
    .addr .loword(Anim_Scripts+4392)
    .incbin "assets/anim/scripts.bin", $1124, $1
    .addr .loword(Anim_Scripts+4392)
    .incbin "assets/anim/scripts.bin", $1127, $16
    .addr .loword(Anim_Scripts+4422)
    .incbin "assets/anim/scripts.bin", $113F, $1
    .addr .loword(Anim_Scripts+4422)
    .incbin "assets/anim/scripts.bin", $1142, $1
    .addr .loword(Anim_Scripts+4422)
    .incbin "assets/anim/scripts.bin", $1145, $16
    .addr .loword(Anim_Scripts+4452)
    .incbin "assets/anim/scripts.bin", $115D, $1
    .addr .loword(Anim_Scripts+4452)
    .incbin "assets/anim/scripts.bin", $1160, $1
    .addr .loword(Anim_Scripts+4452)
    .incbin "assets/anim/scripts.bin", $1163, $10
    .addr .loword(Anim_Scripts+3851)
    .incbin "assets/anim/scripts.bin", $1175, $1
    .addr .loword(Anim_Scripts+4376)
    .incbin "assets/anim/scripts.bin", $1178, $2
    .addr .loword(Anim_Scripts+3859)
    .incbin "assets/anim/scripts.bin", $117C, $1
    .addr .loword(Anim_Scripts+4406)
    .incbin "assets/anim/scripts.bin", $117F, $2
    .addr .loword(Anim_Scripts+3867)
    .incbin "assets/anim/scripts.bin", $1183, $1
    .addr .loword(Anim_Scripts+4436)
    .incbin "assets/anim/scripts.bin", $1186, $2
    .addr .loword(Anim_Scripts+3896)
    .incbin "assets/anim/scripts.bin", $118A, $1
    .addr .loword(Anim_Scripts+4376)
    .incbin "assets/anim/scripts.bin", $118D, $2
    .addr .loword(Anim_Scripts+3906)
    .incbin "assets/anim/scripts.bin", $1191, $1
    .addr .loword(Anim_Scripts+4406)
    .incbin "assets/anim/scripts.bin", $1194, $2
    .addr .loword(Anim_Scripts+3916)
    .incbin "assets/anim/scripts.bin", $1198, $1
    .addr .loword(Anim_Scripts+4436)
    .incbin "assets/anim/scripts.bin", $119B, $5
    .addr .loword(Anim_Scripts+4600)
    .incbin "assets/anim/scripts.bin", $11A2, $4
    .addr .loword(Anim_Scripts+4610)
    .incbin "assets/anim/scripts.bin", $11A8, $4
    .addr .loword(Anim_Scripts+4600)
    .incbin "assets/anim/scripts.bin", $11AE, $4
    .addr .loword(Anim_Scripts+4610)
    .incbin "assets/anim/scripts.bin", $11B4, $4
    .addr .loword(Anim_Scripts+4600)
    .incbin "assets/anim/scripts.bin", $11BA, $4
    .addr .loword(Anim_Scripts+4610)
    .incbin "assets/anim/scripts.bin", $11C0, $4
    .addr .loword(Anim_Scripts+4600)
    .incbin "assets/anim/scripts.bin", $11C6, $4
    .addr .loword(Anim_Scripts+4610)
    .incbin "assets/anim/scripts.bin", $11CC, $4
    .addr .loword(Anim_Scripts+4600)
    .incbin "assets/anim/scripts.bin", $11D2, $4
    .addr .loword(Anim_Scripts+4610)
    .incbin "assets/anim/scripts.bin", $11D8, $4
    .addr .loword(Anim_Scripts+4600)
    .incbin "assets/anim/scripts.bin", $11DE, $4
    .addr .loword(Anim_Scripts+4610)
    .incbin "assets/anim/scripts.bin", $11E4, $4
    .addr .loword(Anim_Scripts+4600)
    .incbin "assets/anim/scripts.bin", $11EA, $4
    .addr .loword(Anim_Scripts+4610)
    .incbin "assets/anim/scripts.bin", $11F0, $4
    .addr .loword(Anim_Scripts+4600)
    .incbin "assets/anim/scripts.bin", $11F6, $19
    .addr .loword(Anim_Scripts+4392)
    .incbin "assets/anim/scripts.bin", $1211, $2
    .addr .loword(Anim_Scripts+3662)
    .incbin "assets/anim/scripts.bin", $1215, $1
    .addr .loword(Anim_Scripts+3734)
    .incbin "assets/anim/scripts.bin", $1218, $1
    .addr .loword(Anim_Scripts+3698)
    .incbin "assets/anim/scripts.bin", $121B, $7
    .addr .loword(Anim_Scripts+4422)
    .incbin "assets/anim/scripts.bin", $1224, $2
    .addr .loword(Anim_Scripts+3674)
    .incbin "assets/anim/scripts.bin", $1228, $1
    .addr .loword(Anim_Scripts+3746)
    .incbin "assets/anim/scripts.bin", $122B, $1
    .addr .loword(Anim_Scripts+3710)
    .incbin "assets/anim/scripts.bin", $122E, $7
    .addr .loword(Anim_Scripts+4452)
    .incbin "assets/anim/scripts.bin", $1237, $2
    .addr .loword(Anim_Scripts+3686)
    .incbin "assets/anim/scripts.bin", $123B, $1
    .addr .loword(Anim_Scripts+3758)
    .incbin "assets/anim/scripts.bin", $123E, $1
    .addr .loword(Anim_Scripts+3722)
    .incbin "assets/anim/scripts.bin", $1241, $3
    .addr .loword(Anim_Scripts+4689)
    .incbin "assets/anim/scripts.bin", $1246, $2
    .addr .loword(Anim_Scripts+4392)
    .incbin "assets/anim/scripts.bin", $124A, $1
    .addr .loword(Anim_Scripts+4392)
    .incbin "assets/anim/scripts.bin", $124D, $1
    .addr .loword(Anim_Scripts+4392)
    .incbin "assets/anim/scripts.bin", $1250, $12
    .addr .loword(Anim_Scripts+4719)
    .incbin "assets/anim/scripts.bin", $1264, $2
    .addr .loword(Anim_Scripts+4422)
    .incbin "assets/anim/scripts.bin", $1268, $1
    .addr .loword(Anim_Scripts+4422)
    .incbin "assets/anim/scripts.bin", $126B, $1
    .addr .loword(Anim_Scripts+4422)
    .incbin "assets/anim/scripts.bin", $126E, $12
    .addr .loword(Anim_Scripts+4749)
    .incbin "assets/anim/scripts.bin", $1282, $2
    .addr .loword(Anim_Scripts+4452)
    .incbin "assets/anim/scripts.bin", $1286, $1
    .addr .loword(Anim_Scripts+4452)
    .incbin "assets/anim/scripts.bin", $1289, $1
    .addr .loword(Anim_Scripts+4452)
    .incbin "assets/anim/scripts.bin", $128C, $E3
    .addr .loword(Anim_Scripts+4950)
    .incbin "assets/anim/scripts.bin", $1371, $1
    .addr .loword(Anim_Scripts+4872)
    .incbin "assets/anim/scripts.bin", $1374, $2
    .addr .loword(Anim_Scripts+4958)
    .incbin "assets/anim/scripts.bin", $1378, $1
    .addr .loword(Anim_Scripts+4898)
    .incbin "assets/anim/scripts.bin", $137B, $2
    .addr .loword(Anim_Scripts+4966)
    .incbin "assets/anim/scripts.bin", $137F, $1
    .addr .loword(Anim_Scripts+4924)
    .incbin "assets/anim/scripts.bin", $1382, $20
    .addr .loword(Anim_Scripts+4995)
    .incbin "assets/anim/scripts.bin", $13A4, $1
    .addr .loword(Anim_Scripts+4872)
    .incbin "assets/anim/scripts.bin", $13A7, $2
    .addr .loword(Anim_Scripts+5005)
    .incbin "assets/anim/scripts.bin", $13AB, $1
    .addr .loword(Anim_Scripts+4898)
    .incbin "assets/anim/scripts.bin", $13AE, $2
    .addr .loword(Anim_Scripts+5015)
    .incbin "assets/anim/scripts.bin", $13B2, $1
    .addr .loword(Anim_Scripts+4924)
    .incbin "assets/anim/scripts.bin", $13B5, $2
    .addr .loword(Anim_Scripts+4764)
    .incbin "assets/anim/scripts.bin", $13B9, $1
    .addr .loword(Anim_Scripts+4830)
    .incbin "assets/anim/scripts.bin", $13BC, $2
    .addr .loword(Anim_Scripts+4778)
    .incbin "assets/anim/scripts.bin", $13C0, $1
    .addr .loword(Anim_Scripts+4844)
    .incbin "assets/anim/scripts.bin", $13C3, $2
    .addr .loword(Anim_Scripts+4792)
    .incbin "assets/anim/scripts.bin", $13C7, $1
    .addr .loword(Anim_Scripts+4858)
    .incbin "assets/anim/scripts.bin", $13CA, $2
    .addr .loword(Anim_Scripts+4950)
    .incbin "assets/anim/scripts.bin", $13CE, $1
    .addr .loword(Anim_Scripts+4764)
    .incbin "assets/anim/scripts.bin", $13D1, $1
    .addr .loword(Anim_Scripts+4830)
    .incbin "assets/anim/scripts.bin", $13D4, $2
    .addr .loword(Anim_Scripts+4958)
    .incbin "assets/anim/scripts.bin", $13D8, $1
    .addr .loword(Anim_Scripts+4778)
    .incbin "assets/anim/scripts.bin", $13DB, $1
    .addr .loword(Anim_Scripts+4844)
    .incbin "assets/anim/scripts.bin", $13DE, $2
    .addr .loword(Anim_Scripts+4966)
    .incbin "assets/anim/scripts.bin", $13E2, $1
    .addr .loword(Anim_Scripts+4792)
    .incbin "assets/anim/scripts.bin", $13E5, $1
    .addr .loword(Anim_Scripts+4858)
    .incbin "assets/anim/scripts.bin", $13E8, $2
    .addr .loword(Anim_Scripts+4995)
    .incbin "assets/anim/scripts.bin", $13EC, $1
    .addr .loword(Anim_Scripts+4764)
    .incbin "assets/anim/scripts.bin", $13EF, $1
    .addr .loword(Anim_Scripts+4830)
    .incbin "assets/anim/scripts.bin", $13F2, $2
    .addr .loword(Anim_Scripts+5005)
    .incbin "assets/anim/scripts.bin", $13F6, $1
    .addr .loword(Anim_Scripts+4778)
    .incbin "assets/anim/scripts.bin", $13F9, $1
    .addr .loword(Anim_Scripts+4844)
    .incbin "assets/anim/scripts.bin", $13FC, $2
    .addr .loword(Anim_Scripts+5015)
    .incbin "assets/anim/scripts.bin", $1400, $1
    .addr .loword(Anim_Scripts+4792)
    .incbin "assets/anim/scripts.bin", $1403, $1
    .addr .loword(Anim_Scripts+4858)
    .incbin "assets/anim/scripts.bin", $1406, $53
    .addr .loword(Anim_Scripts+4764)
    .incbin "assets/anim/scripts.bin", $145B, $1
    .addr .loword(Anim_Scripts+4830)
    .incbin "assets/anim/scripts.bin", $145E, $1
    .addr .loword(Anim_Scripts+5127)
    .incbin "assets/anim/scripts.bin", $1461, $2
    .addr .loword(Anim_Scripts+4778)
    .incbin "assets/anim/scripts.bin", $1465, $1
    .addr .loword(Anim_Scripts+4844)
    .incbin "assets/anim/scripts.bin", $1468, $1
    .addr .loword(Anim_Scripts+5154)
    .incbin "assets/anim/scripts.bin", $146B, $2
    .addr .loword(Anim_Scripts+4792)
    .incbin "assets/anim/scripts.bin", $146F, $1
    .addr .loword(Anim_Scripts+4858)
    .incbin "assets/anim/scripts.bin", $1472, $1
    .addr .loword(Anim_Scripts+5181)
    .incbin "assets/anim/scripts.bin", $1475, $2
    .addr .loword(Anim_Scripts+4950)
    .incbin "assets/anim/scripts.bin", $1479, $1
    .addr .loword(Anim_Scripts+4764)
    .incbin "assets/anim/scripts.bin", $147C, $1
    .addr .loword(Anim_Scripts+4830)
    .incbin "assets/anim/scripts.bin", $147F, $1
    .addr .loword(Anim_Scripts+5127)
    .incbin "assets/anim/scripts.bin", $1482, $2
    .addr .loword(Anim_Scripts+4958)
    .incbin "assets/anim/scripts.bin", $1486, $1
    .addr .loword(Anim_Scripts+4778)
    .incbin "assets/anim/scripts.bin", $1489, $1
    .addr .loword(Anim_Scripts+4844)
    .incbin "assets/anim/scripts.bin", $148C, $1
    .addr .loword(Anim_Scripts+5154)
    .incbin "assets/anim/scripts.bin", $148F, $2
    .addr .loword(Anim_Scripts+4966)
    .incbin "assets/anim/scripts.bin", $1493, $1
    .addr .loword(Anim_Scripts+4792)
    .incbin "assets/anim/scripts.bin", $1496, $1
    .addr .loword(Anim_Scripts+4858)
    .incbin "assets/anim/scripts.bin", $1499, $1
    .addr .loword(Anim_Scripts+5181)
    .incbin "assets/anim/scripts.bin", $149C, $2
    .addr .loword(Anim_Scripts+4995)
    .incbin "assets/anim/scripts.bin", $14A0, $1
    .addr .loword(Anim_Scripts+4764)
    .incbin "assets/anim/scripts.bin", $14A3, $1
    .addr .loword(Anim_Scripts+4830)
    .incbin "assets/anim/scripts.bin", $14A6, $1
    .addr .loword(Anim_Scripts+5127)
    .incbin "assets/anim/scripts.bin", $14A9, $2
    .addr .loword(Anim_Scripts+5005)
    .incbin "assets/anim/scripts.bin", $14AD, $1
    .addr .loword(Anim_Scripts+4778)
    .incbin "assets/anim/scripts.bin", $14B0, $1
    .addr .loword(Anim_Scripts+4844)
    .incbin "assets/anim/scripts.bin", $14B3, $1
    .addr .loword(Anim_Scripts+5154)
    .incbin "assets/anim/scripts.bin", $14B6, $2
    .addr .loword(Anim_Scripts+5015)
    .incbin "assets/anim/scripts.bin", $14BA, $1
    .addr .loword(Anim_Scripts+4792)
    .incbin "assets/anim/scripts.bin", $14BD, $1
    .addr .loword(Anim_Scripts+4858)
    .incbin "assets/anim/scripts.bin", $14C0, $1
    .addr .loword(Anim_Scripts+5181)
    .incbin "assets/anim/scripts.bin", $14C3, $2
    .addr .loword(Anim_Scripts+4764)
    .incbin "assets/anim/scripts.bin", $14C7, $4
    .addr .loword(Anim_Scripts+5653)
    .incbin "assets/anim/scripts.bin", $14CD, $7
    .addr .loword(Anim_Scripts+4806)
    .incbin "assets/anim/scripts.bin", $14D6, $3
    .addr .loword(Anim_Scripts+4778)
    .incbin "assets/anim/scripts.bin", $14DB, $4
    .addr .loword(Anim_Scripts+5670)
    .incbin "assets/anim/scripts.bin", $14E1, $7
    .addr .loword(Anim_Scripts+4814)
    .incbin "assets/anim/scripts.bin", $14EA, $3
    .addr .loword(Anim_Scripts+4792)
    .incbin "assets/anim/scripts.bin", $14EF, $4
    .addr .loword(Anim_Scripts+5687)
    .incbin "assets/anim/scripts.bin", $14F5, $7
    .addr .loword(Anim_Scripts+4822)
    .incbin "assets/anim/scripts.bin", $14FE, $3
    .addr .loword(Anim_Scripts+4950)
    .incbin "assets/anim/scripts.bin", $1503, $1
    .addr .loword(Anim_Scripts+5316)
    .incbin "assets/anim/scripts.bin", $1506, $2
    .addr .loword(Anim_Scripts+4958)
    .incbin "assets/anim/scripts.bin", $150A, $1
    .addr .loword(Anim_Scripts+5336)
    .incbin "assets/anim/scripts.bin", $150D, $2
    .addr .loword(Anim_Scripts+4966)
    .incbin "assets/anim/scripts.bin", $1511, $1
    .addr .loword(Anim_Scripts+5356)
    .incbin "assets/anim/scripts.bin", $1514, $2
    .addr .loword(Anim_Scripts+4995)
    .incbin "assets/anim/scripts.bin", $1518, $1
    .addr .loword(Anim_Scripts+5316)
    .incbin "assets/anim/scripts.bin", $151B, $2
    .addr .loword(Anim_Scripts+5005)
    .incbin "assets/anim/scripts.bin", $151F, $1
    .addr .loword(Anim_Scripts+5336)
    .incbin "assets/anim/scripts.bin", $1522, $2
    .addr .loword(Anim_Scripts+5015)
    .incbin "assets/anim/scripts.bin", $1526, $1
    .addr .loword(Anim_Scripts+5356)
    .incbin "assets/anim/scripts.bin", $1529, $2
    .addr .loword(Anim_Scripts+5428)
    .incbin "assets/anim/scripts.bin", $152D, $1
    .addr .loword(Anim_Scripts+5428)
    .incbin "assets/anim/scripts.bin", $1530, $1
    .addr .loword(Anim_Scripts+5428)
    .incbin "assets/anim/scripts.bin", $1533, $13
    .addr .loword(Anim_Scripts+5455)
    .incbin "assets/anim/scripts.bin", $1548, $1
    .addr .loword(Anim_Scripts+5455)
    .incbin "assets/anim/scripts.bin", $154B, $1
    .addr .loword(Anim_Scripts+5455)
    .incbin "assets/anim/scripts.bin", $154E, $13
    .addr .loword(Anim_Scripts+5482)
    .incbin "assets/anim/scripts.bin", $1563, $1
    .addr .loword(Anim_Scripts+5482)
    .incbin "assets/anim/scripts.bin", $1566, $1
    .addr .loword(Anim_Scripts+5482)
    .incbin "assets/anim/scripts.bin", $1569, $13
    .addr .loword(Anim_Scripts+4950)
    .incbin "assets/anim/scripts.bin", $157E, $1
    .addr .loword(Anim_Scripts+5418)
    .incbin "assets/anim/scripts.bin", $1581, $2
    .addr .loword(Anim_Scripts+4958)
    .incbin "assets/anim/scripts.bin", $1585, $1
    .addr .loword(Anim_Scripts+5445)
    .incbin "assets/anim/scripts.bin", $1588, $2
    .addr .loword(Anim_Scripts+4966)
    .incbin "assets/anim/scripts.bin", $158C, $1
    .addr .loword(Anim_Scripts+5472)
    .incbin "assets/anim/scripts.bin", $158F, $2
    .addr .loword(Anim_Scripts+4995)
    .incbin "assets/anim/scripts.bin", $1593, $1
    .addr .loword(Anim_Scripts+5418)
    .incbin "assets/anim/scripts.bin", $1596, $2
    .addr .loword(Anim_Scripts+5005)
    .incbin "assets/anim/scripts.bin", $159A, $1
    .addr .loword(Anim_Scripts+5445)
    .incbin "assets/anim/scripts.bin", $159D, $2
    .addr .loword(Anim_Scripts+5015)
    .incbin "assets/anim/scripts.bin", $15A1, $1
    .addr .loword(Anim_Scripts+5472)
    .incbin "assets/anim/scripts.bin", $15A4, $5
    .addr .loword(Anim_Scripts+5633)
    .incbin "assets/anim/scripts.bin", $15AB, $4
    .addr .loword(Anim_Scripts+5643)
    .incbin "assets/anim/scripts.bin", $15B1, $4
    .addr .loword(Anim_Scripts+5633)
    .incbin "assets/anim/scripts.bin", $15B7, $4
    .addr .loword(Anim_Scripts+5643)
    .incbin "assets/anim/scripts.bin", $15BD, $4
    .addr .loword(Anim_Scripts+5633)
    .incbin "assets/anim/scripts.bin", $15C3, $4
    .addr .loword(Anim_Scripts+5643)
    .incbin "assets/anim/scripts.bin", $15C9, $4
    .addr .loword(Anim_Scripts+5633)
    .incbin "assets/anim/scripts.bin", $15CF, $4
    .addr .loword(Anim_Scripts+5643)
    .incbin "assets/anim/scripts.bin", $15D5, $4
    .addr .loword(Anim_Scripts+5633)
    .incbin "assets/anim/scripts.bin", $15DB, $4
    .addr .loword(Anim_Scripts+5643)
    .incbin "assets/anim/scripts.bin", $15E1, $4
    .addr .loword(Anim_Scripts+5633)
    .incbin "assets/anim/scripts.bin", $15E7, $4
    .addr .loword(Anim_Scripts+5643)
    .incbin "assets/anim/scripts.bin", $15ED, $4
    .addr .loword(Anim_Scripts+5633)
    .incbin "assets/anim/scripts.bin", $15F3, $4
    .addr .loword(Anim_Scripts+5643)
    .incbin "assets/anim/scripts.bin", $15F9, $4
    .addr .loword(Anim_Scripts+5633)
    .incbin "assets/anim/scripts.bin", $15FF, $4F
    .addr .loword(Anim_Scripts+5653)
    .incbin "assets/anim/scripts.bin", $1650, $6
    .addr .loword(Anim_Scripts+4764)
    .incbin "assets/anim/scripts.bin", $1658, $1
    .addr .loword(Anim_Scripts+4830)
    .incbin "assets/anim/scripts.bin", $165B, $1
    .addr .loword(Anim_Scripts+5127)
    .incbin "assets/anim/scripts.bin", $165E, $7
    .addr .loword(Anim_Scripts+5670)
    .incbin "assets/anim/scripts.bin", $1667, $6
    .addr .loword(Anim_Scripts+4778)
    .incbin "assets/anim/scripts.bin", $166F, $1
    .addr .loword(Anim_Scripts+4844)
    .incbin "assets/anim/scripts.bin", $1672, $1
    .addr .loword(Anim_Scripts+5154)
    .incbin "assets/anim/scripts.bin", $1675, $7
    .addr .loword(Anim_Scripts+5687)
    .incbin "assets/anim/scripts.bin", $167E, $6
    .addr .loword(Anim_Scripts+4792)
    .incbin "assets/anim/scripts.bin", $1686, $1
    .addr .loword(Anim_Scripts+4858)
    .incbin "assets/anim/scripts.bin", $1689, $1
    .addr .loword(Anim_Scripts+5181)
    .incbin "assets/anim/scripts.bin", $168C, $3
    .addr .loword(Anim_Scripts+5633)
    .incbin "assets/anim/scripts.bin", $1691, $1
    .addr .loword(Anim_Scripts+5643)
    .incbin "assets/anim/scripts.bin", $1694, $2
    .addr .loword(Anim_Scripts+5316)
    .incbin "assets/anim/scripts.bin", $1698, $3
    .addr .loword(Anim_Scripts+5633)
    .incbin "assets/anim/scripts.bin", $169D, $1
    .addr .loword(Anim_Scripts+5643)
    .incbin "assets/anim/scripts.bin", $16A0, $2
    .addr .loword(Anim_Scripts+5336)
    .incbin "assets/anim/scripts.bin", $16A4, $3
    .addr .loword(Anim_Scripts+5633)
    .incbin "assets/anim/scripts.bin", $16A9, $1
    .addr .loword(Anim_Scripts+5643)
    .incbin "assets/anim/scripts.bin", $16AC, $2
    .addr .loword(Anim_Scripts+5356)
    .incbin "assets/anim/scripts.bin", $16B0, $A1
    .addr .loword(Anim_Scripts+5911)
    .incbin "assets/anim/scripts.bin", $1753, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $1756, $2
    .addr .loword(Anim_Scripts+5930)
    .incbin "assets/anim/scripts.bin", $175A, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $175D, $2
    .addr .loword(Anim_Scripts+5949)
    .incbin "assets/anim/scripts.bin", $1761, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $1764, $1A
    .addr .loword(Anim_Scripts+5989)
    .incbin "assets/anim/scripts.bin", $1780, $1
    .addr .loword(Anim_Scripts+5911)
    .incbin "assets/anim/scripts.bin", $1783, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $1786, $2
    .addr .loword(Anim_Scripts+5997)
    .incbin "assets/anim/scripts.bin", $178A, $1
    .addr .loword(Anim_Scripts+5930)
    .incbin "assets/anim/scripts.bin", $178D, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $1790, $2
    .addr .loword(Anim_Scripts+6005)
    .incbin "assets/anim/scripts.bin", $1794, $1
    .addr .loword(Anim_Scripts+5949)
    .incbin "assets/anim/scripts.bin", $1797, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $179A, $20
    .addr .loword(Anim_Scripts+6043)
    .incbin "assets/anim/scripts.bin", $17BC, $1
    .addr .loword(Anim_Scripts+5911)
    .incbin "assets/anim/scripts.bin", $17BF, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $17C2, $2
    .addr .loword(Anim_Scripts+6053)
    .incbin "assets/anim/scripts.bin", $17C6, $1
    .addr .loword(Anim_Scripts+5930)
    .incbin "assets/anim/scripts.bin", $17C9, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $17CC, $2
    .addr .loword(Anim_Scripts+6063)
    .incbin "assets/anim/scripts.bin", $17D0, $1
    .addr .loword(Anim_Scripts+5949)
    .incbin "assets/anim/scripts.bin", $17D3, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $17D6, $3B
    .addr .loword(Anim_Scripts+6103)
    .incbin "assets/anim/scripts.bin", $1813, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $1816, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $1819, $2
    .addr .loword(Anim_Scripts+6122)
    .incbin "assets/anim/scripts.bin", $181D, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $1820, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $1823, $2
    .addr .loword(Anim_Scripts+6141)
    .incbin "assets/anim/scripts.bin", $1827, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $182A, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $182D, $2
    .addr .loword(Anim_Scripts+6103)
    .incbin "assets/anim/scripts.bin", $1831, $1
    .addr .loword(Anim_Scripts+5989)
    .incbin "assets/anim/scripts.bin", $1834, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $1837, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $183A, $2
    .addr .loword(Anim_Scripts+6122)
    .incbin "assets/anim/scripts.bin", $183E, $1
    .addr .loword(Anim_Scripts+5997)
    .incbin "assets/anim/scripts.bin", $1841, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $1844, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $1847, $2
    .addr .loword(Anim_Scripts+6141)
    .incbin "assets/anim/scripts.bin", $184B, $1
    .addr .loword(Anim_Scripts+6005)
    .incbin "assets/anim/scripts.bin", $184E, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $1851, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $1854, $2
    .addr .loword(Anim_Scripts+6103)
    .incbin "assets/anim/scripts.bin", $1858, $1
    .addr .loword(Anim_Scripts+6043)
    .incbin "assets/anim/scripts.bin", $185B, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $185E, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $1861, $2
    .addr .loword(Anim_Scripts+6122)
    .incbin "assets/anim/scripts.bin", $1865, $1
    .addr .loword(Anim_Scripts+6053)
    .incbin "assets/anim/scripts.bin", $1868, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $186B, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $186E, $2
    .addr .loword(Anim_Scripts+6141)
    .incbin "assets/anim/scripts.bin", $1872, $1
    .addr .loword(Anim_Scripts+6063)
    .incbin "assets/anim/scripts.bin", $1875, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $1878, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $187B, $4D
    .addr .loword(Anim_Scripts+5911)
    .incbin "assets/anim/scripts.bin", $18CA, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $18CD, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $18D0, $1
    .addr .loword(Anim_Scripts+6268)
    .incbin "assets/anim/scripts.bin", $18D3, $2
    .addr .loword(Anim_Scripts+5930)
    .incbin "assets/anim/scripts.bin", $18D7, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $18DA, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $18DD, $1
    .addr .loword(Anim_Scripts+6293)
    .incbin "assets/anim/scripts.bin", $18E0, $2
    .addr .loword(Anim_Scripts+5949)
    .incbin "assets/anim/scripts.bin", $18E4, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $18E7, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $18EA, $1
    .addr .loword(Anim_Scripts+6318)
    .incbin "assets/anim/scripts.bin", $18ED, $2
    .addr .loword(Anim_Scripts+5911)
    .incbin "assets/anim/scripts.bin", $18F1, $1
    .addr .loword(Anim_Scripts+5989)
    .incbin "assets/anim/scripts.bin", $18F4, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $18F7, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $18FA, $1
    .addr .loword(Anim_Scripts+6268)
    .incbin "assets/anim/scripts.bin", $18FD, $2
    .addr .loword(Anim_Scripts+5930)
    .incbin "assets/anim/scripts.bin", $1901, $1
    .addr .loword(Anim_Scripts+5997)
    .incbin "assets/anim/scripts.bin", $1904, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $1907, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $190A, $1
    .addr .loword(Anim_Scripts+6293)
    .incbin "assets/anim/scripts.bin", $190D, $2
    .addr .loword(Anim_Scripts+5949)
    .incbin "assets/anim/scripts.bin", $1911, $1
    .addr .loword(Anim_Scripts+6005)
    .incbin "assets/anim/scripts.bin", $1914, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $1917, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $191A, $1
    .addr .loword(Anim_Scripts+6318)
    .incbin "assets/anim/scripts.bin", $191D, $2
    .addr .loword(Anim_Scripts+5911)
    .incbin "assets/anim/scripts.bin", $1921, $1
    .addr .loword(Anim_Scripts+6043)
    .incbin "assets/anim/scripts.bin", $1924, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $1927, $1
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $192A, $1
    .addr .loword(Anim_Scripts+6268)
    .incbin "assets/anim/scripts.bin", $192D, $2
    .addr .loword(Anim_Scripts+5930)
    .incbin "assets/anim/scripts.bin", $1931, $1
    .addr .loword(Anim_Scripts+6053)
    .incbin "assets/anim/scripts.bin", $1934, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $1937, $1
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $193A, $1
    .addr .loword(Anim_Scripts+6293)
    .incbin "assets/anim/scripts.bin", $193D, $2
    .addr .loword(Anim_Scripts+5949)
    .incbin "assets/anim/scripts.bin", $1941, $1
    .addr .loword(Anim_Scripts+6063)
    .incbin "assets/anim/scripts.bin", $1944, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $1947, $1
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $194A, $1
    .addr .loword(Anim_Scripts+6318)
    .incbin "assets/anim/scripts.bin", $194D, $4A
    .addr .loword(Anim_Scripts+6103)
    .incbin "assets/anim/scripts.bin", $1999, $1
    .addr .loword(Anim_Scripts+5809)
    .incbin "assets/anim/scripts.bin", $199C, $1
    .addr .loword(Anim_Scripts+5845)
    .incbin "assets/anim/scripts.bin", $199F, $1
    .addr .loword(Anim_Scripts+6478)
    .incbin "assets/anim/scripts.bin", $19A2, $1
    .addr .loword(Anim_Scripts+6508)
    .incbin "assets/anim/scripts.bin", $19A5, $2
    .addr .loword(Anim_Scripts+6122)
    .incbin "assets/anim/scripts.bin", $19A9, $1
    .addr .loword(Anim_Scripts+5821)
    .incbin "assets/anim/scripts.bin", $19AC, $1
    .addr .loword(Anim_Scripts+5857)
    .incbin "assets/anim/scripts.bin", $19AF, $1
    .addr .loword(Anim_Scripts+6488)
    .incbin "assets/anim/scripts.bin", $19B2, $1
    .addr .loword(Anim_Scripts+6522)
    .incbin "assets/anim/scripts.bin", $19B5, $2
    .addr .loword(Anim_Scripts+6141)
    .incbin "assets/anim/scripts.bin", $19B9, $1
    .addr .loword(Anim_Scripts+5833)
    .incbin "assets/anim/scripts.bin", $19BC, $1
    .addr .loword(Anim_Scripts+5869)
    .incbin "assets/anim/scripts.bin", $19BF, $1
    .addr .loword(Anim_Scripts+6498)
    .incbin "assets/anim/scripts.bin", $19C2, $1
    .addr .loword(Anim_Scripts+6536)
    .incbin "assets/anim/scripts.bin", $19C5, $2
    .addr .loword(Anim_Scripts+6103)
    .incbin "assets/anim/scripts.bin", $19C9, $1
    .addr .loword(Anim_Scripts+5989)
    .incbin "assets/anim/scripts.bin", $19CC, $1
    .addr .loword(Anim_Scripts+5809)
    .incbin "assets/anim/scripts.bin", $19CF, $1
    .addr .loword(Anim_Scripts+5845)
    .incbin "assets/anim/scripts.bin", $19D2, $1
    .addr .loword(Anim_Scripts+6478)
    .incbin "assets/anim/scripts.bin", $19D5, $1
    .addr .loword(Anim_Scripts+6508)
    .incbin "assets/anim/scripts.bin", $19D8, $2
    .addr .loword(Anim_Scripts+6122)
    .incbin "assets/anim/scripts.bin", $19DC, $1
    .addr .loword(Anim_Scripts+5997)
    .incbin "assets/anim/scripts.bin", $19DF, $1
    .addr .loword(Anim_Scripts+5821)
    .incbin "assets/anim/scripts.bin", $19E2, $1
    .addr .loword(Anim_Scripts+5857)
    .incbin "assets/anim/scripts.bin", $19E5, $1
    .addr .loword(Anim_Scripts+6488)
    .incbin "assets/anim/scripts.bin", $19E8, $1
    .addr .loword(Anim_Scripts+6522)
    .incbin "assets/anim/scripts.bin", $19EB, $2
    .addr .loword(Anim_Scripts+6141)
    .incbin "assets/anim/scripts.bin", $19EF, $1
    .addr .loword(Anim_Scripts+6005)
    .incbin "assets/anim/scripts.bin", $19F2, $1
    .addr .loword(Anim_Scripts+5833)
    .incbin "assets/anim/scripts.bin", $19F5, $1
    .addr .loword(Anim_Scripts+5869)
    .incbin "assets/anim/scripts.bin", $19F8, $1
    .addr .loword(Anim_Scripts+6498)
    .incbin "assets/anim/scripts.bin", $19FB, $1
    .addr .loword(Anim_Scripts+6536)
    .incbin "assets/anim/scripts.bin", $19FE, $2
    .addr .loword(Anim_Scripts+6103)
    .incbin "assets/anim/scripts.bin", $1A02, $1
    .addr .loword(Anim_Scripts+6043)
    .incbin "assets/anim/scripts.bin", $1A05, $1
    .addr .loword(Anim_Scripts+5809)
    .incbin "assets/anim/scripts.bin", $1A08, $1
    .addr .loword(Anim_Scripts+5845)
    .incbin "assets/anim/scripts.bin", $1A0B, $1
    .addr .loword(Anim_Scripts+6478)
    .incbin "assets/anim/scripts.bin", $1A0E, $1
    .addr .loword(Anim_Scripts+6508)
    .incbin "assets/anim/scripts.bin", $1A11, $2
    .addr .loword(Anim_Scripts+6122)
    .incbin "assets/anim/scripts.bin", $1A15, $1
    .addr .loword(Anim_Scripts+6053)
    .incbin "assets/anim/scripts.bin", $1A18, $1
    .addr .loword(Anim_Scripts+5821)
    .incbin "assets/anim/scripts.bin", $1A1B, $1
    .addr .loword(Anim_Scripts+5857)
    .incbin "assets/anim/scripts.bin", $1A1E, $1
    .addr .loword(Anim_Scripts+6488)
    .incbin "assets/anim/scripts.bin", $1A21, $1
    .addr .loword(Anim_Scripts+6522)
    .incbin "assets/anim/scripts.bin", $1A24, $2
    .addr .loword(Anim_Scripts+6141)
    .incbin "assets/anim/scripts.bin", $1A28, $1
    .addr .loword(Anim_Scripts+6063)
    .incbin "assets/anim/scripts.bin", $1A2B, $1
    .addr .loword(Anim_Scripts+5833)
    .incbin "assets/anim/scripts.bin", $1A2E, $1
    .addr .loword(Anim_Scripts+5869)
    .incbin "assets/anim/scripts.bin", $1A31, $1
    .addr .loword(Anim_Scripts+6498)
    .incbin "assets/anim/scripts.bin", $1A34, $1
    .addr .loword(Anim_Scripts+6536)
    .incbin "assets/anim/scripts.bin", $1A37, $6
    .addr .loword(Anim_Scripts+6726)
    .incbin "assets/anim/scripts.bin", $1A3F, $1
    .addr .loword(Anim_Scripts+6726)
    .incbin "assets/anim/scripts.bin", $1A42, $1
    .addr .loword(Anim_Scripts+6726)
    .incbin "assets/anim/scripts.bin", $1A45, $17
    .addr .loword(Anim_Scripts+6757)
    .incbin "assets/anim/scripts.bin", $1A5E, $1
    .addr .loword(Anim_Scripts+6757)
    .incbin "assets/anim/scripts.bin", $1A61, $1
    .addr .loword(Anim_Scripts+6757)
    .incbin "assets/anim/scripts.bin", $1A64, $17
    .addr .loword(Anim_Scripts+6788)
    .incbin "assets/anim/scripts.bin", $1A7D, $1
    .addr .loword(Anim_Scripts+6788)
    .incbin "assets/anim/scripts.bin", $1A80, $1
    .addr .loword(Anim_Scripts+6788)
    .incbin "assets/anim/scripts.bin", $1A83, $13
    .addr .loword(Anim_Scripts+5989)
    .incbin "assets/anim/scripts.bin", $1A98, $1
    .addr .loword(Anim_Scripts+6712)
    .incbin "assets/anim/scripts.bin", $1A9B, $2
    .addr .loword(Anim_Scripts+5997)
    .incbin "assets/anim/scripts.bin", $1A9F, $1
    .addr .loword(Anim_Scripts+6743)
    .incbin "assets/anim/scripts.bin", $1AA2, $2
    .addr .loword(Anim_Scripts+6005)
    .incbin "assets/anim/scripts.bin", $1AA6, $1
    .addr .loword(Anim_Scripts+6774)
    .incbin "assets/anim/scripts.bin", $1AA9, $2
    .addr .loword(Anim_Scripts+6043)
    .incbin "assets/anim/scripts.bin", $1AAD, $1
    .addr .loword(Anim_Scripts+6712)
    .incbin "assets/anim/scripts.bin", $1AB0, $2
    .addr .loword(Anim_Scripts+6053)
    .incbin "assets/anim/scripts.bin", $1AB4, $1
    .addr .loword(Anim_Scripts+6743)
    .incbin "assets/anim/scripts.bin", $1AB7, $2
    .addr .loword(Anim_Scripts+6063)
    .incbin "assets/anim/scripts.bin", $1ABB, $1
    .addr .loword(Anim_Scripts+6774)
    .incbin "assets/anim/scripts.bin", $1ABE, $5
    .addr .loword(Anim_Scripts+6939)
    .incbin "assets/anim/scripts.bin", $1AC5, $4
    .addr .loword(Anim_Scripts+6949)
    .incbin "assets/anim/scripts.bin", $1ACB, $4
    .addr .loword(Anim_Scripts+6939)
    .incbin "assets/anim/scripts.bin", $1AD1, $4
    .addr .loword(Anim_Scripts+6949)
    .incbin "assets/anim/scripts.bin", $1AD7, $4
    .addr .loword(Anim_Scripts+6939)
    .incbin "assets/anim/scripts.bin", $1ADD, $4
    .addr .loword(Anim_Scripts+6949)
    .incbin "assets/anim/scripts.bin", $1AE3, $4
    .addr .loword(Anim_Scripts+6939)
    .incbin "assets/anim/scripts.bin", $1AE9, $4
    .addr .loword(Anim_Scripts+6949)
    .incbin "assets/anim/scripts.bin", $1AEF, $4
    .addr .loword(Anim_Scripts+6939)
    .incbin "assets/anim/scripts.bin", $1AF5, $4
    .addr .loword(Anim_Scripts+6949)
    .incbin "assets/anim/scripts.bin", $1AFB, $4
    .addr .loword(Anim_Scripts+6939)
    .incbin "assets/anim/scripts.bin", $1B01, $4
    .addr .loword(Anim_Scripts+6949)
    .incbin "assets/anim/scripts.bin", $1B07, $4
    .addr .loword(Anim_Scripts+6939)
    .incbin "assets/anim/scripts.bin", $1B0D, $4
    .addr .loword(Anim_Scripts+6949)
    .incbin "assets/anim/scripts.bin", $1B13, $4
    .addr .loword(Anim_Scripts+6939)
    .incbin "assets/anim/scripts.bin", $1B19, $17
    .addr .loword(Anim_Scripts+6103)
    .incbin "assets/anim/scripts.bin", $1B32, $2
    .addr .loword(Anim_Scripts+6977)
    .incbin "assets/anim/scripts.bin", $1B36, $2
    .addr .loword(Anim_Scripts+6726)
    .incbin "assets/anim/scripts.bin", $1B3A, $1
    .addr .loword(Anim_Scripts+6726)
    .incbin "assets/anim/scripts.bin", $1B3D, $1
    .addr .loword(Anim_Scripts+6726)
    .incbin "assets/anim/scripts.bin", $1B40, $11
    .addr .loword(Anim_Scripts+6122)
    .incbin "assets/anim/scripts.bin", $1B53, $2
    .addr .loword(Anim_Scripts+7010)
    .incbin "assets/anim/scripts.bin", $1B57, $2
    .addr .loword(Anim_Scripts+6757)
    .incbin "assets/anim/scripts.bin", $1B5B, $1
    .addr .loword(Anim_Scripts+6757)
    .incbin "assets/anim/scripts.bin", $1B5E, $1
    .addr .loword(Anim_Scripts+6757)
    .incbin "assets/anim/scripts.bin", $1B61, $11
    .addr .loword(Anim_Scripts+6141)
    .incbin "assets/anim/scripts.bin", $1B74, $2
    .addr .loword(Anim_Scripts+7043)
    .incbin "assets/anim/scripts.bin", $1B78, $2
    .addr .loword(Anim_Scripts+6788)
    .incbin "assets/anim/scripts.bin", $1B7C, $1
    .addr .loword(Anim_Scripts+6788)
    .incbin "assets/anim/scripts.bin", $1B7F, $1
    .addr .loword(Anim_Scripts+6788)
    .incbin "assets/anim/scripts.bin", $1B82, $16
    .addr .loword(Anim_Scripts+6726)
    .incbin "assets/anim/scripts.bin", $1B9A, $2
    .addr .loword(Anim_Scripts+5881)
    .incbin "assets/anim/scripts.bin", $1B9E, $1
    .addr .loword(Anim_Scripts+7115)
    .incbin "assets/anim/scripts.bin", $1BA1, $1
    .addr .loword(Anim_Scripts+7115)
    .incbin "assets/anim/scripts.bin", $1BA4, $7
    .addr .loword(Anim_Scripts+6757)
    .incbin "assets/anim/scripts.bin", $1BAD, $2
    .addr .loword(Anim_Scripts+5891)
    .incbin "assets/anim/scripts.bin", $1BB1, $1
    .addr .loword(Anim_Scripts+7158)
    .incbin "assets/anim/scripts.bin", $1BB4, $1
    .addr .loword(Anim_Scripts+7158)
    .incbin "assets/anim/scripts.bin", $1BB7, $7
    .addr .loword(Anim_Scripts+6788)
    .incbin "assets/anim/scripts.bin", $1BC0, $2
    .addr .loword(Anim_Scripts+5901)
    .incbin "assets/anim/scripts.bin", $1BC4, $1
    .addr .loword(Anim_Scripts+7201)
    .incbin "assets/anim/scripts.bin", $1BC7, $1
    .addr .loword(Anim_Scripts+7201)
    .incbin "assets/anim/scripts.bin", $1BCA, $10A
    .addr .loword(Anim_Scripts+7349)
    .incbin "assets/anim/scripts.bin", $1CD6, $1
    .addr .loword(Anim_Scripts+7307)
    .incbin "assets/anim/scripts.bin", $1CD9, $2
    .addr .loword(Anim_Scripts+7359)
    .incbin "assets/anim/scripts.bin", $1CDD, $1
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1CE0, $2
    .addr .loword(Anim_Scripts+7369)
    .incbin "assets/anim/scripts.bin", $1CE4, $1
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1CE7, $9
    .addr .loword(Anim_Scripts+7307)
    .incbin "assets/anim/scripts.bin", $1CF2, $A
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1CFE, $A
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1D0A, $6F
    .addr .loword(Anim_Scripts+7436)
    .incbin "assets/anim/scripts.bin", $1D7B, $1
    .addr .loword(Anim_Scripts+7307)
    .incbin "assets/anim/scripts.bin", $1D7E, $2
    .addr .loword(Anim_Scripts+7472)
    .incbin "assets/anim/scripts.bin", $1D82, $1
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1D85, $2
    .addr .loword(Anim_Scripts+7508)
    .incbin "assets/anim/scripts.bin", $1D89, $1
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1D8C, $2
    .addr .loword(Anim_Scripts+7307)
    .incbin "assets/anim/scripts.bin", $1D90, $1
    .addr .loword(Anim_Scripts+7265)
    .incbin "assets/anim/scripts.bin", $1D93, $1
    .addr .loword(Anim_Scripts+7307)
    .incbin "assets/anim/scripts.bin", $1D96, $2
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1D9A, $1
    .addr .loword(Anim_Scripts+7279)
    .incbin "assets/anim/scripts.bin", $1D9D, $1
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1DA0, $2
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1DA4, $1
    .addr .loword(Anim_Scripts+7293)
    .incbin "assets/anim/scripts.bin", $1DA7, $1
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1DAA, $2
    .addr .loword(Anim_Scripts+7265)
    .incbin "assets/anim/scripts.bin", $1DAE, $1
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1DB1, $E
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1DC1, $2
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1DC5, $1
    .addr .loword(Anim_Scripts+7265)
    .incbin "assets/anim/scripts.bin", $1DC8, $1
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1DCB, $F
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1DDC, $E
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1DEC, $1
    .addr .loword(Anim_Scripts+7265)
    .incbin "assets/anim/scripts.bin", $1DEF, $2
    .addr .loword(Anim_Scripts+7307)
    .incbin "assets/anim/scripts.bin", $1DF3, $7
    .addr .loword(Anim_Scripts+7265)
    .incbin "assets/anim/scripts.bin", $1DFC, $7
    .addr .loword(Anim_Scripts+7307)
    .incbin "assets/anim/scripts.bin", $1E05, $2
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1E09, $7
    .addr .loword(Anim_Scripts+7279)
    .incbin "assets/anim/scripts.bin", $1E12, $7
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1E1B, $2
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1E1F, $7
    .addr .loword(Anim_Scripts+7293)
    .incbin "assets/anim/scripts.bin", $1E28, $7
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1E31, $11
    .addr .loword(Anim_Scripts+7307)
    .incbin "assets/anim/scripts.bin", $1E44, $1
    .addr .loword(Anim_Scripts+7265)
    .incbin "assets/anim/scripts.bin", $1E47, $1
    .addr .loword(Anim_Scripts+7307)
    .incbin "assets/anim/scripts.bin", $1E4A, $1
    .addr .loword(Anim_Scripts+7265)
    .incbin "assets/anim/scripts.bin", $1E4D, $11
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1E60, $1
    .addr .loword(Anim_Scripts+7279)
    .incbin "assets/anim/scripts.bin", $1E63, $1
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1E66, $1
    .addr .loword(Anim_Scripts+7279)
    .incbin "assets/anim/scripts.bin", $1E69, $10
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1E7B, $1
    .addr .loword(Anim_Scripts+7293)
    .incbin "assets/anim/scripts.bin", $1E7E, $1
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1E81, $1
    .addr .loword(Anim_Scripts+7293)
    .incbin "assets/anim/scripts.bin", $1E84, $2
    .addr .loword(Anim_Scripts+7436)
    .incbin "assets/anim/scripts.bin", $1E88, $1
    .addr .loword(Anim_Scripts+7265)
    .incbin "assets/anim/scripts.bin", $1E8B, $2
    .addr .loword(Anim_Scripts+7307)
    .incbin "assets/anim/scripts.bin", $1E8F, $3
    .addr .loword(Anim_Scripts+7265)
    .incbin "assets/anim/scripts.bin", $1E94, $3
    .addr .loword(Anim_Scripts+7307)
    .incbin "assets/anim/scripts.bin", $1E99, $3
    .addr .loword(Anim_Scripts+7265)
    .incbin "assets/anim/scripts.bin", $1E9E, $3
    .addr .loword(Anim_Scripts+7472)
    .incbin "assets/anim/scripts.bin", $1EA3, $1
    .addr .loword(Anim_Scripts+7279)
    .incbin "assets/anim/scripts.bin", $1EA6, $2
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1EAA, $3
    .addr .loword(Anim_Scripts+7279)
    .incbin "assets/anim/scripts.bin", $1EAF, $3
    .addr .loword(Anim_Scripts+7321)
    .incbin "assets/anim/scripts.bin", $1EB4, $3
    .addr .loword(Anim_Scripts+7279)
    .incbin "assets/anim/scripts.bin", $1EB9, $3
    .addr .loword(Anim_Scripts+7508)
    .incbin "assets/anim/scripts.bin", $1EBE, $1
    .addr .loword(Anim_Scripts+7293)
    .incbin "assets/anim/scripts.bin", $1EC1, $2
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1EC5, $3
    .addr .loword(Anim_Scripts+7293)
    .incbin "assets/anim/scripts.bin", $1ECA, $3
    .addr .loword(Anim_Scripts+7335)
    .incbin "assets/anim/scripts.bin", $1ECF, $3
    .addr .loword(Anim_Scripts+7293)
    .incbin "assets/anim/scripts.bin", $1ED4, $A9
    .addr .loword(Anim_Scripts+8000)
    .incbin "assets/anim/scripts.bin", $1F7F, $1
    .addr .loword(Anim_Scripts+7952)
    .incbin "assets/anim/scripts.bin", $1F82, $2
    .addr .loword(Anim_Scripts+8010)
    .incbin "assets/anim/scripts.bin", $1F86, $1
    .addr .loword(Anim_Scripts+7968)
    .incbin "assets/anim/scripts.bin", $1F89, $2
    .addr .loword(Anim_Scripts+8020)
    .incbin "assets/anim/scripts.bin", $1F8D, $1
    .addr .loword(Anim_Scripts+7984)
    .incbin "assets/anim/scripts.bin", $1F90, $B
    .addr .loword(Anim_Scripts+7952)
    .incbin "assets/anim/scripts.bin", $1F9D, $C
    .addr .loword(Anim_Scripts+7968)
    .incbin "assets/anim/scripts.bin", $1FAB, $C
    .addr .loword(Anim_Scripts+7984)
    .incbin "assets/anim/scripts.bin", $1FB9, $7E
    .addr .loword(Anim_Scripts+7952)
    .incbin "assets/anim/scripts.bin", $2039, $1D
    .addr .loword(Anim_Scripts+7968)
    .incbin "assets/anim/scripts.bin", $2058, $1D
    .addr .loword(Anim_Scripts+7984)
    .incbin "assets/anim/scripts.bin", $2077, $F
    .addr .loword(Anim_Scripts+7952)
    .incbin "assets/anim/scripts.bin", $2088, $F
    .addr .loword(Anim_Scripts+7968)
    .incbin "assets/anim/scripts.bin", $2099, $F
    .addr .loword(Anim_Scripts+7984)
    .incbin "assets/anim/scripts.bin", $20AA, $5
    .addr .loword(Anim_Scripts+8050)
    .incbin "assets/anim/scripts.bin", $20B1, $1
    .addr .loword(Anim_Scripts+8040)
    .incbin "assets/anim/scripts.bin", $20B4, $4
    .addr .loword(Anim_Scripts+8050)
    .incbin "assets/anim/scripts.bin", $20BA, $1
    .addr .loword(Anim_Scripts+8040)
    .incbin "assets/anim/scripts.bin", $20BD, $1
    .addr .loword(Anim_Scripts+7952)
    .incbin "assets/anim/scripts.bin", $20C0, $5
    .addr .loword(Anim_Scripts+8040)
    .incbin "assets/anim/scripts.bin", $20C7, $1
    .addr .loword(Anim_Scripts+8050)
    .incbin "assets/anim/scripts.bin", $20CA, $4
    .addr .loword(Anim_Scripts+8040)
    .incbin "assets/anim/scripts.bin", $20D0, $1
    .addr .loword(Anim_Scripts+8050)
    .incbin "assets/anim/scripts.bin", $20D3, $1
    .addr .loword(Anim_Scripts+7968)
    .incbin "assets/anim/scripts.bin", $20D6, $5
    .addr .loword(Anim_Scripts+8050)
    .incbin "assets/anim/scripts.bin", $20DD, $1
    .addr .loword(Anim_Scripts+8040)
    .incbin "assets/anim/scripts.bin", $20E0, $4
    .addr .loword(Anim_Scripts+8050)
    .incbin "assets/anim/scripts.bin", $20E6, $1
    .addr .loword(Anim_Scripts+8040)
    .incbin "assets/anim/scripts.bin", $20E9, $1
    .addr .loword(Anim_Scripts+7984)
    .incbin "assets/anim/scripts.bin", $20EC, $6E
    .addr .loword(Anim_Scripts+8050)
    .incbin "assets/anim/scripts.bin", $215C, $3
    .addr .loword(Anim_Scripts+8040)
    .incbin "assets/anim/scripts.bin", $2161, $3
    .addr .loword(Anim_Scripts+7952)
    .incbin "assets/anim/scripts.bin", $2166, $9
    .addr .loword(Anim_Scripts+8040)
    .incbin "assets/anim/scripts.bin", $2171, $3
    .addr .loword(Anim_Scripts+8050)
    .incbin "assets/anim/scripts.bin", $2176, $3
    .addr .loword(Anim_Scripts+7968)
    .incbin "assets/anim/scripts.bin", $217B, $9
    .addr .loword(Anim_Scripts+8050)
    .incbin "assets/anim/scripts.bin", $2186, $3
    .addr .loword(Anim_Scripts+8040)
    .incbin "assets/anim/scripts.bin", $218B, $3
    .addr .loword(Anim_Scripts+7984)
    .incbin "assets/anim/scripts.bin", $2190, $57
    .addr .loword(Anim_Scripts+8627)
    .incbin "assets/anim/scripts.bin", $21E9, $1
    .addr .loword(Anim_Scripts+8594)
    .incbin "assets/anim/scripts.bin", $21EC, $2
    .addr .loword(Anim_Scripts+8644)
    .incbin "assets/anim/scripts.bin", $21F0, $1
    .addr .loword(Anim_Scripts+8605)
    .incbin "assets/anim/scripts.bin", $21F3, $2
    .addr .loword(Anim_Scripts+8661)
    .incbin "assets/anim/scripts.bin", $21F7, $1
    .addr .loword(Anim_Scripts+8616)
    .incbin "assets/anim/scripts.bin", $21FA, $26
    .addr .loword(Anim_Scripts+8699)
    .incbin "assets/anim/scripts.bin", $2222, $1
    .addr .loword(Anim_Scripts+8594)
    .incbin "assets/anim/scripts.bin", $2225, $2
    .addr .loword(Anim_Scripts+8711)
    .incbin "assets/anim/scripts.bin", $2229, $1
    .addr .loword(Anim_Scripts+8605)
    .incbin "assets/anim/scripts.bin", $222C, $2
    .addr .loword(Anim_Scripts+8723)
    .incbin "assets/anim/scripts.bin", $2230, $1
    .addr .loword(Anim_Scripts+8616)
    .incbin "assets/anim/scripts.bin", $2233, $9
    .addr .loword(Anim_Scripts+8594)
    .incbin "assets/anim/scripts.bin", $223E, $A
    .addr .loword(Anim_Scripts+8605)
    .incbin "assets/anim/scripts.bin", $224A, $A
    .addr .loword(Anim_Scripts+8616)
    .incbin "assets/anim/scripts.bin", $2256, $60
    .addr .loword(Anim_Scripts+8792)
    .incbin "assets/anim/scripts.bin", $22B8, $1
    .addr .loword(Anim_Scripts+8594)
    .incbin "assets/anim/scripts.bin", $22BB, $2
    .addr .loword(Anim_Scripts+8823)
    .incbin "assets/anim/scripts.bin", $22BF, $1
    .addr .loword(Anim_Scripts+8605)
    .incbin "assets/anim/scripts.bin", $22C2, $2
    .addr .loword(Anim_Scripts+8854)
    .incbin "assets/anim/scripts.bin", $22C6, $1
    .addr .loword(Anim_Scripts+8616)
    .incbin "assets/anim/scripts.bin", $22C9, $35
    .addr .loword(Anim_Scripts+8906)
    .incbin "assets/anim/scripts.bin", $2300, $1
    .addr .loword(Anim_Scripts+8594)
    .incbin "assets/anim/scripts.bin", $2303, $2
    .addr .loword(Anim_Scripts+8923)
    .incbin "assets/anim/scripts.bin", $2307, $1
    .addr .loword(Anim_Scripts+8605)
    .incbin "assets/anim/scripts.bin", $230A, $2
    .addr .loword(Anim_Scripts+8940)
    .incbin "assets/anim/scripts.bin", $230E, $1
    .addr .loword(Anim_Scripts+8616)
    .incbin "assets/anim/scripts.bin", $2311, $BC
    .addr .loword(Anim_Scripts+9071)
    .incbin "assets/anim/scripts.bin", $23CF, $1
    .addr .loword(Anim_Scripts+8594)
    .incbin "assets/anim/scripts.bin", $23D2, $2
    .addr .loword(Anim_Scripts+9102)
    .incbin "assets/anim/scripts.bin", $23D6, $1
    .addr .loword(Anim_Scripts+8605)
    .incbin "assets/anim/scripts.bin", $23D9, $2
    .addr .loword(Anim_Scripts+9133)
    .incbin "assets/anim/scripts.bin", $23DD, $1
    .addr .loword(Anim_Scripts+8616)
    .incbin "assets/anim/scripts.bin", $23E0, $37B
    .addr .loword(Anim_Scripts+10061)
    .incbin "assets/anim/scripts.bin", $275D, $4
    .addr .loword(Anim_Scripts+10064)
    .incbin "assets/anim/scripts.bin", $2763, $5
    .addr .loword(Anim_Scripts+10129)
    .incbin "assets/anim/scripts.bin", $276A, $4
    .addr .loword(Anim_Scripts+10129)
    .incbin "assets/anim/scripts.bin", $2770, $4
    .addr .loword(Anim_Scripts+10129)
    .incbin "assets/anim/scripts.bin", $2776, $4
    .addr .loword(Anim_Scripts+10129)
    .incbin "assets/anim/scripts.bin", $277C, $4
    .addr .loword(Anim_Scripts+10129)
    .incbin "assets/anim/scripts.bin", $2782, $4
    .addr .loword(Anim_Scripts+10129)
    .incbin "assets/anim/scripts.bin", $2788, $4
    .addr .loword(Anim_Scripts+10129)
    .incbin "assets/anim/scripts.bin", $278E, $5A
    .addr .loword(Anim_Scripts+10192)
    .incbin "assets/anim/scripts.bin", $27EA, $4
    .addr .loword(Anim_Scripts+10200)
    .incbin "assets/anim/scripts.bin", $27F0, $4
    .addr .loword(Anim_Scripts+10208)
    .incbin "assets/anim/scripts.bin", $27F6, $4
    .addr .loword(Anim_Scripts+10208)
    .incbin "assets/anim/scripts.bin", $27FC, $14
    .addr .loword(Anim_Scripts+10238)
    .incbin "assets/anim/scripts.bin", $2812, $14
    .addr .loword(Anim_Scripts+10260)
    .incbin "assets/anim/scripts.bin", $2828, $12
    .addr .loword(Anim_Scripts+10282)
    .incbin "assets/anim/scripts.bin", $283C, $E
    .addr .loword(Anim_Scripts+10302)
    .incbin "assets/anim/scripts.bin", $284C, $14
    .addr .loword(Anim_Scripts+10318)
    .incbin "assets/anim/scripts.bin", $2862, $17
    .addr .loword(Anim_Scripts+10343)
    .incbin "assets/anim/scripts.bin", $287B, $10
    .addr .loword(Anim_Scripts+10365)
    .incbin "assets/anim/scripts.bin", $288D, $10
    .addr .loword(Anim_Scripts+10383)
    .incbin "assets/anim/scripts.bin", $289F, $F1
    .addr .loword(Anim_Scripts+10626)
    .incbin "assets/anim/scripts.bin", $2992, $11
    .addr .loword(Anim_Scripts+10645)
    .incbin "assets/anim/scripts.bin", $29A5, $11
    .addr .loword(Anim_Scripts+10664)
    .incbin "assets/anim/scripts.bin", $29B8, $4
    .addr .loword(Anim_Scripts+10302)
    .incbin "assets/anim/scripts.bin", $29BE, $4
    .addr .loword(Anim_Scripts+10302)
    .incbin "assets/anim/scripts.bin", $29C4, $3E6
    .addr .loword(Anim_Scripts+10930)
    .incbin "assets/anim/scripts.bin", $2DAC, $41
    .addr .loword(Anim_Scripts+10966)
    .incbin "assets/anim/scripts.bin", $2DEF, $21
    .addr .loword(Anim_Scripts+10947)
    .incbin "assets/anim/scripts.bin", $2E12, $5
    .addr .loword(Anim_Scripts+11109)
    .incbin "assets/anim/scripts.bin", $2E19, $57
    .addr .loword(Anim_Scripts+10902)
    .incbin "assets/anim/scripts.bin", $2E72, $E
    .addr .loword(Anim_Scripts+10976)
    .incbin "assets/anim/scripts.bin", $2E82, $B
    .addr .loword(Anim_Scripts+10902)
    .incbin "assets/anim/scripts.bin", $2E8F, $F
    .addr .loword(Anim_Scripts+10980)
    .incbin "assets/anim/scripts.bin", $2EA0, $B
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $2EAD, $1
    .addr .loword(Anim_Scripts+11155)
    .incbin "assets/anim/scripts.bin", $2EB0, $1F
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $2ED1, $1
    .addr .loword(Anim_Scripts+11155)
    .incbin "assets/anim/scripts.bin", $2ED4, $27
    .addr .loword(Anim_Scripts+11103)
    .incbin "assets/anim/scripts.bin", $2EFD, $11
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $2F10, $F
    .addr .loword(Anim_Scripts+11091)
    .incbin "assets/anim/scripts.bin", $2F21, $11
    .addr .loword(Anim_Scripts+10908)
    .incbin "assets/anim/scripts.bin", $2F34, $13
    .addr .loword(Anim_Scripts+10955)
    .incbin "assets/anim/scripts.bin", $2F49, $4
    .addr .loword(Anim_Scripts+11262)
    .incbin "assets/anim/scripts.bin", $2F4F, $1
    .addr .loword(Anim_Scripts+11035)
    .incbin "assets/anim/scripts.bin", $2F52, $1
    .addr .loword(Anim_Scripts+11317)
    .incbin "assets/anim/scripts.bin", $2F55, $2
    .addr .loword(Anim_Scripts+11262)
    .incbin "assets/anim/scripts.bin", $2F59, $1
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $2F5C, $1
    .addr .loword(Anim_Scripts+11317)
    .incbin "assets/anim/scripts.bin", $2F5F, $24
    .addr .loword(Anim_Scripts+11091)
    .incbin "assets/anim/scripts.bin", $2F85, $4
    .addr .loword(Anim_Scripts+11091)
    .incbin "assets/anim/scripts.bin", $2F8B, $107
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $3094, $D
    .addr .loword(Anim_Scripts+11179)
    .incbin "assets/anim/scripts.bin", $30A3, $F
    .addr .loword(Anim_Scripts+11035)
    .incbin "assets/anim/scripts.bin", $30B4, $D
    .addr .loword(Anim_Scripts+11235)
    .incbin "assets/anim/scripts.bin", $30C3, $11
    .addr .loword(Anim_Scripts+11103)
    .incbin "assets/anim/scripts.bin", $30D6, $11
    .addr .loword(Anim_Scripts+11035)
    .incbin "assets/anim/scripts.bin", $30E9, $1
    .addr .loword(Anim_Scripts+11035)
    .incbin "assets/anim/scripts.bin", $30EC, $8
    .addr .loword(Anim_Scripts+10902)
    .incbin "assets/anim/scripts.bin", $30F6, $8
    .addr .loword(Anim_Scripts+11134)
    .incbin "assets/anim/scripts.bin", $3100, $7
    .addr .loword(Anim_Scripts+10902)
    .incbin "assets/anim/scripts.bin", $3109, $8
    .addr .loword(Anim_Scripts+11134)
    .incbin "assets/anim/scripts.bin", $3113, $F
    .addr .loword(Anim_Scripts+10902)
    .incbin "assets/anim/scripts.bin", $3124, $4
    .addr .loword(Anim_Scripts+11134)
    .incbin "assets/anim/scripts.bin", $312A, $1
    .addr .loword(Anim_Scripts+11155)
    .incbin "assets/anim/scripts.bin", $312D, $15
    .addr .loword(Anim_Scripts+10923)
    .incbin "assets/anim/scripts.bin", $3144, $5
    .addr .loword(Anim_Scripts+10923)
    .incbin "assets/anim/scripts.bin", $314B, $10
    .addr .loword(Anim_Scripts+10908)
    .incbin "assets/anim/scripts.bin", $315D, $7
    .addr .loword(Anim_Scripts+10908)
    .incbin "assets/anim/scripts.bin", $3166, $12
    .addr .loword(Anim_Scripts+10895)
    .incbin "assets/anim/scripts.bin", $317A, $9
    .addr .loword(Anim_Scripts+10895)
    .incbin "assets/anim/scripts.bin", $3185, $17
    .addr .loword(Anim_Scripts+10884)
    .incbin "assets/anim/scripts.bin", $319E, $B
    .addr .loword(Anim_Scripts+10884)
    .incbin "assets/anim/scripts.bin", $31AB, $E
    .addr .loword(Anim_Scripts+11358)
    .incbin "assets/anim/scripts.bin", $31BB, $D
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $31CA, $4
    .addr .loword(Anim_Scripts+11384)
    .incbin "assets/anim/scripts.bin", $31D0, $2
    .addr .loword(Anim_Scripts+11358)
    .incbin "assets/anim/scripts.bin", $31D4, $1C
    .addr .loword(Anim_Scripts+11091)
    .incbin "assets/anim/scripts.bin", $31F2, $13
    .addr .loword(Anim_Scripts+11384)
    .incbin "assets/anim/scripts.bin", $3207, $3
    .addr .loword(Anim_Scripts+11408)
    .incbin "assets/anim/scripts.bin", $320C, $B
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $3219, $1
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $321C, $2
    .addr .loword(Anim_Scripts+11434)
    .incbin "assets/anim/scripts.bin", $3220, $2
    .addr .loword(Anim_Scripts+11408)
    .incbin "assets/anim/scripts.bin", $3224, $B
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $3231, $1
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $3234, $4
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $323A, $1
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $323D, $7
    .addr .loword(Anim_Scripts+11434)
    .incbin "assets/anim/scripts.bin", $3246, $2
    .addr .loword(Anim_Scripts+11408)
    .incbin "assets/anim/scripts.bin", $324A, $1A
    .addr .loword(Anim_Scripts+11035)
    .incbin "assets/anim/scripts.bin", $3266, $1
    .addr .loword(Anim_Scripts+11035)
    .incbin "assets/anim/scripts.bin", $3269, $11
    .addr .loword(Anim_Scripts+11434)
    .incbin "assets/anim/scripts.bin", $327C, $2
    .addr .loword(Anim_Scripts+11408)
    .incbin "assets/anim/scripts.bin", $3280, $1A
    .addr .loword(Anim_Scripts+11035)
    .incbin "assets/anim/scripts.bin", $329C, $1
    .addr .loword(Anim_Scripts+11035)
    .incbin "assets/anim/scripts.bin", $329F, $4
    .addr .loword(Anim_Scripts+11035)
    .incbin "assets/anim/scripts.bin", $32A5, $1
    .addr .loword(Anim_Scripts+11035)
    .incbin "assets/anim/scripts.bin", $32A8, $11
    .addr .loword(Anim_Scripts+11434)
    .incbin "assets/anim/scripts.bin", $32BB, $2E
    .addr .loword(Anim_Scripts+10930)
    .incbin "assets/anim/scripts.bin", $32EB, $3C
    .addr .loword(Anim_Scripts+11103)
    .incbin "assets/anim/scripts.bin", $3329, $10
    .addr .loword(Anim_Scripts+10987)
    .incbin "assets/anim/scripts.bin", $333B, $27
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $3364, $19
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $337F, $1
    .addr .loword(Anim_Scripts+11155)
    .incbin "assets/anim/scripts.bin", $3382, $F
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $3393, $9
    .addr .loword(Anim_Scripts+11130)
    .incbin "assets/anim/scripts.bin", $339E, $1
    .addr .loword(Anim_Scripts+11155)
    .incbin "assets/anim/scripts.bin", $33A1, $1F
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $33C2, $1
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $33C5, $1
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $33C8, $2A
    .addr .loword(Anim_Scripts+10917)
    .incbin "assets/anim/scripts.bin", $33F4, $30
    .addr .loword(Anim_Scripts+10932)
    .incbin "assets/anim/scripts.bin", $3426, $2B
    .addr .loword(Anim_Scripts+10917)
    .incbin "assets/anim/scripts.bin", $3453, $2B
    .addr .loword(Anim_Scripts+10968)
    .incbin "assets/anim/scripts.bin", $3480, $35
    .addr .loword(Anim_Scripts+10989)
    .incbin "assets/anim/scripts.bin", $34B7, $8
    .addr .loword(Anim_Scripts+11091)
    .incbin "assets/anim/scripts.bin", $34C1, $14
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $34D7, $8
    .addr .loword(Anim_Scripts+11146)
    .incbin "assets/anim/scripts.bin", $34E1, $9
    .addr .loword(Anim_Scripts+11161)
    .incbin "assets/anim/scripts.bin", $34EC, $7
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $34F5, $8
    .addr .loword(Anim_Scripts+11155)
    .incbin "assets/anim/scripts.bin", $34FF, $17
    .addr .loword(Anim_Scripts+11103)
    .incbin "assets/anim/scripts.bin", $3518, $B
    .addr .loword(Anim_Scripts+10947)
    .incbin "assets/anim/scripts.bin", $3525, $C
    .addr .loword(Anim_Scripts+10947)
    .incbin "assets/anim/scripts.bin", $3533, $C
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $3541, $E
    .addr .loword(Anim_Scripts+10991)
    .incbin "assets/anim/scripts.bin", $3551, $15
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $3568, $B
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $3575, $1
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $3578, $F
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $3589, $7
    .addr .loword(Anim_Scripts+11179)
    .incbin "assets/anim/scripts.bin", $3592, $F
    .addr .loword(Anim_Scripts+11035)
    .incbin "assets/anim/scripts.bin", $35A3, $7
    .addr .loword(Anim_Scripts+11235)
    .incbin "assets/anim/scripts.bin", $35AC, $26
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $35D4, $3D
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $3613, $1
    .addr .loword(Anim_Scripts+11155)
    .incbin "assets/anim/scripts.bin", $3616, $4B
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $3663, $1
    .addr .loword(Anim_Scripts+11155)
    .incbin "assets/anim/scripts.bin", $3666, $39
    .addr .loword(Anim_Scripts+11103)
    .incbin "assets/anim/scripts.bin", $36A1, $5A
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $36FD, $14
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $3713, $1
    .addr .loword(Anim_Scripts+11155)
    .incbin "assets/anim/scripts.bin", $3716, $11
    .addr .loword(Anim_Scripts+11408)
    .incbin "assets/anim/scripts.bin", $3729, $4
    .addr .loword(Anim_Scripts+11434)
    .incbin "assets/anim/scripts.bin", $372F, $C
    .addr .loword(Anim_Scripts+11204)
    .incbin "assets/anim/scripts.bin", $373D, $B
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $374A, $1
    .addr .loword(Anim_Scripts+11434)
    .incbin "assets/anim/scripts.bin", $374D, $3
    .addr .loword(Anim_Scripts+11408)
    .incbin "assets/anim/scripts.bin", $3752, $F
    .addr .loword(Anim_Scripts+11204)
    .incbin "assets/anim/scripts.bin", $3763, $9
    .addr .loword(Anim_Scripts+11091)
    .incbin "assets/anim/scripts.bin", $376E, $1
    .addr .loword(Anim_Scripts+11434)
    .incbin "assets/anim/scripts.bin", $3771, $4
    .addr .loword(Anim_Scripts+11458)
    .incbin "assets/anim/scripts.bin", $3777, $27
    .addr .loword(Anim_Scripts+11597)
    .incbin "assets/anim/scripts.bin", $37A0, $9
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $37AB, $7
    .addr .loword(Anim_Scripts+11146)
    .incbin "assets/anim/scripts.bin", $37B4, $30
    .addr .loword(Anim_Scripts+11010)
    .incbin "assets/anim/scripts.bin", $37E6, $7
    .addr .loword(Anim_Scripts+11146)
    .incbin "assets/anim/scripts.bin", $37EF, $1B
    .addr .loword(Anim_Scripts+11146)
    .incbin "assets/anim/scripts.bin", $380C, $3B
    .addr .loword(Anim_Scripts+10968)
    .incbin "assets/anim/scripts.bin", $3849, $1A
    .addr .loword(Anim_Scripts+11124)
    .incbin "assets/anim/scripts.bin", $3865, $B
    .addr .loword(Anim_Scripts+11458)
    .incbin "assets/anim/scripts.bin", $3872, $27
    .addr .loword(Anim_Scripts+11597)
    .incbin "assets/anim/scripts.bin", $389B, $A4
    .addr .loword(Anim_Scripts+11155)
    .incbin "assets/anim/scripts.bin", $3941, $6F
    .addr .loword(Anim_Scripts+11148)
    .incbin "assets/anim/scripts.bin", $39B2, $1
    .addr .loword(Anim_Scripts+11155)
    .incbin "assets/anim/scripts.bin", $39B5, $38
    .addr .loword(Anim_Scripts+11062)
    .incbin "assets/anim/scripts.bin", $39EF, $24
    .addr .loword(Anim_Scripts+11035)
    .incbin "assets/anim/scripts.bin", $3A15, $22
    .addr .loword(Anim_Scripts+11122)
    .incbin "assets/anim/scripts.bin", $3A39, $2C
    .addr .loword(Anim_Scripts+11103)
    .incbin "assets/anim/scripts.bin", $3A67, $5
    .addr .loword(Anim_Scripts+11358)
    .incbin "assets/anim/scripts.bin", $3A6E, $1A
    .addr .loword(Anim_Scripts+10902)
    .incbin "assets/anim/scripts.bin", $3A8A, $3B
    .addr .loword(Anim_Scripts+10968)
    .incbin "assets/anim/scripts.bin", $3AC7, $19
    .addr .loword(Anim_Scripts+11124)
    .incbin "assets/anim/scripts.bin", $3AE2, $11
    .addr .loword(Anim_Scripts+11168)
    .incbin "assets/anim/scripts.bin", $3AF5, $2
    .addr .loword(Anim_Scripts+15098)
    .incbin "assets/anim/scripts.bin", $3AF9, $6
    .addr .loword(Anim_Scripts+11168)
    .incbin "assets/anim/scripts.bin", $3B01, $11
    .addr .loword(Anim_Scripts+11168)
    .incbin "assets/anim/scripts.bin", $3B14, $21
    .addr .loword(Anim_Scripts+11168)
    .incbin "assets/anim/scripts.bin", $3B37, $6
    .addr .loword(Anim_Scripts+11168)
    .incbin "assets/anim/scripts.bin", $3B3F, $C
    .addr .loword(Anim_Scripts+11168)
    .incbin "assets/anim/scripts.bin", $3B4D, $6
    .addr .loword(Anim_Scripts+10902)
    .incbin "assets/anim/scripts.bin", $3B55, $8
    .addr .loword(Anim_Scripts+11134)
    .incbin "assets/anim/scripts.bin", $3B5F, $25
    .addr .loword(Anim_Scripts+11247)
    .incbin "assets/anim/scripts.bin", $3B86, $6
    .addr .loword(Anim_Scripts+11247)
    .incbin "assets/anim/scripts.bin", $3B8E, $C
    .addr .loword(Anim_Scripts+11247)
    .incbin "assets/anim/scripts.bin", $3B9C, $6
    .addr .loword(Anim_Scripts+10981)
    .incbin "assets/anim/scripts.bin", $3BA4, $8
    .addr .loword(Anim_Scripts+11213)
    .incbin "assets/anim/scripts.bin", $3BAE, $11
    .addr .loword(Anim_Scripts+11232)
    .incbin "assets/anim/scripts.bin", $3BC1, $A3
    .addr .loword(Anim_Scripts+36270)
    .incbin "assets/anim/scripts.bin", $3C66, $1F
    .addr .loword(Anim_Scripts+36270)
    .incbin "assets/anim/scripts.bin", $3C87, $1F
    .addr .loword(Anim_Scripts+36270)
    .incbin "assets/anim/scripts.bin", $3CA8, $79
    .addr .loword(Anim_Scripts+15933)
    .incbin "assets/anim/scripts.bin", $3D23, $11
    .addr .loword(Anim_Scripts+15948)
    .incbin "assets/anim/scripts.bin", $3D36, $9
    .addr .loword(Anim_Scripts+15957)
    .incbin "assets/anim/scripts.bin", $3D41, $11
    .addr .loword(Anim_Scripts+15933)
    .incbin "assets/anim/scripts.bin", $3D54, $11
    .addr .loword(Anim_Scripts+15948)
    .incbin "assets/anim/scripts.bin", $3D67, $11
    .addr .loword(Anim_Scripts+15957)
    .incbin "assets/anim/scripts.bin", $3D7A, $60
    .addr .loword(Anim_Scripts+15933)
    .incbin "assets/anim/scripts.bin", $3DDC, $27
    .addr .loword(Anim_Scripts+15948)
    .incbin "assets/anim/scripts.bin", $3E05, $27
    .addr .loword(Anim_Scripts+15957)
    .incbin "assets/anim/scripts.bin", $3E2E, $DB
    .addr .loword(Anim_Scripts+36365)
    .incbin "assets/anim/scripts.bin", $3F0B, $26
    .addr .loword(Anim_Scripts+36365)
    .incbin "assets/anim/scripts.bin", $3F33, $1E
    .addr .loword(Anim_Scripts+36365)
    .incbin "assets/anim/scripts.bin", $3F53, $2
    .addr .loword(Anim_Scripts+15360)
    .incbin "assets/anim/scripts.bin", $3F57, $3
    .addr .loword(Anim_Scripts+15367)
    .incbin "assets/anim/scripts.bin", $3F5C, $3
    .addr .loword(Anim_Scripts+15374)
    .incbin "assets/anim/scripts.bin", $3F61, $5
    .addr .loword(Anim_Scripts+15360)
    .incbin "assets/anim/scripts.bin", $3F68, $4
    .addr .loword(Anim_Scripts+15367)
    .incbin "assets/anim/scripts.bin", $3F6E, $4
    .addr .loword(Anim_Scripts+15374)
    .incbin "assets/anim/scripts.bin", $3F74, $104
    .addr .loword(Anim_Scripts+16699)
    .incbin "assets/anim/scripts.bin", $407A, $11
    .addr .loword(Anim_Scripts+16718)
    .incbin "assets/anim/scripts.bin", $408D, $11
    .addr .loword(Anim_Scripts+16735)
    .incbin "assets/anim/scripts.bin", $40A0, $38
    .addr .loword(Anim_Scripts+16699)
    .incbin "assets/anim/scripts.bin", $40DA, $27
    .addr .loword(Anim_Scripts+16718)
    .incbin "assets/anim/scripts.bin", $4103, $27
    .addr .loword(Anim_Scripts+16735)
    .incbin "assets/anim/scripts.bin", $412C, $DF
    .addr .loword(Anim_Scripts+28943)
    .incbin "assets/anim/scripts.bin", $420D, $26
    .addr .loword(Anim_Scripts+28943)
    .incbin "assets/anim/scripts.bin", $4235, $1E
    .addr .loword(Anim_Scripts+28943)
    .incbin "assets/anim/scripts.bin", $4255, $2
    .addr .loword(Anim_Scripts+16257)
    .incbin "assets/anim/scripts.bin", $4259, $3
    .addr .loword(Anim_Scripts+16264)
    .incbin "assets/anim/scripts.bin", $425E, $3
    .addr .loword(Anim_Scripts+16271)
    .incbin "assets/anim/scripts.bin", $4263, $5
    .addr .loword(Anim_Scripts+16257)
    .incbin "assets/anim/scripts.bin", $426A, $4
    .addr .loword(Anim_Scripts+16264)
    .incbin "assets/anim/scripts.bin", $4270, $4
    .addr .loword(Anim_Scripts+16271)
    .incbin "assets/anim/scripts.bin", $4276, $102
    .addr .loword(Anim_Scripts+17453)
    .incbin "assets/anim/scripts.bin", $437A, $9
    .addr .loword(Anim_Scripts+17472)
    .incbin "assets/anim/scripts.bin", $4385, $9
    .addr .loword(Anim_Scripts+17491)
    .incbin "assets/anim/scripts.bin", $4390, $3A
    .addr .loword(Anim_Scripts+17453)
    .incbin "assets/anim/scripts.bin", $43CC, $27
    .addr .loword(Anim_Scripts+17472)
    .incbin "assets/anim/scripts.bin", $43F5, $27
    .addr .loword(Anim_Scripts+17491)
    .incbin "assets/anim/scripts.bin", $441E, $E3
    .addr .loword(Anim_Scripts+30904)
    .incbin "assets/anim/scripts.bin", $4503, $26
    .addr .loword(Anim_Scripts+30904)
    .incbin "assets/anim/scripts.bin", $452B, $1E
    .addr .loword(Anim_Scripts+30904)
    .incbin "assets/anim/scripts.bin", $454B, $2
    .addr .loword(Anim_Scripts+17027)
    .incbin "assets/anim/scripts.bin", $454F, $3
    .addr .loword(Anim_Scripts+17038)
    .incbin "assets/anim/scripts.bin", $4554, $3
    .addr .loword(Anim_Scripts+17049)
    .incbin "assets/anim/scripts.bin", $4559, $39
    .addr .loword(Anim_Scripts+17794)
    .incbin "assets/anim/scripts.bin", $4594, $6
    .addr .loword(Anim_Scripts+17794)
    .incbin "assets/anim/scripts.bin", $459C, $6
    .addr .loword(Anim_Scripts+17794)
    .incbin "assets/anim/scripts.bin", $45A4, $6
    .addr .loword(Anim_Scripts+31737)
    .incbin "assets/anim/scripts.bin", $45AC, $6
    .addr .loword(Anim_Scripts+31737)
    .incbin "assets/anim/scripts.bin", $45B4, $6
    .addr .loword(Anim_Scripts+31737)
    .incbin "assets/anim/scripts.bin", $45BC, $15
    .addr .loword(Anim_Scripts+17794)
    .incbin "assets/anim/scripts.bin", $45D3, $6
    .addr .loword(Anim_Scripts+17794)
    .incbin "assets/anim/scripts.bin", $45DB, $6
    .addr .loword(Anim_Scripts+17794)
    .incbin "assets/anim/scripts.bin", $45E3, $6
    .addr .loword(Anim_Scripts+17794)
    .incbin "assets/anim/scripts.bin", $45EB, $6
    .addr .loword(Anim_Scripts+17794)
    .incbin "assets/anim/scripts.bin", $45F3, $13
    .addr .loword(Anim_Scripts+18101)
    .incbin "assets/anim/scripts.bin", $4608, $11
    .addr .loword(Anim_Scripts+18101)
    .incbin "assets/anim/scripts.bin", $461B, $19
    .addr .loword(Anim_Scripts+18101)
    .incbin "assets/anim/scripts.bin", $4636, $23
    .addr .loword(Anim_Scripts+18101)
    .incbin "assets/anim/scripts.bin", $465B, $23
    .addr .loword(Anim_Scripts+18101)
    .incbin "assets/anim/scripts.bin", $4680, $23
    .addr .loword(Anim_Scripts+18101)
    .incbin "assets/anim/scripts.bin", $46A5, $AE
    .addr .loword(Anim_Scripts+31503)
    .incbin "assets/anim/scripts.bin", $4755, $26
    .addr .loword(Anim_Scripts+31503)
    .incbin "assets/anim/scripts.bin", $477D, $1E
    .addr .loword(Anim_Scripts+31503)
    .incbin "assets/anim/scripts.bin", $479D, $2
    .addr .loword(Anim_Scripts+17794)
    .incbin "assets/anim/scripts.bin", $47A1, $14
    .addr .loword(Anim_Scripts+18101)
    .incbin "assets/anim/scripts.bin", $47B7, $15
    .addr .loword(Anim_Scripts+32929)
    .incbin "assets/anim/scripts.bin", $47CE, $6
    .addr .loword(Anim_Scripts+32929)
    .incbin "assets/anim/scripts.bin", $47D6, $6
    .addr .loword(Anim_Scripts+32929)
    .incbin "assets/anim/scripts.bin", $47DE, $2F
    .addr .loword(Anim_Scripts+18360)
    .incbin "assets/anim/scripts.bin", $480F, $6
    .addr .loword(Anim_Scripts+18360)
    .incbin "assets/anim/scripts.bin", $4817, $6
    .addr .loword(Anim_Scripts+18360)
    .incbin "assets/anim/scripts.bin", $481F, $6
    .addr .loword(Anim_Scripts+18360)
    .incbin "assets/anim/scripts.bin", $4827, $6
    .addr .loword(Anim_Scripts+18360)
    .incbin "assets/anim/scripts.bin", $482F, $6
    .addr .loword(Anim_Scripts+18360)
    .incbin "assets/anim/scripts.bin", $4837, $B
    .addr .loword(Anim_Scripts+18673)
    .incbin "assets/anim/scripts.bin", $4844, $11
    .addr .loword(Anim_Scripts+18673)
    .incbin "assets/anim/scripts.bin", $4857, $19
    .addr .loword(Anim_Scripts+18673)
    .incbin "assets/anim/scripts.bin", $4872, $23
    .addr .loword(Anim_Scripts+18673)
    .incbin "assets/anim/scripts.bin", $4897, $23
    .addr .loword(Anim_Scripts+18673)
    .incbin "assets/anim/scripts.bin", $48BC, $23
    .addr .loword(Anim_Scripts+18673)
    .incbin "assets/anim/scripts.bin", $48E1, $6B
    .addr .loword(Anim_Scripts+18360)
    .incbin "assets/anim/scripts.bin", $494E, $14
    .addr .loword(Anim_Scripts+18673)
    .incbin "assets/anim/scripts.bin", $4964, $167
    .addr .loword(Anim_Scripts+19283)
    .incbin "assets/anim/scripts.bin", $4ACD, $17
    .addr .loword(Anim_Scripts+19283)
    .incbin "assets/anim/scripts.bin", $4AE6, $1D
    .addr .loword(Anim_Scripts+19283)
    .incbin "assets/anim/scripts.bin", $4B05, $1D
    .addr .loword(Anim_Scripts+19283)
    .incbin "assets/anim/scripts.bin", $4B24, $1D
    .addr .loword(Anim_Scripts+19283)
    .incbin "assets/anim/scripts.bin", $4B43, $90
    .addr .loword(Anim_Scripts+18789)
    .incbin "assets/anim/scripts.bin", $4BD5, $3
    .addr .loword(Anim_Scripts+18800)
    .incbin "assets/anim/scripts.bin", $4BDA, $3
    .addr .loword(Anim_Scripts+18811)
    .incbin "assets/anim/scripts.bin", $4BDF, $22
    .addr .loword(Anim_Scripts+19283)
    .incbin "assets/anim/scripts.bin", $4C03, $190
    .addr .loword(Anim_Scripts+19988)
    .incbin "assets/anim/scripts.bin", $4D95, $31
    .addr .loword(Anim_Scripts+19988)
    .incbin "assets/anim/scripts.bin", $4DC8, $1C
    .addr .loword(Anim_Scripts+19988)
    .incbin "assets/anim/scripts.bin", $4DE6, $1C
    .addr .loword(Anim_Scripts+19988)
    .incbin "assets/anim/scripts.bin", $4E04, $B2
    .addr .loword(Anim_Scripts+30514)
    .incbin "assets/anim/scripts.bin", $4EB8, $26
    .addr .loword(Anim_Scripts+30514)
    .incbin "assets/anim/scripts.bin", $4EE0, $1E
    .addr .loword(Anim_Scripts+30514)
    .incbin "assets/anim/scripts.bin", $4F00, $2
    .addr .loword(Anim_Scripts+19460)
    .incbin "assets/anim/scripts.bin", $4F04, $E
    .addr .loword(Anim_Scripts+19460)
    .incbin "assets/anim/scripts.bin", $4F14, $11
    .addr .loword(Anim_Scripts+33648)
    .incbin "assets/anim/scripts.bin", $4F27, $6
    .addr .loword(Anim_Scripts+33648)
    .incbin "assets/anim/scripts.bin", $4F2F, $6
    .addr .loword(Anim_Scripts+33648)
    .incbin "assets/anim/scripts.bin", $4F37, $6
    .addr .loword(Anim_Scripts+33648)
    .incbin "assets/anim/scripts.bin", $4F3F, $6
    .addr .loword(Anim_Scripts+33648)
    .incbin "assets/anim/scripts.bin", $4F47, $6
    .addr .loword(Anim_Scripts+33648)
    .incbin "assets/anim/scripts.bin", $4F4F, $D
    .addr .loword(Anim_Scripts+33656)
    .incbin "assets/anim/scripts.bin", $4F5E, $6
    .addr .loword(Anim_Scripts+33656)
    .incbin "assets/anim/scripts.bin", $4F66, $6
    .addr .loword(Anim_Scripts+33656)
    .incbin "assets/anim/scripts.bin", $4F6E, $6
    .addr .loword(Anim_Scripts+33656)
    .incbin "assets/anim/scripts.bin", $4F76, $6
    .addr .loword(Anim_Scripts+33656)
    .incbin "assets/anim/scripts.bin", $4F7E, $6
    .addr .loword(Anim_Scripts+33656)
    .incbin "assets/anim/scripts.bin", $4F86, $1F
    .addr .loword(Anim_Scripts+20487)
    .incbin "assets/anim/scripts.bin", $4FA7, $25
    .addr .loword(Anim_Scripts+20487)
    .incbin "assets/anim/scripts.bin", $4FCE, $13
    .addr .loword(Anim_Scripts+20487)
    .incbin "assets/anim/scripts.bin", $4FE3, $13
    .addr .loword(Anim_Scripts+20487)
    .incbin "assets/anim/scripts.bin", $4FF8, $A1
    .addr .loword(Anim_Scripts+34551)
    .incbin "assets/anim/scripts.bin", $509B, $26
    .addr .loword(Anim_Scripts+34551)
    .incbin "assets/anim/scripts.bin", $50C3, $1E
    .addr .loword(Anim_Scripts+34551)
    .incbin "assets/anim/scripts.bin", $50E3, $2
    .addr .loword(Anim_Scripts+20245)
    .incbin "assets/anim/scripts.bin", $50E7, $30
    .addr .loword(Anim_Scripts+20726)
    .incbin "assets/anim/scripts.bin", $5119, $5
    .addr .loword(Anim_Scripts+20741)
    .incbin "assets/anim/scripts.bin", $5120, $5
    .addr .loword(Anim_Scripts+20741)
    .incbin "assets/anim/scripts.bin", $5127, $3
    .addr .loword(Anim_Scripts+31257)
    .incbin "assets/anim/scripts.bin", $512C, $3
    .addr .loword(Anim_Scripts+31268)
    .incbin "assets/anim/scripts.bin", $5131, $2
    .addr .loword(Anim_Scripts+31090)
    .incbin "assets/anim/scripts.bin", $5135, $2
    .addr .loword(Anim_Scripts+31257)
    .incbin "assets/anim/scripts.bin", $5139, $3
    .addr .loword(Anim_Scripts+31268)
    .incbin "assets/anim/scripts.bin", $513E, $2
    .addr .loword(Anim_Scripts+31090)
    .incbin "assets/anim/scripts.bin", $5142, $2
    .addr .loword(Anim_Scripts+31257)
    .incbin "assets/anim/scripts.bin", $5146, $3
    .addr .loword(Anim_Scripts+31268)
    .incbin "assets/anim/scripts.bin", $514B, $2
    .addr .loword(Anim_Scripts+31090)
    .incbin "assets/anim/scripts.bin", $514F, $4
    .addr .loword(Anim_Scripts+20726)
    .incbin "assets/anim/scripts.bin", $5155, $5
    .addr .loword(Anim_Scripts+20741)
    .incbin "assets/anim/scripts.bin", $515C, $5
    .addr .loword(Anim_Scripts+20741)
    .incbin "assets/anim/scripts.bin", $5163, $5
    .addr .loword(Anim_Scripts+20726)
    .incbin "assets/anim/scripts.bin", $516A, $5
    .addr .loword(Anim_Scripts+20741)
    .incbin "assets/anim/scripts.bin", $5171, $5
    .addr .loword(Anim_Scripts+20741)
    .incbin "assets/anim/scripts.bin", $5178, $20
    .addr .loword(Anim_Scripts+20998)
    .incbin "assets/anim/scripts.bin", $519A, $D
    .addr .loword(Anim_Scripts+21031)
    .incbin "assets/anim/scripts.bin", $51A9, $28
    .addr .loword(Anim_Scripts+20998)
    .incbin "assets/anim/scripts.bin", $51D3, $10
    .addr .loword(Anim_Scripts+21031)
    .incbin "assets/anim/scripts.bin", $51E5, $10
    .addr .loword(Anim_Scripts+21031)
    .incbin "assets/anim/scripts.bin", $51F7, $9A
    .addr .loword(Anim_Scripts+20726)
    .incbin "assets/anim/scripts.bin", $5293, $3
    .addr .loword(Anim_Scripts+20741)
    .incbin "assets/anim/scripts.bin", $5298, $8C
    .addr .loword(Anim_Scripts+21460)
    .incbin "assets/anim/scripts.bin", $5326, $11
    .addr .loword(Anim_Scripts+21460)
    .incbin "assets/anim/scripts.bin", $5339, $18
    .addr .loword(Anim_Scripts+21460)
    .incbin "assets/anim/scripts.bin", $5353, $18
    .addr .loword(Anim_Scripts+21460)
    .incbin "assets/anim/scripts.bin", $536D, $1B
    .addr .loword(Anim_Scripts+21460)
    .incbin "assets/anim/scripts.bin", $538A, $1B
    .addr .loword(Anim_Scripts+21460)
    .incbin "assets/anim/scripts.bin", $53A7, $1B
    .addr .loword(Anim_Scripts+21460)
    .incbin "assets/anim/scripts.bin", $53C4, $A3
    .addr .loword(Anim_Scripts+21460)
    .incbin "assets/anim/scripts.bin", $5469, $1D
    .addr .loword(Anim_Scripts+32686)
    .incbin "assets/anim/scripts.bin", $5488, $5
    .addr .loword(Anim_Scripts+32686)
    .incbin "assets/anim/scripts.bin", $548F, $5
    .addr .loword(Anim_Scripts+32686)
    .incbin "assets/anim/scripts.bin", $5496, $5
    .addr .loword(Anim_Scripts+32686)
    .incbin "assets/anim/scripts.bin", $549D, $5
    .addr .loword(Anim_Scripts+32686)
    .incbin "assets/anim/scripts.bin", $54A4, $5
    .addr .loword(Anim_Scripts+32686)
    .incbin "assets/anim/scripts.bin", $54AB, $6
    .addr .loword(Anim_Scripts+21610)
    .incbin "assets/anim/scripts.bin", $54B3, $6
    .addr .loword(Anim_Scripts+21610)
    .incbin "assets/anim/scripts.bin", $54BB, $6
    .addr .loword(Anim_Scripts+21622)
    .incbin "assets/anim/scripts.bin", $54C3, $6
    .addr .loword(Anim_Scripts+21610)
    .incbin "assets/anim/scripts.bin", $54CB, $6
    .addr .loword(Anim_Scripts+21610)
    .incbin "assets/anim/scripts.bin", $54D3, $6
    .addr .loword(Anim_Scripts+21622)
    .incbin "assets/anim/scripts.bin", $54DB, $12
    .addr .loword(Anim_Scripts+21933)
    .incbin "assets/anim/scripts.bin", $54EF, $11
    .addr .loword(Anim_Scripts+21933)
    .incbin "assets/anim/scripts.bin", $5502, $1E
    .addr .loword(Anim_Scripts+21933)
    .incbin "assets/anim/scripts.bin", $5522, $27
    .addr .loword(Anim_Scripts+21933)
    .incbin "assets/anim/scripts.bin", $554B, $27
    .addr .loword(Anim_Scripts+21933)
    .incbin "assets/anim/scripts.bin", $5574, $27
    .addr .loword(Anim_Scripts+21933)
    .incbin "assets/anim/scripts.bin", $559D, $70
    .addr .loword(Anim_Scripts+21610)
    .incbin "assets/anim/scripts.bin", $560F, $3
    .addr .loword(Anim_Scripts+21622)
    .incbin "assets/anim/scripts.bin", $5614, $14
    .addr .loword(Anim_Scripts+21933)
    .incbin "assets/anim/scripts.bin", $562A, $13
    .addr .loword(Anim_Scripts+22059)
    .incbin "assets/anim/scripts.bin", $563F, $5
    .addr .loword(Anim_Scripts+22059)
    .incbin "assets/anim/scripts.bin", $5646, $5
    .addr .loword(Anim_Scripts+22059)
    .incbin "assets/anim/scripts.bin", $564D, $5
    .addr .loword(Anim_Scripts+32351)
    .incbin "assets/anim/scripts.bin", $5654, $4
    .addr .loword(Anim_Scripts+32351)
    .incbin "assets/anim/scripts.bin", $565A, $4
    .addr .loword(Anim_Scripts+32351)
    .incbin "assets/anim/scripts.bin", $5660, $4
    .addr .loword(Anim_Scripts+22059)
    .incbin "assets/anim/scripts.bin", $5666, $5
    .addr .loword(Anim_Scripts+22059)
    .incbin "assets/anim/scripts.bin", $566D, $5
    .addr .loword(Anim_Scripts+22059)
    .incbin "assets/anim/scripts.bin", $5674, $5
    .addr .loword(Anim_Scripts+22059)
    .incbin "assets/anim/scripts.bin", $567B, $5
    .addr .loword(Anim_Scripts+22059)
    .incbin "assets/anim/scripts.bin", $5682, $5
    .addr .loword(Anim_Scripts+22059)
    .incbin "assets/anim/scripts.bin", $5689, $27
    .addr .loword(Anim_Scripts+22345)
    .incbin "assets/anim/scripts.bin", $56B2, $36
    .addr .loword(Anim_Scripts+22345)
    .incbin "assets/anim/scripts.bin", $56EA, $26
    .addr .loword(Anim_Scripts+22345)
    .incbin "assets/anim/scripts.bin", $5712, $26
    .addr .loword(Anim_Scripts+22345)
    .incbin "assets/anim/scripts.bin", $573A, $63
    .addr .loword(Anim_Scripts+32365)
    .incbin "assets/anim/scripts.bin", $579F, $26
    .addr .loword(Anim_Scripts+32365)
    .incbin "assets/anim/scripts.bin", $57C7, $1E
    .addr .loword(Anim_Scripts+32365)
    .incbin "assets/anim/scripts.bin", $57E7, $2
    .addr .loword(Anim_Scripts+22059)
    .incbin "assets/anim/scripts.bin", $57EB, $61
    .addr .loword(Anim_Scripts+22522)
    .incbin "assets/anim/scripts.bin", $584E, $7
    .addr .loword(Anim_Scripts+22522)
    .incbin "assets/anim/scripts.bin", $5857, $7
    .addr .loword(Anim_Scripts+22522)
    .incbin "assets/anim/scripts.bin", $5860, $7
    .addr .loword(Anim_Scripts+22522)
    .incbin "assets/anim/scripts.bin", $5869, $20
    .addr .loword(Anim_Scripts+22764)
    .incbin "assets/anim/scripts.bin", $588B, $2A
    .addr .loword(Anim_Scripts+22764)
    .incbin "assets/anim/scripts.bin", $58B7, $11
    .addr .loword(Anim_Scripts+22764)
    .incbin "assets/anim/scripts.bin", $58CA, $11
    .addr .loword(Anim_Scripts+22764)
    .incbin "assets/anim/scripts.bin", $58DD, $5C
    .addr .loword(Anim_Scripts+32058)
    .incbin "assets/anim/scripts.bin", $593B, $26
    .addr .loword(Anim_Scripts+32058)
    .incbin "assets/anim/scripts.bin", $5963, $1E
    .addr .loword(Anim_Scripts+32058)
    .incbin "assets/anim/scripts.bin", $5983, $2
    .addr .loword(Anim_Scripts+22522)
    .incbin "assets/anim/scripts.bin", $5987, $C8
    .addr .loword(Anim_Scripts+23249)
    .incbin "assets/anim/scripts.bin", $5A51, $D
    .addr .loword(Anim_Scripts+23249)
    .incbin "assets/anim/scripts.bin", $5A60, $D
    .addr .loword(Anim_Scripts+23249)
    .incbin "assets/anim/scripts.bin", $5A6F, $25
    .addr .loword(Anim_Scripts+23249)
    .incbin "assets/anim/scripts.bin", $5A96, $14
    .addr .loword(Anim_Scripts+23279)
    .incbin "assets/anim/scripts.bin", $5AAC, $14
    .addr .loword(Anim_Scripts+23309)
    .incbin "assets/anim/scripts.bin", $5AC2, $FB
    .addr .loword(Anim_Scripts+30302)
    .incbin "assets/anim/scripts.bin", $5BBF, $26
    .addr .loword(Anim_Scripts+30302)
    .incbin "assets/anim/scripts.bin", $5BE7, $1E
    .addr .loword(Anim_Scripts+30302)
    .incbin "assets/anim/scripts.bin", $5C07, $2
    .addr .loword(Anim_Scripts+22934)
    .incbin "assets/anim/scripts.bin", $5C0B, $3
    .addr .loword(Anim_Scripts+22941)
    .incbin "assets/anim/scripts.bin", $5C10, $3
    .addr .loword(Anim_Scripts+22948)
    .incbin "assets/anim/scripts.bin", $5C15, $5
    .addr .loword(Anim_Scripts+22934)
    .incbin "assets/anim/scripts.bin", $5C1C, $4
    .addr .loword(Anim_Scripts+22941)
    .incbin "assets/anim/scripts.bin", $5C22, $4
    .addr .loword(Anim_Scripts+22948)
    .incbin "assets/anim/scripts.bin", $5C28, $2E
    .addr .loword(Anim_Scripts+23687)
    .incbin "assets/anim/scripts.bin", $5C58, $11
    .addr .loword(Anim_Scripts+23687)
    .incbin "assets/anim/scripts.bin", $5C6B, $9F
    .addr .loword(Anim_Scripts+23605)
    .incbin "assets/anim/scripts.bin", $5D0C, $3
    .addr .loword(Anim_Scripts+23612)
    .incbin "assets/anim/scripts.bin", $5D11, $3
    .addr .loword(Anim_Scripts+23619)
    .incbin "assets/anim/scripts.bin", $5D16, $5
    .addr .loword(Anim_Scripts+23605)
    .incbin "assets/anim/scripts.bin", $5D1D, $4
    .addr .loword(Anim_Scripts+23612)
    .incbin "assets/anim/scripts.bin", $5D23, $4
    .addr .loword(Anim_Scripts+23619)
    .incbin "assets/anim/scripts.bin", $5D29, $1D
    .addr .loword(Anim_Scripts+23862)
    .incbin "assets/anim/scripts.bin", $5D48, $6
    .addr .loword(Anim_Scripts+23862)
    .incbin "assets/anim/scripts.bin", $5D50, $6
    .addr .loword(Anim_Scripts+23868)
    .incbin "assets/anim/scripts.bin", $5D58, $6
    .addr .loword(Anim_Scripts+23862)
    .incbin "assets/anim/scripts.bin", $5D60, $6
    .addr .loword(Anim_Scripts+23862)
    .incbin "assets/anim/scripts.bin", $5D68, $6
    .addr .loword(Anim_Scripts+23868)
    .incbin "assets/anim/scripts.bin", $5D70, $6
    .addr .loword(Anim_Scripts+23862)
    .incbin "assets/anim/scripts.bin", $5D78, $6
    .addr .loword(Anim_Scripts+23862)
    .incbin "assets/anim/scripts.bin", $5D80, $6
    .addr .loword(Anim_Scripts+23868)
    .incbin "assets/anim/scripts.bin", $5D88, $6
    .addr .loword(Anim_Scripts+23862)
    .incbin "assets/anim/scripts.bin", $5D90, $6
    .addr .loword(Anim_Scripts+23862)
    .incbin "assets/anim/scripts.bin", $5D98, $6
    .addr .loword(Anim_Scripts+23868)
    .incbin "assets/anim/scripts.bin", $5DA0, $C
    .addr .loword(Anim_Scripts+24160)
    .incbin "assets/anim/scripts.bin", $5DAE, $9
    .addr .loword(Anim_Scripts+24160)
    .incbin "assets/anim/scripts.bin", $5DB9, $1A
    .addr .loword(Anim_Scripts+24160)
    .incbin "assets/anim/scripts.bin", $5DD5, $27
    .addr .loword(Anim_Scripts+24160)
    .incbin "assets/anim/scripts.bin", $5DFE, $27
    .addr .loword(Anim_Scripts+24160)
    .incbin "assets/anim/scripts.bin", $5E27, $27
    .addr .loword(Anim_Scripts+24160)
    .incbin "assets/anim/scripts.bin", $5E50, $89
    .addr .loword(Anim_Scripts+23862)
    .incbin "assets/anim/scripts.bin", $5EDB, $14
    .addr .loword(Anim_Scripts+24160)
    .incbin "assets/anim/scripts.bin", $5EF1, $C
    .addr .loword(Anim_Scripts+32805)
    .incbin "assets/anim/scripts.bin", $5EFF, $4
    .addr .loword(Anim_Scripts+32805)
    .incbin "assets/anim/scripts.bin", $5F05, $4
    .addr .loword(Anim_Scripts+32805)
    .incbin "assets/anim/scripts.bin", $5F0B, $4
    .addr .loword(Anim_Scripts+32805)
    .incbin "assets/anim/scripts.bin", $5F11, $4
    .addr .loword(Anim_Scripts+32805)
    .incbin "assets/anim/scripts.bin", $5F17, $4
    .addr .loword(Anim_Scripts+32805)
    .incbin "assets/anim/scripts.bin", $5F1D, $4
    .addr .loword(Anim_Scripts+24306)
    .incbin "assets/anim/scripts.bin", $5F23, $5
    .addr .loword(Anim_Scripts+24306)
    .incbin "assets/anim/scripts.bin", $5F2A, $5
    .addr .loword(Anim_Scripts+24306)
    .incbin "assets/anim/scripts.bin", $5F31, $5
    .addr .loword(Anim_Scripts+24306)
    .incbin "assets/anim/scripts.bin", $5F38, $5
    .addr .loword(Anim_Scripts+24306)
    .incbin "assets/anim/scripts.bin", $5F3F, $5
    .addr .loword(Anim_Scripts+24306)
    .incbin "assets/anim/scripts.bin", $5F46, $A
    .addr .loword(Anim_Scripts+24583)
    .incbin "assets/anim/scripts.bin", $5F52, $5
    .addr .loword(Anim_Scripts+24583)
    .incbin "assets/anim/scripts.bin", $5F59, $22
    .addr .loword(Anim_Scripts+24583)
    .incbin "assets/anim/scripts.bin", $5F7D, $27
    .addr .loword(Anim_Scripts+24583)
    .incbin "assets/anim/scripts.bin", $5FA6, $27
    .addr .loword(Anim_Scripts+24583)
    .incbin "assets/anim/scripts.bin", $5FCF, $27
    .addr .loword(Anim_Scripts+24583)
    .incbin "assets/anim/scripts.bin", $5FF8, $71
    .addr .loword(Anim_Scripts+24306)
    .incbin "assets/anim/scripts.bin", $606B, $14
    .addr .loword(Anim_Scripts+24583)
    .incbin "assets/anim/scripts.bin", $6081, $148
    .addr .loword(Anim_Scripts+25092)
    .incbin "assets/anim/scripts.bin", $61CB, $13
    .addr .loword(Anim_Scripts+25103)
    .incbin "assets/anim/scripts.bin", $61E0, $13
    .addr .loword(Anim_Scripts+25114)
    .incbin "assets/anim/scripts.bin", $61F5, $D2
    .addr .loword(Anim_Scripts+32252)
    .incbin "assets/anim/scripts.bin", $62C9, $26
    .addr .loword(Anim_Scripts+32252)
    .incbin "assets/anim/scripts.bin", $62F1, $1E
    .addr .loword(Anim_Scripts+32252)
    .incbin "assets/anim/scripts.bin", $6311, $2
    .addr .loword(Anim_Scripts+24706)
    .incbin "assets/anim/scripts.bin", $6315, $3
    .addr .loword(Anim_Scripts+24713)
    .incbin "assets/anim/scripts.bin", $631A, $3
    .addr .loword(Anim_Scripts+24720)
    .incbin "assets/anim/scripts.bin", $631F, $5
    .addr .loword(Anim_Scripts+24706)
    .incbin "assets/anim/scripts.bin", $6326, $4
    .addr .loword(Anim_Scripts+24713)
    .incbin "assets/anim/scripts.bin", $632C, $4
    .addr .loword(Anim_Scripts+24720)
    .incbin "assets/anim/scripts.bin", $6332, $16B
    .addr .loword(Anim_Scripts+25906)
    .incbin "assets/anim/scripts.bin", $649F, $38
    .addr .loword(Anim_Scripts+25906)
    .incbin "assets/anim/scripts.bin", $64D9, $23
    .addr .loword(Anim_Scripts+25906)
    .incbin "assets/anim/scripts.bin", $64FE, $23
    .addr .loword(Anim_Scripts+25906)
    .incbin "assets/anim/scripts.bin", $6523, $BF
    .addr .loword(Anim_Scripts+35799)
    .incbin "assets/anim/scripts.bin", $65E4, $26
    .addr .loword(Anim_Scripts+35799)
    .incbin "assets/anim/scripts.bin", $660C, $1E
    .addr .loword(Anim_Scripts+35799)
    .incbin "assets/anim/scripts.bin", $662C, $2
    .addr .loword(Anim_Scripts+25407)
    .incbin "assets/anim/scripts.bin", $6630, $3
    .addr .loword(Anim_Scripts+25414)
    .incbin "assets/anim/scripts.bin", $6635, $3
    .addr .loword(Anim_Scripts+25421)
    .incbin "assets/anim/scripts.bin", $663A, $5
    .addr .loword(Anim_Scripts+25407)
    .incbin "assets/anim/scripts.bin", $6641, $4
    .addr .loword(Anim_Scripts+25414)
    .incbin "assets/anim/scripts.bin", $6647, $4
    .addr .loword(Anim_Scripts+25421)
    .incbin "assets/anim/scripts.bin", $664D, $19
    .addr .loword(Anim_Scripts+26202)
    .incbin "assets/anim/scripts.bin", $6668, $6
    .addr .loword(Anim_Scripts+26202)
    .incbin "assets/anim/scripts.bin", $6670, $6
    .addr .loword(Anim_Scripts+26202)
    .incbin "assets/anim/scripts.bin", $6678, $29
    .addr .loword(Anim_Scripts+26202)
    .incbin "assets/anim/scripts.bin", $66A3, $6
    .addr .loword(Anim_Scripts+26202)
    .incbin "assets/anim/scripts.bin", $66AB, $6
    .addr .loword(Anim_Scripts+26202)
    .incbin "assets/anim/scripts.bin", $66B3, $6
    .addr .loword(Anim_Scripts+26202)
    .incbin "assets/anim/scripts.bin", $66BB, $6
    .addr .loword(Anim_Scripts+26202)
    .incbin "assets/anim/scripts.bin", $66C3, $6
    .addr .loword(Anim_Scripts+26202)
    .incbin "assets/anim/scripts.bin", $66CB, $A
    .addr .loword(Anim_Scripts+26513)
    .incbin "assets/anim/scripts.bin", $66D7, $11
    .addr .loword(Anim_Scripts+26513)
    .incbin "assets/anim/scripts.bin", $66EA, $1A
    .addr .loword(Anim_Scripts+26513)
    .incbin "assets/anim/scripts.bin", $6706, $27
    .addr .loword(Anim_Scripts+26513)
    .incbin "assets/anim/scripts.bin", $672F, $27
    .addr .loword(Anim_Scripts+26513)
    .incbin "assets/anim/scripts.bin", $6758, $27
    .addr .loword(Anim_Scripts+26513)
    .incbin "assets/anim/scripts.bin", $6781, $97
    .addr .loword(Anim_Scripts+26202)
    .incbin "assets/anim/scripts.bin", $681A, $14
    .addr .loword(Anim_Scripts+26513)
    .incbin "assets/anim/scripts.bin", $6830, $4F
    .addr .loword(Anim_Scripts+33479)
    .incbin "assets/anim/scripts.bin", $6881, $7
    .addr .loword(Anim_Scripts+32960)
    .incbin "assets/anim/scripts.bin", $688A, $A
    .addr .loword(Anim_Scripts+33479)
    .incbin "assets/anim/scripts.bin", $6896, $7
    .addr .loword(Anim_Scripts+32970)
    .incbin "assets/anim/scripts.bin", $689F, $A
    .addr .loword(Anim_Scripts+33479)
    .incbin "assets/anim/scripts.bin", $68AB, $7
    .addr .loword(Anim_Scripts+32980)
    .incbin "assets/anim/scripts.bin", $68B4, $7F
    .addr .loword(Anim_Scripts+27084)
    .incbin "assets/anim/scripts.bin", $6935, $36
    .addr .loword(Anim_Scripts+27084)
    .incbin "assets/anim/scripts.bin", $696D, $26
    .addr .loword(Anim_Scripts+27084)
    .incbin "assets/anim/scripts.bin", $6995, $26
    .addr .loword(Anim_Scripts+27084)
    .incbin "assets/anim/scripts.bin", $69BD, $A9
    .addr .loword(Anim_Scripts+33527)
    .incbin "assets/anim/scripts.bin", $6A68, $26
    .addr .loword(Anim_Scripts+33527)
    .incbin "assets/anim/scripts.bin", $6A90, $1E
    .addr .loword(Anim_Scripts+33527)
    .incbin "assets/anim/scripts.bin", $6AB0, $2
    .addr .loword(Anim_Scripts+26673)
    .incbin "assets/anim/scripts.bin", $6AB4, $3
    .addr .loword(Anim_Scripts+26680)
    .incbin "assets/anim/scripts.bin", $6AB9, $3
    .addr .loword(Anim_Scripts+26687)
    .incbin "assets/anim/scripts.bin", $6ABE, $5
    .addr .loword(Anim_Scripts+26673)
    .incbin "assets/anim/scripts.bin", $6AC5, $4
    .addr .loword(Anim_Scripts+26680)
    .incbin "assets/anim/scripts.bin", $6ACB, $4
    .addr .loword(Anim_Scripts+26687)
    .incbin "assets/anim/scripts.bin", $6AD1, $2C
    .addr .loword(Anim_Scripts+27588)
    .incbin "assets/anim/scripts.bin", $6AFF, $9
    .addr .loword(Anim_Scripts+27588)
    .incbin "assets/anim/scripts.bin", $6B0A, $9
    .addr .loword(Anim_Scripts+27588)
    .incbin "assets/anim/scripts.bin", $6B15, $236
    .addr .loword(Anim_Scripts+27634)
    .incbin "assets/anim/scripts.bin", $6D4D, $1
    .addr .loword(Anim_Scripts+27634)
    .incbin "assets/anim/scripts.bin", $6D50, $71
    .addr .loword(Anim_Scripts+28108)
    .incbin "assets/anim/scripts.bin", $6DC3, $1
    .addr .loword(Anim_Scripts+28108)
    .incbin "assets/anim/scripts.bin", $6DC6, $B3
    .addr .loword(Anim_Scripts+28523)
    .incbin "assets/anim/scripts.bin", $6E7B, $1
    .addr .loword(Anim_Scripts+28523)
    .incbin "assets/anim/scripts.bin", $6E7E, $1
    .addr .loword(Anim_Scripts+28523)
    .incbin "assets/anim/scripts.bin", $6E81, $1A
    .addr .loword(Anim_Scripts+28523)
    .incbin "assets/anim/scripts.bin", $6E9D, $1
    .addr .loword(Anim_Scripts+28523)
    .incbin "assets/anim/scripts.bin", $6EA0, $1
    .addr .loword(Anim_Scripts+28523)
    .incbin "assets/anim/scripts.bin", $6EA3, $1A
    .addr .loword(Anim_Scripts+28523)
    .incbin "assets/anim/scripts.bin", $6EBF, $1
    .addr .loword(Anim_Scripts+28523)
    .incbin "assets/anim/scripts.bin", $6EC2, $1
    .addr .loword(Anim_Scripts+28523)
    .incbin "assets/anim/scripts.bin", $6EC5, $1D
    .addr .loword(Anim_Scripts+28542)
    .incbin "assets/anim/scripts.bin", $6EE4, $1
    .addr .loword(Anim_Scripts+28542)
    .incbin "assets/anim/scripts.bin", $6EE7, $20
    .addr .loword(Anim_Scripts+28542)
    .incbin "assets/anim/scripts.bin", $6F09, $1
    .addr .loword(Anim_Scripts+28542)
    .incbin "assets/anim/scripts.bin", $6F0C, $20
    .addr .loword(Anim_Scripts+28542)
    .incbin "assets/anim/scripts.bin", $6F2E, $1
    .addr .loword(Anim_Scripts+28542)
    .incbin "assets/anim/scripts.bin", $6F31, $104
    .addr .loword(Anim_Scripts+28783)
    .incbin "assets/anim/scripts.bin", $7037, $1
    .addr .loword(Anim_Scripts+28783)
    .incbin "assets/anim/scripts.bin", $703A, $1
    .addr .loword(Anim_Scripts+28783)
    .incbin "assets/anim/scripts.bin", $703D, $1F
    .addr .loword(Anim_Scripts+28738)
    .incbin "assets/anim/scripts.bin", $705E, $C
    .addr .loword(Anim_Scripts+28738)
    .incbin "assets/anim/scripts.bin", $706C, $D
    .addr .loword(Anim_Scripts+16257)
    .incbin "assets/anim/scripts.bin", $707B, $2
    .addr .loword(Anim_Scripts+16264)
    .incbin "assets/anim/scripts.bin", $707F, $2
    .addr .loword(Anim_Scripts+16271)
    .incbin "assets/anim/scripts.bin", $7083, $49
    .addr .loword(Anim_Scripts+28923)
    .incbin "assets/anim/scripts.bin", $70CE, $4
    .addr .loword(Anim_Scripts+28923)
    .incbin "assets/anim/scripts.bin", $70D4, $4
    .addr .loword(Anim_Scripts+28923)
    .incbin "assets/anim/scripts.bin", $70DA, $4
    .addr .loword(Anim_Scripts+28923)
    .incbin "assets/anim/scripts.bin", $70E0, $1
    .addr .loword(Anim_Scripts+28923)
    .incbin "assets/anim/scripts.bin", $70E3, $42
    .addr .loword(Anim_Scripts+16699)
    .incbin "assets/anim/scripts.bin", $7127, $2
    .addr .loword(Anim_Scripts+29409)
    .incbin "assets/anim/scripts.bin", $712B, $9
    .addr .loword(Anim_Scripts+29409)
    .incbin "assets/anim/scripts.bin", $7136, $9
    .addr .loword(Anim_Scripts+29409)
    .incbin "assets/anim/scripts.bin", $7141, $222
    .addr .loword(Anim_Scripts+29809)
    .incbin "assets/anim/scripts.bin", $7365, $F
    .addr .loword(Anim_Scripts+29809)
    .incbin "assets/anim/scripts.bin", $7376, $F
    .addr .loword(Anim_Scripts+29809)
    .incbin "assets/anim/scripts.bin", $7387, $A0
    .addr .loword(Anim_Scripts+29832)
    .incbin "assets/anim/scripts.bin", $7429, $F
    .addr .loword(Anim_Scripts+29832)
    .incbin "assets/anim/scripts.bin", $743A, $F
    .addr .loword(Anim_Scripts+29832)
    .incbin "assets/anim/scripts.bin", $744B, $7D
    .addr .loword(Anim_Scripts+29961)
    .incbin "assets/anim/scripts.bin", $74CA, $1
    .addr .loword(Anim_Scripts+29961)
    .incbin "assets/anim/scripts.bin", $74CD, $1
    .addr .loword(Anim_Scripts+29961)
    .incbin "assets/anim/scripts.bin", $74D0, $6
    .addr .loword(Anim_Scripts+29887)
    .incbin "assets/anim/scripts.bin", $74D8, $4C
    .addr .loword(Anim_Scripts+23021)
    .incbin "assets/anim/scripts.bin", $7526, $1
    .addr .loword(Anim_Scripts+23021)
    .incbin "assets/anim/scripts.bin", $7529, $8
    .addr .loword(Anim_Scripts+23033)
    .incbin "assets/anim/scripts.bin", $7533, $1
    .addr .loword(Anim_Scripts+23033)
    .incbin "assets/anim/scripts.bin", $7536, $8
    .addr .loword(Anim_Scripts+23045)
    .incbin "assets/anim/scripts.bin", $7540, $1
    .addr .loword(Anim_Scripts+23045)
    .incbin "assets/anim/scripts.bin", $7543, $7E
    .addr .loword(Anim_Scripts+30287)
    .incbin "assets/anim/scripts.bin", $75C3, $F
    .addr .loword(Anim_Scripts+30287)
    .incbin "assets/anim/scripts.bin", $75D4, $F
    .addr .loword(Anim_Scripts+30287)
    .incbin "assets/anim/scripts.bin", $75E5, $8F
    .addr .loword(Anim_Scripts+23249)
    .incbin "assets/anim/scripts.bin", $7676, $D2
    .addr .loword(Anim_Scripts+19988)
    .incbin "assets/anim/scripts.bin", $774A, $2
    .addr .loword(Anim_Scripts+30882)
    .incbin "assets/anim/scripts.bin", $774E, $8
    .addr .loword(Anim_Scripts+30882)
    .incbin "assets/anim/scripts.bin", $7758, $6
    .addr .loword(Anim_Scripts+30882)
    .incbin "assets/anim/scripts.bin", $7760, $111
    .addr .loword(Anim_Scripts+17198)
    .incbin "assets/anim/scripts.bin", $7873, $1
    .addr .loword(Anim_Scripts+17198)
    .incbin "assets/anim/scripts.bin", $7876, $A
    .addr .loword(Anim_Scripts+17214)
    .incbin "assets/anim/scripts.bin", $7882, $1
    .addr .loword(Anim_Scripts+17214)
    .incbin "assets/anim/scripts.bin", $7885, $A
    .addr .loword(Anim_Scripts+17230)
    .incbin "assets/anim/scripts.bin", $7891, $1
    .addr .loword(Anim_Scripts+17230)
    .incbin "assets/anim/scripts.bin", $7894, $3A
    .addr .loword(Anim_Scripts+17453)
    .incbin "assets/anim/scripts.bin", $78D0, $126
    .addr .loword(Anim_Scripts+31285)
    .incbin "assets/anim/scripts.bin", $79F8, $1
    .addr .loword(Anim_Scripts+31285)
    .incbin "assets/anim/scripts.bin", $79FB, $1
    .addr .loword(Anim_Scripts+31285)
    .incbin "assets/anim/scripts.bin", $79FE, $1
    .addr .loword(Anim_Scripts+31285)
    .incbin "assets/anim/scripts.bin", $7A01, $60
    .addr .loword(Anim_Scripts+31490)
    .incbin "assets/anim/scripts.bin", $7A63, $8
    .addr .loword(Anim_Scripts+31490)
    .incbin "assets/anim/scripts.bin", $7A6D, $8
    .addr .loword(Anim_Scripts+31490)
    .incbin "assets/anim/scripts.bin", $7A77, $AE
    .addr .loword(Anim_Scripts+18101)
    .incbin "assets/anim/scripts.bin", $7B27, $45
    .addr .loword(Anim_Scripts+31578)
    .incbin "assets/anim/scripts.bin", $7B6E, $21
    .addr .loword(Anim_Scripts+31599)
    .incbin "assets/anim/scripts.bin", $7B91, $E
    .addr .loword(Anim_Scripts+23890)
    .incbin "assets/anim/scripts.bin", $7BA1, $1
    .addr .loword(Anim_Scripts+23890)
    .incbin "assets/anim/scripts.bin", $7BA4, $1
    .addr .loword(Anim_Scripts+23890)
    .incbin "assets/anim/scripts.bin", $7BA7, $1
    .addr .loword(Anim_Scripts+23890)
    .incbin "assets/anim/scripts.bin", $7BAA, $45
    .addr .loword(Anim_Scripts+31737)
    .incbin "assets/anim/scripts.bin", $7BF1, $1
    .addr .loword(Anim_Scripts+31737)
    .incbin "assets/anim/scripts.bin", $7BF4, $3A
    .addr .loword(Anim_Scripts+31897)
    .incbin "assets/anim/scripts.bin", $7C30, $1
    .addr .loword(Anim_Scripts+31897)
    .incbin "assets/anim/scripts.bin", $7C33, $1
    .addr .loword(Anim_Scripts+31897)
    .incbin "assets/anim/scripts.bin", $7C36, $11
    .addr .loword(Anim_Scripts+31897)
    .incbin "assets/anim/scripts.bin", $7C49, $1
    .addr .loword(Anim_Scripts+31897)
    .incbin "assets/anim/scripts.bin", $7C4C, $1
    .addr .loword(Anim_Scripts+31897)
    .incbin "assets/anim/scripts.bin", $7C4F, $11
    .addr .loword(Anim_Scripts+31897)
    .incbin "assets/anim/scripts.bin", $7C62, $1
    .addr .loword(Anim_Scripts+31897)
    .incbin "assets/anim/scripts.bin", $7C65, $1
    .addr .loword(Anim_Scripts+31897)
    .incbin "assets/anim/scripts.bin", $7C68, $5D
    .addr .loword(Anim_Scripts+32035)
    .incbin "assets/anim/scripts.bin", $7CC7, $4F
    .addr .loword(Anim_Scripts+32035)
    .incbin "assets/anim/scripts.bin", $7D18, $38
    .addr .loword(Anim_Scripts+22764)
    .incbin "assets/anim/scripts.bin", $7D52, $2
    .addr .loword(Anim_Scripts+24727)
    .incbin "assets/anim/scripts.bin", $7D56, $4
    .addr .loword(Anim_Scripts+24741)
    .incbin "assets/anim/scripts.bin", $7D5C, $4
    .addr .loword(Anim_Scripts+24755)
    .incbin "assets/anim/scripts.bin", $7D62, $B0
    .addr .loword(Anim_Scripts+25092)
    .incbin "assets/anim/scripts.bin", $7E14, $6F
    .addr .loword(Anim_Scripts+22345)
    .incbin "assets/anim/scripts.bin", $7E85, $168
    .addr .loword(Anim_Scripts+32805)
    .incbin "assets/anim/scripts.bin", $7FEF, $6
    .addr .loword(Anim_Scripts+32805)
    .incbin "assets/anim/scripts.bin", $7FF7, $6
    .addr .loword(Anim_Scripts+32805)
    .incbin "assets/anim/scripts.bin", $7FFF, $5B
    .addr .loword(Anim_Scripts+32929)
    .incbin "assets/anim/scripts.bin", $805C, $3
    .addr .loword(Anim_Scripts+32890)
    .incbin "assets/anim/scripts.bin", $8061, $5
    .addr .loword(Anim_Scripts+32929)
    .incbin "assets/anim/scripts.bin", $8068, $3
    .addr .loword(Anim_Scripts+32890)
    .incbin "assets/anim/scripts.bin", $806D, $5
    .addr .loword(Anim_Scripts+32929)
    .incbin "assets/anim/scripts.bin", $8074, $3
    .addr .loword(Anim_Scripts+32890)
    .incbin "assets/anim/scripts.bin", $8079, $48
    .addr .loword(Anim_Scripts+33500)
    .incbin "assets/anim/scripts.bin", $80C3, $8
    .addr .loword(Anim_Scripts+33500)
    .incbin "assets/anim/scripts.bin", $80CD, $8
    .addr .loword(Anim_Scripts+33500)
    .incbin "assets/anim/scripts.bin", $80D7, $109
    .addr .loword(Anim_Scripts+33365)
    .incbin "assets/anim/scripts.bin", $81E2, $10
    .addr .loword(Anim_Scripts+33365)
    .incbin "assets/anim/scripts.bin", $81F4, $A
    .addr .loword(Anim_Scripts+33365)
    .incbin "assets/anim/scripts.bin", $8200, $A
    .addr .loword(Anim_Scripts+33415)
    .incbin "assets/anim/scripts.bin", $820C, $E
    .addr .loword(Anim_Scripts+33415)
    .incbin "assets/anim/scripts.bin", $821C, $C
    .addr .loword(Anim_Scripts+33415)
    .incbin "assets/anim/scripts.bin", $822A, $E3
    .addr .loword(Anim_Scripts+27084)
    .incbin "assets/anim/scripts.bin", $830F, $8F
    .addr .loword(Anim_Scripts+33858)
    .incbin "assets/anim/scripts.bin", $83A0, $24
    .addr .loword(Anim_Scripts+33858)
    .incbin "assets/anim/scripts.bin", $83C6, $24
    .addr .loword(Anim_Scripts+33858)
    .incbin "assets/anim/scripts.bin", $83EC, $23
    .addr .loword(Anim_Scripts+33810)
    .incbin "assets/anim/scripts.bin", $8411, $1B
    .addr .loword(Anim_Scripts+33890)
    .incbin "assets/anim/scripts.bin", $842E, $1
    .addr .loword(Anim_Scripts+33890)
    .incbin "assets/anim/scripts.bin", $8431, $1
    .addr .loword(Anim_Scripts+33890)
    .incbin "assets/anim/scripts.bin", $8434, $1
    .addr .loword(Anim_Scripts+33890)
    .incbin "assets/anim/scripts.bin", $8437, $8
    .addr .loword(Anim_Scripts+33827)
    .incbin "assets/anim/scripts.bin", $8441, $63
    .addr .loword(Anim_Scripts+34032)
    .incbin "assets/anim/scripts.bin", $84A6, $1A
    .addr .loword(Anim_Scripts+34032)
    .incbin "assets/anim/scripts.bin", $84C2, $42
    .addr .loword(Anim_Scripts+34184)
    .incbin "assets/anim/scripts.bin", $8506, $1
    .addr .loword(Anim_Scripts+34200)
    .incbin "assets/anim/scripts.bin", $8509, $125
    .addr .loword(Anim_Scripts+34534)
    .incbin "assets/anim/scripts.bin", $8630, $15
    .addr .loword(Anim_Scripts+34534)
    .incbin "assets/anim/scripts.bin", $8647, $15
    .addr .loword(Anim_Scripts+34534)
    .incbin "assets/anim/scripts.bin", $865E, $15
    .addr .loword(Anim_Scripts+34534)
    .incbin "assets/anim/scripts.bin", $8675, $15
    .addr .loword(Anim_Scripts+34534)
    .incbin "assets/anim/scripts.bin", $868C, $15
    .addr .loword(Anim_Scripts+34534)
    .incbin "assets/anim/scripts.bin", $86A3, $6A
    .addr .loword(Anim_Scripts+20487)
    .incbin "assets/anim/scripts.bin", $870F, $87
    .addr .loword(Anim_Scripts+16257)
    .incbin "assets/anim/scripts.bin", $8798, $2
    .addr .loword(Anim_Scripts+16264)
    .incbin "assets/anim/scripts.bin", $879C, $2
    .addr .loword(Anim_Scripts+16271)
    .incbin "assets/anim/scripts.bin", $87A0, $231
    .addr .loword(Anim_Scripts+18789)
    .incbin "assets/anim/scripts.bin", $89D3, $5
    .addr .loword(Anim_Scripts+18800)
    .incbin "assets/anim/scripts.bin", $89DA, $5
    .addr .loword(Anim_Scripts+18811)
    .incbin "assets/anim/scripts.bin", $89E1, $51
    .addr .loword(Anim_Scripts+35548)
    .incbin "assets/anim/scripts.bin", $8A34, $12
    .addr .loword(Anim_Scripts+35563)
    .incbin "assets/anim/scripts.bin", $8A48, $12
    .addr .loword(Anim_Scripts+35578)
    .incbin "assets/anim/scripts.bin", $8A5C, $12
    .addr .loword(Anim_Scripts+35548)
    .incbin "assets/anim/scripts.bin", $8A70, $23
    .addr .loword(Anim_Scripts+35563)
    .incbin "assets/anim/scripts.bin", $8A95, $23
    .addr .loword(Anim_Scripts+35578)
    .incbin "assets/anim/scripts.bin", $8ABA, $7F
    .addr .loword(Anim_Scripts+35664)
    .incbin "assets/anim/scripts.bin", $8B3B, $1
    .addr .loword(Anim_Scripts+35664)
    .incbin "assets/anim/scripts.bin", $8B3E, $1
    .addr .loword(Anim_Scripts+35664)
    .incbin "assets/anim/scripts.bin", $8B41, $82
    .addr .loword(Anim_Scripts+35682)
    .incbin "assets/anim/scripts.bin", $8BC5, $1
    .addr .loword(Anim_Scripts+35682)
    .incbin "assets/anim/scripts.bin", $8BC8, $2
    .addr .loword(Anim_Scripts+35714)
    .incbin "assets/anim/scripts.bin", $8BCC, $1
    .addr .loword(Anim_Scripts+35714)
    .incbin "assets/anim/scripts.bin", $8BCF, $2
    .addr .loword(Anim_Scripts+35746)
    .incbin "assets/anim/scripts.bin", $8BD3, $1
    .addr .loword(Anim_Scripts+35746)
    .incbin "assets/anim/scripts.bin", $8BD6, $17
    .addr .loword(Anim_Scripts+25906)
    .incbin "assets/anim/scripts.bin", $8BEF, $10
    .addr .loword(Anim_Scripts+35928)
    .incbin "assets/anim/scripts.bin", $8C01, $8
    .addr .loword(Anim_Scripts+35928)
    .incbin "assets/anim/scripts.bin", $8C0B, $8
    .addr .loword(Anim_Scripts+35928)
    .incbin "assets/anim/scripts.bin", $8C15, $23
    .addr .loword(Anim_Scripts+35928)
    .incbin "assets/anim/scripts.bin", $8C3A, $1
    .addr .loword(Anim_Scripts+35928)
    .incbin "assets/anim/scripts.bin", $8C3D, $84
    .addr .loword(Anim_Scripts+36270)
    .incbin "assets/anim/scripts.bin", $8CC3, $10
    .addr .loword(Anim_Scripts+36270)
    .incbin "assets/anim/scripts.bin", $8CD5, $E
    .addr .loword(Anim_Scripts+36270)
    .incbin "assets/anim/scripts.bin", $8CE5, $A5
    .addr .loword(Anim_Scripts+36283)
    .incbin "assets/anim/scripts.bin", $8D8C, $1
    .addr .loword(Anim_Scripts+36283)
    .incbin "assets/anim/scripts.bin", $8D8F, $1
    .addr .loword(Anim_Scripts+36283)
    .incbin "assets/anim/scripts.bin", $8D92, $1
    .addr .loword(Anim_Scripts+36283)
    .incbin "assets/anim/scripts.bin", $8D95, $8E
    .addr .loword(Anim_Scripts+15933)
    .incbin "assets/anim/scripts.bin", $8E25, $136
    .addr .loword(Anim_Scripts+17060)
    .incbin "assets/anim/scripts.bin", $8F5D, $2
    .addr .loword(Anim_Scripts+17076)
    .incbin "assets/anim/scripts.bin", $8F61, $2
    .addr .loword(Anim_Scripts+17092)
    .incbin "assets/anim/scripts.bin", $8F65, $2
    .addr .loword(Anim_Scripts+36787)
    .incbin "assets/anim/scripts.bin", $8F69, $1
    .addr .loword(Anim_Scripts+36787)
    .incbin "assets/anim/scripts.bin", $8F6C, $F
    .addr .loword(Anim_Scripts+36801)
    .incbin "assets/anim/scripts.bin", $8F7D, $1
    .addr .loword(Anim_Scripts+36801)
    .incbin "assets/anim/scripts.bin", $8F80, $F
    .addr .loword(Anim_Scripts+36815)
    .incbin "assets/anim/scripts.bin", $8F91, $1
    .addr .loword(Anim_Scripts+36815)
    .incbin "assets/anim/scripts.bin", $8F94, $5A
    .addr .loword(Anim_Scripts+36787)
    .incbin "assets/anim/scripts.bin", $8FF0, $1
    .addr .loword(Anim_Scripts+36787)
    .incbin "assets/anim/scripts.bin", $8FF3, $23
    .addr .loword(Anim_Scripts+36801)
    .incbin "assets/anim/scripts.bin", $9018, $1
    .addr .loword(Anim_Scripts+36801)
    .incbin "assets/anim/scripts.bin", $901B, $23
    .addr .loword(Anim_Scripts+36815)
    .incbin "assets/anim/scripts.bin", $9040, $1
    .addr .loword(Anim_Scripts+36815)
    .incbin "assets/anim/scripts.bin", $9043, $2DF
    .addr .loword(Anim_Scripts+37635)
    .incbin "assets/anim/scripts.bin", $9324, $32
    .addr .loword(Anim_Scripts+37670)
    .incbin "assets/anim/scripts.bin", $9358, $20
    .addr .loword(Anim_Scripts+37722)
    .incbin "assets/anim/scripts.bin", $937A, $1E
    .addr .loword(Anim_Scripts+37756)
    .incbin "assets/anim/scripts.bin", $939A, $20
    .addr .loword(Anim_Scripts+37788)
    .incbin "assets/anim/scripts.bin", $93BC, $1C
    .addr .loword(Anim_Scripts+37822)
    .incbin "assets/anim/scripts.bin", $93DA, $1A
    .addr .loword(Anim_Scripts+37852)
    .incbin "assets/anim/scripts.bin", $93F6, $24
    .addr .loword(Anim_Scripts+37884)
    .incbin "assets/anim/scripts.bin", $941C, $1C
    .addr .loword(Anim_Scripts+37918)
    .incbin "assets/anim/scripts.bin", $943A, $1A
    .addr .loword(Anim_Scripts+37948)
    .incbin "assets/anim/scripts.bin", $9456, $6
    .addr .loword(Anim_Scripts+37956)
    .incbin "assets/anim/scripts.bin", $945E, $A3
    .incbin "rom/D1F101.bin"

Gfx_EffectDigitTiles:
    .incbin "assets/gfx/sprites/D1F118.bin"

Gfx_MirroredObjectTiles:
    .incbin "assets/gfx/sprites/D1F5B0.bin"

Anim_ColorSets:
    .incbin "assets/gfx/sprites/colorsets_D1F600.bin"
