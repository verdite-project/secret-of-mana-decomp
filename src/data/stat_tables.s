; data/stat_tables.s
; D0:0000-D0:4C82
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Ai_TypeTable, Stats_Weapons, Stats_Monsters, Spell_SpiritCasterTable, Stats_Spells
.export Stats_MonsterDrops, Stats_Armor, Stats_Items, Stats_CharacterLevels, Stats_ExpToNextLevel

Ai_TypeTable:
    .incbin "assets/vm/ai_types.bin", $0, $2
    .addr .loword(SpriteFrames_D3+1028)
    .incbin "assets/vm/ai_types.bin", $4, $1
    .addr .loword(AnimTable_Rabite)
    .addr .loword(AttackTable_Rabite)
    .incbin "assets/vm/ai_types.bin", $9, $2
    .addr .loword(FrameList_Rabite)
    .addr .loword(FrameList_Rabite)
    .incbin "assets/vm/ai_types.bin", $F, $3
    .addr .loword(SpriteFrames_D3+106)
    .incbin "assets/vm/ai_types.bin", $14, $1
    .addr .loword(AnimTable_BuzzBee)
    .addr .loword(AttackTable_BuzzBee)
    .incbin "assets/vm/ai_types.bin", $19, $2
    .addr .loword(FrameList_BuzzBee)
    .addr .loword(FrameList_BuzzBee)
    .incbin "assets/vm/ai_types.bin", $1F, $3
    .addr .loword(SpriteFrames_D3+766)
    .incbin "assets/vm/ai_types.bin", $24, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_Mushboom)
    .incbin "assets/vm/ai_types.bin", $29, $2
    .addr .loword(FrameList_Mushboom)
    .addr .loword(FrameList_Mushboom)
    .incbin "assets/vm/ai_types.bin", $2F, $3
    .addr .loword(SpriteFrames_D3+970)
    .incbin "assets/vm/ai_types.bin", $34, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_ChobinHood)
    .incbin "assets/vm/ai_types.bin", $39, $2
    .addr .loword(FrameList_ChobinHood)
    .addr .loword(FrameList_ChobinHood)
    .incbin "assets/vm/ai_types.bin", $3F, $3
    .addr .loword(SpriteFrames_D3+20)
    .incbin "assets/vm/ai_types.bin", $44, $1
    .addr .loword(AnimTable_Lullabud)
    .addr .loword(AttackTable_Lullabud)
    .incbin "assets/vm/ai_types.bin", $49, $2
    .addr .loword(FrameList_Lullabud)
    .addr .loword(FrameList_Lullabud)
    .incbin "assets/vm/ai_types.bin", $4F, $3
    .addr .loword(SpriteFrames_D3+422)
    .incbin "assets/vm/ai_types.bin", $54, $1
    .addr .loword(AnimTable_Iffish)
    .addr .loword(AttackTable_Iffish)
    .incbin "assets/vm/ai_types.bin", $59, $2
    .addr .loword(FrameList_Iffish)
    .addr .loword(FrameList_Iffish)
    .incbin "assets/vm/ai_types.bin", $5F, $3
    .addr .loword(SpriteFrames_D3+502)
    .incbin "assets/vm/ai_types.bin", $64, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_KidGoblin)
    .incbin "assets/vm/ai_types.bin", $69, $2
    .addr .loword(FrameList_KidGoblin)
    .addr .loword(FrameList_KidGoblin)
    .incbin "assets/vm/ai_types.bin", $6F, $3
    .addr .loword(SpriteFrames_D3+340)
    .incbin "assets/vm/ai_types.bin", $74, $1
    .addr .loword(AnimTable_EyeSpy)
    .addr .loword(AttackTable_EyeSpy)
    .incbin "assets/vm/ai_types.bin", $79, $2
    .addr .loword(FrameList_EyeSpy)
    .addr .loword(FrameList_EyeSpy)
    .incbin "assets/vm/ai_types.bin", $7F, $3
    .addr .loword(SpriteFrames_D3+486)
    .incbin "assets/vm/ai_types.bin", $84, $1
    .addr .loword(AnimTable_Lullabud)
    .addr .loword(AttackTable_GreenDrop)
    .incbin "assets/vm/ai_types.bin", $89, $2
    .addr .loword(FrameList_GreenDrop)
    .addr .loword(FrameList_GreenDrop)
    .incbin "assets/vm/ai_types.bin", $8F, $3
    .addr .loword(SpriteFrames_D3+466)
    .incbin "assets/vm/ai_types.bin", $94, $1
    .addr .loword(AnimTable_Specter)
    .addr .loword(AttackTable_Specter)
    .incbin "assets/vm/ai_types.bin", $99, $2
    .addr .loword(FrameList_Specter)
    .addr .loword(FrameList_Specter)
    .incbin "assets/vm/ai_types.bin", $9F, $3
    .addr .loword(SpriteFrames_D3+94)
    .incbin "assets/vm/ai_types.bin", $A4, $1
    .addr .loword(AnimTable_Blat)
    .addr .loword(AttackTable_Blat)
    .incbin "assets/vm/ai_types.bin", $A9, $2
    .addr .loword(FrameList_Blat)
    .addr .loword(FrameList_Blat)
    .incbin "assets/vm/ai_types.bin", $AF, $3
    .addr .loword(SpriteFrames_D3+502)
    .incbin "assets/vm/ai_types.bin", $B4, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_KidGoblin)
    .incbin "assets/vm/ai_types.bin", $B9, $2
    .addr .loword(FrameList_KidGoblin)
    .addr .loword(FrameList_KidGoblin)
    .incbin "assets/vm/ai_types.bin", $BF, $3
    .addr .loword(SpriteFrames_D3+1052)
    .incbin "assets/vm/ai_types.bin", $C4, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_WaterThug)
    .incbin "assets/vm/ai_types.bin", $C9, $2
    .addr .loword(FrameList_WaterThug)
    .addr .loword(FrameList_WaterThug)
    .incbin "assets/vm/ai_types.bin", $CF, $3
    .addr .loword(SpriteFrames_D3+748)
    .incbin "assets/vm/ai_types.bin", $D4, $1
    .addr .loword(AnimTable_PolterChair)
    .addr .loword(AttackTable_PolterChair)
    .incbin "assets/vm/ai_types.bin", $D9, $2
    .addr .loword(FrameList_PolterChair)
    .addr .loword(FrameList_PolterChair)
    .incbin "assets/vm/ai_types.bin", $DF, $3
    .addr .loword(SpriteFrames_D3+502)
    .incbin "assets/vm/ai_types.bin", $E4, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_KidGoblin)
    .incbin "assets/vm/ai_types.bin", $E9, $2
    .addr .loword(FrameList_KidGoblin)
    .addr .loword(FrameList_KidGoblin)
    .incbin "assets/vm/ai_types.bin", $EF, $3
    .addr .loword(SpriteFrames_D3+402)
    .incbin "assets/vm/ai_types.bin", $F4, $1
    .addr .loword(AnimTable_DarkFunk)
    .addr .loword(AttackTable_DarkFunk)
    .incbin "assets/vm/ai_types.bin", $F9, $2
    .addr .loword(FrameList_DarkFunk)
    .addr .loword(FrameList_DarkFunk)
    .incbin "assets/vm/ai_types.bin", $FF, $3
    .addr .loword(SpriteFrames_D3+676)
    .incbin "assets/vm/ai_types.bin", $104, $1
    .addr .loword(AnimTable_Crawler)
    .addr .loword(AttackTable_Crawler)
    .incbin "assets/vm/ai_types.bin", $109, $2
    .addr .loword(FrameList_Crawler)
    .addr .loword(FrameList_Crawler)
    .incbin "assets/vm/ai_types.bin", $10F, $3
    .addr .loword(SpriteFrames_D3+1052)
    .incbin "assets/vm/ai_types.bin", $114, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_WaterThug)
    .incbin "assets/vm/ai_types.bin", $119, $2
    .addr .loword(FrameList_WaterThug)
    .addr .loword(FrameList_WaterThug)
    .incbin "assets/vm/ai_types.bin", $11F, $3
    .addr .loword(SpriteFrames_D3+1356)
    .incbin "assets/vm/ai_types.bin", $124, $1
    .addr .loword(AnimTable_Lullabud)
    .addr .loword(AttackTable_Zombie)
    .incbin "assets/vm/ai_types.bin", $129, $2
    .addr .loword(FrameList_Zombie)
    .addr .loword(FrameList_Zombie)
    .incbin "assets/vm/ai_types.bin", $12F, $3
    .addr .loword(SpriteFrames_D3+374)
    .incbin "assets/vm/ai_types.bin", $134, $1
    .addr .loword(AnimTable_DarkFunk)
    .addr .loword(AttackTable_KimonoBird)
    .incbin "assets/vm/ai_types.bin", $139, $2
    .addr .loword(FrameList_KimonoBird)
    .addr .loword(FrameList_KimonoBird)
    .incbin "assets/vm/ai_types.bin", $13F, $3
    .addr .loword(SpriteFrames_D3+1028)
    .incbin "assets/vm/ai_types.bin", $144, $1
    .addr .loword(AnimTable_Rabite)
    .addr .loword(AttackTable_Rabite)
    .incbin "assets/vm/ai_types.bin", $149, $2
    .addr .loword(FrameList_Rabite)
    .addr .loword(FrameList_Rabite)
    .incbin "assets/vm/ai_types.bin", $14F, $3
    .addr .loword(SpriteFrames_D3)
    .incbin "assets/vm/ai_types.bin", $154, $1
    .addr .loword(AnimTable_Blat)
    .addr .loword(AttackTable_NemesisOwl)
    .incbin "assets/vm/ai_types.bin", $159, $2
    .addr .loword(Anim_FrameLists)
    .addr .loword(Anim_FrameLists)
    .incbin "assets/vm/ai_types.bin", $15F, $3
    .addr .loword(SpriteFrames_D3+810)
    .incbin "assets/vm/ai_types.bin", $164, $1
    .addr .loword(AnimTable_Pebbler)
    .addr .loword(AttackTable_Pebbler)
    .incbin "assets/vm/ai_types.bin", $169, $2
    .addr .loword(FrameList_Pebbler)
    .addr .loword(FrameList_Pebbler)
    .incbin "assets/vm/ai_types.bin", $16F, $3
    .addr .loword(SpriteFrames_D3+1006)
    .incbin "assets/vm/ai_types.bin", $174, $1
    .addr .loword(AnimTable_PumpkinBomb)
    .addr .loword(AttackTable_PumpkinBomb)
    .incbin "assets/vm/ai_types.bin", $179, $2
    .addr .loword(FrameList_PumpkinBomb)
    .addr .loword(FrameList_PumpkinBomb)
    .incbin "assets/vm/ai_types.bin", $17F, $3
    .addr .loword(SpriteFrames_D3+198)
    .incbin "assets/vm/ai_types.bin", $184, $1
    .addr .loword(AnimTable_SteamedCrab)
    .addr .loword(AttackTable_SteamedCrab)
    .incbin "assets/vm/ai_types.bin", $189, $2
    .addr .loword(FrameList_SteamedCrab)
    .addr .loword(FrameList_SteamedCrab)
    .incbin "assets/vm/ai_types.bin", $18F, $3
    .addr .loword(SpriteFrames_D3+1244)
    .incbin "assets/vm/ai_types.bin", $194, $1
    .addr .loword(AnimTable_Iffish)
    .addr .loword(AttackTable_ChessKnight)
    .incbin "assets/vm/ai_types.bin", $199, $2
    .addr .loword(FrameList_ChessKnight)
    .addr .loword(FrameList_ChessKnight)
    .incbin "assets/vm/ai_types.bin", $19F, $3
    .addr .loword(SpriteFrames_D3+340)
    .incbin "assets/vm/ai_types.bin", $1A4, $1
    .addr .loword(AnimTable_EyeSpy)
    .addr .loword(AttackTable_EyeSpy)
    .incbin "assets/vm/ai_types.bin", $1A9, $2
    .addr .loword(FrameList_EyeSpy)
    .addr .loword(FrameList_EyeSpy)
    .incbin "assets/vm/ai_types.bin", $1AF, $3
    .addr .loword(SpriteFrames_D3+1322)
    .incbin "assets/vm/ai_types.bin", $1B4, $1
    .addr .loword(AnimTable_Howler)
    .addr .loword(AttackTable_Howler)
    .incbin "assets/vm/ai_types.bin", $1B9, $2
    .addr .loword(FrameList_Howler)
    .addr .loword(FrameList_Howler)
    .incbin "assets/vm/ai_types.bin", $1BF, $3
    .addr .loword(SpriteFrames_D3+970)
    .incbin "assets/vm/ai_types.bin", $1C4, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_ChobinHood)
    .incbin "assets/vm/ai_types.bin", $1C9, $2
    .addr .loword(FrameList_ChobinHood)
    .addr .loword(FrameList_ChobinHood)
    .incbin "assets/vm/ai_types.bin", $1CF, $3
    .addr .loword(SpriteFrames_D3+402)
    .incbin "assets/vm/ai_types.bin", $1D4, $1
    .addr .loword(AnimTable_DarkFunk)
    .addr .loword(AttackTable_DarkFunk)
    .incbin "assets/vm/ai_types.bin", $1D9, $2
    .addr .loword(FrameList_DarkFunk)
    .addr .loword(FrameList_DarkFunk)
    .incbin "assets/vm/ai_types.bin", $1DF, $3
    .addr .loword(SpriteFrames_D3+94)
    .incbin "assets/vm/ai_types.bin", $1E4, $1
    .addr .loword(AnimTable_Blat)
    .addr .loword(AttackTable_Blat)
    .incbin "assets/vm/ai_types.bin", $1E9, $2
    .addr .loword(FrameList_Blat)
    .addr .loword(FrameList_Blat)
    .incbin "assets/vm/ai_types.bin", $1EF, $3
    .addr .loword(SpriteFrames_D3+1260)
    .incbin "assets/vm/ai_types.bin", $1F4, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_Werewolf)
    .incbin "assets/vm/ai_types.bin", $1F9, $2
    .addr .loword(FrameList_Werewolf)
    .addr .loword(FrameList_Werewolf)
    .incbin "assets/vm/ai_types.bin", $1FF, $3
    .addr .loword(SpriteFrames_D3+1024)
    .incbin "assets/vm/ai_types.bin", $204, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(AttackTable_Boomerang)
    .incbin "assets/vm/ai_types.bin", $209, $2
    .addr .loword(FrameList_Set6)
    .addr .loword(FrameList_Set6)
    .incbin "assets/vm/ai_types.bin", $20F, $3
    .addr .loword(SpriteFrames_D3+320)
    .incbin "assets/vm/ai_types.bin", $214, $1
    .addr .loword(AnimTable_EvilSword)
    .addr .loword(AttackTable_EvilSword)
    .incbin "assets/vm/ai_types.bin", $219, $2
    .addr .loword(FrameList_EvilSword)
    .addr .loword(FrameList_EvilSword)
    .incbin "assets/vm/ai_types.bin", $21F, $3
    .addr .loword(SpriteFrames_D3+298)
    .incbin "assets/vm/ai_types.bin", $224, $1
    .addr .loword(AnimTable_DarkFunk)
    .addr .loword(AttackTable_TomatoMan)
    .incbin "assets/vm/ai_types.bin", $229, $2
    .addr .loword(FrameList_TomatoMan)
    .addr .loword(FrameList_TomatoMan)
    .incbin "assets/vm/ai_types.bin", $22F, $3
    .addr .loword(SpriteFrames_D3+710)
    .incbin "assets/vm/ai_types.bin", $234, $1
    .addr .loword(AnimTable_Blat)
    .addr .loword(AttackTable_MysticBook)
    .incbin "assets/vm/ai_types.bin", $239, $2
    .addr .loword(FrameList_MysticBook)
    .addr .loword(FrameList_MysticBook)
    .incbin "assets/vm/ai_types.bin", $23F, $3
    .addr .loword(SpriteFrames_D3+1086)
    .incbin "assets/vm/ai_types.bin", $244, $1
    .addr .loword(AnimTable_SandStinger)
    .addr .loword(AttackTable_SandStinger)
    .incbin "assets/vm/ai_types.bin", $249, $2
    .addr .loword(FrameList_SandStinger)
    .addr .loword(FrameList_SandStinger)
    .incbin "assets/vm/ai_types.bin", $24F, $3
    .addr .loword(SpriteFrames_D3+154)
    .incbin "assets/vm/ai_types.bin", $254, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_MadMallard)
    .incbin "assets/vm/ai_types.bin", $259, $2
    .addr .loword(FrameList_MadMallard)
    .addr .loword(FrameList_MadMallard)
    .incbin "assets/vm/ai_types.bin", $25F, $3
    .addr .loword(SpriteFrames_D3+594)
    .incbin "assets/vm/ai_types.bin", $264, $1
    .addr .loword(AnimTable_Emberman)
    .addr .loword(AttackTable_Emberman)
    .incbin "assets/vm/ai_types.bin", $269, $2
    .addr .loword(FrameList_Emberman)
    .addr .loword(FrameList_Emberman)
    .incbin "assets/vm/ai_types.bin", $26F, $3
    .addr .loword(SpriteFrames_D3+486)
    .incbin "assets/vm/ai_types.bin", $274, $1
    .addr .loword(AnimTable_Lullabud)
    .addr .loword(AttackTable_GreenDrop)
    .incbin "assets/vm/ai_types.bin", $279, $2
    .addr .loword(FrameList_GreenDrop)
    .addr .loword(FrameList_GreenDrop)
    .incbin "assets/vm/ai_types.bin", $27F, $3
    .addr .loword(SpriteFrames_D3+126)
    .incbin "assets/vm/ai_types.bin", $284, $1
    .addr .loword(AnimTable_SandStinger)
    .addr .loword(AttackTable_Eggatrice)
    .incbin "assets/vm/ai_types.bin", $289, $2
    .addr .loword(FrameList_Eggatrice)
    .addr .loword(FrameList_Eggatrice)
    .incbin "assets/vm/ai_types.bin", $28F, $3
    .addr .loword(SpriteFrames_D3+106)
    .incbin "assets/vm/ai_types.bin", $294, $1
    .addr .loword(AnimTable_BuzzBee)
    .addr .loword(AttackTable_BuzzBee)
    .incbin "assets/vm/ai_types.bin", $299, $2
    .addr .loword(FrameList_BuzzBee)
    .addr .loword(FrameList_BuzzBee)
    .incbin "assets/vm/ai_types.bin", $29F, $3
    .addr .loword(SpriteFrames_D3+766)
    .incbin "assets/vm/ai_types.bin", $2A4, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_Mushboom)
    .incbin "assets/vm/ai_types.bin", $2A9, $2
    .addr .loword(FrameList_Mushboom)
    .addr .loword(FrameList_Mushboom)
    .incbin "assets/vm/ai_types.bin", $2AF, $3
    .addr .loword(SpriteFrames_D3+20)
    .incbin "assets/vm/ai_types.bin", $2B4, $1
    .addr .loword(AnimTable_Lullabud)
    .addr .loword(AttackTable_Lullabud)
    .incbin "assets/vm/ai_types.bin", $2B9, $2
    .addr .loword(FrameList_Lullabud)
    .addr .loword(FrameList_Lullabud)
    .incbin "assets/vm/ai_types.bin", $2BF, $3
    .addr .loword(SpriteFrames_D3+422)
    .incbin "assets/vm/ai_types.bin", $2C4, $1
    .addr .loword(AnimTable_Iffish)
    .addr .loword(AttackTable_Iffish)
    .incbin "assets/vm/ai_types.bin", $2C9, $2
    .addr .loword(FrameList_Iffish)
    .addr .loword(FrameList_Iffish)
    .incbin "assets/vm/ai_types.bin", $2CF, $3
    .addr .loword(SpriteFrames_D3+796)
    .incbin "assets/vm/ai_types.bin", $2D4, $1
    .addr .loword(AnimTable_PolterChair)
    .addr .loword(AttackTable_MimicBox)
    .incbin "assets/vm/ai_types.bin", $2D9, $2
    .addr .loword(FrameList_MimicBox)
    .addr .loword(FrameList_MimicBox)
    .incbin "assets/vm/ai_types.bin", $2DF, $3
    .addr .loword(SpriteFrames_D3)
    .incbin "assets/vm/ai_types.bin", $2E4, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(AttackTable_Sword)
    .incbin "assets/vm/ai_types.bin", $2E9, $2
    .addr .loword(FrameList_Set1)
    .addr .loword(FrameList_Set1)
    .incbin "assets/vm/ai_types.bin", $2EF, $3
    .addr .loword(SpriteFrames_D3+374)
    .incbin "assets/vm/ai_types.bin", $2F4, $1
    .addr .loword(AnimTable_DarkFunk)
    .addr .loword(AttackTable_KimonoBird)
    .incbin "assets/vm/ai_types.bin", $2F9, $2
    .addr .loword(FrameList_KimonoBird)
    .addr .loword(FrameList_KimonoBird)
    .incbin "assets/vm/ai_types.bin", $2FF, $3
    .addr .loword(SpriteFrames_D3+466)
    .incbin "assets/vm/ai_types.bin", $304, $1
    .addr .loword(AnimTable_Specter)
    .addr .loword(AttackTable_Specter)
    .incbin "assets/vm/ai_types.bin", $309, $2
    .addr .loword(FrameList_Specter)
    .addr .loword(FrameList_Specter)
    .incbin "assets/vm/ai_types.bin", $30F, $3
    .addr .loword(SpriteFrames_D3+676)
    .incbin "assets/vm/ai_types.bin", $314, $1
    .addr .loword(AnimTable_Crawler)
    .addr .loword(AttackTable_Crawler)
    .incbin "assets/vm/ai_types.bin", $319, $2
    .addr .loword(FrameList_Crawler)
    .addr .loword(FrameList_Crawler)
    .incbin "assets/vm/ai_types.bin", $31F, $3
    .addr .loword(SpriteFrames_D3+1154)
    .incbin "assets/vm/ai_types.bin", $324, $1
    .addr .loword(AnimTable_EyeSpy)
    .addr .loword(AttackTable_SpiderLegs)
    .incbin "assets/vm/ai_types.bin", $329, $2
    .addr .loword(FrameList_SpiderLegs)
    .addr .loword(FrameList_SpiderLegs)
    .incbin "assets/vm/ai_types.bin", $32F, $3
    .addr .loword(SpriteFrames_D3+36)
    .incbin "assets/vm/ai_types.bin", $334, $1
    .addr .loword(AnimTable_DarkFunk)
    .addr .loword(AttackTable_WeepyEye)
    .incbin "assets/vm/ai_types.bin", $339, $2
    .addr .loword(FrameList_WeepyEye)
    .addr .loword(FrameList_WeepyEye)
    .incbin "assets/vm/ai_types.bin", $33F, $3
    .addr .loword(SpriteFrames_D3+1208)
    .incbin "assets/vm/ai_types.bin", $344, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_Shellblast)
    .incbin "assets/vm/ai_types.bin", $349, $2
    .addr .loword(FrameList_Shellblast)
    .addr .loword(FrameList_Shellblast)
    .incbin "assets/vm/ai_types.bin", $34F, $3
    .addr .loword(SpriteFrames_D3+1322)
    .incbin "assets/vm/ai_types.bin", $354, $1
    .addr .loword(AnimTable_Howler)
    .addr .loword(AttackTable_Howler)
    .incbin "assets/vm/ai_types.bin", $359, $2
    .addr .loword(FrameList_Howler)
    .addr .loword(FrameList_Howler)
    .incbin "assets/vm/ai_types.bin", $35F, $3
    .addr .loword(SpriteFrames_D3+1356)
    .incbin "assets/vm/ai_types.bin", $364, $1
    .addr .loword(AnimTable_Lullabud)
    .addr .loword(AttackTable_Zombie)
    .incbin "assets/vm/ai_types.bin", $369, $2
    .addr .loword(FrameList_Zombie)
    .addr .loword(FrameList_Zombie)
    .incbin "assets/vm/ai_types.bin", $36F, $3
    .addr .loword(SpriteFrames_D3+1176)
    .incbin "assets/vm/ai_types.bin", $374, $1
    .addr .loword(AnimTable_Imp)
    .addr .loword(AttackTable_Imp)
    .incbin "assets/vm/ai_types.bin", $379, $2
    .addr .loword(FrameList_Imp)
    .addr .loword(FrameList_Imp)
    .incbin "assets/vm/ai_types.bin", $37F, $3
    .addr .loword(SpriteFrames_D3+486)
    .incbin "assets/vm/ai_types.bin", $384, $1
    .addr .loword(AnimTable_Lullabud)
    .addr .loword(AttackTable_GreenDrop)
    .incbin "assets/vm/ai_types.bin", $389, $2
    .addr .loword(FrameList_GreenDrop)
    .addr .loword(FrameList_GreenDrop)
    .incbin "assets/vm/ai_types.bin", $38F, $3
    .addr .loword(SpriteFrames_D3+546)
    .incbin "assets/vm/ai_types.bin", $394, $1
    .addr .loword(AnimTable_Marmablue)
    .addr .loword(AttackTable_Marmablue)
    .incbin "assets/vm/ai_types.bin", $399, $2
    .addr .loword(FrameList_Marmablue)
    .addr .loword(FrameList_Marmablue)
    .incbin "assets/vm/ai_types.bin", $39F, $3
    .addr .loword(SpriteFrames_D3+274)
    .incbin "assets/vm/ai_types.bin", $3A4, $1
    .addr .loword(AnimTable_PumpkinBomb)
    .addr .loword(AttackTable_FierceHead)
    .incbin "assets/vm/ai_types.bin", $3A9, $2
    .addr .loword(FrameList_FierceHead)
    .addr .loword(FrameList_FierceHead)
    .incbin "assets/vm/ai_types.bin", $3AF, $3
    .addr .loword(SpriteFrames_D3+580)
    .incbin "assets/vm/ai_types.bin", $3B4, $1
    .addr .loword(AnimTable_Rabite)
    .addr .loword(AttackTable_GriffinHand)
    .incbin "assets/vm/ai_types.bin", $3B9, $2
    .addr .loword(FrameList_GriffinHand)
    .addr .loword(FrameList_GriffinHand)
    .incbin "assets/vm/ai_types.bin", $3BF, $3
    .addr .loword(SpriteFrames_D3+810)
    .incbin "assets/vm/ai_types.bin", $3C4, $1
    .addr .loword(AnimTable_Pebbler)
    .addr .loword(AttackTable_Pebbler)
    .incbin "assets/vm/ai_types.bin", $3C9, $2
    .addr .loword(FrameList_Pebbler)
    .addr .loword(FrameList_Pebbler)
    .incbin "assets/vm/ai_types.bin", $3CF, $3
    .addr .loword(SpriteFrames_D3+198)
    .incbin "assets/vm/ai_types.bin", $3D4, $1
    .addr .loword(AnimTable_SteamedCrab)
    .addr .loword(AttackTable_SteamedCrab)
    .incbin "assets/vm/ai_types.bin", $3D9, $2
    .addr .loword(FrameList_SteamedCrab)
    .addr .loword(FrameList_SteamedCrab)
    .incbin "assets/vm/ai_types.bin", $3DF, $3
    .addr .loword(SpriteFrames_D3+618)
    .incbin "assets/vm/ai_types.bin", $3E4, $1
    .addr .loword(AnimTable_Lullabud)
    .addr .loword(AttackTable_ArmoredMan)
    .incbin "assets/vm/ai_types.bin", $3E9, $2
    .addr .loword(FrameList_ArmoredMan)
    .addr .loword(FrameList_ArmoredMan)
    .incbin "assets/vm/ai_types.bin", $3EF, $3
    .addr .loword(SpriteFrames_D3+512)
    .incbin "assets/vm/ai_types.bin", $3F4, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $3F9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $3FF, $3
    .addr .loword(SpriteFrames_D3+298)
    .incbin "assets/vm/ai_types.bin", $404, $1
    .addr .loword(AnimTable_DarkFunk)
    .addr .loword(AttackTable_TomatoMan)
    .incbin "assets/vm/ai_types.bin", $409, $2
    .addr .loword(FrameList_TomatoMan)
    .addr .loword(FrameList_TomatoMan)
    .incbin "assets/vm/ai_types.bin", $40F, $3
    .addr .loword(SpriteFrames_D3+154)
    .incbin "assets/vm/ai_types.bin", $414, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_MadMallard)
    .incbin "assets/vm/ai_types.bin", $419, $2
    .addr .loword(FrameList_MadMallard)
    .addr .loword(FrameList_MadMallard)
    .incbin "assets/vm/ai_types.bin", $41F, $3
    .addr .loword(SpriteFrames_D3+1006)
    .incbin "assets/vm/ai_types.bin", $424, $1
    .addr .loword(AnimTable_PumpkinBomb)
    .addr .loword(AttackTable_PumpkinBomb)
    .incbin "assets/vm/ai_types.bin", $429, $2
    .addr .loword(FrameList_PumpkinBomb)
    .addr .loword(FrameList_PumpkinBomb)
    .incbin "assets/vm/ai_types.bin", $42F, $3
    .addr .loword(SpriteFrames_D3+1208)
    .incbin "assets/vm/ai_types.bin", $434, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_Shellblast)
    .incbin "assets/vm/ai_types.bin", $439, $2
    .addr .loword(FrameList_Shellblast)
    .addr .loword(FrameList_Shellblast)
    .incbin "assets/vm/ai_types.bin", $43F, $3
    .addr .loword(SpriteFrames_D3+594)
    .incbin "assets/vm/ai_types.bin", $444, $1
    .addr .loword(AnimTable_Emberman)
    .addr .loword(AttackTable_Emberman)
    .incbin "assets/vm/ai_types.bin", $449, $2
    .addr .loword(FrameList_Emberman)
    .addr .loword(FrameList_Emberman)
    .incbin "assets/vm/ai_types.bin", $44F, $3
    .addr .loword(SpriteFrames_D3+82)
    .incbin "assets/vm/ai_types.bin", $454, $1
    .addr .loword(AnimTable_Rabite)
    .addr .loword(AttackTable_Basilisk)
    .incbin "assets/vm/ai_types.bin", $459, $2
    .addr .loword(FrameList_Basilisk)
    .addr .loword(FrameList_Basilisk)
    .incbin "assets/vm/ai_types.bin", $45F, $3
    .addr .loword(SpriteFrames_D3+1176)
    .incbin "assets/vm/ai_types.bin", $464, $1
    .addr .loword(AnimTable_Imp)
    .addr .loword(AttackTable_Imp)
    .incbin "assets/vm/ai_types.bin", $469, $2
    .addr .loword(FrameList_Imp)
    .addr .loword(FrameList_Imp)
    .incbin "assets/vm/ai_types.bin", $46F, $3
    .addr .loword(SpriteFrames_D3+1086)
    .incbin "assets/vm/ai_types.bin", $474, $1
    .addr .loword(AnimTable_SandStinger)
    .addr .loword(AttackTable_SandStinger)
    .incbin "assets/vm/ai_types.bin", $479, $2
    .addr .loword(FrameList_SandStinger)
    .addr .loword(FrameList_SandStinger)
    .incbin "assets/vm/ai_types.bin", $47F, $3
    .addr .loword(SpriteFrames_D3+916)
    .incbin "assets/vm/ai_types.bin", $484, $1
    .addr .loword(Anim_MonsterTables)
    .addr .loword(AttackTable_DarkNinja)
    .incbin "assets/vm/ai_types.bin", $489, $2
    .addr .loword(FrameList_DarkNinja)
    .addr .loword(FrameList_DarkNinja)
    .incbin "assets/vm/ai_types.bin", $48F, $3
    .addr .loword(SpriteFrames_D3+36)
    .incbin "assets/vm/ai_types.bin", $494, $1
    .addr .loword(AnimTable_DarkFunk)
    .addr .loword(AttackTable_WeepyEye)
    .incbin "assets/vm/ai_types.bin", $499, $2
    .addr .loword(FrameList_WeepyEye)
    .addr .loword(FrameList_WeepyEye)
    .incbin "assets/vm/ai_types.bin", $49F, $3
    .addr .loword(SpriteFrames_D3+1322)
    .incbin "assets/vm/ai_types.bin", $4A4, $1
    .addr .loword(AnimTable_Howler)
    .addr .loword(AttackTable_Howler)
    .incbin "assets/vm/ai_types.bin", $4A9, $2
    .addr .loword(FrameList_Howler)
    .addr .loword(FrameList_Howler)
    .incbin "assets/vm/ai_types.bin", $4AF, $3
    .addr .loword(SpriteFrames_D3+274)
    .incbin "assets/vm/ai_types.bin", $4B4, $1
    .addr .loword(AnimTable_PumpkinBomb)
    .addr .loword(AttackTable_FierceHead)
    .incbin "assets/vm/ai_types.bin", $4B9, $2
    .addr .loword(FrameList_FierceHead)
    .addr .loword(FrameList_FierceHead)
    .incbin "assets/vm/ai_types.bin", $4BF, $3
    .addr .loword(SpriteFrames_D3+710)
    .incbin "assets/vm/ai_types.bin", $4C4, $1
    .addr .loword(AnimTable_Blat)
    .addr .loword(AttackTable_MysticBook)
    .incbin "assets/vm/ai_types.bin", $4C9, $2
    .addr .loword(FrameList_MysticBook)
    .addr .loword(FrameList_MysticBook)
    .incbin "assets/vm/ai_types.bin", $4CF, $3
    .addr .loword(SpriteFrames_D3+916)
    .incbin "assets/vm/ai_types.bin", $4D4, $1
    .addr .loword(Anim_MonsterTables)
    .addr .loword(AttackTable_DarkNinja)
    .incbin "assets/vm/ai_types.bin", $4D9, $2
    .addr .loword(FrameList_DarkNinja)
    .addr .loword(FrameList_DarkNinja)
    .incbin "assets/vm/ai_types.bin", $4DF, $3
    .addr .loword(SpriteFrames_D3+618)
    .incbin "assets/vm/ai_types.bin", $4E4, $1
    .addr .loword(AnimTable_Lullabud)
    .addr .loword(AttackTable_ArmoredMan)
    .incbin "assets/vm/ai_types.bin", $4E9, $2
    .addr .loword(FrameList_ArmoredMan)
    .addr .loword(FrameList_ArmoredMan)
    .incbin "assets/vm/ai_types.bin", $4EF, $3
    .addr .loword(SpriteFrames_D3+486)
    .incbin "assets/vm/ai_types.bin", $4F4, $1
    .addr .loword(AnimTable_Lullabud)
    .addr .loword(AttackTable_GreenDrop)
    .incbin "assets/vm/ai_types.bin", $4F9, $2
    .addr .loword(FrameList_GreenDrop)
    .addr .loword(FrameList_GreenDrop)
    .incbin "assets/vm/ai_types.bin", $4FF, $3
    .addr .loword(SpriteFrames_D3+1260)
    .incbin "assets/vm/ai_types.bin", $504, $1
    .addr .loword(AnimTable_Mushboom)
    .addr .loword(AttackTable_Werewolf)
    .incbin "assets/vm/ai_types.bin", $509, $2
    .addr .loword(FrameList_Werewolf)
    .addr .loword(FrameList_Werewolf)
    .incbin "assets/vm/ai_types.bin", $50F, $3
    .addr .loword(SpriteFrames_D3+320)
    .incbin "assets/vm/ai_types.bin", $514, $1
    .addr .loword(AnimTable_EvilSword)
    .addr .loword(AttackTable_EvilSword)
    .incbin "assets/vm/ai_types.bin", $519, $2
    .addr .loword(FrameList_EvilSword)
    .addr .loword(FrameList_EvilSword)
    .incbin "assets/vm/ai_types.bin", $51F, $3
    .addr .loword(SpriteFrames_D3+618)
    .incbin "assets/vm/ai_types.bin", $524, $1
    .addr .loword(AnimTable_Lullabud)
    .addr .loword(AttackTable_ArmoredMan)
    .incbin "assets/vm/ai_types.bin", $529, $2
    .addr .loword(FrameList_ArmoredMan)
    .addr .loword(FrameList_ArmoredMan)
    .incbin "assets/vm/ai_types.bin", $52F, $3
    .addr .loword(SpriteFrames_D3+916)
    .incbin "assets/vm/ai_types.bin", $534, $1
    .addr .loword(Anim_MonsterTables)
    .addr .loword(AttackTable_DarkNinja)
    .incbin "assets/vm/ai_types.bin", $539, $2
    .addr .loword(FrameList_DarkNinja)
    .addr .loword(FrameList_DarkNinja)
    .incbin "assets/vm/ai_types.bin", $53F, $3
    .addr .loword(SpriteFrames_D3+1698)
    .incbin "assets/vm/ai_types.bin", $544, $1
    .addr .loword(AnimTable_Type54)
    .addr .loword(AnimTable_Type54)
    .incbin "assets/vm/ai_types.bin", $549, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $54F, $3
    .addr .loword(SpriteFrames_D3+1408)
    .incbin "assets/vm/ai_types.bin", $554, $1
    .addr .loword(AnimTable_CrystalOrb)
    .addr .loword(AnimTable_CrystalOrb)
    .incbin "assets/vm/ai_types.bin", $559, $2
    .addr .loword(FrameList_Rabite)
    .addr .loword(FrameList_Rabite)
    .incbin "assets/vm/ai_types.bin", $55F, $3
    .addr .loword(SpriteFrames_D3+1024)
    .incbin "assets/vm/ai_types.bin", $564, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $569, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $56F, $293
    .addr .loword(SpriteFrames_D2)
    .incbin "assets/vm/ai_types.bin", $804, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $809, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $80F, $3
    .addr .loword(SpriteFrames_D2+512)
    .incbin "assets/vm/ai_types.bin", $814, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $819, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $81F, $3
    .addr .loword(SpriteFrames_D2+1024)
    .incbin "assets/vm/ai_types.bin", $824, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $829, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $82F, $3
    .addr .loword(SpriteFrames_D3+1698)
    .incbin "assets/vm/ai_types.bin", $834, $1
    .addr .loword(AnimTable_Type54)
    .addr .loword(AnimTable_Type54)
    .incbin "assets/vm/ai_types.bin", $839, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $83F, $3
    .addr .loword(SpriteFrames_D2+2398)
    .incbin "assets/vm/ai_types.bin", $844, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $849, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $84F, $3
    .addr .loword(SpriteFrames_D2+2432)
    .incbin "assets/vm/ai_types.bin", $854, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $859, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $85F, $3
    .addr .loword(SpriteFrames_D2+2448)
    .incbin "assets/vm/ai_types.bin", $864, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $869, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $86F, $3
    .addr .loword(SpriteFrames_D2+2464)
    .incbin "assets/vm/ai_types.bin", $874, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $879, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $87F, $3
    .addr .loword(SpriteFrames_D2+2576)
    .incbin "assets/vm/ai_types.bin", $884, $1
    .addr .loword(AnimTable_Type88)
    .addr .loword(AnimTable_Type88)
    .incbin "assets/vm/ai_types.bin", $889, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $88F, $3
    .addr .loword(SpriteFrames_D2+2662)
    .incbin "assets/vm/ai_types.bin", $894, $1
    .addr .loword(AnimTable_Type89)
    .addr .loword(AnimTable_Type89)
    .incbin "assets/vm/ai_types.bin", $899, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $89F, $3
    .addr .loword(SpriteFrames_D2)
    .incbin "assets/vm/ai_types.bin", $8A4, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $8A9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $8AF, $3
    .addr .loword(SpriteFrames_D2+512)
    .incbin "assets/vm/ai_types.bin", $8B4, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $8B9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $8BF, $3
    .addr .loword(SpriteFrames_D2+1024)
    .incbin "assets/vm/ai_types.bin", $8C4, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $8C9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $8CF, $3
    .addr .loword(SpriteFrames_D2)
    .incbin "assets/vm/ai_types.bin", $8D4, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $8D9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $8DF, $3
    .addr .loword(SpriteFrames_D2+512)
    .incbin "assets/vm/ai_types.bin", $8E4, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $8E9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $8EF, $3
    .addr .loword(SpriteFrames_D2+1024)
    .incbin "assets/vm/ai_types.bin", $8F4, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $8F9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $8FF, $3
    .addr .loword(SpriteFrames_D2+1536)
    .incbin "assets/vm/ai_types.bin", $904, $1
    .addr .loword(AnimTable_Type90)
    .addr .loword(AnimTable_Type90)
    .incbin "assets/vm/ai_types.bin", $909, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $90F, $3
    .addr .loword(SpriteFrames_D2+1542)
    .incbin "assets/vm/ai_types.bin", $914, $1
    .addr .loword(AnimTable_Type91)
    .addr .loword(AnimTable_Type91)
    .incbin "assets/vm/ai_types.bin", $919, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $91F, $3
    .addr .loword(SpriteFrames_D2+1550)
    .incbin "assets/vm/ai_types.bin", $924, $1
    .addr .loword(AnimTable_Type92)
    .addr .loword(AnimTable_Type92)
    .incbin "assets/vm/ai_types.bin", $929, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $92F, $3
    .addr .loword(SpriteFrames_D2+1558)
    .incbin "assets/vm/ai_types.bin", $934, $1
    .addr .loword(AnimTable_Type93)
    .addr .loword(AnimTable_Type93)
    .incbin "assets/vm/ai_types.bin", $939, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $93F, $3
    .addr .loword(SpriteFrames_D2+1562)
    .incbin "assets/vm/ai_types.bin", $944, $1
    .addr .loword(AnimTable_Type94)
    .addr .loword(AnimTable_Type94)
    .incbin "assets/vm/ai_types.bin", $949, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $94F, $3
    .addr .loword(SpriteFrames_D2+1566)
    .incbin "assets/vm/ai_types.bin", $954, $1
    .addr .loword(AnimTable_Type95)
    .addr .loword(AnimTable_Type95)
    .incbin "assets/vm/ai_types.bin", $959, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $95F, $3
    .addr .loword(SpriteFrames_D2+1570)
    .incbin "assets/vm/ai_types.bin", $964, $1
    .addr .loword(AnimTable_Type96)
    .addr .loword(AnimTable_Type96)
    .incbin "assets/vm/ai_types.bin", $969, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $96F, $3
    .addr .loword(SpriteFrames_D2+1574)
    .incbin "assets/vm/ai_types.bin", $974, $1
    .addr .loword(AnimTable_Type97)
    .addr .loword(AnimTable_Type97)
    .incbin "assets/vm/ai_types.bin", $979, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $97F, $3
    .addr .loword(SpriteFrames_D2+2562)
    .incbin "assets/vm/ai_types.bin", $984, $1
    .addr .loword(AnimTable_Type98)
    .addr .loword(AnimTable_Type98)
    .incbin "assets/vm/ai_types.bin", $989, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $98F, $3
    .addr .loword(SpriteFrames_D2+1636)
    .incbin "assets/vm/ai_types.bin", $994, $1
    .addr .loword(AnimTable_ShopkeeperDoublePrice)
    .addr .loword(AnimTable_ShopkeeperDoublePrice)
    .incbin "assets/vm/ai_types.bin", $999, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $99F, $3
    .addr .loword(SpriteFrames_D2+1650)
    .incbin "assets/vm/ai_types.bin", $9A4, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $9A9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $9AF, $3
    .addr .loword(SpriteFrames_D2+1666)
    .incbin "assets/vm/ai_types.bin", $9B4, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $9B9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $9BF, $3
    .addr .loword(SpriteFrames_D2+1686)
    .incbin "assets/vm/ai_types.bin", $9C4, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $9C9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $9CF, $3
    .addr .loword(SpriteFrames_D2+1702)
    .incbin "assets/vm/ai_types.bin", $9D4, $1
    .addr .loword(AnimTable_Type9D)
    .addr .loword(AnimTable_Type9D)
    .incbin "assets/vm/ai_types.bin", $9D9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $9DF, $3
    .addr .loword(SpriteFrames_D2+2648)
    .incbin "assets/vm/ai_types.bin", $9E4, $1
    .addr .loword(AnimTable_Type9E)
    .addr .loword(AnimTable_Type9E)
    .incbin "assets/vm/ai_types.bin", $9E9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $9EF, $3
    .addr .loword(SpriteFrames_D2+1708)
    .incbin "assets/vm/ai_types.bin", $9F4, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $9F9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $9FF, $3
    .addr .loword(SpriteFrames_D2+1732)
    .incbin "assets/vm/ai_types.bin", $A04, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $A09, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A0F, $3
    .addr .loword(SpriteFrames_D2+1754)
    .incbin "assets/vm/ai_types.bin", $A14, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $A19, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A1F, $3
    .addr .loword(SpriteFrames_D2+1774)
    .incbin "assets/vm/ai_types.bin", $A24, $1
    .addr .loword(AnimTable_TypeA2)
    .addr .loword(AnimTable_TypeA2)
    .incbin "assets/vm/ai_types.bin", $A29, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A2F, $3
    .addr .loword(SpriteFrames_D2+1778)
    .incbin "assets/vm/ai_types.bin", $A34, $1
    .addr .loword(AnimTable_TypeA3)
    .addr .loword(AnimTable_TypeA3)
    .incbin "assets/vm/ai_types.bin", $A39, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A3F, $3
    .addr .loword(SpriteFrames_D2+1786)
    .incbin "assets/vm/ai_types.bin", $A44, $1
    .addr .loword(AnimTable_TypeA4)
    .addr .loword(AnimTable_TypeA4)
    .incbin "assets/vm/ai_types.bin", $A49, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A4F, $3
    .addr .loword(SpriteFrames_D2+1812)
    .incbin "assets/vm/ai_types.bin", $A54, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $A59, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A5F, $3
    .addr .loword(SpriteFrames_D2+1832)
    .incbin "assets/vm/ai_types.bin", $A64, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $A69, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A6F, $3
    .addr .loword(SpriteFrames_D2+1848)
    .incbin "assets/vm/ai_types.bin", $A74, $1
    .addr .loword(AnimTable_TypeA7)
    .addr .loword(AnimTable_TypeA7)
    .incbin "assets/vm/ai_types.bin", $A79, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A7F, $3
    .addr .loword(SpriteFrames_D2+1878)
    .incbin "assets/vm/ai_types.bin", $A84, $1
    .addr .loword(AnimTable_TypeA8)
    .addr .loword(AnimTable_TypeA8)
    .incbin "assets/vm/ai_types.bin", $A89, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A8F, $3
    .addr .loword(SpriteFrames_D2+1906)
    .incbin "assets/vm/ai_types.bin", $A94, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $A99, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A9F, $3
    .addr .loword(SpriteFrames_D2+1926)
    .incbin "assets/vm/ai_types.bin", $AA4, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $AA9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $AAF, $3
    .addr .loword(SpriteFrames_D2+1926)
    .incbin "assets/vm/ai_types.bin", $AB4, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $AB9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $ABF, $3
    .addr .loword(SpriteFrames_D2+1946)
    .incbin "assets/vm/ai_types.bin", $AC4, $1
    .addr .loword(AnimTable_TypeA8)
    .addr .loword(AnimTable_TypeA8)
    .incbin "assets/vm/ai_types.bin", $AC9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $ACF, $3
    .addr .loword(SpriteFrames_D2+1974)
    .incbin "assets/vm/ai_types.bin", $AD4, $1
    .addr .loword(AnimTable_TypeAD)
    .addr .loword(AnimTable_TypeAD)
    .incbin "assets/vm/ai_types.bin", $AD9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $ADF, $3
    .addr .loword(SpriteFrames_D2+1994)
    .incbin "assets/vm/ai_types.bin", $AE4, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $AE9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $AEF, $3
    .addr .loword(SpriteFrames_D2+2634)
    .incbin "assets/vm/ai_types.bin", $AF4, $1
    .addr .loword(AnimTable_Type9E)
    .addr .loword(AnimTable_Type9E)
    .incbin "assets/vm/ai_types.bin", $AF9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $AFF, $3
    .addr .loword(SpriteFrames_D2+2014)
    .incbin "assets/vm/ai_types.bin", $B04, $1
    .addr .loword(AnimTable_TypeB0)
    .addr .loword(AnimTable_TypeB0)
    .incbin "assets/vm/ai_types.bin", $B09, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B0F, $3
    .addr .loword(SpriteFrames_D2+2032)
    .incbin "assets/vm/ai_types.bin", $B14, $1
    .addr .loword(AnimTable_TypeB1)
    .addr .loword(AnimTable_TypeB1)
    .incbin "assets/vm/ai_types.bin", $B19, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B1F, $3
    .addr .loword(SpriteFrames_D2+2056)
    .incbin "assets/vm/ai_types.bin", $B24, $1
    .addr .loword(AnimTable_TypeA8)
    .addr .loword(AnimTable_TypeA8)
    .incbin "assets/vm/ai_types.bin", $B29, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B2F, $3
    .addr .loword(SpriteFrames_D2+2084)
    .incbin "assets/vm/ai_types.bin", $B34, $1
    .addr .loword(AnimTable_TypeB0)
    .addr .loword(AnimTable_TypeB0)
    .incbin "assets/vm/ai_types.bin", $B39, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B3F, $3
    .addr .loword(SpriteFrames_D2+2104)
    .incbin "assets/vm/ai_types.bin", $B44, $1
    .addr .loword(AnimTable_TypeB4)
    .addr .loword(AnimTable_TypeB4)
    .incbin "assets/vm/ai_types.bin", $B49, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B4F, $3
    .addr .loword(SpriteFrames_D2+2130)
    .incbin "assets/vm/ai_types.bin", $B54, $1
    .addr .loword(AnimTable_TypeB5)
    .addr .loword(AnimTable_TypeB5)
    .incbin "assets/vm/ai_types.bin", $B59, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B5F, $3
    .addr .loword(SpriteFrames_D2+2134)
    .incbin "assets/vm/ai_types.bin", $B64, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $B69, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B6F, $3
    .addr .loword(SpriteFrames_D2+2154)
    .incbin "assets/vm/ai_types.bin", $B74, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $B79, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B7F, $3
    .addr .loword(SpriteFrames_D2+2174)
    .incbin "assets/vm/ai_types.bin", $B84, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $B89, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B8F, $3
    .addr .loword(SpriteFrames_D2+2194)
    .incbin "assets/vm/ai_types.bin", $B94, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $B99, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B9F, $3
    .addr .loword(SpriteFrames_D2+2214)
    .incbin "assets/vm/ai_types.bin", $BA4, $1
    .addr .loword(AnimTable_TypeBA)
    .addr .loword(AnimTable_TypeBA)
    .incbin "assets/vm/ai_types.bin", $BA9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $BAF, $3
    .addr .loword(SpriteFrames_D2+2244)
    .incbin "assets/vm/ai_types.bin", $BB4, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $BB9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $BBF, $3
    .addr .loword(SpriteFrames_D2+2228)
    .incbin "assets/vm/ai_types.bin", $BC4, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $BC9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $BCF, $3
    .addr .loword(SpriteFrames_D2+2260)
    .incbin "assets/vm/ai_types.bin", $BD4, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $BD9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $BDF, $3
    .addr .loword(SpriteFrames_D2+2670)
    .incbin "assets/vm/ai_types.bin", $BE4, $1
    .addr .loword(AnimTable_TypeBE)
    .addr .loword(AnimTable_TypeBE)
    .incbin "assets/vm/ai_types.bin", $BE9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $BEF, $3
    .addr .loword(SpriteFrames_D2+2280)
    .incbin "assets/vm/ai_types.bin", $BF4, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $BF9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $BFF, $3
    .addr .loword(SpriteFrames_D2+2300)
    .incbin "assets/vm/ai_types.bin", $C04, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $C09, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C0F, $3
    .addr .loword(SpriteFrames_D2+2320)
    .incbin "assets/vm/ai_types.bin", $C14, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $C19, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C1F, $3
    .addr .loword(SpriteFrames_D2+2340)
    .incbin "assets/vm/ai_types.bin", $C24, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $C29, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C2F, $3
    .addr .loword(SpriteFrames_D2+2356)
    .incbin "assets/vm/ai_types.bin", $C34, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $C39, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C3F, $3
    .addr .loword(SpriteFrames_D2+2372)
    .incbin "assets/vm/ai_types.bin", $C44, $1
    .addr .loword(AnimTable_TypeC4)
    .addr .loword(AnimTable_TypeC4)
    .incbin "assets/vm/ai_types.bin", $C49, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C4F, $3
    .addr .loword(SpriteFrames_D2+2398)
    .incbin "assets/vm/ai_types.bin", $C54, $1
    .addr .loword(AnimTable_TypeB0)
    .addr .loword(AnimTable_TypeB0)
    .incbin "assets/vm/ai_types.bin", $C59, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C5F, $3
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $C64, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $C69, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C6F, $3
    .addr .loword(SpriteFrames_D2+2432)
    .incbin "assets/vm/ai_types.bin", $C74, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $C79, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C7F, $3
    .addr .loword(SpriteFrames_D2+2448)
    .incbin "assets/vm/ai_types.bin", $C84, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $C89, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C8F, $3
    .addr .loword(SpriteFrames_D2+2464)
    .incbin "assets/vm/ai_types.bin", $C94, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $C99, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C9F, $3
    .addr .loword(SpriteFrames_D2+2480)
    .incbin "assets/vm/ai_types.bin", $CA4, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $CA9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $CAF, $3
    .addr .loword(SpriteFrames_D2+2496)
    .incbin "assets/vm/ai_types.bin", $CB4, $1
    .addr .loword(AnimTable_TypeA8)
    .addr .loword(AnimTable_TypeA8)
    .incbin "assets/vm/ai_types.bin", $CB9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $CBF, $3
    .addr .loword(SpriteFrames_D2+2526)
    .incbin "assets/vm/ai_types.bin", $CC4, $1
    .addr .loword(AnimTable_TypeCC)
    .addr .loword(AnimTable_TypeCC)
    .incbin "assets/vm/ai_types.bin", $CC9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $CCF, $3
    .addr .loword(SpriteFrames_D2+2530)
    .incbin "assets/vm/ai_types.bin", $CD4, $1
    .addr .loword(AnimTable_TypeB5)
    .addr .loword(AnimTable_TypeB5)
    .incbin "assets/vm/ai_types.bin", $CD9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $CDF, $3
    .addr .loword(SpriteFrames_D2+2534)
    .incbin "assets/vm/ai_types.bin", $CE4, $1
    .addr .loword(AnimTable_TypeCE)
    .addr .loword(AnimTable_TypeCE)
    .incbin "assets/vm/ai_types.bin", $CE9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $CEF, $3
    .addr .loword(SpriteFrames_D2+2542)
    .incbin "assets/vm/ai_types.bin", $CF4, $1
    .addr .loword(AnimTable_Shopkeeper)
    .addr .loword(AnimTable_Shopkeeper)
    .incbin "assets/vm/ai_types.bin", $CF9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $CFF, $3
    .addr .loword(SpriteFrames_D2+2666)
    .incbin "assets/vm/ai_types.bin", $D04, $1
    .addr .loword(AnimTable_TypeD0)
    .addr .loword(AnimTable_TypeD0)
    .incbin "assets/vm/ai_types.bin", $D09, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D0F, $3
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $D14, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $D19, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D1F, $3
    .addr .loword(SpriteFrames_D2+2628)
    .incbin "assets/vm/ai_types.bin", $D24, $1
    .addr .loword(AnimTable_CrystalOrb)
    .addr .loword(AnimTable_CrystalOrb)
    .incbin "assets/vm/ai_types.bin", $D29, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D2F, $3
    .addr .loword(SpriteFrames_D2+2614)
    .incbin "assets/vm/ai_types.bin", $D34, $1
    .addr .loword(AnimTable_TypeD3)
    .addr .loword(AnimTable_TypeD3)
    .incbin "assets/vm/ai_types.bin", $D39, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D3F, $3
    .addr .loword(SpriteFrames_D2+1594)
    .incbin "assets/vm/ai_types.bin", $D44, $1
    .addr .loword(AnimTable_TypeD4)
    .addr .loword(AnimTable_TypeD4)
    .incbin "assets/vm/ai_types.bin", $D49, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D4F, $3
    .addr .loword(SpriteFrames_D2+1610)
    .incbin "assets/vm/ai_types.bin", $D54, $1
    .addr .loword(AnimTable_TypeD5)
    .addr .loword(AnimTable_TypeD5)
    .incbin "assets/vm/ai_types.bin", $D59, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D5F, $3
    .addr .loword(SpriteFrames_D2+1610)
    .incbin "assets/vm/ai_types.bin", $D64, $1
    .addr .loword(AnimTable_TypeD6)
    .addr .loword(AnimTable_TypeD6)
    .incbin "assets/vm/ai_types.bin", $D69, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D6F, $3
    .addr .loword(SpriteFrames_D2+1750)
    .incbin "assets/vm/ai_types.bin", $D74, $1
    .addr .loword(AnimTable_Type9B)
    .addr .loword(AnimTable_Type9B)
    .incbin "assets/vm/ai_types.bin", $D79, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D7F, $3
    .addr .loword(SpriteFrames_D2+1580)
    .incbin "assets/vm/ai_types.bin", $D84, $1
    .addr .loword(AnimTable_TypeD8)
    .addr .loword(AnimTable_TypeD8)
    .incbin "assets/vm/ai_types.bin", $D89, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D8F, $3
    .addr .loword(SpriteFrames_D2+1588)
    .incbin "assets/vm/ai_types.bin", $D94, $1
    .addr .loword(AnimTable_TypeD9)
    .addr .loword(AnimTable_TypeD9)
    .incbin "assets/vm/ai_types.bin", $D99, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D9F, $3
    .addr .loword(SpriteFrames_D2+1588)
    .incbin "assets/vm/ai_types.bin", $DA4, $1
    .addr .loword(AnimTable_TypeDA)
    .addr .loword(AnimTable_TypeDA)
    .incbin "assets/vm/ai_types.bin", $DA9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $DAF, $3
    .addr .loword(SpriteFrames_D2+2588)
    .incbin "assets/vm/ai_types.bin", $DB4, $1
    .addr .loword(AnimTable_TypeDB)
    .addr .loword(AnimTable_TypeDB)
    .incbin "assets/vm/ai_types.bin", $DB9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $DBF, $3
    .addr .loword(SpriteFrames_D2+1588)
    .incbin "assets/vm/ai_types.bin", $DC4, $1
    .addr .loword(AnimTable_TypeD4)
    .addr .loword(AnimTable_TypeD4)
    .incbin "assets/vm/ai_types.bin", $DC9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $DCF, $3
    .addr .loword(SpriteFrames_D2+1594)
    .incbin "assets/vm/ai_types.bin", $DD4, $1
    .addr .loword(AnimTable_TypeD9)
    .addr .loword(AnimTable_TypeD9)
    .incbin "assets/vm/ai_types.bin", $DD9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $DDF, $3
    .addr .loword(SpriteFrames_D2+1594)
    .incbin "assets/vm/ai_types.bin", $DE4, $1
    .addr .loword(AnimTable_TypeDA)
    .addr .loword(AnimTable_TypeDA)
    .incbin "assets/vm/ai_types.bin", $DE9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $DEF, $3
    .addr .loword(SpriteFrames_D2+2604)
    .incbin "assets/vm/ai_types.bin", $DF4, $1
    .addr .loword(AnimTable_TypeDF)
    .addr .loword(AnimTable_TypeDF)
    .incbin "assets/vm/ai_types.bin", $DF9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $DFF, $3
    .addr .loword(SpriteFrames_D2+462)
    .incbin "assets/vm/ai_types.bin", $E04, $1
    .addr .loword(AnimTable_TypeE0)
    .addr .loword(AttackTable_TypeE0)
    .incbin "assets/vm/ai_types.bin", $E09, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E0F, $3
    .addr .loword(SpriteFrames_D2+974)
    .incbin "assets/vm/ai_types.bin", $E14, $1
    .addr .loword(AnimTable_TypeE0)
    .addr .loword(AttackTable_TypeE0)
    .incbin "assets/vm/ai_types.bin", $E19, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E1F, $3
    .addr .loword(SpriteFrames_D2+1486)
    .incbin "assets/vm/ai_types.bin", $E24, $1
    .addr .loword(AnimTable_TypeE0)
    .addr .loword(AttackTable_TypeE0)
    .incbin "assets/vm/ai_types.bin", $E29, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E2F, $3
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $E34, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $E39, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E3F, $3
    .addr .loword(SpriteFrames_D2)
    .incbin "assets/vm/ai_types.bin", $E44, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $E49, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E4F, $3
    .addr .loword(SpriteFrames_D2+512)
    .incbin "assets/vm/ai_types.bin", $E54, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $E59, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E5F, $3
    .addr .loword(SpriteFrames_D2+1024)
    .incbin "assets/vm/ai_types.bin", $E64, $1
    .addr .loword(AnimTable_ShadowX3)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $E69, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E6F, $3
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $E74, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $E79, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E7F, $3
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $E84, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $E89, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E8F, $3
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $E94, $1
    .addr .loword(AnimTable_Type84)
    .addr .loword(AnimTable_Type84)
    .incbin "assets/vm/ai_types.bin", $E99, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E9F, $3
    .addr .loword(SpriteFrames_D2+1410)
    .incbin "assets/vm/ai_types.bin", $EA4, $1
    .addr .loword(AnimTable_MagicLock)
    .addr .loword(AnimTable_MagicLock)
    .incbin "assets/vm/ai_types.bin", $EA9, $2
    .addr .loword(FrameList_MagicLock)
    .addr .loword(FrameList_MagicLock)
    .incbin "assets/vm/ai_types.bin", $EAF, $3
    .addr .loword(SpriteFrames_D2+2630)
    .incbin "assets/vm/ai_types.bin", $EB4, $1
    .addr .loword(AnimTable_MagicLock)
    .addr .loword(AnimTable_MagicLock)
    .incbin "assets/vm/ai_types.bin", $EB9, $2
    .addr .loword(FrameList_MagicLock)
    .addr .loword(FrameList_MagicLock)
    .incbin "assets/vm/ai_types.bin", $EBF, $3
    .addr .loword(SpriteFrames_D2+2560)
    .incbin "assets/vm/ai_types.bin", $EC4, $1
    .addr .loword(AnimTable_TypeD0)
    .addr .loword(AnimTable_TypeD0)
    .incbin "assets/vm/ai_types.bin", $EC9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $ECF, $3
    .addr .loword(SpriteFrames_D2+2558)
    .incbin "assets/vm/ai_types.bin", $ED4, $1
    .addr .loword(AnimTable_TypeD0)
    .addr .loword(AnimTable_TypeD0)
    .incbin "assets/vm/ai_types.bin", $ED9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $EDF, $3
    .addr .loword(SpriteFrames_D2+2550)
    .incbin "assets/vm/ai_types.bin", $EE4, $1
    .addr .loword(AnimTable_Type54)
    .addr .loword(AnimTable_Type54)
    .incbin "assets/vm/ai_types.bin", $EE9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $EEF, $3
    .addr .loword(SpriteFrames_D2+2554)
    .incbin "assets/vm/ai_types.bin", $EF4, $1
    .addr .loword(AnimTable_Type54)
    .addr .loword(AnimTable_Type54)
    .incbin "assets/vm/ai_types.bin", $EF9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $EFF, $3
    .addr .loword(SpriteFrames_D2+2562)
    .incbin "assets/vm/ai_types.bin", $F04, $1
    .addr .loword(AnimTable_TypeF0)
    .addr .loword(AnimTable_TypeF0)
    .incbin "assets/vm/ai_types.bin", $F09, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $F0F, $3
    .addr .loword(SpriteFrames_D2+2562)
    .incbin "assets/vm/ai_types.bin", $F14, $1
    .addr .loword(AnimTable_TypeF0)
    .addr .loword(AnimTable_TypeF0)
    .incbin "assets/vm/ai_types.bin", $F19, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $F1F, $3
    .addr .loword(SpriteFrames_D2+2562)
    .incbin "assets/vm/ai_types.bin", $F24, $1
    .addr .loword(AnimTable_TypeF0)
    .addr .loword(AnimTable_TypeF0)
    .incbin "assets/vm/ai_types.bin", $F29, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $F2F, $3
    .addr .loword(SpriteFrames_D2+2576)
    .incbin "assets/vm/ai_types.bin", $F34, $1
    .addr .loword(AnimTable_TypeF3)
    .addr .loword(AnimTable_TypeF3)
    .incbin "assets/vm/ai_types.bin", $F39, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $F3F, $3
    .addr .loword(SpriteFrames_D2+2576)
    .incbin "assets/vm/ai_types.bin", $F44, $1
    .addr .loword(AnimTable_TypeF3)
    .addr .loword(AnimTable_TypeF3)
    .incbin "assets/vm/ai_types.bin", $F49, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $F4F, $3
    .addr .loword(SpriteFrames_D2+2576)
    .incbin "assets/vm/ai_types.bin", $F54, $1
    .addr .loword(AnimTable_TypeF3)
    .addr .loword(AnimTable_TypeF3)
    .incbin "assets/vm/ai_types.bin", $F59, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $F5F, $3
    .addr .loword(SpriteFrames_D2+462)
    .incbin "assets/vm/ai_types.bin", $F64, $1
    .addr .loword(AnimTable_TypeE0)
    .addr .loword(FrameList_Set5+336)
    .incbin "assets/vm/ai_types.bin", $F69, $2
    .addr .loword(AttackAnim_ByMonsterType+128)
    .addr .loword(AttackAnim_ByMonsterType+128)
    .incbin "assets/vm/ai_types.bin", $F6F, $3
    .addr .loword(SpriteFrames_D2+974)
    .incbin "assets/vm/ai_types.bin", $F74, $1
    .addr .loword(AnimTable_TypeE0)
    .addr .loword(FrameList_Set5+336)
    .incbin "assets/vm/ai_types.bin", $F79, $2
    .addr .loword(AttackAnim_ByMonsterType+128)
    .addr .loword(AttackAnim_ByMonsterType+128)
    .incbin "assets/vm/ai_types.bin", $F7F, $3
    .addr .loword(SpriteFrames_D2+1486)
    .incbin "assets/vm/ai_types.bin", $F84, $1
    .addr .loword(AnimTable_TypeE0)
    .addr .loword(FrameList_Set5+336)
    .incbin "assets/vm/ai_types.bin", $F89, $2
    .addr .loword(AttackAnim_ByMonsterType+128)
    .addr .loword(AttackAnim_ByMonsterType+128)
    .incbin "assets/vm/ai_types.bin", $F8F, $3
    .addr .loword(SpriteFrames_D3+1520)
    .incbin "assets/vm/ai_types.bin", $F94, $1
    .addr .loword(AnimTable_TypeF9)
    .addr .loword(AnimTable_TypeF9)
    .incbin "assets/vm/ai_types.bin", $F99, $2
    .addr .loword(FrameList_TypeF9)
    .addr .loword(FrameList_TypeF9)
    .incbin "assets/vm/ai_types.bin", $F9F, $3
    .addr .loword(SpriteFrames_D3+1544)
    .incbin "assets/vm/ai_types.bin", $FA4, $1
    .addr .loword(AnimTable_TypeFA)
    .addr .loword(AnimTable_TypeFA)
    .incbin "assets/vm/ai_types.bin", $FA9, $2
    .addr .loword(FrameList_TypeF9)
    .addr .loword(FrameList_TypeF9)
    .incbin "assets/vm/ai_types.bin", $FAF, $3
    .addr .loword(SpriteFrames_D3+1586)
    .incbin "assets/vm/ai_types.bin", $FB4, $1
    .addr .loword(AnimTable_TypeFB)
    .addr .loword(AnimTable_TypeFB)
    .incbin "assets/vm/ai_types.bin", $FB9, $2
    .addr .loword(FrameList_TypeF9)
    .addr .loword(FrameList_TypeF9)
    .incbin "assets/vm/ai_types.bin", $FBF, $3
    .addr .loword(SpriteFrames_D3+1606)
    .incbin "assets/vm/ai_types.bin", $FC4, $1
    .addr .loword(AnimTable_TypeFC)
    .addr .loword(AnimTable_TypeFC)
    .incbin "assets/vm/ai_types.bin", $FC9, $2
    .addr .loword(FrameList_TypeF9)
    .addr .loword(FrameList_TypeF9)
    .incbin "assets/vm/ai_types.bin", $FCF, $3
    .addr .loword(SpriteFrames_D3+1622)
    .incbin "assets/vm/ai_types.bin", $FD4, $1
    .addr .loword(AnimTable_TypeFD)
    .addr .loword(AnimTable_TypeFD)
    .incbin "assets/vm/ai_types.bin", $FD9, $2
    .addr .loword(FrameList_TypeF9)
    .addr .loword(FrameList_TypeF9)
    .incbin "assets/vm/ai_types.bin", $FDF, $3
    .addr .loword(SpriteFrames_D3+1658)
    .incbin "assets/vm/ai_types.bin", $FE4, $1
    .addr .loword(AnimTable_TypeFE)
    .addr .loword(AnimTable_TypeFE)
    .incbin "assets/vm/ai_types.bin", $FE9, $2
    .addr .loword(FrameList_TypeF9)
    .addr .loword(FrameList_TypeF9)
    .incbin "assets/vm/ai_types.bin", $FEF, $3
    .addr .loword(SpriteFrames_D3+1684)
    .incbin "assets/vm/ai_types.bin", $FF4, $1
    .addr .loword(AnimTable_TypeFF)
    .addr .loword(AnimTable_TypeFF)
    .incbin "assets/vm/ai_types.bin", $FF9, $2
    .addr .loword(FrameList_TypeF9)
    .addr .loword(FrameList_TypeF9)
    .incbin "assets/vm/ai_types.bin", $FFF, $1

Stats_Weapons:
    .incbin "assets/tables/weapons.bin"

Stats_Monsters:
    .incbin "assets/tables/monsters.bin"

; 8 records of 4 bytes by spellSpirit: caster colour-set nibbles and piece table (Spell_StartEffect).
Spell_SpiritCasterTable:
    .incbin "assets/tables/spell_2a80.bin", $0, $2
    .addr .loword(Pieces_Caster)
    .incbin "assets/tables/spell_2a80.bin", $4, $2
    .addr .loword(Pieces_Spirit1)
    .incbin "assets/tables/spell_2a80.bin", $8, $2
    .addr .loword(Pieces_Spirit2)
    .incbin "assets/tables/spell_2a80.bin", $C, $2
    .addr .loword(Pieces_Spirit3)
    .incbin "assets/tables/spell_2a80.bin", $10, $2
    .addr .loword(Pieces_Spirit4)
    .incbin "assets/tables/spell_2a80.bin", $14, $2
    .addr .loword(Pieces_Spirit5)
    .incbin "assets/tables/spell_2a80.bin", $18, $2
    .addr .loword(Pieces_Spirit6)
    .incbin "assets/tables/spell_2a80.bin", $1C, $2
    .addr .loword(Pieces_Spirit7)

Stats_Spells:
    .addr .loword(Anim_Scripts+10802)
    .incbin "assets/tables/spells.bin", $2, $8
    .addr .loword(Pieces_Spell00_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+11654)
    .incbin "assets/tables/spells.bin", $10, $2
    .addr .loword(Pieces_Spell00_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+11654)
    .incbin "assets/tables/spells.bin", $18, $2
    .addr .loword(Pieces_Spell00_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+11721)
    .incbin "assets/tables/spells.bin", $20, $2
    .addr .loword(Pieces_Spell00_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+11721)
    .incbin "assets/tables/spells.bin", $28, $2
    .addr .loword(Pieces_Spell00_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+11721)
    .incbin "assets/tables/spells.bin", $30, $2
    .addr .loword(Pieces_Spell00_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+11721)
    .incbin "assets/tables/spells.bin", $38, $8
    .addr .loword(Anim_Scripts+10802)
    .incbin "assets/tables/spells.bin", $42, $8
    .addr .loword(Pieces_Spell01_B1)
    .addr .loword(Anim_Scripts+15084)
    .addr .loword(Anim_Scripts+11788)
    .incbin "assets/tables/spells.bin", $50, $2
    .addr .loword(Pieces_Spell01_B1)
    .addr .loword(Anim_Scripts+15084)
    .addr .loword(Anim_Scripts+11788)
    .incbin "assets/tables/spells.bin", $58, $2
    .addr .loword(Pieces_Spell01_B3)
    .addr .loword(Anim_Scripts+15085)
    .addr .loword(Anim_Scripts+11788)
    .incbin "assets/tables/spells.bin", $60, $2
    .addr .loword(Pieces_Spell01_B3)
    .addr .loword(Anim_Scripts+15085)
    .addr .loword(Anim_Scripts+11788)
    .incbin "assets/tables/spells.bin", $68, $2
    .addr .loword(Pieces_Spell01_B5)
    .addr .loword(Anim_Scripts+15085)
    .addr .loword(Anim_Scripts+11833)
    .incbin "assets/tables/spells.bin", $70, $2
    .addr .loword(Pieces_Spell01_B5)
    .addr .loword(Anim_Scripts+15085)
    .addr .loword(Anim_Scripts+11833)
    .incbin "assets/tables/spells.bin", $78, $8
    .addr .loword(Anim_Scripts+10802)
    .incbin "assets/tables/spells.bin", $82, $8
    .addr .loword(Pieces_Spell02_B1)
    .addr .loword(Anim_Scripts+15085)
    .addr .loword(Anim_Scripts+11909)
    .incbin "assets/tables/spells.bin", $90, $2
    .addr .loword(Pieces_Spell02_B1)
    .addr .loword(Anim_Scripts+15085)
    .addr .loword(Anim_Scripts+11909)
    .incbin "assets/tables/spells.bin", $98, $2
    .addr .loword(Pieces_Spell02_B3)
    .addr .loword(Anim_Scripts+15085)
    .addr .loword(Anim_Scripts+11939)
    .incbin "assets/tables/spells.bin", $A0, $2
    .addr .loword(Pieces_Spell02_B3)
    .addr .loword(Anim_Scripts+15085)
    .addr .loword(Anim_Scripts+11939)
    .incbin "assets/tables/spells.bin", $A8, $2
    .addr .loword(Pieces_Spell02_B5)
    .addr .loword(Anim_Scripts+15085)
    .addr .loword(Anim_Scripts+11975)
    .incbin "assets/tables/spells.bin", $B0, $2
    .addr .loword(Pieces_Spell02_B5)
    .addr .loword(Anim_Scripts+15085)
    .addr .loword(Anim_Scripts+11975)
    .incbin "assets/tables/spells.bin", $B8, $8
    .addr .loword(Anim_Scripts+10802)
    .incbin "assets/tables/spells.bin", $C2, $8
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15086)
    .addr .loword(Anim_Scripts+12013)
    .incbin "assets/tables/spells.bin", $D0, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15086)
    .addr .loword(Anim_Scripts+12013)
    .incbin "assets/tables/spells.bin", $D8, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15086)
    .addr .loword(Anim_Scripts+12013)
    .incbin "assets/tables/spells.bin", $E0, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15086)
    .addr .loword(Anim_Scripts+12013)
    .incbin "assets/tables/spells.bin", $E8, $2
    .addr .loword(Pieces_Spell03_B5)
    .addr .loword(Anim_Scripts+15086)
    .addr .loword(Anim_Scripts+12013)
    .incbin "assets/tables/spells.bin", $F0, $2
    .addr .loword(Pieces_Spell03_B5)
    .addr .loword(Anim_Scripts+15086)
    .addr .loword(Anim_Scripts+12013)
    .incbin "assets/tables/spells.bin", $F8, $8
    .addr .loword(Anim_Scripts+10802)
    .incbin "assets/tables/spells.bin", $102, $8
    .addr .loword(Pieces_Spell04_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12034)
    .incbin "assets/tables/spells.bin", $110, $2
    .addr .loword(Pieces_Spell04_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12034)
    .incbin "assets/tables/spells.bin", $118, $2
    .addr .loword(Pieces_Spell04_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12034)
    .incbin "assets/tables/spells.bin", $120, $2
    .addr .loword(Pieces_Spell04_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12034)
    .incbin "assets/tables/spells.bin", $128, $2
    .addr .loword(Pieces_Spell04_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12051)
    .incbin "assets/tables/spells.bin", $130, $2
    .addr .loword(Pieces_Spell04_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12051)
    .incbin "assets/tables/spells.bin", $138, $8
    .addr .loword(Anim_Scripts+10802)
    .incbin "assets/tables/spells.bin", $142, $8
    .addr .loword(Pieces_Spell05_B1)
    .addr .loword(Anim_Scripts+12087)
    .addr .loword(Anim_Scripts+12068)
    .incbin "assets/tables/spells.bin", $150, $2
    .addr .loword(Pieces_Spell05_B1)
    .addr .loword(Anim_Scripts+12087)
    .addr .loword(Anim_Scripts+12068)
    .incbin "assets/tables/spells.bin", $158, $2
    .addr .loword(Pieces_Spell05_B3)
    .addr .loword(Anim_Scripts+12087)
    .addr .loword(Anim_Scripts+12087)
    .incbin "assets/tables/spells.bin", $160, $2
    .addr .loword(Pieces_Spell05_B3)
    .addr .loword(Anim_Scripts+12087)
    .addr .loword(Anim_Scripts+12087)
    .incbin "assets/tables/spells.bin", $168, $2
    .addr .loword(Pieces_Spell05_B5)
    .addr .loword(Anim_Scripts+12087)
    .addr .loword(Anim_Scripts+12087)
    .incbin "assets/tables/spells.bin", $170, $2
    .addr .loword(Pieces_Spell05_B5)
    .addr .loword(Anim_Scripts+12087)
    .addr .loword(Anim_Scripts+12087)
    .incbin "assets/tables/spells.bin", $178, $8
    .addr .loword(Anim_Scripts+10694)
    .incbin "assets/tables/spells.bin", $182, $8
    .addr .loword(Pieces_Spell06_B1)
    .addr .loword(Anim_Scripts+15094)
    .addr .loword(Anim_Scripts+12108)
    .incbin "assets/tables/spells.bin", $190, $2
    .addr .loword(Pieces_Spell06_B1)
    .addr .loword(Anim_Scripts+15094)
    .addr .loword(Anim_Scripts+12108)
    .incbin "assets/tables/spells.bin", $198, $2
    .addr .loword(Pieces_Spell06_B3)
    .addr .loword(Anim_Scripts+15094)
    .addr .loword(Anim_Scripts+12118)
    .incbin "assets/tables/spells.bin", $1A0, $2
    .addr .loword(Pieces_Spell06_B3)
    .addr .loword(Anim_Scripts+15094)
    .addr .loword(Anim_Scripts+12118)
    .incbin "assets/tables/spells.bin", $1A8, $2
    .addr .loword(Pieces_Spell06_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12128)
    .incbin "assets/tables/spells.bin", $1B0, $2
    .addr .loword(Pieces_Spell06_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12128)
    .incbin "assets/tables/spells.bin", $1B8, $8
    .addr .loword(Anim_Scripts+10694)
    .incbin "assets/tables/spells.bin", $1C2, $8
    .addr .loword(Pieces_Spell07_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12192)
    .incbin "assets/tables/spells.bin", $1D0, $2
    .addr .loword(Pieces_Spell07_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12192)
    .incbin "assets/tables/spells.bin", $1D8, $2
    .addr .loword(Pieces_Spell07_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12238)
    .incbin "assets/tables/spells.bin", $1E0, $2
    .addr .loword(Pieces_Spell07_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12238)
    .incbin "assets/tables/spells.bin", $1E8, $2
    .addr .loword(Pieces_Spell07_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12302)
    .incbin "assets/tables/spells.bin", $1F0, $2
    .addr .loword(Pieces_Spell07_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12302)
    .incbin "assets/tables/spells.bin", $1F8, $8
    .addr .loword(Anim_Scripts+10694)
    .incbin "assets/tables/spells.bin", $202, $8
    .addr .loword(Pieces_Spell08_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12422)
    .incbin "assets/tables/spells.bin", $210, $2
    .addr .loword(Pieces_Spell08_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12422)
    .incbin "assets/tables/spells.bin", $218, $2
    .addr .loword(Pieces_Spell08_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12422)
    .incbin "assets/tables/spells.bin", $220, $2
    .addr .loword(Pieces_Spell08_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12422)
    .incbin "assets/tables/spells.bin", $228, $2
    .addr .loword(Pieces_Spell08_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12454)
    .incbin "assets/tables/spells.bin", $230, $2
    .addr .loword(Pieces_Spell08_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12454)
    .incbin "assets/tables/spells.bin", $238, $8
    .addr .loword(Anim_Scripts+10694)
    .incbin "assets/tables/spells.bin", $242, $8
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15098)
    .addr .loword(Anim_Scripts+12486)
    .incbin "assets/tables/spells.bin", $250, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15098)
    .addr .loword(Anim_Scripts+12486)
    .incbin "assets/tables/spells.bin", $258, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15098)
    .addr .loword(Anim_Scripts+12486)
    .incbin "assets/tables/spells.bin", $260, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15098)
    .addr .loword(Anim_Scripts+12486)
    .incbin "assets/tables/spells.bin", $268, $2
    .addr .loword(Pieces_Spell03_B5)
    .addr .loword(Anim_Scripts+15098)
    .addr .loword(Anim_Scripts+12486)
    .incbin "assets/tables/spells.bin", $270, $2
    .addr .loword(Pieces_Spell03_B5)
    .addr .loword(Anim_Scripts+15098)
    .addr .loword(Anim_Scripts+12486)
    .incbin "assets/tables/spells.bin", $278, $8
    .addr .loword(Anim_Scripts+10694)
    .incbin "assets/tables/spells.bin", $282, $8
    .addr .loword(Pieces_Spell0A_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12507)
    .incbin "assets/tables/spells.bin", $290, $2
    .addr .loword(Pieces_Spell0A_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12507)
    .incbin "assets/tables/spells.bin", $298, $2
    .addr .loword(Pieces_Spell0A_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12507)
    .incbin "assets/tables/spells.bin", $2A0, $2
    .addr .loword(Pieces_Spell0A_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12507)
    .incbin "assets/tables/spells.bin", $2A8, $2
    .addr .loword(Pieces_Spell0A_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12507)
    .incbin "assets/tables/spells.bin", $2B0, $2
    .addr .loword(Pieces_Spell0A_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12507)
    .incbin "assets/tables/spells.bin", $2B8, $8
    .addr .loword(Anim_Scripts+10694)
    .incbin "assets/tables/spells.bin", $2C2, $8
    .addr .loword(Pieces_Spell0B_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12527)
    .incbin "assets/tables/spells.bin", $2D0, $2
    .addr .loword(Pieces_Spell0B_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12527)
    .incbin "assets/tables/spells.bin", $2D8, $2
    .addr .loword(Pieces_Spell0B_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12546)
    .incbin "assets/tables/spells.bin", $2E0, $2
    .addr .loword(Pieces_Spell0B_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12546)
    .incbin "assets/tables/spells.bin", $2E8, $2
    .addr .loword(Pieces_Spell0B_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12569)
    .incbin "assets/tables/spells.bin", $2F0, $2
    .addr .loword(Pieces_Spell0B_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12569)
    .incbin "assets/tables/spells.bin", $2F8, $8
    .addr .loword(Anim_Scripts+10720)
    .incbin "assets/tables/spells.bin", $302, $8
    .addr .loword(Pieces_Spell0C_B1)
    .addr .loword(Anim_Scripts+15106)
    .addr .loword(Anim_Scripts+12601)
    .incbin "assets/tables/spells.bin", $310, $2
    .addr .loword(Pieces_Spell0C_B2)
    .addr .loword(Anim_Scripts+15106)
    .addr .loword(Anim_Scripts+12626)
    .incbin "assets/tables/spells.bin", $318, $2
    .addr .loword(Pieces_Spell0C_B3)
    .addr .loword(Anim_Scripts+15106)
    .addr .loword(Anim_Scripts+12655)
    .incbin "assets/tables/spells.bin", $320, $2
    .addr .loword(Pieces_Spell0C_B4)
    .addr .loword(Anim_Scripts+15106)
    .addr .loword(Anim_Scripts+12688)
    .incbin "assets/tables/spells.bin", $328, $2
    .addr .loword(Pieces_Spell0C_B4)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12688)
    .incbin "assets/tables/spells.bin", $330, $2
    .addr .loword(Pieces_Spell0C_B4)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12688)
    .incbin "assets/tables/spells.bin", $338, $8
    .addr .loword(Anim_Scripts+10720)
    .incbin "assets/tables/spells.bin", $342, $8
    .addr .loword(Pieces_Spell0D_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12728)
    .incbin "assets/tables/spells.bin", $350, $2
    .addr .loword(Pieces_Spell0D_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12728)
    .incbin "assets/tables/spells.bin", $358, $2
    .addr .loword(Pieces_Spell0D_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12753)
    .incbin "assets/tables/spells.bin", $360, $2
    .addr .loword(Pieces_Spell0D_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12753)
    .incbin "assets/tables/spells.bin", $368, $2
    .addr .loword(Pieces_Spell0D_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12808)
    .incbin "assets/tables/spells.bin", $370, $2
    .addr .loword(Pieces_Spell0D_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+12808)
    .incbin "assets/tables/spells.bin", $378, $8
    .addr .loword(Anim_Scripts+10720)
    .incbin "assets/tables/spells.bin", $382, $8
    .addr .loword(Pieces_Spell0E_B1)
    .addr .loword(Anim_Scripts+15117)
    .addr .loword(Anim_Scripts+12809)
    .incbin "assets/tables/spells.bin", $390, $2
    .addr .loword(Pieces_Spell0E_B1)
    .addr .loword(Anim_Scripts+15117)
    .addr .loword(Anim_Scripts+12833)
    .incbin "assets/tables/spells.bin", $398, $2
    .addr .loword(Pieces_Spell0E_B3)
    .addr .loword(Anim_Scripts+15117)
    .addr .loword(Anim_Scripts+12871)
    .incbin "assets/tables/spells.bin", $3A0, $2
    .addr .loword(Pieces_Spell0E_B3)
    .addr .loword(Anim_Scripts+15117)
    .addr .loword(Anim_Scripts+12925)
    .incbin "assets/tables/spells.bin", $3A8, $2
    .addr .loword(Pieces_Spell0E_B5)
    .addr .loword(Anim_Scripts+15117)
    .addr .loword(Anim_Scripts+12988)
    .incbin "assets/tables/spells.bin", $3B0, $2
    .addr .loword(Pieces_Spell0E_B5)
    .addr .loword(Anim_Scripts+15117)
    .addr .loword(Anim_Scripts+12988)
    .incbin "assets/tables/spells.bin", $3B8, $8
    .addr .loword(Anim_Scripts+10720)
    .incbin "assets/tables/spells.bin", $3C2, $8
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15117)
    .addr .loword(Anim_Scripts+13081)
    .incbin "assets/tables/spells.bin", $3D0, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15117)
    .addr .loword(Anim_Scripts+13081)
    .incbin "assets/tables/spells.bin", $3D8, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15117)
    .addr .loword(Anim_Scripts+13081)
    .incbin "assets/tables/spells.bin", $3E0, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15117)
    .addr .loword(Anim_Scripts+13081)
    .incbin "assets/tables/spells.bin", $3E8, $2
    .addr .loword(Pieces_Spell03_B5)
    .addr .loword(Anim_Scripts+15117)
    .addr .loword(Anim_Scripts+13081)
    .incbin "assets/tables/spells.bin", $3F0, $2
    .addr .loword(Pieces_Spell03_B5)
    .addr .loword(Anim_Scripts+15117)
    .addr .loword(Anim_Scripts+13081)
    .incbin "assets/tables/spells.bin", $3F8, $8
    .addr .loword(Anim_Scripts+10720)
    .incbin "assets/tables/spells.bin", $402, $8
    .addr .loword(Pieces_Spell10_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13101)
    .incbin "assets/tables/spells.bin", $410, $2
    .addr .loword(Pieces_Spell10_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13101)
    .incbin "assets/tables/spells.bin", $418, $2
    .addr .loword(Pieces_Spell10_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13101)
    .incbin "assets/tables/spells.bin", $420, $2
    .addr .loword(Pieces_Spell10_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13101)
    .incbin "assets/tables/spells.bin", $428, $2
    .addr .loword(Pieces_Spell10_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13141)
    .incbin "assets/tables/spells.bin", $430, $2
    .addr .loword(Pieces_Spell10_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13141)
    .incbin "assets/tables/spells.bin", $438, $8
    .addr .loword(Anim_Scripts+10720)
    .incbin "assets/tables/spells.bin", $442, $8
    .addr .loword(Pieces_Spell11_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13142)
    .incbin "assets/tables/spells.bin", $450, $2
    .addr .loword(Pieces_Spell11_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13142)
    .incbin "assets/tables/spells.bin", $458, $2
    .addr .loword(Pieces_Spell11_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13169)
    .incbin "assets/tables/spells.bin", $460, $2
    .addr .loword(Pieces_Spell11_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13169)
    .incbin "assets/tables/spells.bin", $468, $2
    .addr .loword(Pieces_Spell11_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13189)
    .incbin "assets/tables/spells.bin", $470, $2
    .addr .loword(Pieces_Spell11_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13189)
    .incbin "assets/tables/spells.bin", $478, $8
    .addr .loword(Anim_Scripts+10748)
    .incbin "assets/tables/spells.bin", $482, $8
    .addr .loword(Pieces_Spell12_B1)
    .addr .loword(Anim_Scripts+15126)
    .addr .loword(Anim_Scripts+13220)
    .incbin "assets/tables/spells.bin", $490, $2
    .addr .loword(Pieces_Spell12_B2)
    .addr .loword(Anim_Scripts+15138)
    .addr .loword(Anim_Scripts+13220)
    .incbin "assets/tables/spells.bin", $498, $2
    .addr .loword(Pieces_Spell12_B2)
    .addr .loword(Anim_Scripts+15138)
    .addr .loword(Anim_Scripts+13220)
    .incbin "assets/tables/spells.bin", $4A0, $2
    .addr .loword(Pieces_Spell12_B4)
    .addr .loword(Anim_Scripts+15138)
    .addr .loword(Anim_Scripts+13220)
    .incbin "assets/tables/spells.bin", $4A8, $2
    .addr .loword(Pieces_Spell12_B5)
    .addr .loword(Anim_Scripts+15152)
    .addr .loword(Anim_Scripts+13236)
    .incbin "assets/tables/spells.bin", $4B0, $2
    .addr .loword(Pieces_Spell12_B5)
    .addr .loword(Anim_Scripts+15152)
    .addr .loword(Anim_Scripts+13236)
    .incbin "assets/tables/spells.bin", $4B8, $8
    .addr .loword(Anim_Scripts+10748)
    .incbin "assets/tables/spells.bin", $4C2, $8
    .addr .loword(Pieces_Spell13_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13259)
    .incbin "assets/tables/spells.bin", $4D0, $2
    .addr .loword(Pieces_Spell13_B2)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13304)
    .incbin "assets/tables/spells.bin", $4D8, $2
    .addr .loword(Pieces_Spell13_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13354)
    .incbin "assets/tables/spells.bin", $4E0, $2
    .addr .loword(Pieces_Spell13_B4)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13399)
    .incbin "assets/tables/spells.bin", $4E8, $2
    .addr .loword(Pieces_Spell13_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13444)
    .incbin "assets/tables/spells.bin", $4F0, $2
    .addr .loword(Pieces_Spell13_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13444)
    .incbin "assets/tables/spells.bin", $4F8, $8
    .addr .loword(Anim_Scripts+10748)
    .incbin "assets/tables/spells.bin", $502, $8
    .addr .loword(Pieces_Spell14_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13499)
    .incbin "assets/tables/spells.bin", $510, $2
    .addr .loword(Pieces_Spell14_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13499)
    .incbin "assets/tables/spells.bin", $518, $2
    .addr .loword(Pieces_Spell14_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13521)
    .incbin "assets/tables/spells.bin", $520, $2
    .addr .loword(Pieces_Spell14_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13521)
    .incbin "assets/tables/spells.bin", $528, $2
    .addr .loword(Pieces_Spell14_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13551)
    .incbin "assets/tables/spells.bin", $530, $2
    .addr .loword(Pieces_Spell14_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13551)
    .incbin "assets/tables/spells.bin", $538, $8
    .addr .loword(Anim_Scripts+10748)
    .incbin "assets/tables/spells.bin", $542, $8
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15152)
    .addr .loword(Anim_Scripts+13576)
    .incbin "assets/tables/spells.bin", $550, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15152)
    .addr .loword(Anim_Scripts+13576)
    .incbin "assets/tables/spells.bin", $558, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15152)
    .addr .loword(Anim_Scripts+13576)
    .incbin "assets/tables/spells.bin", $560, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15152)
    .addr .loword(Anim_Scripts+13576)
    .incbin "assets/tables/spells.bin", $568, $2
    .addr .loword(Pieces_Spell03_B5)
    .addr .loword(Anim_Scripts+15152)
    .addr .loword(Anim_Scripts+13576)
    .incbin "assets/tables/spells.bin", $570, $2
    .addr .loword(Pieces_Spell03_B5)
    .addr .loword(Anim_Scripts+15152)
    .addr .loword(Anim_Scripts+13576)
    .incbin "assets/tables/spells.bin", $578, $8
    .addr .loword(Anim_Scripts+10748)
    .incbin "assets/tables/spells.bin", $582, $8
    .addr .loword(Pieces_Spell16_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13597)
    .incbin "assets/tables/spells.bin", $590, $2
    .addr .loword(Pieces_Spell16_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13597)
    .incbin "assets/tables/spells.bin", $598, $2
    .addr .loword(Pieces_Spell16_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13611)
    .incbin "assets/tables/spells.bin", $5A0, $2
    .addr .loword(Pieces_Spell16_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13611)
    .incbin "assets/tables/spells.bin", $5A8, $2
    .addr .loword(Pieces_Spell16_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13625)
    .incbin "assets/tables/spells.bin", $5B0, $2
    .addr .loword(Pieces_Spell16_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13625)
    .incbin "assets/tables/spells.bin", $5B8, $8
    .addr .loword(Anim_Scripts+10748)
    .incbin "assets/tables/spells.bin", $5C2, $8
    .addr .loword(Pieces_Spell17_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13639)
    .incbin "assets/tables/spells.bin", $5D0, $2
    .addr .loword(Pieces_Spell17_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13639)
    .incbin "assets/tables/spells.bin", $5D8, $2
    .addr .loword(Pieces_Spell17_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13639)
    .incbin "assets/tables/spells.bin", $5E0, $2
    .addr .loword(Pieces_Spell17_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13639)
    .incbin "assets/tables/spells.bin", $5E8, $2
    .addr .loword(Pieces_Spell17_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13639)
    .incbin "assets/tables/spells.bin", $5F0, $2
    .addr .loword(Pieces_Spell17_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13639)
    .incbin "assets/tables/spells.bin", $5F8, $8
    .addr .loword(Anim_Scripts+10780)
    .incbin "assets/tables/spells.bin", $602, $8
    .addr .loword(Pieces_Spell18_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13662)
    .incbin "assets/tables/spells.bin", $610, $2
    .addr .loword(Pieces_Spell18_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13662)
    .incbin "assets/tables/spells.bin", $618, $2
    .addr .loword(Pieces_Spell18_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13662)
    .incbin "assets/tables/spells.bin", $620, $2
    .addr .loword(Pieces_Spell18_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13662)
    .incbin "assets/tables/spells.bin", $628, $2
    .addr .loword(Pieces_Spell18_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13675)
    .incbin "assets/tables/spells.bin", $630, $2
    .addr .loword(Pieces_Spell18_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13675)
    .incbin "assets/tables/spells.bin", $638, $8
    .addr .loword(Anim_Scripts+10780)
    .incbin "assets/tables/spells.bin", $642, $8
    .addr .loword(Pieces_Spell08_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13691)
    .incbin "assets/tables/spells.bin", $650, $2
    .addr .loword(Pieces_Spell08_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13691)
    .incbin "assets/tables/spells.bin", $658, $2
    .addr .loword(Pieces_Spell08_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13691)
    .incbin "assets/tables/spells.bin", $660, $2
    .addr .loword(Pieces_Spell08_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13691)
    .incbin "assets/tables/spells.bin", $668, $2
    .addr .loword(Pieces_Spell08_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13717)
    .incbin "assets/tables/spells.bin", $670, $2
    .addr .loword(Pieces_Spell08_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13717)
    .incbin "assets/tables/spells.bin", $678, $8
    .addr .loword(Anim_Scripts+10780)
    .incbin "assets/tables/spells.bin", $682, $8
    .addr .loword(Pieces_Spell1A_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13743)
    .incbin "assets/tables/spells.bin", $690, $2
    .addr .loword(Pieces_Spell1A_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13743)
    .incbin "assets/tables/spells.bin", $698, $2
    .addr .loword(Pieces_Spell1A_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13801)
    .incbin "assets/tables/spells.bin", $6A0, $2
    .addr .loword(Pieces_Spell1A_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13801)
    .incbin "assets/tables/spells.bin", $6A8, $2
    .addr .loword(Pieces_Spell1A_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13871)
    .incbin "assets/tables/spells.bin", $6B0, $2
    .addr .loword(Pieces_Spell1A_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13871)
    .incbin "assets/tables/spells.bin", $6B8, $8
    .addr .loword(Anim_Scripts+10780)
    .incbin "assets/tables/spells.bin", $6C2, $8
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15160)
    .addr .loword(Anim_Scripts+13969)
    .incbin "assets/tables/spells.bin", $6D0, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15160)
    .addr .loword(Anim_Scripts+13969)
    .incbin "assets/tables/spells.bin", $6D8, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15160)
    .addr .loword(Anim_Scripts+13969)
    .incbin "assets/tables/spells.bin", $6E0, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15160)
    .addr .loword(Anim_Scripts+13969)
    .incbin "assets/tables/spells.bin", $6E8, $2
    .addr .loword(Pieces_Spell03_B5)
    .addr .loword(Anim_Scripts+15160)
    .addr .loword(Anim_Scripts+13969)
    .incbin "assets/tables/spells.bin", $6F0, $2
    .addr .loword(Pieces_Spell03_B5)
    .addr .loword(Anim_Scripts+15160)
    .addr .loword(Anim_Scripts+13969)
    .incbin "assets/tables/spells.bin", $6F8, $8
    .addr .loword(Anim_Scripts+10780)
    .incbin "assets/tables/spells.bin", $702, $8
    .addr .loword(Pieces_Spell1C_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13989)
    .incbin "assets/tables/spells.bin", $710, $2
    .addr .loword(Pieces_Spell1C_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13989)
    .incbin "assets/tables/spells.bin", $718, $2
    .addr .loword(Pieces_Spell1C_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13989)
    .incbin "assets/tables/spells.bin", $720, $2
    .addr .loword(Pieces_Spell1C_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+13989)
    .incbin "assets/tables/spells.bin", $728, $2
    .addr .loword(Pieces_Spell1C_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14008)
    .incbin "assets/tables/spells.bin", $730, $2
    .addr .loword(Pieces_Spell1C_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14008)
    .incbin "assets/tables/spells.bin", $738, $8
    .addr .loword(Anim_Scripts+10780)
    .incbin "assets/tables/spells.bin", $742, $8
    .addr .loword(Pieces_Spell1D_B1)
    .addr .loword(Anim_Scripts+15168)
    .addr .loword(Anim_Scripts+14046)
    .incbin "assets/tables/spells.bin", $750, $2
    .addr .loword(Pieces_Spell1D_B1)
    .addr .loword(Anim_Scripts+15168)
    .addr .loword(Anim_Scripts+14046)
    .incbin "assets/tables/spells.bin", $758, $2
    .addr .loword(Pieces_Spell1D_B1)
    .addr .loword(Anim_Scripts+15168)
    .addr .loword(Anim_Scripts+14046)
    .incbin "assets/tables/spells.bin", $760, $2
    .addr .loword(Pieces_Spell1D_B1)
    .addr .loword(Anim_Scripts+15168)
    .addr .loword(Anim_Scripts+14046)
    .incbin "assets/tables/spells.bin", $768, $2
    .addr .loword(Pieces_Spell1D_B1)
    .addr .loword(Anim_Scripts+15168)
    .addr .loword(Anim_Scripts+14046)
    .incbin "assets/tables/spells.bin", $770, $2
    .addr .loword(Pieces_Spell1D_B1)
    .addr .loword(Anim_Scripts+15168)
    .addr .loword(Anim_Scripts+14046)
    .incbin "assets/tables/spells.bin", $778, $8
    .addr .loword(Anim_Scripts+10802)
    .incbin "assets/tables/spells.bin", $782, $8
    .addr .loword(Pieces_Spell1E_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14067)
    .incbin "assets/tables/spells.bin", $790, $2
    .addr .loword(Pieces_Spell1E_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14067)
    .incbin "assets/tables/spells.bin", $798, $2
    .addr .loword(Pieces_Spell1E_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14067)
    .incbin "assets/tables/spells.bin", $7A0, $2
    .addr .loword(Pieces_Spell1E_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14067)
    .incbin "assets/tables/spells.bin", $7A8, $2
    .addr .loword(Pieces_Spell1E_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14089)
    .incbin "assets/tables/spells.bin", $7B0, $2
    .addr .loword(Pieces_Spell1E_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14089)
    .incbin "assets/tables/spells.bin", $7B8, $8
    .addr .loword(Anim_Scripts+10802)
    .incbin "assets/tables/spells.bin", $7C2, $8
    .addr .loword(Pieces_Spell0D_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14118)
    .incbin "assets/tables/spells.bin", $7D0, $2
    .addr .loword(Pieces_Spell0D_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14118)
    .incbin "assets/tables/spells.bin", $7D8, $2
    .addr .loword(Pieces_Spell0D_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14159)
    .incbin "assets/tables/spells.bin", $7E0, $2
    .addr .loword(Pieces_Spell0D_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14159)
    .incbin "assets/tables/spells.bin", $7E8, $2
    .addr .loword(Pieces_Spell0D_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14195)
    .incbin "assets/tables/spells.bin", $7F0, $2
    .addr .loword(Pieces_Spell0D_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14195)
    .incbin "assets/tables/spells.bin", $7F8, $8
    .addr .loword(Anim_Scripts+10802)
    .incbin "assets/tables/spells.bin", $802, $8
    .addr .loword(Pieces_Spell20_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14196)
    .incbin "assets/tables/spells.bin", $810, $2
    .addr .loword(Pieces_Spell20_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14196)
    .incbin "assets/tables/spells.bin", $818, $2
    .addr .loword(Pieces_Spell20_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14196)
    .incbin "assets/tables/spells.bin", $820, $2
    .addr .loword(Pieces_Spell20_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14196)
    .incbin "assets/tables/spells.bin", $828, $2
    .addr .loword(Pieces_Spell20_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14196)
    .incbin "assets/tables/spells.bin", $830, $2
    .addr .loword(Pieces_Spell20_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14196)
    .incbin "assets/tables/spells.bin", $838, $8
    .addr .loword(Anim_Scripts+10802)
    .incbin "assets/tables/spells.bin", $842, $8
    .addr .loword(Pieces_Spell21_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14241)
    .incbin "assets/tables/spells.bin", $850, $2
    .addr .loword(Pieces_Spell21_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14241)
    .incbin "assets/tables/spells.bin", $858, $2
    .addr .loword(Pieces_Spell21_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14241)
    .incbin "assets/tables/spells.bin", $860, $2
    .addr .loword(Pieces_Spell21_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14241)
    .incbin "assets/tables/spells.bin", $868, $2
    .addr .loword(Pieces_Spell21_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14282)
    .incbin "assets/tables/spells.bin", $870, $2
    .addr .loword(Pieces_Spell21_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14282)
    .incbin "assets/tables/spells.bin", $878, $8
    .addr .loword(Anim_Scripts+10802)
    .incbin "assets/tables/spells.bin", $882, $8
    .addr .loword(Pieces_Spell22_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14383)
    .incbin "assets/tables/spells.bin", $890, $2
    .addr .loword(Pieces_Spell22_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14383)
    .incbin "assets/tables/spells.bin", $898, $2
    .addr .loword(Pieces_Spell22_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14383)
    .incbin "assets/tables/spells.bin", $8A0, $2
    .addr .loword(Pieces_Spell22_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14383)
    .incbin "assets/tables/spells.bin", $8A8, $2
    .addr .loword(Pieces_Spell22_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14411)
    .incbin "assets/tables/spells.bin", $8B0, $2
    .addr .loword(Pieces_Spell22_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14411)
    .incbin "assets/tables/spells.bin", $8B8, $8
    .addr .loword(Anim_Scripts+10802)
    .incbin "assets/tables/spells.bin", $8C2, $8
    .addr .loword(Pieces_Spell20_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14447)
    .incbin "assets/tables/spells.bin", $8D0, $2
    .addr .loword(Pieces_Spell20_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14447)
    .incbin "assets/tables/spells.bin", $8D8, $2
    .addr .loword(Pieces_Spell20_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14447)
    .incbin "assets/tables/spells.bin", $8E0, $2
    .addr .loword(Pieces_Spell20_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14447)
    .incbin "assets/tables/spells.bin", $8E8, $2
    .addr .loword(Pieces_Spell20_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14447)
    .incbin "assets/tables/spells.bin", $8F0, $2
    .addr .loword(Pieces_Spell20_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14447)
    .incbin "assets/tables/spells.bin", $8F8, $8
    .addr .loword(Anim_Scripts+10826)
    .incbin "assets/tables/spells.bin", $902, $8
    .addr .loword(Pieces_Spell24_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14492)
    .incbin "assets/tables/spells.bin", $910, $2
    .addr .loword(Pieces_Spell24_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14492)
    .incbin "assets/tables/spells.bin", $918, $2
    .addr .loword(Pieces_Spell24_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14492)
    .incbin "assets/tables/spells.bin", $920, $2
    .addr .loword(Pieces_Spell24_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14492)
    .incbin "assets/tables/spells.bin", $928, $2
    .addr .loword(Pieces_Spell24_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14582)
    .incbin "assets/tables/spells.bin", $930, $2
    .addr .loword(Pieces_Spell24_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14582)
    .incbin "assets/tables/spells.bin", $938, $8
    .addr .loword(Anim_Scripts+10826)
    .incbin "assets/tables/spells.bin", $942, $8
    .addr .loword(Pieces_Spell25_B1)
    .addr .loword(Anim_Scripts+14820)
    .addr .loword(Anim_Scripts+14583)
    .incbin "assets/tables/spells.bin", $950, $2
    .addr .loword(Pieces_Spell25_B1)
    .addr .loword(Anim_Scripts+14820)
    .addr .loword(Anim_Scripts+14583)
    .incbin "assets/tables/spells.bin", $958, $2
    .addr .loword(Pieces_Spell25_B3)
    .addr .loword(Anim_Scripts+14820)
    .addr .loword(Anim_Scripts+14688)
    .incbin "assets/tables/spells.bin", $960, $2
    .addr .loword(Pieces_Spell25_B3)
    .addr .loword(Anim_Scripts+14820)
    .addr .loword(Anim_Scripts+14688)
    .incbin "assets/tables/spells.bin", $968, $2
    .addr .loword(Pieces_Spell25_B3)
    .addr .loword(Anim_Scripts+14820)
    .addr .loword(Anim_Scripts+14820)
    .incbin "assets/tables/spells.bin", $970, $2
    .addr .loword(Pieces_Spell25_B3)
    .addr .loword(Anim_Scripts+14820)
    .addr .loword(Anim_Scripts+14820)
    .incbin "assets/tables/spells.bin", $978, $8
    .addr .loword(Anim_Scripts+10826)
    .incbin "assets/tables/spells.bin", $982, $8
    .addr .loword(Pieces_Spell26_B1)
    .addr .loword(Anim_Scripts+15174)
    .addr .loword(Anim_Scripts+14821)
    .incbin "assets/tables/spells.bin", $990, $2
    .addr .loword(Pieces_Spell26_B1)
    .addr .loword(Anim_Scripts+15174)
    .addr .loword(Anim_Scripts+14821)
    .incbin "assets/tables/spells.bin", $998, $2
    .addr .loword(Pieces_Spell26_B3)
    .addr .loword(Anim_Scripts+15174)
    .addr .loword(Anim_Scripts+14859)
    .incbin "assets/tables/spells.bin", $9A0, $2
    .addr .loword(Pieces_Spell26_B3)
    .addr .loword(Anim_Scripts+15174)
    .addr .loword(Anim_Scripts+14859)
    .incbin "assets/tables/spells.bin", $9A8, $2
    .addr .loword(Pieces_Spell26_B5)
    .addr .loword(Anim_Scripts+15174)
    .addr .loword(Anim_Scripts+14895)
    .incbin "assets/tables/spells.bin", $9B0, $2
    .addr .loword(Pieces_Spell26_B5)
    .addr .loword(Anim_Scripts+15174)
    .addr .loword(Anim_Scripts+14895)
    .incbin "assets/tables/spells.bin", $9B8, $8
    .addr .loword(Anim_Scripts+10856)
    .incbin "assets/tables/spells.bin", $9C2, $8
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15174)
    .addr .loword(Anim_Scripts+14935)
    .incbin "assets/tables/spells.bin", $9D0, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15174)
    .addr .loword(Anim_Scripts+14935)
    .incbin "assets/tables/spells.bin", $9D8, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15174)
    .addr .loword(Anim_Scripts+14935)
    .incbin "assets/tables/spells.bin", $9E0, $2
    .addr .loword(Pieces_Spell03_B1)
    .addr .loword(Anim_Scripts+15174)
    .addr .loword(Anim_Scripts+14935)
    .incbin "assets/tables/spells.bin", $9E8, $2
    .addr .loword(Pieces_Spell03_B5)
    .addr .loword(Anim_Scripts+15174)
    .addr .loword(Anim_Scripts+14935)
    .incbin "assets/tables/spells.bin", $9F0, $2
    .addr .loword(Pieces_Spell03_B5)
    .addr .loword(Anim_Scripts+15174)
    .addr .loword(Anim_Scripts+14935)
    .incbin "assets/tables/spells.bin", $9F8, $8
    .addr .loword(Anim_Scripts+10856)
    .incbin "assets/tables/spells.bin", $A02, $8
    .addr .loword(Pieces_Spell28_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14955)
    .incbin "assets/tables/spells.bin", $A10, $2
    .addr .loword(Pieces_Spell28_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14955)
    .incbin "assets/tables/spells.bin", $A18, $2
    .addr .loword(Pieces_Spell28_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14955)
    .incbin "assets/tables/spells.bin", $A20, $2
    .addr .loword(Pieces_Spell28_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+14955)
    .incbin "assets/tables/spells.bin", $A28, $2
    .addr .loword(Pieces_Spell28_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+15021)
    .incbin "assets/tables/spells.bin", $A30, $2
    .addr .loword(Pieces_Spell28_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+15021)
    .incbin "assets/tables/spells.bin", $A38, $8
    .addr .loword(Anim_Scripts+10856)
    .incbin "assets/tables/spells.bin", $A42, $8
    .addr .loword(Pieces_Spell22_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+15022)
    .incbin "assets/tables/spells.bin", $A50, $2
    .addr .loword(Pieces_Spell22_B1)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+15022)
    .incbin "assets/tables/spells.bin", $A58, $2
    .addr .loword(Pieces_Spell22_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+15022)
    .incbin "assets/tables/spells.bin", $A60, $2
    .addr .loword(Pieces_Spell22_B3)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+15022)
    .incbin "assets/tables/spells.bin", $A68, $2
    .addr .loword(Pieces_Spell22_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+15049)
    .incbin "assets/tables/spells.bin", $A70, $2
    .addr .loword(Pieces_Spell22_B5)
    .addr .loword(AttackAnim_CharChoice)
    .addr .loword(Anim_Scripts+15049)
    .incbin "assets/tables/spells.bin", $A78, $518

; 16 words, mostly 0 with single bits set, between the spell filler and Stats_MonsterDrops; no reader.
Unused_Stats_FlagWords:
    .incbin "assets/tables/unref_3a30.bin"

Stats_MonsterDrops:
    .incbin "assets/tables/drops.bin"

; 256 words rising from 0 to $FFFF (0, 1, 2, ... up to steps of about 500); no reader.
Unused_Stats_RisingWords:
    .incbin "assets/tables/unref_3cd0.bin"

Stats_Armor:
    .incbin "assets/tables/armor.bin"

Stats_Items:
    .incbin "assets/tables/items.bin", $0, $A
    .addr .loword(Pieces_Spell0B_B1)
    .addr .loword(Anim_Scripts+12527)
    .incbin "assets/tables/items.bin", $E, $C
    .addr .loword(Pieces_Spell0B_B3)
    .addr .loword(Anim_Scripts+12546)
    .incbin "assets/tables/items.bin", $1E, $C
    .addr .loword(Pieces_Spell0B_B5)
    .addr .loword(Anim_Scripts+12569)
    .incbin "assets/tables/items.bin", $2E, $C
    .addr .loword(Pieces_Spell0B_B3)
    .addr .loword(Anim_Scripts+15182)
    .incbin "assets/tables/items.bin", $3E, $C
    .addr .loword(Pieces_Spell0A_B1)
    .addr .loword(Anim_Scripts+12507)
    .incbin "assets/tables/items.bin", $4E, $C
    .addr .loword(Pieces_Spell21_B1)
    .addr .loword(Anim_Scripts+14241)
    .incbin "assets/tables/items.bin", $5E, $C
    .addr .loword(Pieces_Item06)
    .addr .loword(Anim_Scripts+10697)
    .incbin "assets/tables/items.bin", $6E, $C
    .addr .loword(Pieces_Spell0B_B1)
    .addr .loword(Anim_Scripts+12527)
    .incbin "assets/tables/items.bin", $7E, $C
    .addr .loword(Pieces_Spell18_B3)
    .addr .loword(Anim_Scripts+13662)
    .incbin "assets/tables/items.bin", $8E, $C
    .addr .loword(Pieces_Spell18_B1)
    .addr .loword(Anim_Scripts+13662)
    .incbin "assets/tables/items.bin", $9E, $C
    .addr .loword(Pieces_Spell18_B3)
    .addr .loword(Anim_Scripts+13662)
    .incbin "assets/tables/items.bin", $AE, $C
    .addr .loword(Pieces_Spell0B_B1)
    .addr .loword(Anim_Scripts+12527)
    .incbin "assets/tables/items.bin", $BE, $2

Stats_CharacterLevels:
    .incbin "assets/tables/levels.bin"

Stats_ExpToNextLevel:
    .incbin "assets/tables/exp.bin"
