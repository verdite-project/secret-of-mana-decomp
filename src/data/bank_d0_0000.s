; data/bank_d0_0000.s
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
    .addr .loword(Anim_MonsterTables+756)
    .addr .loword(Anim_MonsterTables+2646)
    .incbin "assets/vm/ai_types.bin", $9, $2
    .addr .loword(Anim_FrameLists+1964)
    .addr .loword(Anim_FrameLists+1964)
    .incbin "assets/vm/ai_types.bin", $F, $3
    .addr .loword(SpriteFrames_D3+106)
    .incbin "assets/vm/ai_types.bin", $14, $1
    .addr .loword(Anim_MonsterTables+1890)
    .addr .loword(Anim_MonsterTables+3378)
    .incbin "assets/vm/ai_types.bin", $19, $2
    .addr .loword(Anim_FrameLists+240)
    .addr .loword(Anim_FrameLists+240)
    .incbin "assets/vm/ai_types.bin", $1F, $3
    .addr .loword(SpriteFrames_D3+766)
    .incbin "assets/vm/ai_types.bin", $24, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+2694)
    .incbin "assets/vm/ai_types.bin", $29, $2
    .addr .loword(Anim_FrameLists+1564)
    .addr .loword(Anim_FrameLists+1564)
    .incbin "assets/vm/ai_types.bin", $2F, $3
    .addr .loword(SpriteFrames_D3+970)
    .incbin "assets/vm/ai_types.bin", $34, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+2850)
    .incbin "assets/vm/ai_types.bin", $39, $2
    .addr .loword(Anim_FrameLists+1880)
    .addr .loword(Anim_FrameLists+1880)
    .incbin "assets/vm/ai_types.bin", $3F, $3
    .addr .loword(SpriteFrames_D3+20)
    .incbin "assets/vm/ai_types.bin", $44, $1
    .addr .loword(Anim_MonsterTables+252)
    .addr .loword(Anim_MonsterTables+3054)
    .incbin "assets/vm/ai_types.bin", $49, $2
    .addr .loword(Anim_FrameLists+28)
    .addr .loword(Anim_FrameLists+28)
    .incbin "assets/vm/ai_types.bin", $4F, $3
    .addr .loword(SpriteFrames_D3+422)
    .incbin "assets/vm/ai_types.bin", $54, $1
    .addr .loword(Anim_MonsterTables+630)
    .addr .loword(Anim_MonsterTables+4122)
    .incbin "assets/vm/ai_types.bin", $59, $2
    .addr .loword(Anim_FrameLists+850)
    .addr .loword(Anim_FrameLists+850)
    .incbin "assets/vm/ai_types.bin", $5F, $3
    .addr .loword(SpriteFrames_D3+502)
    .incbin "assets/vm/ai_types.bin", $64, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+3912)
    .incbin "assets/vm/ai_types.bin", $69, $2
    .addr .loword(Anim_FrameLists+1098)
    .addr .loword(Anim_FrameLists+1098)
    .incbin "assets/vm/ai_types.bin", $6F, $3
    .addr .loword(SpriteFrames_D3+340)
    .incbin "assets/vm/ai_types.bin", $74, $1
    .addr .loword(Anim_MonsterTables+1764)
    .addr .loword(Anim_MonsterTables+4092)
    .incbin "assets/vm/ai_types.bin", $79, $2
    .addr .loword(Anim_FrameLists+664)
    .addr .loword(Anim_FrameLists+664)
    .incbin "assets/vm/ai_types.bin", $7F, $3
    .addr .loword(SpriteFrames_D3+486)
    .incbin "assets/vm/ai_types.bin", $84, $1
    .addr .loword(Anim_MonsterTables+252)
    .addr .loword(Anim_MonsterTables+2742)
    .incbin "assets/vm/ai_types.bin", $89, $2
    .addr .loword(Anim_FrameLists+1034)
    .addr .loword(Anim_FrameLists+1034)
    .incbin "assets/vm/ai_types.bin", $8F, $3
    .addr .loword(SpriteFrames_D3+466)
    .incbin "assets/vm/ai_types.bin", $94, $1
    .addr .loword(Anim_MonsterTables+2016)
    .addr .loword(Anim_MonsterTables+3660)
    .incbin "assets/vm/ai_types.bin", $99, $2
    .addr .loword(Anim_FrameLists+1006)
    .addr .loword(Anim_FrameLists+1006)
    .incbin "assets/vm/ai_types.bin", $9F, $3
    .addr .loword(SpriteFrames_D3+94)
    .incbin "assets/vm/ai_types.bin", $A4, $1
    .addr .loword(Anim_MonsterTables+378)
    .addr .loword(Anim_MonsterTables+3432)
    .incbin "assets/vm/ai_types.bin", $A9, $2
    .addr .loword(Anim_FrameLists+214)
    .addr .loword(Anim_FrameLists+214)
    .incbin "assets/vm/ai_types.bin", $AF, $3
    .addr .loword(SpriteFrames_D3+502)
    .incbin "assets/vm/ai_types.bin", $B4, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+3912)
    .incbin "assets/vm/ai_types.bin", $B9, $2
    .addr .loword(Anim_FrameLists+1098)
    .addr .loword(Anim_FrameLists+1098)
    .incbin "assets/vm/ai_types.bin", $BF, $3
    .addr .loword(SpriteFrames_D3+1052)
    .incbin "assets/vm/ai_types.bin", $C4, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+2880)
    .incbin "assets/vm/ai_types.bin", $C9, $2
    .addr .loword(Anim_FrameLists+2000)
    .addr .loword(Anim_FrameLists+2000)
    .incbin "assets/vm/ai_types.bin", $CF, $3
    .addr .loword(SpriteFrames_D3+748)
    .incbin "assets/vm/ai_types.bin", $D4, $1
    .addr .loword(Anim_MonsterTables+2268)
    .addr .loword(Anim_MonsterTables+4176)
    .incbin "assets/vm/ai_types.bin", $D9, $2
    .addr .loword(Anim_FrameLists+1526)
    .addr .loword(Anim_FrameLists+1526)
    .incbin "assets/vm/ai_types.bin", $DF, $3
    .addr .loword(SpriteFrames_D3+502)
    .incbin "assets/vm/ai_types.bin", $E4, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+3912)
    .incbin "assets/vm/ai_types.bin", $E9, $2
    .addr .loword(Anim_FrameLists+1098)
    .addr .loword(Anim_FrameLists+1098)
    .incbin "assets/vm/ai_types.bin", $EF, $3
    .addr .loword(SpriteFrames_D3+402)
    .incbin "assets/vm/ai_types.bin", $F4, $1
    .addr .loword(Anim_MonsterTables+1260)
    .addr .loword(Anim_MonsterTables+3876)
    .incbin "assets/vm/ai_types.bin", $F9, $2
    .addr .loword(Anim_FrameLists+788)
    .addr .loword(Anim_FrameLists+788)
    .incbin "assets/vm/ai_types.bin", $FF, $3
    .addr .loword(SpriteFrames_D3+676)
    .incbin "assets/vm/ai_types.bin", $104, $1
    .addr .loword(Anim_MonsterTables+1638)
    .addr .loword(Anim_MonsterTables+3102)
    .incbin "assets/vm/ai_types.bin", $109, $2
    .addr .loword(Anim_FrameLists+1386)
    .addr .loword(Anim_FrameLists+1386)
    .incbin "assets/vm/ai_types.bin", $10F, $3
    .addr .loword(SpriteFrames_D3+1052)
    .incbin "assets/vm/ai_types.bin", $114, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+2880)
    .incbin "assets/vm/ai_types.bin", $119, $2
    .addr .loword(Anim_FrameLists+2000)
    .addr .loword(Anim_FrameLists+2000)
    .incbin "assets/vm/ai_types.bin", $11F, $3
    .addr .loword(SpriteFrames_D3+1356)
    .incbin "assets/vm/ai_types.bin", $124, $1
    .addr .loword(Anim_MonsterTables+252)
    .addr .loword(Anim_MonsterTables+3186)
    .incbin "assets/vm/ai_types.bin", $129, $2
    .addr .loword(Anim_FrameLists+2502)
    .addr .loword(Anim_FrameLists+2502)
    .incbin "assets/vm/ai_types.bin", $12F, $3
    .addr .loword(SpriteFrames_D3+374)
    .incbin "assets/vm/ai_types.bin", $134, $1
    .addr .loword(Anim_MonsterTables+1260)
    .addr .loword(Anim_MonsterTables+3636)
    .incbin "assets/vm/ai_types.bin", $139, $2
    .addr .loword(Anim_FrameLists+752)
    .addr .loword(Anim_FrameLists+752)
    .incbin "assets/vm/ai_types.bin", $13F, $3
    .addr .loword(SpriteFrames_D3+1028)
    .incbin "assets/vm/ai_types.bin", $144, $1
    .addr .loword(Anim_MonsterTables+756)
    .addr .loword(Anim_MonsterTables+2646)
    .incbin "assets/vm/ai_types.bin", $149, $2
    .addr .loword(Anim_FrameLists+1964)
    .addr .loword(Anim_FrameLists+1964)
    .incbin "assets/vm/ai_types.bin", $14F, $3
    .addr .loword(SpriteFrames_D3)
    .incbin "assets/vm/ai_types.bin", $154, $1
    .addr .loword(Anim_MonsterTables+378)
    .addr .loword(Anim_MonsterTables+3408)
    .incbin "assets/vm/ai_types.bin", $159, $2
    .addr .loword(Anim_FrameLists)
    .addr .loword(Anim_FrameLists)
    .incbin "assets/vm/ai_types.bin", $15F, $3
    .addr .loword(SpriteFrames_D3+810)
    .incbin "assets/vm/ai_types.bin", $164, $1
    .addr .loword(Anim_MonsterTables+2520)
    .addr .loword(Anim_MonsterTables+3726)
    .incbin "assets/vm/ai_types.bin", $169, $2
    .addr .loword(Anim_FrameLists+1676)
    .addr .loword(Anim_FrameLists+1676)
    .incbin "assets/vm/ai_types.bin", $16F, $3
    .addr .loword(SpriteFrames_D3+1006)
    .incbin "assets/vm/ai_types.bin", $174, $1
    .addr .loword(Anim_MonsterTables+1386)
    .addr .loword(Anim_MonsterTables+3546)
    .incbin "assets/vm/ai_types.bin", $179, $2
    .addr .loword(Anim_FrameLists+1938)
    .addr .loword(Anim_FrameLists+1938)
    .incbin "assets/vm/ai_types.bin", $17F, $3
    .addr .loword(SpriteFrames_D3+198)
    .incbin "assets/vm/ai_types.bin", $184, $1
    .addr .loword(Anim_MonsterTables+1512)
    .addr .loword(Anim_MonsterTables+3462)
    .incbin "assets/vm/ai_types.bin", $189, $2
    .addr .loword(Anim_FrameLists+444)
    .addr .loword(Anim_FrameLists+444)
    .incbin "assets/vm/ai_types.bin", $18F, $3
    .addr .loword(SpriteFrames_D3+1244)
    .incbin "assets/vm/ai_types.bin", $194, $1
    .addr .loword(Anim_MonsterTables+630)
    .addr .loword(Anim_MonsterTables+3234)
    .incbin "assets/vm/ai_types.bin", $199, $2
    .addr .loword(Anim_FrameLists+2316)
    .addr .loword(Anim_FrameLists+2316)
    .incbin "assets/vm/ai_types.bin", $19F, $3
    .addr .loword(SpriteFrames_D3+340)
    .incbin "assets/vm/ai_types.bin", $1A4, $1
    .addr .loword(Anim_MonsterTables+1764)
    .addr .loword(Anim_MonsterTables+4092)
    .incbin "assets/vm/ai_types.bin", $1A9, $2
    .addr .loword(Anim_FrameLists+664)
    .addr .loword(Anim_FrameLists+664)
    .incbin "assets/vm/ai_types.bin", $1AF, $3
    .addr .loword(SpriteFrames_D3+1322)
    .incbin "assets/vm/ai_types.bin", $1B4, $1
    .addr .loword(Anim_MonsterTables+2142)
    .addr .loword(Anim_MonsterTables+3504)
    .incbin "assets/vm/ai_types.bin", $1B9, $2
    .addr .loword(Anim_FrameLists+2450)
    .addr .loword(Anim_FrameLists+2450)
    .incbin "assets/vm/ai_types.bin", $1BF, $3
    .addr .loword(SpriteFrames_D3+970)
    .incbin "assets/vm/ai_types.bin", $1C4, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+2850)
    .incbin "assets/vm/ai_types.bin", $1C9, $2
    .addr .loword(Anim_FrameLists+1880)
    .addr .loword(Anim_FrameLists+1880)
    .incbin "assets/vm/ai_types.bin", $1CF, $3
    .addr .loword(SpriteFrames_D3+402)
    .incbin "assets/vm/ai_types.bin", $1D4, $1
    .addr .loword(Anim_MonsterTables+1260)
    .addr .loword(Anim_MonsterTables+3876)
    .incbin "assets/vm/ai_types.bin", $1D9, $2
    .addr .loword(Anim_FrameLists+788)
    .addr .loword(Anim_FrameLists+788)
    .incbin "assets/vm/ai_types.bin", $1DF, $3
    .addr .loword(SpriteFrames_D3+94)
    .incbin "assets/vm/ai_types.bin", $1E4, $1
    .addr .loword(Anim_MonsterTables+378)
    .addr .loword(Anim_MonsterTables+3432)
    .incbin "assets/vm/ai_types.bin", $1E9, $2
    .addr .loword(Anim_FrameLists+214)
    .addr .loword(Anim_FrameLists+214)
    .incbin "assets/vm/ai_types.bin", $1EF, $3
    .addr .loword(SpriteFrames_D3+1260)
    .incbin "assets/vm/ai_types.bin", $1F4, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+4038)
    .incbin "assets/vm/ai_types.bin", $1F9, $2
    .addr .loword(Anim_FrameLists+2356)
    .addr .loword(Anim_FrameLists+2356)
    .incbin "assets/vm/ai_types.bin", $1FF, $3
    .addr .loword(SpriteFrames_D3+1024)
    .incbin "assets/vm/ai_types.bin", $204, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables+1440)
    .incbin "assets/vm/ai_types.bin", $209, $2
    .addr .loword(Anim_CharFrameLists+3072)
    .addr .loword(Anim_CharFrameLists+3072)
    .incbin "assets/vm/ai_types.bin", $20F, $3
    .addr .loword(SpriteFrames_D3+320)
    .incbin "assets/vm/ai_types.bin", $214, $1
    .addr .loword(Anim_MonsterTables+1134)
    .addr .loword(Anim_MonsterTables+2922)
    .incbin "assets/vm/ai_types.bin", $219, $2
    .addr .loword(Anim_FrameLists+638)
    .addr .loword(Anim_FrameLists+638)
    .incbin "assets/vm/ai_types.bin", $21F, $3
    .addr .loword(SpriteFrames_D3+298)
    .incbin "assets/vm/ai_types.bin", $224, $1
    .addr .loword(Anim_MonsterTables+1260)
    .addr .loword(Anim_MonsterTables+3612)
    .incbin "assets/vm/ai_types.bin", $229, $2
    .addr .loword(Anim_FrameLists+602)
    .addr .loword(Anim_FrameLists+602)
    .incbin "assets/vm/ai_types.bin", $22F, $3
    .addr .loword(SpriteFrames_D3+710)
    .incbin "assets/vm/ai_types.bin", $234, $1
    .addr .loword(Anim_MonsterTables+378)
    .addr .loword(Anim_MonsterTables+3312)
    .incbin "assets/vm/ai_types.bin", $239, $2
    .addr .loword(Anim_FrameLists+1478)
    .addr .loword(Anim_FrameLists+1478)
    .incbin "assets/vm/ai_types.bin", $23F, $3
    .addr .loword(SpriteFrames_D3+1086)
    .incbin "assets/vm/ai_types.bin", $244, $1
    .addr .loword(Anim_MonsterTables+882)
    .addr .loword(Anim_MonsterTables+3960)
    .incbin "assets/vm/ai_types.bin", $249, $2
    .addr .loword(Anim_FrameLists+2076)
    .addr .loword(Anim_FrameLists+2076)
    .incbin "assets/vm/ai_types.bin", $24F, $3
    .addr .loword(SpriteFrames_D3+154)
    .incbin "assets/vm/ai_types.bin", $254, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+3828)
    .incbin "assets/vm/ai_types.bin", $259, $2
    .addr .loword(Anim_FrameLists+326)
    .addr .loword(Anim_FrameLists+326)
    .incbin "assets/vm/ai_types.bin", $25F, $3
    .addr .loword(SpriteFrames_D3+594)
    .incbin "assets/vm/ai_types.bin", $264, $1
    .addr .loword(Anim_MonsterTables+1008)
    .addr .loword(Anim_MonsterTables+3258)
    .incbin "assets/vm/ai_types.bin", $269, $2
    .addr .loword(Anim_FrameLists+1254)
    .addr .loword(Anim_FrameLists+1254)
    .incbin "assets/vm/ai_types.bin", $26F, $3
    .addr .loword(SpriteFrames_D3+486)
    .incbin "assets/vm/ai_types.bin", $274, $1
    .addr .loword(Anim_MonsterTables+252)
    .addr .loword(Anim_MonsterTables+2742)
    .incbin "assets/vm/ai_types.bin", $279, $2
    .addr .loword(Anim_FrameLists+1034)
    .addr .loword(Anim_FrameLists+1034)
    .incbin "assets/vm/ai_types.bin", $27F, $3
    .addr .loword(SpriteFrames_D3+126)
    .incbin "assets/vm/ai_types.bin", $284, $1
    .addr .loword(Anim_MonsterTables+882)
    .addr .loword(Anim_MonsterTables+3786)
    .incbin "assets/vm/ai_types.bin", $289, $2
    .addr .loword(Anim_FrameLists+292)
    .addr .loword(Anim_FrameLists+292)
    .incbin "assets/vm/ai_types.bin", $28F, $3
    .addr .loword(SpriteFrames_D3+106)
    .incbin "assets/vm/ai_types.bin", $294, $1
    .addr .loword(Anim_MonsterTables+1890)
    .addr .loword(Anim_MonsterTables+3378)
    .incbin "assets/vm/ai_types.bin", $299, $2
    .addr .loword(Anim_FrameLists+240)
    .addr .loword(Anim_FrameLists+240)
    .incbin "assets/vm/ai_types.bin", $29F, $3
    .addr .loword(SpriteFrames_D3+766)
    .incbin "assets/vm/ai_types.bin", $2A4, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+2694)
    .incbin "assets/vm/ai_types.bin", $2A9, $2
    .addr .loword(Anim_FrameLists+1564)
    .addr .loword(Anim_FrameLists+1564)
    .incbin "assets/vm/ai_types.bin", $2AF, $3
    .addr .loword(SpriteFrames_D3+20)
    .incbin "assets/vm/ai_types.bin", $2B4, $1
    .addr .loword(Anim_MonsterTables+252)
    .addr .loword(Anim_MonsterTables+3054)
    .incbin "assets/vm/ai_types.bin", $2B9, $2
    .addr .loword(Anim_FrameLists+28)
    .addr .loword(Anim_FrameLists+28)
    .incbin "assets/vm/ai_types.bin", $2BF, $3
    .addr .loword(SpriteFrames_D3+422)
    .incbin "assets/vm/ai_types.bin", $2C4, $1
    .addr .loword(Anim_MonsterTables+630)
    .addr .loword(Anim_MonsterTables+4122)
    .incbin "assets/vm/ai_types.bin", $2C9, $2
    .addr .loword(Anim_FrameLists+850)
    .addr .loword(Anim_FrameLists+850)
    .incbin "assets/vm/ai_types.bin", $2CF, $3
    .addr .loword(SpriteFrames_D3+796)
    .incbin "assets/vm/ai_types.bin", $2D4, $1
    .addr .loword(Anim_MonsterTables+2268)
    .addr .loword(Anim_MonsterTables+4200)
    .incbin "assets/vm/ai_types.bin", $2D9, $2
    .addr .loword(Anim_FrameLists+1638)
    .addr .loword(Anim_FrameLists+1638)
    .incbin "assets/vm/ai_types.bin", $2DF, $3
    .addr .loword(SpriteFrames_D3)
    .incbin "assets/vm/ai_types.bin", $2E4, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables+240)
    .incbin "assets/vm/ai_types.bin", $2E9, $2
    .addr .loword(Anim_CharFrameLists+512)
    .addr .loword(Anim_CharFrameLists+512)
    .incbin "assets/vm/ai_types.bin", $2EF, $3
    .addr .loword(SpriteFrames_D3+374)
    .incbin "assets/vm/ai_types.bin", $2F4, $1
    .addr .loword(Anim_MonsterTables+1260)
    .addr .loword(Anim_MonsterTables+3636)
    .incbin "assets/vm/ai_types.bin", $2F9, $2
    .addr .loword(Anim_FrameLists+752)
    .addr .loword(Anim_FrameLists+752)
    .incbin "assets/vm/ai_types.bin", $2FF, $3
    .addr .loword(SpriteFrames_D3+466)
    .incbin "assets/vm/ai_types.bin", $304, $1
    .addr .loword(Anim_MonsterTables+2016)
    .addr .loword(Anim_MonsterTables+3660)
    .incbin "assets/vm/ai_types.bin", $309, $2
    .addr .loword(Anim_FrameLists+1006)
    .addr .loword(Anim_FrameLists+1006)
    .incbin "assets/vm/ai_types.bin", $30F, $3
    .addr .loword(SpriteFrames_D3+676)
    .incbin "assets/vm/ai_types.bin", $314, $1
    .addr .loword(Anim_MonsterTables+1638)
    .addr .loword(Anim_MonsterTables+3102)
    .incbin "assets/vm/ai_types.bin", $319, $2
    .addr .loword(Anim_FrameLists+1386)
    .addr .loword(Anim_FrameLists+1386)
    .incbin "assets/vm/ai_types.bin", $31F, $3
    .addr .loword(SpriteFrames_D3+1154)
    .incbin "assets/vm/ai_types.bin", $324, $1
    .addr .loword(Anim_MonsterTables+1764)
    .addr .loword(Anim_MonsterTables+4320)
    .incbin "assets/vm/ai_types.bin", $329, $2
    .addr .loword(Anim_FrameLists+2146)
    .addr .loword(Anim_FrameLists+2146)
    .incbin "assets/vm/ai_types.bin", $32F, $3
    .addr .loword(SpriteFrames_D3+36)
    .incbin "assets/vm/ai_types.bin", $334, $1
    .addr .loword(Anim_MonsterTables+1260)
    .addr .loword(Anim_MonsterTables+4338)
    .incbin "assets/vm/ai_types.bin", $339, $2
    .addr .loword(Anim_FrameLists+78)
    .addr .loword(Anim_FrameLists+78)
    .incbin "assets/vm/ai_types.bin", $33F, $3
    .addr .loword(SpriteFrames_D3+1208)
    .incbin "assets/vm/ai_types.bin", $344, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+3000)
    .incbin "assets/vm/ai_types.bin", $349, $2
    .addr .loword(Anim_FrameLists+2240)
    .addr .loword(Anim_FrameLists+2240)
    .incbin "assets/vm/ai_types.bin", $34F, $3
    .addr .loword(SpriteFrames_D3+1322)
    .incbin "assets/vm/ai_types.bin", $354, $1
    .addr .loword(Anim_MonsterTables+2142)
    .addr .loword(Anim_MonsterTables+3504)
    .incbin "assets/vm/ai_types.bin", $359, $2
    .addr .loword(Anim_FrameLists+2450)
    .addr .loword(Anim_FrameLists+2450)
    .incbin "assets/vm/ai_types.bin", $35F, $3
    .addr .loword(SpriteFrames_D3+1356)
    .incbin "assets/vm/ai_types.bin", $364, $1
    .addr .loword(Anim_MonsterTables+252)
    .addr .loword(Anim_MonsterTables+3186)
    .incbin "assets/vm/ai_types.bin", $369, $2
    .addr .loword(Anim_FrameLists+2502)
    .addr .loword(Anim_FrameLists+2502)
    .incbin "assets/vm/ai_types.bin", $36F, $3
    .addr .loword(SpriteFrames_D3+1176)
    .incbin "assets/vm/ai_types.bin", $374, $1
    .addr .loword(Anim_MonsterTables+2394)
    .addr .loword(Anim_MonsterTables+4002)
    .incbin "assets/vm/ai_types.bin", $379, $2
    .addr .loword(Anim_FrameLists+2176)
    .addr .loword(Anim_FrameLists+2176)
    .incbin "assets/vm/ai_types.bin", $37F, $3
    .addr .loword(SpriteFrames_D3+486)
    .incbin "assets/vm/ai_types.bin", $384, $1
    .addr .loword(Anim_MonsterTables+252)
    .addr .loword(Anim_MonsterTables+2742)
    .incbin "assets/vm/ai_types.bin", $389, $2
    .addr .loword(Anim_FrameLists+1034)
    .addr .loword(Anim_FrameLists+1034)
    .incbin "assets/vm/ai_types.bin", $38F, $3
    .addr .loword(SpriteFrames_D3+546)
    .incbin "assets/vm/ai_types.bin", $394, $1
    .addr .loword(Anim_MonsterTables+504)
    .addr .loword(Anim_MonsterTables+3690)
    .incbin "assets/vm/ai_types.bin", $399, $2
    .addr .loword(Anim_FrameLists+1190)
    .addr .loword(Anim_FrameLists+1190)
    .incbin "assets/vm/ai_types.bin", $39F, $3
    .addr .loword(SpriteFrames_D3+274)
    .incbin "assets/vm/ai_types.bin", $3A4, $1
    .addr .loword(Anim_MonsterTables+1386)
    .addr .loword(Anim_MonsterTables+3582)
    .incbin "assets/vm/ai_types.bin", $3A9, $2
    .addr .loword(Anim_FrameLists+532)
    .addr .loword(Anim_FrameLists+532)
    .incbin "assets/vm/ai_types.bin", $3AF, $3
    .addr .loword(SpriteFrames_D3+580)
    .incbin "assets/vm/ai_types.bin", $3B4, $1
    .addr .loword(Anim_MonsterTables+756)
    .addr .loword(Anim_MonsterTables+2802)
    .incbin "assets/vm/ai_types.bin", $3B9, $2
    .addr .loword(Anim_FrameLists+1226)
    .addr .loword(Anim_FrameLists+1226)
    .incbin "assets/vm/ai_types.bin", $3BF, $3
    .addr .loword(SpriteFrames_D3+810)
    .incbin "assets/vm/ai_types.bin", $3C4, $1
    .addr .loword(Anim_MonsterTables+2520)
    .addr .loword(Anim_MonsterTables+3726)
    .incbin "assets/vm/ai_types.bin", $3C9, $2
    .addr .loword(Anim_FrameLists+1676)
    .addr .loword(Anim_FrameLists+1676)
    .incbin "assets/vm/ai_types.bin", $3CF, $3
    .addr .loword(SpriteFrames_D3+198)
    .incbin "assets/vm/ai_types.bin", $3D4, $1
    .addr .loword(Anim_MonsterTables+1512)
    .addr .loword(Anim_MonsterTables+3462)
    .incbin "assets/vm/ai_types.bin", $3D9, $2
    .addr .loword(Anim_FrameLists+444)
    .addr .loword(Anim_FrameLists+444)
    .incbin "assets/vm/ai_types.bin", $3DF, $3
    .addr .loword(SpriteFrames_D3+618)
    .incbin "assets/vm/ai_types.bin", $3E4, $1
    .addr .loword(Anim_MonsterTables+252)
    .addr .loword(Anim_MonsterTables+4368)
    .incbin "assets/vm/ai_types.bin", $3E9, $2
    .addr .loword(Anim_FrameLists+1300)
    .addr .loword(Anim_FrameLists+1300)
    .incbin "assets/vm/ai_types.bin", $3EF, $3
    .addr .loword(SpriteFrames_D3+512)
    .incbin "assets/vm/ai_types.bin", $3F4, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $3F9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $3FF, $3
    .addr .loword(SpriteFrames_D3+298)
    .incbin "assets/vm/ai_types.bin", $404, $1
    .addr .loword(Anim_MonsterTables+1260)
    .addr .loword(Anim_MonsterTables+3612)
    .incbin "assets/vm/ai_types.bin", $409, $2
    .addr .loword(Anim_FrameLists+602)
    .addr .loword(Anim_FrameLists+602)
    .incbin "assets/vm/ai_types.bin", $40F, $3
    .addr .loword(SpriteFrames_D3+154)
    .incbin "assets/vm/ai_types.bin", $414, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+3828)
    .incbin "assets/vm/ai_types.bin", $419, $2
    .addr .loword(Anim_FrameLists+326)
    .addr .loword(Anim_FrameLists+326)
    .incbin "assets/vm/ai_types.bin", $41F, $3
    .addr .loword(SpriteFrames_D3+1006)
    .incbin "assets/vm/ai_types.bin", $424, $1
    .addr .loword(Anim_MonsterTables+1386)
    .addr .loword(Anim_MonsterTables+3546)
    .incbin "assets/vm/ai_types.bin", $429, $2
    .addr .loword(Anim_FrameLists+1938)
    .addr .loword(Anim_FrameLists+1938)
    .incbin "assets/vm/ai_types.bin", $42F, $3
    .addr .loword(SpriteFrames_D3+1208)
    .incbin "assets/vm/ai_types.bin", $434, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+3000)
    .incbin "assets/vm/ai_types.bin", $439, $2
    .addr .loword(Anim_FrameLists+2240)
    .addr .loword(Anim_FrameLists+2240)
    .incbin "assets/vm/ai_types.bin", $43F, $3
    .addr .loword(SpriteFrames_D3+594)
    .incbin "assets/vm/ai_types.bin", $444, $1
    .addr .loword(Anim_MonsterTables+1008)
    .addr .loword(Anim_MonsterTables+3258)
    .incbin "assets/vm/ai_types.bin", $449, $2
    .addr .loword(Anim_FrameLists+1254)
    .addr .loword(Anim_FrameLists+1254)
    .incbin "assets/vm/ai_types.bin", $44F, $3
    .addr .loword(SpriteFrames_D3+82)
    .incbin "assets/vm/ai_types.bin", $454, $1
    .addr .loword(Anim_MonsterTables+756)
    .addr .loword(Anim_MonsterTables+3150)
    .incbin "assets/vm/ai_types.bin", $459, $2
    .addr .loword(Anim_FrameLists+180)
    .addr .loword(Anim_FrameLists+180)
    .incbin "assets/vm/ai_types.bin", $45F, $3
    .addr .loword(SpriteFrames_D3+1176)
    .incbin "assets/vm/ai_types.bin", $464, $1
    .addr .loword(Anim_MonsterTables+2394)
    .addr .loword(Anim_MonsterTables+4002)
    .incbin "assets/vm/ai_types.bin", $469, $2
    .addr .loword(Anim_FrameLists+2176)
    .addr .loword(Anim_FrameLists+2176)
    .incbin "assets/vm/ai_types.bin", $46F, $3
    .addr .loword(SpriteFrames_D3+1086)
    .incbin "assets/vm/ai_types.bin", $474, $1
    .addr .loword(Anim_MonsterTables+882)
    .addr .loword(Anim_MonsterTables+3960)
    .incbin "assets/vm/ai_types.bin", $479, $2
    .addr .loword(Anim_FrameLists+2076)
    .addr .loword(Anim_FrameLists+2076)
    .incbin "assets/vm/ai_types.bin", $47F, $3
    .addr .loword(SpriteFrames_D3+916)
    .incbin "assets/vm/ai_types.bin", $484, $1
    .addr .loword(Anim_MonsterTables)
    .addr .loword(Anim_MonsterTables+4242)
    .incbin "assets/vm/ai_types.bin", $489, $2
    .addr .loword(Anim_FrameLists+1788)
    .addr .loword(Anim_FrameLists+1788)
    .incbin "assets/vm/ai_types.bin", $48F, $3
    .addr .loword(SpriteFrames_D3+36)
    .incbin "assets/vm/ai_types.bin", $494, $1
    .addr .loword(Anim_MonsterTables+1260)
    .addr .loword(Anim_MonsterTables+4338)
    .incbin "assets/vm/ai_types.bin", $499, $2
    .addr .loword(Anim_FrameLists+78)
    .addr .loword(Anim_FrameLists+78)
    .incbin "assets/vm/ai_types.bin", $49F, $3
    .addr .loword(SpriteFrames_D3+1322)
    .incbin "assets/vm/ai_types.bin", $4A4, $1
    .addr .loword(Anim_MonsterTables+2142)
    .addr .loword(Anim_MonsterTables+3504)
    .incbin "assets/vm/ai_types.bin", $4A9, $2
    .addr .loword(Anim_FrameLists+2450)
    .addr .loword(Anim_FrameLists+2450)
    .incbin "assets/vm/ai_types.bin", $4AF, $3
    .addr .loword(SpriteFrames_D3+274)
    .incbin "assets/vm/ai_types.bin", $4B4, $1
    .addr .loword(Anim_MonsterTables+1386)
    .addr .loword(Anim_MonsterTables+3582)
    .incbin "assets/vm/ai_types.bin", $4B9, $2
    .addr .loword(Anim_FrameLists+532)
    .addr .loword(Anim_FrameLists+532)
    .incbin "assets/vm/ai_types.bin", $4BF, $3
    .addr .loword(SpriteFrames_D3+710)
    .incbin "assets/vm/ai_types.bin", $4C4, $1
    .addr .loword(Anim_MonsterTables+378)
    .addr .loword(Anim_MonsterTables+3312)
    .incbin "assets/vm/ai_types.bin", $4C9, $2
    .addr .loword(Anim_FrameLists+1478)
    .addr .loword(Anim_FrameLists+1478)
    .incbin "assets/vm/ai_types.bin", $4CF, $3
    .addr .loword(SpriteFrames_D3+916)
    .incbin "assets/vm/ai_types.bin", $4D4, $1
    .addr .loword(Anim_MonsterTables)
    .addr .loword(Anim_MonsterTables+4242)
    .incbin "assets/vm/ai_types.bin", $4D9, $2
    .addr .loword(Anim_FrameLists+1788)
    .addr .loword(Anim_FrameLists+1788)
    .incbin "assets/vm/ai_types.bin", $4DF, $3
    .addr .loword(SpriteFrames_D3+618)
    .incbin "assets/vm/ai_types.bin", $4E4, $1
    .addr .loword(Anim_MonsterTables+252)
    .addr .loword(Anim_MonsterTables+4368)
    .incbin "assets/vm/ai_types.bin", $4E9, $2
    .addr .loword(Anim_FrameLists+1300)
    .addr .loword(Anim_FrameLists+1300)
    .incbin "assets/vm/ai_types.bin", $4EF, $3
    .addr .loword(SpriteFrames_D3+486)
    .incbin "assets/vm/ai_types.bin", $4F4, $1
    .addr .loword(Anim_MonsterTables+252)
    .addr .loword(Anim_MonsterTables+2742)
    .incbin "assets/vm/ai_types.bin", $4F9, $2
    .addr .loword(Anim_FrameLists+1034)
    .addr .loword(Anim_FrameLists+1034)
    .incbin "assets/vm/ai_types.bin", $4FF, $3
    .addr .loword(SpriteFrames_D3+1260)
    .incbin "assets/vm/ai_types.bin", $504, $1
    .addr .loword(Anim_MonsterTables+126)
    .addr .loword(Anim_MonsterTables+4038)
    .incbin "assets/vm/ai_types.bin", $509, $2
    .addr .loword(Anim_FrameLists+2356)
    .addr .loword(Anim_FrameLists+2356)
    .incbin "assets/vm/ai_types.bin", $50F, $3
    .addr .loword(SpriteFrames_D3+320)
    .incbin "assets/vm/ai_types.bin", $514, $1
    .addr .loword(Anim_MonsterTables+1134)
    .addr .loword(Anim_MonsterTables+2922)
    .incbin "assets/vm/ai_types.bin", $519, $2
    .addr .loword(Anim_FrameLists+638)
    .addr .loword(Anim_FrameLists+638)
    .incbin "assets/vm/ai_types.bin", $51F, $3
    .addr .loword(SpriteFrames_D3+618)
    .incbin "assets/vm/ai_types.bin", $524, $1
    .addr .loword(Anim_MonsterTables+252)
    .addr .loword(Anim_MonsterTables+4368)
    .incbin "assets/vm/ai_types.bin", $529, $2
    .addr .loword(Anim_FrameLists+1300)
    .addr .loword(Anim_FrameLists+1300)
    .incbin "assets/vm/ai_types.bin", $52F, $3
    .addr .loword(SpriteFrames_D3+916)
    .incbin "assets/vm/ai_types.bin", $534, $1
    .addr .loword(Anim_MonsterTables)
    .addr .loword(Anim_MonsterTables+4242)
    .incbin "assets/vm/ai_types.bin", $539, $2
    .addr .loword(Anim_FrameLists+1788)
    .addr .loword(Anim_FrameLists+1788)
    .incbin "assets/vm/ai_types.bin", $53F, $3
    .addr .loword(SpriteFrames_D3+1698)
    .incbin "assets/vm/ai_types.bin", $544, $1
    .addr .loword(Anim_CharAttackTables+2680)
    .addr .loword(Anim_CharAttackTables+2680)
    .incbin "assets/vm/ai_types.bin", $549, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $54F, $3
    .addr .loword(SpriteFrames_D3+1408)
    .incbin "assets/vm/ai_types.bin", $554, $1
    .addr .loword(Anim_CharAttackTables+2596)
    .addr .loword(Anim_CharAttackTables+2596)
    .incbin "assets/vm/ai_types.bin", $559, $2
    .addr .loword(Anim_FrameLists+1964)
    .addr .loword(Anim_FrameLists+1964)
    .incbin "assets/vm/ai_types.bin", $55F, $3
    .addr .loword(SpriteFrames_D3+1024)
    .incbin "assets/vm/ai_types.bin", $564, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $569, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $56F, $293
    .addr .loword(SpriteFrames_D2)
    .incbin "assets/vm/ai_types.bin", $804, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $809, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $80F, $3
    .addr .loword(SpriteFrames_D2+512)
    .incbin "assets/vm/ai_types.bin", $814, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $819, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $81F, $3
    .addr .loword(SpriteFrames_D2+1024)
    .incbin "assets/vm/ai_types.bin", $824, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $829, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $82F, $3
    .addr .loword(SpriteFrames_D2+1698)
    .incbin "assets/vm/ai_types.bin", $834, $1
    .addr .loword(Anim_CharAttackTables+2680)
    .addr .loword(Anim_CharAttackTables+2680)
    .incbin "assets/vm/ai_types.bin", $839, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $83F, $3
    .addr .loword(SpriteFrames_D2+2398)
    .incbin "assets/vm/ai_types.bin", $844, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $849, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $84F, $3
    .addr .loword(SpriteFrames_D2+2432)
    .incbin "assets/vm/ai_types.bin", $854, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $859, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $85F, $3
    .addr .loword(SpriteFrames_D2+2448)
    .incbin "assets/vm/ai_types.bin", $864, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $869, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $86F, $3
    .addr .loword(SpriteFrames_D2+2464)
    .incbin "assets/vm/ai_types.bin", $874, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $879, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $87F, $3
    .addr .loword(SpriteFrames_D2+2576)
    .incbin "assets/vm/ai_types.bin", $884, $1
    .addr .loword(Anim_CharAttackTables+3048)
    .addr .loword(Anim_CharAttackTables+3048)
    .incbin "assets/vm/ai_types.bin", $889, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $88F, $3
    .addr .loword(SpriteFrames_D2+2662)
    .incbin "assets/vm/ai_types.bin", $894, $1
    .addr .loword(Anim_CharAttackTables+3696)
    .addr .loword(Anim_CharAttackTables+3696)
    .incbin "assets/vm/ai_types.bin", $899, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $89F, $3
    .addr .loword(SpriteFrames_D2)
    .incbin "assets/vm/ai_types.bin", $8A4, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $8A9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $8AF, $3
    .addr .loword(SpriteFrames_D2+512)
    .incbin "assets/vm/ai_types.bin", $8B4, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $8B9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $8BF, $3
    .addr .loword(SpriteFrames_D2+1024)
    .incbin "assets/vm/ai_types.bin", $8C4, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $8C9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $8CF, $3
    .addr .loword(SpriteFrames_D2)
    .incbin "assets/vm/ai_types.bin", $8D4, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $8D9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $8DF, $3
    .addr .loword(SpriteFrames_D2+512)
    .incbin "assets/vm/ai_types.bin", $8E4, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $8E9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $8EF, $3
    .addr .loword(SpriteFrames_D2+1024)
    .incbin "assets/vm/ai_types.bin", $8F4, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $8F9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $8FF, $3
    .addr .loword(SpriteFrames_D2+1536)
    .incbin "assets/vm/ai_types.bin", $904, $1
    .addr .loword(Anim_CharAttackTables+2526)
    .addr .loword(Anim_CharAttackTables+2526)
    .incbin "assets/vm/ai_types.bin", $909, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $90F, $3
    .addr .loword(SpriteFrames_D2+1542)
    .incbin "assets/vm/ai_types.bin", $914, $1
    .addr .loword(Anim_CharAttackTables+2532)
    .addr .loword(Anim_CharAttackTables+2532)
    .incbin "assets/vm/ai_types.bin", $919, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $91F, $3
    .addr .loword(SpriteFrames_D2+1550)
    .incbin "assets/vm/ai_types.bin", $924, $1
    .addr .loword(Anim_CharAttackTables+2538)
    .addr .loword(Anim_CharAttackTables+2538)
    .incbin "assets/vm/ai_types.bin", $929, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $92F, $3
    .addr .loword(SpriteFrames_D2+1558)
    .incbin "assets/vm/ai_types.bin", $934, $1
    .addr .loword(Anim_CharAttackTables+2544)
    .addr .loword(Anim_CharAttackTables+2544)
    .incbin "assets/vm/ai_types.bin", $939, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $93F, $3
    .addr .loword(SpriteFrames_D2+1562)
    .incbin "assets/vm/ai_types.bin", $944, $1
    .addr .loword(Anim_CharAttackTables+2550)
    .addr .loword(Anim_CharAttackTables+2550)
    .incbin "assets/vm/ai_types.bin", $949, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $94F, $3
    .addr .loword(SpriteFrames_D2+1566)
    .incbin "assets/vm/ai_types.bin", $954, $1
    .addr .loword(Anim_CharAttackTables+2556)
    .addr .loword(Anim_CharAttackTables+2556)
    .incbin "assets/vm/ai_types.bin", $959, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $95F, $3
    .addr .loword(SpriteFrames_D2+1570)
    .incbin "assets/vm/ai_types.bin", $964, $1
    .addr .loword(Anim_CharAttackTables+2562)
    .addr .loword(Anim_CharAttackTables+2562)
    .incbin "assets/vm/ai_types.bin", $969, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $96F, $3
    .addr .loword(SpriteFrames_D2+1574)
    .incbin "assets/vm/ai_types.bin", $974, $1
    .addr .loword(Anim_CharAttackTables+2568)
    .addr .loword(Anim_CharAttackTables+2568)
    .incbin "assets/vm/ai_types.bin", $979, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $97F, $3
    .addr .loword(SpriteFrames_D2+2562)
    .incbin "assets/vm/ai_types.bin", $984, $1
    .addr .loword(Anim_CharAttackTables+2748)
    .addr .loword(Anim_CharAttackTables+2748)
    .incbin "assets/vm/ai_types.bin", $989, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $98F, $3
    .addr .loword(SpriteFrames_D2+1636)
    .incbin "assets/vm/ai_types.bin", $994, $1
    .addr .loword(Anim_CharAttackTables+3456)
    .addr .loword(Anim_CharAttackTables+3456)
    .incbin "assets/vm/ai_types.bin", $999, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $99F, $3
    .addr .loword(SpriteFrames_D2+1650)
    .incbin "assets/vm/ai_types.bin", $9A4, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $9A9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $9AF, $3
    .addr .loword(SpriteFrames_D2+1666)
    .incbin "assets/vm/ai_types.bin", $9B4, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $9B9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $9BF, $3
    .addr .loword(SpriteFrames_D2+1686)
    .incbin "assets/vm/ai_types.bin", $9C4, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $9C9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $9CF, $3
    .addr .loword(SpriteFrames_D2+1702)
    .incbin "assets/vm/ai_types.bin", $9D4, $1
    .addr .loword(Anim_CharAttackTables+3474)
    .addr .loword(Anim_CharAttackTables+3474)
    .incbin "assets/vm/ai_types.bin", $9D9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $9DF, $3
    .addr .loword(SpriteFrames_D2+2648)
    .incbin "assets/vm/ai_types.bin", $9E4, $1
    .addr .loword(Anim_CharAttackTables+3684)
    .addr .loword(Anim_CharAttackTables+3684)
    .incbin "assets/vm/ai_types.bin", $9E9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $9EF, $3
    .addr .loword(SpriteFrames_D2+1708)
    .incbin "assets/vm/ai_types.bin", $9F4, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $9F9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $9FF, $3
    .addr .loword(SpriteFrames_D2+1732)
    .incbin "assets/vm/ai_types.bin", $A04, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $A09, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A0F, $3
    .addr .loword(SpriteFrames_D2+1754)
    .incbin "assets/vm/ai_types.bin", $A14, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $A19, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A1F, $3
    .addr .loword(SpriteFrames_D2+1774)
    .incbin "assets/vm/ai_types.bin", $A24, $1
    .addr .loword(Anim_CharAttackTables+3492)
    .addr .loword(Anim_CharAttackTables+3492)
    .incbin "assets/vm/ai_types.bin", $A29, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A2F, $3
    .addr .loword(SpriteFrames_D2+1778)
    .incbin "assets/vm/ai_types.bin", $A34, $1
    .addr .loword(Anim_CharAttackTables+3510)
    .addr .loword(Anim_CharAttackTables+3510)
    .incbin "assets/vm/ai_types.bin", $A39, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A3F, $3
    .addr .loword(SpriteFrames_D2+1786)
    .incbin "assets/vm/ai_types.bin", $A44, $1
    .addr .loword(Anim_CharAttackTables+3648)
    .addr .loword(Anim_CharAttackTables+3648)
    .incbin "assets/vm/ai_types.bin", $A49, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A4F, $3
    .addr .loword(SpriteFrames_D2+1812)
    .incbin "assets/vm/ai_types.bin", $A54, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $A59, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A5F, $3
    .addr .loword(SpriteFrames_D2+1832)
    .incbin "assets/vm/ai_types.bin", $A64, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $A69, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A6F, $3
    .addr .loword(SpriteFrames_D2+1848)
    .incbin "assets/vm/ai_types.bin", $A74, $1
    .addr .loword(Anim_CharAttackTables+3420)
    .addr .loword(Anim_CharAttackTables+3420)
    .incbin "assets/vm/ai_types.bin", $A79, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A7F, $3
    .addr .loword(SpriteFrames_D2+1878)
    .incbin "assets/vm/ai_types.bin", $A84, $1
    .addr .loword(Anim_CharAttackTables+3384)
    .addr .loword(Anim_CharAttackTables+3384)
    .incbin "assets/vm/ai_types.bin", $A89, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A8F, $3
    .addr .loword(SpriteFrames_D2+1906)
    .incbin "assets/vm/ai_types.bin", $A94, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $A99, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $A9F, $3
    .addr .loword(SpriteFrames_D2+1926)
    .incbin "assets/vm/ai_types.bin", $AA4, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $AA9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $AAF, $3
    .addr .loword(SpriteFrames_D2+1926)
    .incbin "assets/vm/ai_types.bin", $AB4, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $AB9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $ABF, $3
    .addr .loword(SpriteFrames_D2+1946)
    .incbin "assets/vm/ai_types.bin", $AC4, $1
    .addr .loword(Anim_CharAttackTables+3384)
    .addr .loword(Anim_CharAttackTables+3384)
    .incbin "assets/vm/ai_types.bin", $AC9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $ACF, $3
    .addr .loword(SpriteFrames_D2+1974)
    .incbin "assets/vm/ai_types.bin", $AD4, $1
    .addr .loword(Anim_CharAttackTables+3564)
    .addr .loword(Anim_CharAttackTables+3564)
    .incbin "assets/vm/ai_types.bin", $AD9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $ADF, $3
    .addr .loword(SpriteFrames_D2+1994)
    .incbin "assets/vm/ai_types.bin", $AE4, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $AE9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $AEF, $3
    .addr .loword(SpriteFrames_D2+2634)
    .incbin "assets/vm/ai_types.bin", $AF4, $1
    .addr .loword(Anim_CharAttackTables+3684)
    .addr .loword(Anim_CharAttackTables+3684)
    .incbin "assets/vm/ai_types.bin", $AF9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $AFF, $3
    .addr .loword(SpriteFrames_D2+2014)
    .incbin "assets/vm/ai_types.bin", $B04, $1
    .addr .loword(Anim_CharAttackTables+3402)
    .addr .loword(Anim_CharAttackTables+3402)
    .incbin "assets/vm/ai_types.bin", $B09, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B0F, $3
    .addr .loword(SpriteFrames_D2+2032)
    .incbin "assets/vm/ai_types.bin", $B14, $1
    .addr .loword(Anim_CharAttackTables+3438)
    .addr .loword(Anim_CharAttackTables+3438)
    .incbin "assets/vm/ai_types.bin", $B19, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B1F, $3
    .addr .loword(SpriteFrames_D2+2056)
    .incbin "assets/vm/ai_types.bin", $B24, $1
    .addr .loword(Anim_CharAttackTables+3384)
    .addr .loword(Anim_CharAttackTables+3384)
    .incbin "assets/vm/ai_types.bin", $B29, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B2F, $3
    .addr .loword(SpriteFrames_D2+2084)
    .incbin "assets/vm/ai_types.bin", $B34, $1
    .addr .loword(Anim_CharAttackTables+3402)
    .addr .loword(Anim_CharAttackTables+3402)
    .incbin "assets/vm/ai_types.bin", $B39, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B3F, $3
    .addr .loword(SpriteFrames_D2+2104)
    .incbin "assets/vm/ai_types.bin", $B44, $1
    .addr .loword(Anim_CharAttackTables+3582)
    .addr .loword(Anim_CharAttackTables+3582)
    .incbin "assets/vm/ai_types.bin", $B49, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B4F, $3
    .addr .loword(SpriteFrames_D2+2130)
    .incbin "assets/vm/ai_types.bin", $B54, $1
    .addr .loword(Anim_CharAttackTables+3636)
    .addr .loword(Anim_CharAttackTables+3636)
    .incbin "assets/vm/ai_types.bin", $B59, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B5F, $3
    .addr .loword(SpriteFrames_D2+2134)
    .incbin "assets/vm/ai_types.bin", $B64, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $B69, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B6F, $3
    .addr .loword(SpriteFrames_D2+2154)
    .incbin "assets/vm/ai_types.bin", $B74, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $B79, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B7F, $3
    .addr .loword(SpriteFrames_D2+2174)
    .incbin "assets/vm/ai_types.bin", $B84, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $B89, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B8F, $3
    .addr .loword(SpriteFrames_D2+2194)
    .incbin "assets/vm/ai_types.bin", $B94, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $B99, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $B9F, $3
    .addr .loword(SpriteFrames_D2+2214)
    .incbin "assets/vm/ai_types.bin", $BA4, $1
    .addr .loword(Anim_CharAttackTables+3600)
    .addr .loword(Anim_CharAttackTables+3600)
    .incbin "assets/vm/ai_types.bin", $BA9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $BAF, $3
    .addr .loword(SpriteFrames_D2+2244)
    .incbin "assets/vm/ai_types.bin", $BB4, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $BB9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $BBF, $3
    .addr .loword(SpriteFrames_D2+2228)
    .incbin "assets/vm/ai_types.bin", $BC4, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $BC9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $BCF, $3
    .addr .loword(SpriteFrames_D2+2260)
    .incbin "assets/vm/ai_types.bin", $BD4, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $BD9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $BDF, $3
    .addr .loword(SpriteFrames_D2+2670)
    .incbin "assets/vm/ai_types.bin", $BE4, $1
    .addr .loword(Anim_CharAttackTables+2710)
    .addr .loword(Anim_CharAttackTables+2710)
    .incbin "assets/vm/ai_types.bin", $BE9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $BEF, $3
    .addr .loword(SpriteFrames_D2+2280)
    .incbin "assets/vm/ai_types.bin", $BF4, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $BF9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $BFF, $3
    .addr .loword(SpriteFrames_D2+2300)
    .incbin "assets/vm/ai_types.bin", $C04, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $C09, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C0F, $3
    .addr .loword(SpriteFrames_D2+2320)
    .incbin "assets/vm/ai_types.bin", $C14, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $C19, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C1F, $3
    .addr .loword(SpriteFrames_D2+2340)
    .incbin "assets/vm/ai_types.bin", $C24, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $C29, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C2F, $3
    .addr .loword(SpriteFrames_D2+2356)
    .incbin "assets/vm/ai_types.bin", $C34, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $C39, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C3F, $3
    .addr .loword(SpriteFrames_D2+2372)
    .incbin "assets/vm/ai_types.bin", $C44, $1
    .addr .loword(Anim_CharAttackTables+3666)
    .addr .loword(Anim_CharAttackTables+3666)
    .incbin "assets/vm/ai_types.bin", $C49, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C4F, $3
    .addr .loword(SpriteFrames_D2+2398)
    .incbin "assets/vm/ai_types.bin", $C54, $1
    .addr .loword(Anim_CharAttackTables+3402)
    .addr .loword(Anim_CharAttackTables+3402)
    .incbin "assets/vm/ai_types.bin", $C59, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C5F, $3
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $C64, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $C69, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C6F, $3
    .addr .loword(SpriteFrames_D2+2432)
    .incbin "assets/vm/ai_types.bin", $C74, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $C79, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C7F, $3
    .addr .loword(SpriteFrames_D2+2448)
    .incbin "assets/vm/ai_types.bin", $C84, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $C89, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C8F, $3
    .addr .loword(SpriteFrames_D2+2464)
    .incbin "assets/vm/ai_types.bin", $C94, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $C99, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $C9F, $3
    .addr .loword(SpriteFrames_D2+2480)
    .incbin "assets/vm/ai_types.bin", $CA4, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $CA9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $CAF, $3
    .addr .loword(SpriteFrames_D2+2496)
    .incbin "assets/vm/ai_types.bin", $CB4, $1
    .addr .loword(Anim_CharAttackTables+3384)
    .addr .loword(Anim_CharAttackTables+3384)
    .incbin "assets/vm/ai_types.bin", $CB9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $CBF, $3
    .addr .loword(SpriteFrames_D2+2526)
    .incbin "assets/vm/ai_types.bin", $CC4, $1
    .addr .loword(Anim_CharAttackTables+3618)
    .addr .loword(Anim_CharAttackTables+3618)
    .incbin "assets/vm/ai_types.bin", $CC9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $CCF, $3
    .addr .loword(SpriteFrames_D2+2530)
    .incbin "assets/vm/ai_types.bin", $CD4, $1
    .addr .loword(Anim_CharAttackTables+3636)
    .addr .loword(Anim_CharAttackTables+3636)
    .incbin "assets/vm/ai_types.bin", $CD9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $CDF, $3
    .addr .loword(SpriteFrames_D2+2534)
    .incbin "assets/vm/ai_types.bin", $CE4, $1
    .addr .loword(Anim_CharAttackTables+3528)
    .addr .loword(Anim_CharAttackTables+3528)
    .incbin "assets/vm/ai_types.bin", $CE9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $CEF, $3
    .addr .loword(SpriteFrames_D2+2542)
    .incbin "assets/vm/ai_types.bin", $CF4, $1
    .addr .loword(Anim_CharAttackTables+3546)
    .addr .loword(Anim_CharAttackTables+3546)
    .incbin "assets/vm/ai_types.bin", $CF9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $CFF, $3
    .addr .loword(SpriteFrames_D2+2666)
    .incbin "assets/vm/ai_types.bin", $D04, $1
    .addr .loword(Anim_CharAttackTables+2650)
    .addr .loword(Anim_CharAttackTables+2650)
    .incbin "assets/vm/ai_types.bin", $D09, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D0F, $3
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $D14, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $D19, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D1F, $3
    .addr .loword(SpriteFrames_D2+2628)
    .incbin "assets/vm/ai_types.bin", $D24, $1
    .addr .loword(Anim_CharAttackTables+2596)
    .addr .loword(Anim_CharAttackTables+2596)
    .incbin "assets/vm/ai_types.bin", $D29, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D2F, $3
    .addr .loword(SpriteFrames_D2+2614)
    .incbin "assets/vm/ai_types.bin", $D34, $1
    .addr .loword(Anim_CharAttackTables+2736)
    .addr .loword(Anim_CharAttackTables+2736)
    .incbin "assets/vm/ai_types.bin", $D39, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D3F, $3
    .addr .loword(SpriteFrames_D2+1594)
    .incbin "assets/vm/ai_types.bin", $D44, $1
    .addr .loword(Anim_CharAttackTables+2720)
    .addr .loword(Anim_CharAttackTables+2720)
    .incbin "assets/vm/ai_types.bin", $D49, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D4F, $3
    .addr .loword(SpriteFrames_D2+1610)
    .incbin "assets/vm/ai_types.bin", $D54, $1
    .addr .loword(Anim_CharAttackTables+2732)
    .addr .loword(Anim_CharAttackTables+2732)
    .incbin "assets/vm/ai_types.bin", $D59, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D5F, $3
    .addr .loword(SpriteFrames_D2+1610)
    .incbin "assets/vm/ai_types.bin", $D64, $1
    .addr .loword(Anim_CharAttackTables+2734)
    .addr .loword(Anim_CharAttackTables+2734)
    .incbin "assets/vm/ai_types.bin", $D69, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D6F, $3
    .addr .loword(SpriteFrames_D2+1750)
    .incbin "assets/vm/ai_types.bin", $D74, $1
    .addr .loword(Anim_CharAttackTables+3366)
    .addr .loword(Anim_CharAttackTables+3366)
    .incbin "assets/vm/ai_types.bin", $D79, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D7F, $3
    .addr .loword(SpriteFrames_D2+1580)
    .incbin "assets/vm/ai_types.bin", $D84, $1
    .addr .loword(Anim_CharAttackTables+2574)
    .addr .loword(Anim_CharAttackTables+2574)
    .incbin "assets/vm/ai_types.bin", $D89, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D8F, $3
    .addr .loword(SpriteFrames_D2+1588)
    .incbin "assets/vm/ai_types.bin", $D94, $1
    .addr .loword(Anim_CharAttackTables+2716)
    .addr .loword(Anim_CharAttackTables+2716)
    .incbin "assets/vm/ai_types.bin", $D99, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $D9F, $3
    .addr .loword(SpriteFrames_D2+1588)
    .incbin "assets/vm/ai_types.bin", $DA4, $1
    .addr .loword(Anim_CharAttackTables+2718)
    .addr .loword(Anim_CharAttackTables+2718)
    .incbin "assets/vm/ai_types.bin", $DA9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $DAF, $3
    .addr .loword(SpriteFrames_D2+2588)
    .incbin "assets/vm/ai_types.bin", $DB4, $1
    .addr .loword(Anim_CharAttackTables+2578)
    .addr .loword(Anim_CharAttackTables+2578)
    .incbin "assets/vm/ai_types.bin", $DB9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $DBF, $3
    .addr .loword(SpriteFrames_D2+1588)
    .incbin "assets/vm/ai_types.bin", $DC4, $1
    .addr .loword(Anim_CharAttackTables+2720)
    .addr .loword(Anim_CharAttackTables+2720)
    .incbin "assets/vm/ai_types.bin", $DC9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $DCF, $3
    .addr .loword(SpriteFrames_D2+1594)
    .incbin "assets/vm/ai_types.bin", $DD4, $1
    .addr .loword(Anim_CharAttackTables+2716)
    .addr .loword(Anim_CharAttackTables+2716)
    .incbin "assets/vm/ai_types.bin", $DD9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $DDF, $3
    .addr .loword(SpriteFrames_D2+1594)
    .incbin "assets/vm/ai_types.bin", $DE4, $1
    .addr .loword(Anim_CharAttackTables+2718)
    .addr .loword(Anim_CharAttackTables+2718)
    .incbin "assets/vm/ai_types.bin", $DE9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $DEF, $3
    .addr .loword(SpriteFrames_D2+2604)
    .incbin "assets/vm/ai_types.bin", $DF4, $1
    .addr .loword(Anim_CharAttackTables+2584)
    .addr .loword(Anim_CharAttackTables+2584)
    .incbin "assets/vm/ai_types.bin", $DF9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $DFF, $3
    .addr .loword(SpriteFrames_D2+462)
    .incbin "assets/vm/ai_types.bin", $E04, $1
    .addr .loword(Anim_CharAttackTables+2238)
    .addr .loword(Anim_CharAttackTables+1920)
    .incbin "assets/vm/ai_types.bin", $E09, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E0F, $3
    .addr .loword(SpriteFrames_D2+974)
    .incbin "assets/vm/ai_types.bin", $E14, $1
    .addr .loword(Anim_CharAttackTables+2238)
    .addr .loword(Anim_CharAttackTables+1920)
    .incbin "assets/vm/ai_types.bin", $E19, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E1F, $3
    .addr .loword(SpriteFrames_D2+1486)
    .incbin "assets/vm/ai_types.bin", $E24, $1
    .addr .loword(Anim_CharAttackTables+2238)
    .addr .loword(Anim_CharAttackTables+1920)
    .incbin "assets/vm/ai_types.bin", $E29, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E2F, $3
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $E34, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $E39, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E3F, $3
    .addr .loword(SpriteFrames_D2)
    .incbin "assets/vm/ai_types.bin", $E44, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $E49, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E4F, $3
    .addr .loword(SpriteFrames_D2+512)
    .incbin "assets/vm/ai_types.bin", $E54, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $E59, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E5F, $3
    .addr .loword(SpriteFrames_D2+1024)
    .incbin "assets/vm/ai_types.bin", $E64, $1
    .addr .loword(Anim_CharAttackTables+1932)
    .addr .loword(Anim_CharAttackTables)
    .incbin "assets/vm/ai_types.bin", $E69, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E6F, $3
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $E74, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $E79, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E7F, $3
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $E84, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $E89, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E8F, $3
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $E94, $1
    .addr .loword(Anim_CharAttackTables+3348)
    .addr .loword(Anim_CharAttackTables+3348)
    .incbin "assets/vm/ai_types.bin", $E99, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $E9F, $3
    .addr .loword(SpriteFrames_D2+1410)
    .incbin "assets/vm/ai_types.bin", $EA4, $1
    .addr .loword(Anim_MonsterTables+4398)
    .addr .loword(Anim_MonsterTables+4398)
    .incbin "assets/vm/ai_types.bin", $EA9, $2
    .addr .loword(Anim_FrameLists+2590)
    .addr .loword(Anim_FrameLists+2590)
    .incbin "assets/vm/ai_types.bin", $EAF, $3
    .addr .loword(SpriteFrames_D2+2630)
    .incbin "assets/vm/ai_types.bin", $EB4, $1
    .addr .loword(Anim_MonsterTables+4398)
    .addr .loword(Anim_MonsterTables+4398)
    .incbin "assets/vm/ai_types.bin", $EB9, $2
    .addr .loword(Anim_FrameLists+2590)
    .addr .loword(Anim_FrameLists+2590)
    .incbin "assets/vm/ai_types.bin", $EBF, $3
    .addr .loword(SpriteFrames_D2+2560)
    .incbin "assets/vm/ai_types.bin", $EC4, $1
    .addr .loword(Anim_CharAttackTables+2650)
    .addr .loword(Anim_CharAttackTables+2650)
    .incbin "assets/vm/ai_types.bin", $EC9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $ECF, $3
    .addr .loword(SpriteFrames_D2+2558)
    .incbin "assets/vm/ai_types.bin", $ED4, $1
    .addr .loword(Anim_CharAttackTables+2650)
    .addr .loword(Anim_CharAttackTables+2650)
    .incbin "assets/vm/ai_types.bin", $ED9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $EDF, $3
    .addr .loword(SpriteFrames_D2+2550)
    .incbin "assets/vm/ai_types.bin", $EE4, $1
    .addr .loword(Anim_CharAttackTables+2680)
    .addr .loword(Anim_CharAttackTables+2680)
    .incbin "assets/vm/ai_types.bin", $EE9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $EEF, $3
    .addr .loword(SpriteFrames_D2+2554)
    .incbin "assets/vm/ai_types.bin", $EF4, $1
    .addr .loword(Anim_CharAttackTables+2680)
    .addr .loword(Anim_CharAttackTables+2680)
    .incbin "assets/vm/ai_types.bin", $EF9, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $EFF, $3
    .addr .loword(SpriteFrames_D2+2562)
    .incbin "assets/vm/ai_types.bin", $F04, $1
    .addr .loword(Anim_CharAttackTables+2760)
    .addr .loword(Anim_CharAttackTables+2760)
    .incbin "assets/vm/ai_types.bin", $F09, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $F0F, $3
    .addr .loword(SpriteFrames_D2+2562)
    .incbin "assets/vm/ai_types.bin", $F14, $1
    .addr .loword(Anim_CharAttackTables+2760)
    .addr .loword(Anim_CharAttackTables+2760)
    .incbin "assets/vm/ai_types.bin", $F19, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $F1F, $3
    .addr .loword(SpriteFrames_D2+2562)
    .incbin "assets/vm/ai_types.bin", $F24, $1
    .addr .loword(Anim_CharAttackTables+2760)
    .addr .loword(Anim_CharAttackTables+2760)
    .incbin "assets/vm/ai_types.bin", $F29, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $F2F, $3
    .addr .loword(SpriteFrames_D2+2576)
    .incbin "assets/vm/ai_types.bin", $F34, $1
    .addr .loword(Anim_CharAttackTables+3060)
    .addr .loword(Anim_CharAttackTables+3060)
    .incbin "assets/vm/ai_types.bin", $F39, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $F3F, $3
    .addr .loword(SpriteFrames_D2+2576)
    .incbin "assets/vm/ai_types.bin", $F44, $1
    .addr .loword(Anim_CharAttackTables+3060)
    .addr .loword(Anim_CharAttackTables+3060)
    .incbin "assets/vm/ai_types.bin", $F49, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $F4F, $3
    .addr .loword(SpriteFrames_D2+2576)
    .incbin "assets/vm/ai_types.bin", $F54, $1
    .addr .loword(Anim_CharAttackTables+3060)
    .addr .loword(Anim_CharAttackTables+3060)
    .incbin "assets/vm/ai_types.bin", $F59, $2
    .addr .loword(Anim_CharFrameLists)
    .addr .loword(Anim_CharFrameLists)
    .incbin "assets/vm/ai_types.bin", $F5F, $3
    .addr .loword(SpriteFrames_D2+462)
    .incbin "assets/vm/ai_types.bin", $F64, $1
    .addr .loword(Anim_CharAttackTables+2238)
    .incbin "assets/vm/ai_types.bin", $F67, $B
    .addr .loword(SpriteFrames_D2+974)
    .incbin "assets/vm/ai_types.bin", $F74, $1
    .addr .loword(Anim_CharAttackTables+2238)
    .incbin "assets/vm/ai_types.bin", $F77, $B
    .addr .loword(SpriteFrames_D2+1486)
    .incbin "assets/vm/ai_types.bin", $F84, $1
    .addr .loword(Anim_CharAttackTables+2238)
    .incbin "assets/vm/ai_types.bin", $F87, $B
    .addr .loword(SpriteFrames_D2+1520)
    .incbin "assets/vm/ai_types.bin", $F94, $1
    .addr .loword(Anim_MonsterTables+4446)
    .addr .loword(Anim_MonsterTables+4446)
    .incbin "assets/vm/ai_types.bin", $F99, $2
    .addr .loword(Anim_FrameLists+2700)
    .addr .loword(Anim_FrameLists+2700)
    .incbin "assets/vm/ai_types.bin", $F9F, $3
    .addr .loword(SpriteFrames_D2+1544)
    .incbin "assets/vm/ai_types.bin", $FA4, $1
    .addr .loword(Anim_MonsterTables+4452)
    .addr .loword(Anim_MonsterTables+4452)
    .incbin "assets/vm/ai_types.bin", $FA9, $2
    .addr .loword(Anim_FrameLists+2700)
    .addr .loword(Anim_FrameLists+2700)
    .incbin "assets/vm/ai_types.bin", $FAF, $3
    .addr .loword(SpriteFrames_D2+1586)
    .incbin "assets/vm/ai_types.bin", $FB4, $1
    .addr .loword(Anim_MonsterTables+4458)
    .addr .loword(Anim_MonsterTables+4458)
    .incbin "assets/vm/ai_types.bin", $FB9, $2
    .addr .loword(Anim_FrameLists+2700)
    .addr .loword(Anim_FrameLists+2700)
    .incbin "assets/vm/ai_types.bin", $FBF, $3
    .addr .loword(SpriteFrames_D2+1606)
    .incbin "assets/vm/ai_types.bin", $FC4, $1
    .addr .loword(Anim_MonsterTables+4464)
    .addr .loword(Anim_MonsterTables+4464)
    .incbin "assets/vm/ai_types.bin", $FC9, $2
    .addr .loword(Anim_FrameLists+2700)
    .addr .loword(Anim_FrameLists+2700)
    .incbin "assets/vm/ai_types.bin", $FCF, $3
    .addr .loword(SpriteFrames_D2+1622)
    .incbin "assets/vm/ai_types.bin", $FD4, $1
    .addr .loword(Anim_MonsterTables+4470)
    .addr .loword(Anim_MonsterTables+4470)
    .incbin "assets/vm/ai_types.bin", $FD9, $2
    .addr .loword(Anim_FrameLists+2700)
    .addr .loword(Anim_FrameLists+2700)
    .incbin "assets/vm/ai_types.bin", $FDF, $3
    .addr .loword(SpriteFrames_D2+1658)
    .incbin "assets/vm/ai_types.bin", $FE4, $1
    .addr .loword(Anim_MonsterTables+4476)
    .addr .loword(Anim_MonsterTables+4476)
    .incbin "assets/vm/ai_types.bin", $FE9, $2
    .addr .loword(Anim_FrameLists+2700)
    .addr .loword(Anim_FrameLists+2700)
    .incbin "assets/vm/ai_types.bin", $FEF, $3
    .addr .loword(SpriteFrames_D2+1684)
    .incbin "assets/vm/ai_types.bin", $FF4, $1
    .addr .loword(Anim_MonsterTables+4482)
    .addr .loword(Anim_MonsterTables+4482)
    .incbin "assets/vm/ai_types.bin", $FF9, $2
    .addr .loword(Anim_FrameLists+2700)
    .addr .loword(Anim_FrameLists+2700)
    .incbin "assets/vm/ai_types.bin", $FFF, $1

Stats_Weapons:
    .incbin "assets/tables/weapons.bin"

Stats_Monsters:
    .incbin "assets/tables/monsters.bin"

; 8 records of 4 bytes by spellSpirit: caster colour-set nibbles and piece table (Spell_StartEffect).
Spell_SpiritCasterTable:
    .incbin "assets/tables/spell_2a80.bin"

Stats_Spells:
    .incbin "assets/tables/spells.bin"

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
    .incbin "assets/tables/items.bin"

Stats_CharacterLevels:
    .incbin "assets/tables/levels.bin"

Stats_ExpToNextLevel:
    .incbin "assets/tables/exp.bin"
