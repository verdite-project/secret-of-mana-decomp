; data/bank_d0_0000.s
; D0:0000-D0:4C82
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Ai_TypeTable, Stats_Weapons, Stats_Monsters, data_D02A80, Stats_Spells, Stats_MonsterDrops
.export Stats_Armor, Stats_Items, Stats_CharacterLevels, Stats_ExpToNextLevel

Ai_TypeTable:
    .incbin "assets/vm/ai_types.bin", $0, $2
    .addr .loword(SpriteFrames_D3+1028)
    .incbin "assets/vm/ai_types.bin", $4, $E
    .addr .loword(SpriteFrames_D3+106)
    .incbin "assets/vm/ai_types.bin", $14, $E
    .addr .loword(SpriteFrames_D3+766)
    .incbin "assets/vm/ai_types.bin", $24, $E
    .addr .loword(SpriteFrames_D3+970)
    .incbin "assets/vm/ai_types.bin", $34, $E
    .addr .loword(SpriteFrames_D3+20)
    .incbin "assets/vm/ai_types.bin", $44, $E
    .addr .loword(SpriteFrames_D3+422)
    .incbin "assets/vm/ai_types.bin", $54, $E
    .addr .loword(SpriteFrames_D3+502)
    .incbin "assets/vm/ai_types.bin", $64, $E
    .addr .loword(SpriteFrames_D3+340)
    .incbin "assets/vm/ai_types.bin", $74, $E
    .addr .loword(SpriteFrames_D3+486)
    .incbin "assets/vm/ai_types.bin", $84, $E
    .addr .loword(SpriteFrames_D3+466)
    .incbin "assets/vm/ai_types.bin", $94, $E
    .addr .loword(SpriteFrames_D3+94)
    .incbin "assets/vm/ai_types.bin", $A4, $E
    .addr .loword(SpriteFrames_D3+502)
    .incbin "assets/vm/ai_types.bin", $B4, $E
    .addr .loword(SpriteFrames_D3+1052)
    .incbin "assets/vm/ai_types.bin", $C4, $E
    .addr .loword(SpriteFrames_D3+748)
    .incbin "assets/vm/ai_types.bin", $D4, $E
    .addr .loword(SpriteFrames_D3+502)
    .incbin "assets/vm/ai_types.bin", $E4, $E
    .addr .loword(SpriteFrames_D3+402)
    .incbin "assets/vm/ai_types.bin", $F4, $E
    .addr .loword(SpriteFrames_D3+676)
    .incbin "assets/vm/ai_types.bin", $104, $E
    .addr .loword(SpriteFrames_D3+1052)
    .incbin "assets/vm/ai_types.bin", $114, $E
    .addr .loword(SpriteFrames_D3+1356)
    .incbin "assets/vm/ai_types.bin", $124, $E
    .addr .loword(SpriteFrames_D3+374)
    .incbin "assets/vm/ai_types.bin", $134, $E
    .addr .loword(SpriteFrames_D3+1028)
    .incbin "assets/vm/ai_types.bin", $144, $E
    .addr .loword(SpriteFrames_D3)
    .incbin "assets/vm/ai_types.bin", $154, $E
    .addr .loword(SpriteFrames_D3+810)
    .incbin "assets/vm/ai_types.bin", $164, $E
    .addr .loword(SpriteFrames_D3+1006)
    .incbin "assets/vm/ai_types.bin", $174, $E
    .addr .loword(SpriteFrames_D3+198)
    .incbin "assets/vm/ai_types.bin", $184, $E
    .addr .loword(SpriteFrames_D3+1244)
    .incbin "assets/vm/ai_types.bin", $194, $E
    .addr .loword(SpriteFrames_D3+340)
    .incbin "assets/vm/ai_types.bin", $1A4, $E
    .addr .loword(SpriteFrames_D3+1322)
    .incbin "assets/vm/ai_types.bin", $1B4, $E
    .addr .loword(SpriteFrames_D3+970)
    .incbin "assets/vm/ai_types.bin", $1C4, $E
    .addr .loword(SpriteFrames_D3+402)
    .incbin "assets/vm/ai_types.bin", $1D4, $E
    .addr .loword(SpriteFrames_D3+94)
    .incbin "assets/vm/ai_types.bin", $1E4, $E
    .addr .loword(SpriteFrames_D3+1260)
    .incbin "assets/vm/ai_types.bin", $1F4, $E
    .addr .loword(SpriteFrames_D3+1024)
    .incbin "assets/vm/ai_types.bin", $204, $E
    .addr .loword(SpriteFrames_D3+320)
    .incbin "assets/vm/ai_types.bin", $214, $E
    .addr .loword(SpriteFrames_D3+298)
    .incbin "assets/vm/ai_types.bin", $224, $E
    .addr .loword(SpriteFrames_D3+710)
    .incbin "assets/vm/ai_types.bin", $234, $E
    .addr .loword(SpriteFrames_D3+1086)
    .incbin "assets/vm/ai_types.bin", $244, $E
    .addr .loword(SpriteFrames_D3+154)
    .incbin "assets/vm/ai_types.bin", $254, $E
    .addr .loword(SpriteFrames_D3+594)
    .incbin "assets/vm/ai_types.bin", $264, $E
    .addr .loword(SpriteFrames_D3+486)
    .incbin "assets/vm/ai_types.bin", $274, $E
    .addr .loword(SpriteFrames_D3+126)
    .incbin "assets/vm/ai_types.bin", $284, $E
    .addr .loword(SpriteFrames_D3+106)
    .incbin "assets/vm/ai_types.bin", $294, $E
    .addr .loword(SpriteFrames_D3+766)
    .incbin "assets/vm/ai_types.bin", $2A4, $E
    .addr .loword(SpriteFrames_D3+20)
    .incbin "assets/vm/ai_types.bin", $2B4, $E
    .addr .loword(SpriteFrames_D3+422)
    .incbin "assets/vm/ai_types.bin", $2C4, $E
    .addr .loword(SpriteFrames_D3+796)
    .incbin "assets/vm/ai_types.bin", $2D4, $E
    .addr .loword(SpriteFrames_D3)
    .incbin "assets/vm/ai_types.bin", $2E4, $E
    .addr .loword(SpriteFrames_D3+374)
    .incbin "assets/vm/ai_types.bin", $2F4, $E
    .addr .loword(SpriteFrames_D3+466)
    .incbin "assets/vm/ai_types.bin", $304, $E
    .addr .loword(SpriteFrames_D3+676)
    .incbin "assets/vm/ai_types.bin", $314, $E
    .addr .loword(SpriteFrames_D3+1154)
    .incbin "assets/vm/ai_types.bin", $324, $E
    .addr .loword(SpriteFrames_D3+36)
    .incbin "assets/vm/ai_types.bin", $334, $E
    .addr .loword(SpriteFrames_D3+1208)
    .incbin "assets/vm/ai_types.bin", $344, $E
    .addr .loword(SpriteFrames_D3+1322)
    .incbin "assets/vm/ai_types.bin", $354, $E
    .addr .loword(SpriteFrames_D3+1356)
    .incbin "assets/vm/ai_types.bin", $364, $E
    .addr .loword(SpriteFrames_D3+1176)
    .incbin "assets/vm/ai_types.bin", $374, $E
    .addr .loword(SpriteFrames_D3+486)
    .incbin "assets/vm/ai_types.bin", $384, $E
    .addr .loword(SpriteFrames_D3+546)
    .incbin "assets/vm/ai_types.bin", $394, $E
    .addr .loword(SpriteFrames_D3+274)
    .incbin "assets/vm/ai_types.bin", $3A4, $E
    .addr .loword(SpriteFrames_D3+580)
    .incbin "assets/vm/ai_types.bin", $3B4, $E
    .addr .loword(SpriteFrames_D3+810)
    .incbin "assets/vm/ai_types.bin", $3C4, $E
    .addr .loword(SpriteFrames_D3+198)
    .incbin "assets/vm/ai_types.bin", $3D4, $E
    .addr .loword(SpriteFrames_D3+618)
    .incbin "assets/vm/ai_types.bin", $3E4, $E
    .addr .loword(SpriteFrames_D3+512)
    .incbin "assets/vm/ai_types.bin", $3F4, $E
    .addr .loword(SpriteFrames_D3+298)
    .incbin "assets/vm/ai_types.bin", $404, $E
    .addr .loword(SpriteFrames_D3+154)
    .incbin "assets/vm/ai_types.bin", $414, $E
    .addr .loword(SpriteFrames_D3+1006)
    .incbin "assets/vm/ai_types.bin", $424, $E
    .addr .loword(SpriteFrames_D3+1208)
    .incbin "assets/vm/ai_types.bin", $434, $E
    .addr .loword(SpriteFrames_D3+594)
    .incbin "assets/vm/ai_types.bin", $444, $E
    .addr .loword(SpriteFrames_D3+82)
    .incbin "assets/vm/ai_types.bin", $454, $E
    .addr .loword(SpriteFrames_D3+1176)
    .incbin "assets/vm/ai_types.bin", $464, $E
    .addr .loword(SpriteFrames_D3+1086)
    .incbin "assets/vm/ai_types.bin", $474, $E
    .addr .loword(SpriteFrames_D3+916)
    .incbin "assets/vm/ai_types.bin", $484, $E
    .addr .loword(SpriteFrames_D3+36)
    .incbin "assets/vm/ai_types.bin", $494, $E
    .addr .loword(SpriteFrames_D3+1322)
    .incbin "assets/vm/ai_types.bin", $4A4, $E
    .addr .loword(SpriteFrames_D3+274)
    .incbin "assets/vm/ai_types.bin", $4B4, $E
    .addr .loword(SpriteFrames_D3+710)
    .incbin "assets/vm/ai_types.bin", $4C4, $E
    .addr .loword(SpriteFrames_D3+916)
    .incbin "assets/vm/ai_types.bin", $4D4, $E
    .addr .loword(SpriteFrames_D3+618)
    .incbin "assets/vm/ai_types.bin", $4E4, $E
    .addr .loword(SpriteFrames_D3+486)
    .incbin "assets/vm/ai_types.bin", $4F4, $E
    .addr .loword(SpriteFrames_D3+1260)
    .incbin "assets/vm/ai_types.bin", $504, $E
    .addr .loword(SpriteFrames_D3+320)
    .incbin "assets/vm/ai_types.bin", $514, $E
    .addr .loword(SpriteFrames_D3+618)
    .incbin "assets/vm/ai_types.bin", $524, $E
    .addr .loword(SpriteFrames_D3+916)
    .incbin "assets/vm/ai_types.bin", $534, $E
    .addr .loword(SpriteFrames_D3+1698)
    .incbin "assets/vm/ai_types.bin", $544, $E
    .addr .loword(SpriteFrames_D3+1408)
    .incbin "assets/vm/ai_types.bin", $554, $E
    .addr .loword(SpriteFrames_D3+1024)
    .incbin "assets/vm/ai_types.bin", $564, $29E
    .addr .loword(SpriteFrames_D2)
    .incbin "assets/vm/ai_types.bin", $804, $E
    .addr .loword(SpriteFrames_D2+512)
    .incbin "assets/vm/ai_types.bin", $814, $E
    .addr .loword(SpriteFrames_D2+1024)
    .incbin "assets/vm/ai_types.bin", $824, $E
    .addr .loword(SpriteFrames_D2+1698)
    .incbin "assets/vm/ai_types.bin", $834, $E
    .addr .loword(SpriteFrames_D2+2398)
    .incbin "assets/vm/ai_types.bin", $844, $E
    .addr .loword(SpriteFrames_D2+2432)
    .incbin "assets/vm/ai_types.bin", $854, $E
    .addr .loword(SpriteFrames_D2+2448)
    .incbin "assets/vm/ai_types.bin", $864, $E
    .addr .loword(SpriteFrames_D2+2464)
    .incbin "assets/vm/ai_types.bin", $874, $E
    .addr .loword(SpriteFrames_D2+2576)
    .incbin "assets/vm/ai_types.bin", $884, $E
    .addr .loword(SpriteFrames_D2+2662)
    .incbin "assets/vm/ai_types.bin", $894, $E
    .addr .loword(SpriteFrames_D2)
    .incbin "assets/vm/ai_types.bin", $8A4, $E
    .addr .loword(SpriteFrames_D2+512)
    .incbin "assets/vm/ai_types.bin", $8B4, $E
    .addr .loword(SpriteFrames_D2+1024)
    .incbin "assets/vm/ai_types.bin", $8C4, $E
    .addr .loword(SpriteFrames_D2)
    .incbin "assets/vm/ai_types.bin", $8D4, $E
    .addr .loword(SpriteFrames_D2+512)
    .incbin "assets/vm/ai_types.bin", $8E4, $E
    .addr .loword(SpriteFrames_D2+1024)
    .incbin "assets/vm/ai_types.bin", $8F4, $E
    .addr .loword(SpriteFrames_D2+1536)
    .incbin "assets/vm/ai_types.bin", $904, $E
    .addr .loword(SpriteFrames_D2+1542)
    .incbin "assets/vm/ai_types.bin", $914, $E
    .addr .loword(SpriteFrames_D2+1550)
    .incbin "assets/vm/ai_types.bin", $924, $E
    .addr .loword(SpriteFrames_D2+1558)
    .incbin "assets/vm/ai_types.bin", $934, $E
    .addr .loword(SpriteFrames_D2+1562)
    .incbin "assets/vm/ai_types.bin", $944, $E
    .addr .loword(SpriteFrames_D2+1566)
    .incbin "assets/vm/ai_types.bin", $954, $E
    .addr .loword(SpriteFrames_D2+1570)
    .incbin "assets/vm/ai_types.bin", $964, $E
    .addr .loword(SpriteFrames_D2+1574)
    .incbin "assets/vm/ai_types.bin", $974, $E
    .addr .loword(SpriteFrames_D2+2562)
    .incbin "assets/vm/ai_types.bin", $984, $E
    .addr .loword(SpriteFrames_D2+1636)
    .incbin "assets/vm/ai_types.bin", $994, $E
    .addr .loword(SpriteFrames_D2+1650)
    .incbin "assets/vm/ai_types.bin", $9A4, $E
    .addr .loword(SpriteFrames_D2+1666)
    .incbin "assets/vm/ai_types.bin", $9B4, $E
    .addr .loword(SpriteFrames_D2+1686)
    .incbin "assets/vm/ai_types.bin", $9C4, $E
    .addr .loword(SpriteFrames_D2+1702)
    .incbin "assets/vm/ai_types.bin", $9D4, $E
    .addr .loword(SpriteFrames_D2+2648)
    .incbin "assets/vm/ai_types.bin", $9E4, $E
    .addr .loword(SpriteFrames_D2+1708)
    .incbin "assets/vm/ai_types.bin", $9F4, $E
    .addr .loword(SpriteFrames_D2+1732)
    .incbin "assets/vm/ai_types.bin", $A04, $E
    .addr .loword(SpriteFrames_D2+1754)
    .incbin "assets/vm/ai_types.bin", $A14, $E
    .addr .loword(SpriteFrames_D2+1774)
    .incbin "assets/vm/ai_types.bin", $A24, $E
    .addr .loword(SpriteFrames_D2+1778)
    .incbin "assets/vm/ai_types.bin", $A34, $E
    .addr .loword(SpriteFrames_D2+1786)
    .incbin "assets/vm/ai_types.bin", $A44, $E
    .addr .loword(SpriteFrames_D2+1812)
    .incbin "assets/vm/ai_types.bin", $A54, $E
    .addr .loword(SpriteFrames_D2+1832)
    .incbin "assets/vm/ai_types.bin", $A64, $E
    .addr .loword(SpriteFrames_D2+1848)
    .incbin "assets/vm/ai_types.bin", $A74, $E
    .addr .loword(SpriteFrames_D2+1878)
    .incbin "assets/vm/ai_types.bin", $A84, $E
    .addr .loword(SpriteFrames_D2+1906)
    .incbin "assets/vm/ai_types.bin", $A94, $E
    .addr .loword(SpriteFrames_D2+1926)
    .incbin "assets/vm/ai_types.bin", $AA4, $E
    .addr .loword(SpriteFrames_D2+1926)
    .incbin "assets/vm/ai_types.bin", $AB4, $E
    .addr .loword(SpriteFrames_D2+1946)
    .incbin "assets/vm/ai_types.bin", $AC4, $E
    .addr .loword(SpriteFrames_D2+1974)
    .incbin "assets/vm/ai_types.bin", $AD4, $E
    .addr .loword(SpriteFrames_D2+1994)
    .incbin "assets/vm/ai_types.bin", $AE4, $E
    .addr .loword(SpriteFrames_D2+2634)
    .incbin "assets/vm/ai_types.bin", $AF4, $E
    .addr .loword(SpriteFrames_D2+2014)
    .incbin "assets/vm/ai_types.bin", $B04, $E
    .addr .loword(SpriteFrames_D2+2032)
    .incbin "assets/vm/ai_types.bin", $B14, $E
    .addr .loword(SpriteFrames_D2+2056)
    .incbin "assets/vm/ai_types.bin", $B24, $E
    .addr .loword(SpriteFrames_D2+2084)
    .incbin "assets/vm/ai_types.bin", $B34, $E
    .addr .loword(SpriteFrames_D2+2104)
    .incbin "assets/vm/ai_types.bin", $B44, $E
    .addr .loword(SpriteFrames_D2+2130)
    .incbin "assets/vm/ai_types.bin", $B54, $E
    .addr .loword(SpriteFrames_D2+2134)
    .incbin "assets/vm/ai_types.bin", $B64, $E
    .addr .loword(SpriteFrames_D2+2154)
    .incbin "assets/vm/ai_types.bin", $B74, $E
    .addr .loword(SpriteFrames_D2+2174)
    .incbin "assets/vm/ai_types.bin", $B84, $E
    .addr .loword(SpriteFrames_D2+2194)
    .incbin "assets/vm/ai_types.bin", $B94, $E
    .addr .loword(SpriteFrames_D2+2214)
    .incbin "assets/vm/ai_types.bin", $BA4, $E
    .addr .loword(SpriteFrames_D2+2244)
    .incbin "assets/vm/ai_types.bin", $BB4, $E
    .addr .loword(SpriteFrames_D2+2228)
    .incbin "assets/vm/ai_types.bin", $BC4, $E
    .addr .loword(SpriteFrames_D2+2260)
    .incbin "assets/vm/ai_types.bin", $BD4, $E
    .addr .loword(SpriteFrames_D2+2670)
    .incbin "assets/vm/ai_types.bin", $BE4, $E
    .addr .loword(SpriteFrames_D2+2280)
    .incbin "assets/vm/ai_types.bin", $BF4, $E
    .addr .loword(SpriteFrames_D2+2300)
    .incbin "assets/vm/ai_types.bin", $C04, $E
    .addr .loword(SpriteFrames_D2+2320)
    .incbin "assets/vm/ai_types.bin", $C14, $E
    .addr .loword(SpriteFrames_D2+2340)
    .incbin "assets/vm/ai_types.bin", $C24, $E
    .addr .loword(SpriteFrames_D2+2356)
    .incbin "assets/vm/ai_types.bin", $C34, $E
    .addr .loword(SpriteFrames_D2+2372)
    .incbin "assets/vm/ai_types.bin", $C44, $E
    .addr .loword(SpriteFrames_D2+2398)
    .incbin "assets/vm/ai_types.bin", $C54, $E
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $C64, $E
    .addr .loword(SpriteFrames_D2+2432)
    .incbin "assets/vm/ai_types.bin", $C74, $E
    .addr .loword(SpriteFrames_D2+2448)
    .incbin "assets/vm/ai_types.bin", $C84, $E
    .addr .loword(SpriteFrames_D2+2464)
    .incbin "assets/vm/ai_types.bin", $C94, $E
    .addr .loword(SpriteFrames_D2+2480)
    .incbin "assets/vm/ai_types.bin", $CA4, $E
    .addr .loword(SpriteFrames_D2+2496)
    .incbin "assets/vm/ai_types.bin", $CB4, $E
    .addr .loword(SpriteFrames_D2+2526)
    .incbin "assets/vm/ai_types.bin", $CC4, $E
    .addr .loword(SpriteFrames_D2+2530)
    .incbin "assets/vm/ai_types.bin", $CD4, $E
    .addr .loword(SpriteFrames_D2+2534)
    .incbin "assets/vm/ai_types.bin", $CE4, $E
    .addr .loword(SpriteFrames_D2+2542)
    .incbin "assets/vm/ai_types.bin", $CF4, $E
    .addr .loword(SpriteFrames_D2+2666)
    .incbin "assets/vm/ai_types.bin", $D04, $E
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $D14, $E
    .addr .loword(SpriteFrames_D2+2628)
    .incbin "assets/vm/ai_types.bin", $D24, $E
    .addr .loword(SpriteFrames_D2+2614)
    .incbin "assets/vm/ai_types.bin", $D34, $E
    .addr .loword(SpriteFrames_D2+1594)
    .incbin "assets/vm/ai_types.bin", $D44, $E
    .addr .loword(SpriteFrames_D2+1610)
    .incbin "assets/vm/ai_types.bin", $D54, $E
    .addr .loword(SpriteFrames_D2+1610)
    .incbin "assets/vm/ai_types.bin", $D64, $E
    .addr .loword(SpriteFrames_D2+1750)
    .incbin "assets/vm/ai_types.bin", $D74, $E
    .addr .loword(SpriteFrames_D2+1580)
    .incbin "assets/vm/ai_types.bin", $D84, $E
    .addr .loword(SpriteFrames_D2+1588)
    .incbin "assets/vm/ai_types.bin", $D94, $E
    .addr .loword(SpriteFrames_D2+1588)
    .incbin "assets/vm/ai_types.bin", $DA4, $E
    .addr .loword(SpriteFrames_D2+2588)
    .incbin "assets/vm/ai_types.bin", $DB4, $E
    .addr .loword(SpriteFrames_D2+1588)
    .incbin "assets/vm/ai_types.bin", $DC4, $E
    .addr .loword(SpriteFrames_D2+1594)
    .incbin "assets/vm/ai_types.bin", $DD4, $E
    .addr .loword(SpriteFrames_D2+1594)
    .incbin "assets/vm/ai_types.bin", $DE4, $E
    .addr .loword(SpriteFrames_D2+2604)
    .incbin "assets/vm/ai_types.bin", $DF4, $E
    .addr .loword(SpriteFrames_D2+462)
    .incbin "assets/vm/ai_types.bin", $E04, $E
    .addr .loword(SpriteFrames_D2+974)
    .incbin "assets/vm/ai_types.bin", $E14, $E
    .addr .loword(SpriteFrames_D2+1486)
    .incbin "assets/vm/ai_types.bin", $E24, $E
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $E34, $E
    .addr .loword(SpriteFrames_D2)
    .incbin "assets/vm/ai_types.bin", $E44, $E
    .addr .loword(SpriteFrames_D2+512)
    .incbin "assets/vm/ai_types.bin", $E54, $E
    .addr .loword(SpriteFrames_D2+1024)
    .incbin "assets/vm/ai_types.bin", $E64, $E
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $E74, $E
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $E84, $E
    .addr .loword(SpriteFrames_D2+2416)
    .incbin "assets/vm/ai_types.bin", $E94, $E
    .addr .loword(SpriteFrames_D2+1410)
    .incbin "assets/vm/ai_types.bin", $EA4, $E
    .addr .loword(SpriteFrames_D2+2630)
    .incbin "assets/vm/ai_types.bin", $EB4, $E
    .addr .loword(SpriteFrames_D2+2560)
    .incbin "assets/vm/ai_types.bin", $EC4, $E
    .addr .loword(SpriteFrames_D2+2558)
    .incbin "assets/vm/ai_types.bin", $ED4, $E
    .addr .loword(SpriteFrames_D2+2550)
    .incbin "assets/vm/ai_types.bin", $EE4, $E
    .addr .loword(SpriteFrames_D2+2554)
    .incbin "assets/vm/ai_types.bin", $EF4, $E
    .addr .loword(SpriteFrames_D2+2562)
    .incbin "assets/vm/ai_types.bin", $F04, $E
    .addr .loword(SpriteFrames_D2+2562)
    .incbin "assets/vm/ai_types.bin", $F14, $E
    .addr .loword(SpriteFrames_D2+2562)
    .incbin "assets/vm/ai_types.bin", $F24, $E
    .addr .loword(SpriteFrames_D2+2576)
    .incbin "assets/vm/ai_types.bin", $F34, $E
    .addr .loword(SpriteFrames_D2+2576)
    .incbin "assets/vm/ai_types.bin", $F44, $E
    .addr .loword(SpriteFrames_D2+2576)
    .incbin "assets/vm/ai_types.bin", $F54, $E
    .addr .loword(SpriteFrames_D2+462)
    .incbin "assets/vm/ai_types.bin", $F64, $E
    .addr .loword(SpriteFrames_D2+974)
    .incbin "assets/vm/ai_types.bin", $F74, $E
    .addr .loword(SpriteFrames_D2+1486)
    .incbin "assets/vm/ai_types.bin", $F84, $E
    .addr .loword(SpriteFrames_D2+1520)
    .incbin "assets/vm/ai_types.bin", $F94, $E
    .addr .loword(SpriteFrames_D2+1544)
    .incbin "assets/vm/ai_types.bin", $FA4, $E
    .addr .loword(SpriteFrames_D2+1586)
    .incbin "assets/vm/ai_types.bin", $FB4, $E
    .addr .loword(SpriteFrames_D2+1606)
    .incbin "assets/vm/ai_types.bin", $FC4, $E
    .addr .loword(SpriteFrames_D2+1622)
    .incbin "assets/vm/ai_types.bin", $FD4, $E
    .addr .loword(SpriteFrames_D2+1658)
    .incbin "assets/vm/ai_types.bin", $FE4, $E
    .addr .loword(SpriteFrames_D2+1684)
    .incbin "assets/vm/ai_types.bin", $FF4, $C

Stats_Weapons:
    .incbin "assets/tables/weapons.bin"

Stats_Monsters:
    .incbin "assets/tables/monsters.bin"

data_D02A80:
    .incbin "assets/tables/spell_2a80.bin"

Stats_Spells:
    .incbin "assets/tables/spells.bin"

data_D03A30:
    .incbin "assets/tables/unref_3a30.bin"

Stats_MonsterDrops:
    .incbin "assets/tables/drops.bin"

data_D03CD0:
    .incbin "assets/tables/unref_3cd0.bin"

Stats_Armor:
    .incbin "assets/tables/armor.bin"

Stats_Items:
    .incbin "assets/tables/items.bin"

Stats_CharacterLevels:
    .incbin "assets/tables/levels.bin"

Stats_ExpToNextLevel:
    .incbin "assets/tables/exp.bin"
