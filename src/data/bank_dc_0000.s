; data/bank_dc_0000.s
; DC:0000-DC:F927
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_DC"

.export data_DC0000, ScriptedObj_ConstPool, data_DCE800, data_DCF240, data_DCF800, data_DCF801
.export data_DCF802, data_DCF803, data_DCF804, data_DCF806, data_DCF807, data_DCF808, data_DCF80A
.export data_DCF80B, data_DCF80C, data_DCF80E, data_DCF81E, data_DCF838, data_DCF83D, data_DCF842
.export data_DCF88F, data_DCF899, data_DCF8A3, data_DCF8D7

data_DC0000:
    .incbin "assets/gfx/sprites/DC0000.bin"
    .res 128, $FF

data_DC01C0:
    .incbin "assets/gfx/sprites/DC01C0.bin"

data_DC04C0:
    .incbin "assets/gfx/sprites/DC04C0.bin"
    .res 960, $FF

data_DC0900:
    .incbin "assets/gfx/sprites/DC0900.bin"

data_DC1280:
    .incbin "assets/gfx/sprites/DC1280.bin"

data_DC1880:
    .incbin "assets/gfx/sprites/DC1880.bin"

data_DC2200:
    .incbin "assets/gfx/sprites/DC2200.bin"

data_DC2C80:
    .incbin "assets/gfx/sprites/DC2C80.bin"
    .res 1120, $00

data_DC3580:
    .incbin "assets/gfx/sprites/DC3580.bin"

data_DC4700:
    .incbin "assets/gfx/sprites/DC4700.bin"

data_DC4BC0:
    .incbin "assets/gfx/sprites/DC4BC0.bin"

data_DC5240:
    .incbin "assets/gfx/sprites/DC5240.bin"

data_DC5900:
    .incbin "assets/gfx/sprites/DC5900.bin"

data_DC6100:
    .incbin "assets/gfx/sprites/DC6100.bin"

data_DC6280:
    .incbin "assets/gfx/sprites/DC6280.bin"

data_DC6640:
    .incbin "assets/gfx/sprites/DC6640.bin"

data_DC69C0:
    .incbin "assets/gfx/sprites/DC69C0.bin"

data_DC6BC0:
    .incbin "assets/gfx/sprites/DC6BC0.bin"

data_DC7880:
    .incbin "assets/gfx/sprites/DC7880.bin"
    .res 416, $FF

data_DC7E60:
    .incbin "assets/gfx/bg/DC7E60.bin"

ScriptedObj_ConstPool:
    .addr .loword(ScriptedObj_Data+34)
    .addr .loword(ScriptedObj_Data+34)
    .addr .loword(ScriptedObj_Data+36)
    .addr .loword(ScriptedObj_Data+32)
    .addr .loword(ScriptedObj_Data+32)
    .addr .loword(ScriptedObj_Data+44)
    .addr .loword(ScriptedObj_Data+38)
    .addr .loword(ScriptedObj_Data+48)
    .addr .loword(ScriptedObj_Data+54)
    .addr .loword(ScriptedObj_Data+54)
    .addr .loword(ScriptedObj_Data+52)
    .addr .loword(ScriptedObj_Data+56)
    .addr .loword(ScriptedObj_Data+56)
    .addr .loword(ScriptedObj_Data+52)
    .addr .loword(ScriptedObj_Data+52)
    .addr .loword(ScriptedObj_Data+52)
    .addr .loword(ScriptedObj_Data+71)
    .addr .loword(ScriptedObj_Data+69)
    .addr .loword(ScriptedObj_Data+67)
    .addr .loword(ScriptedObj_Data+67)
    .incbin "assets/setup/boss_pool.bin", $28, $40
    .addr .loword(ScriptedObj_Data+440)
    .addr .loword(ScriptedObj_Data+434)
    .addr .loword(ScriptedObj_Data+438)
    .addr .loword(ScriptedObj_Data+436)
    .addr .loword(ScriptedObj_Data+456)
    .addr .loword(ScriptedObj_Data+450)
    .addr .loword(ScriptedObj_Data+454)
    .addr .loword(ScriptedObj_Data+452)
    .addr .loword(ScriptedObj_Data+464)
    .addr .loword(ScriptedObj_Data+458)
    .addr .loword(ScriptedObj_Data+462)
    .addr .loword(ScriptedObj_Data+460)
    .addr .loword(ScriptedObj_Data+472)
    .addr .loword(ScriptedObj_Data+466)
    .addr .loword(ScriptedObj_Data+470)
    .addr .loword(ScriptedObj_Data+468)
    .addr .loword(ScriptedObj_Data+474)
    .addr .loword(ScriptedObj_Data+474)
    .addr .loword(ScriptedObj_Data+474)
    .addr .loword(ScriptedObj_Data+474)
    .addr .loword(ScriptedObj_Data+484)
    .addr .loword(ScriptedObj_Data+478)
    .addr .loword(ScriptedObj_Data+482)
    .addr .loword(ScriptedObj_Data+480)
    .addr .loword(ScriptedObj_Data+492)
    .addr .loword(ScriptedObj_Data+486)
    .addr .loword(ScriptedObj_Data+490)
    .addr .loword(ScriptedObj_Data+488)
    .addr .loword(ScriptedObj_Data+494)
    .addr .loword(ScriptedObj_Data+494)
    .addr .loword(ScriptedObj_Data+494)
    .addr .loword(ScriptedObj_Data+494)
    .incbin "assets/setup/boss_pool.bin", $A8, $8E
    .addr .loword(ScriptedObj_Data_b+46)
    .addr .loword(ScriptedObj_Data_b+40)
    .addr .loword(ScriptedObj_Data_b+44)
    .addr .loword(ScriptedObj_Data_b+42)
    .addr .loword(ScriptedObj_Data_b+62)
    .addr .loword(ScriptedObj_Data_b+56)
    .addr .loword(ScriptedObj_Data_b+60)
    .addr .loword(ScriptedObj_Data_b+58)
    .addr .loword(ScriptedObj_Data_b+86)
    .addr .loword(ScriptedObj_Data_b+80)
    .addr .loword(ScriptedObj_Data_b+84)
    .addr .loword(ScriptedObj_Data_b+82)
    .addr .loword(ScriptedObj_Data_b+96)
    .addr .loword(ScriptedObj_Data_b+96)
    .addr .loword(ScriptedObj_Data_b+96)
    .addr .loword(ScriptedObj_Data_b+96)
    .addr .loword(ScriptedObj_Data_b+110)
    .addr .loword(ScriptedObj_Data_b+104)
    .addr .loword(ScriptedObj_Data_b+108)
    .addr .loword(ScriptedObj_Data_b+106)
    .addr .loword(ScriptedObj_Data_b+120)
    .addr .loword(ScriptedObj_Data_b+120)
    .addr .loword(ScriptedObj_Data_b+120)
    .addr .loword(ScriptedObj_Data_b+120)
    .addr .loword(ScriptedObj_Data_b+569)
    .addr .loword(ScriptedObj_Data_b+563)
    .addr .loword(ScriptedObj_Data_b+567)
    .addr .loword(ScriptedObj_Data_b+565)
    .addr .loword(ScriptedObj_Data_b+553)
    .addr .loword(ScriptedObj_Data_b+547)
    .addr .loword(ScriptedObj_Data_b+551)
    .addr .loword(ScriptedObj_Data_b+549)
    .addr .loword(ScriptedObj_Data_b+561)
    .addr .loword(ScriptedObj_Data_b+555)
    .addr .loword(ScriptedObj_Data_b+559)
    .addr .loword(ScriptedObj_Data_b+557)
    .addr .loword(ScriptedObj_Data_b+573)
    .addr .loword(ScriptedObj_Data_b+571)
    .addr .loword(ScriptedObj_Data_b+626)
    .addr .loword(ScriptedObj_Data_b+626)
    .addr .loword(ScriptedObj_Data_b+626)
    .addr .loword(ScriptedObj_Data_b+628)
    .addr .loword(ScriptedObj_Data_b+604)
    .addr .loword(ScriptedObj_Data_b+598)
    .addr .loword(ScriptedObj_Data_b+602)
    .addr .loword(ScriptedObj_Data_b+600)
    .addr .loword(ScriptedObj_Data_b+592)
    .addr .loword(ScriptedObj_Data_b+586)
    .addr .loword(ScriptedObj_Data_b+590)
    .addr .loword(ScriptedObj_Data_b+588)
    .addr .loword(ScriptedObj_Data_b+604)
    .addr .loword(ScriptedObj_Data_b+598)
    .addr .loword(ScriptedObj_Data_b+602)
    .addr .loword(ScriptedObj_Data_b+600)
    .addr .loword(ScriptedObj_Data_b+612)
    .addr .loword(ScriptedObj_Data_b+606)
    .addr .loword(ScriptedObj_Data_b+610)
    .addr .loword(ScriptedObj_Data_b+608)
    .addr .loword(ScriptedObj_Data_b+584)
    .addr .loword(ScriptedObj_Data_b+578)
    .addr .loword(ScriptedObj_Data_b+582)
    .addr .loword(ScriptedObj_Data_b+580)
    .addr .loword(ScriptedObj_Data_b+592)
    .addr .loword(ScriptedObj_Data_b+586)
    .addr .loword(ScriptedObj_Data_b+590)
    .addr .loword(ScriptedObj_Data_b+588)
    .addr .loword(ScriptedObj_Data_b+584)
    .addr .loword(ScriptedObj_Data_b+578)
    .addr .loword(ScriptedObj_Data_b+582)
    .addr .loword(ScriptedObj_Data_b+580)
    .addr .loword(ScriptedObj_Data_b+592)
    .addr .loword(ScriptedObj_Data_b+586)
    .addr .loword(ScriptedObj_Data_b+590)
    .addr .loword(ScriptedObj_Data_b+588)
    .incbin "assets/setup/boss_pool.bin", $1CA, $8
    .addr .loword(ScriptedObj_Data_b+592)
    .addr .loword(ScriptedObj_Data_b+586)
    .addr .loword(ScriptedObj_Data_b+590)
    .addr .loword(ScriptedObj_Data_b+588)
    .addr .loword(ScriptedObj_Data_b+592)
    .addr .loword(ScriptedObj_Data_b+586)
    .addr .loword(ScriptedObj_Data_b+590)
    .addr .loword(ScriptedObj_Data_b+588)
    .addr .loword(ScriptedObj_Data_b+623)
    .addr .loword(ScriptedObj_Data_b+614)
    .addr .loword(ScriptedObj_Data_b+620)
    .addr .loword(ScriptedObj_Data_b+617)
    .incbin "assets/setup/boss_pool.bin", $1EA, $64
    .addr .loword(ScriptedObj_Data_b+1725)
    .addr .loword(ScriptedObj_Data_b+1721)
    .addr .loword(ScriptedObj_Data_b+1727)
    .addr .loword(ScriptedObj_Data_b+1723)
    .addr .loword(ScriptedObj_Data_b+1727)
    .addr .loword(ScriptedObj_Data_b+1721)
    .addr .loword(ScriptedObj_Data_b+1725)
    .addr .loword(ScriptedObj_Data_b+1723)
    .addr .loword(ScriptedObj_Data_b+1739)
    .addr .loword(ScriptedObj_Data_b+1745)
    .addr .loword(ScriptedObj_Data_b+1757)
    .addr .loword(ScriptedObj_Data_b+1762)
    .addr .loword(ScriptedObj_Data_b+1733)
    .addr .loword(ScriptedObj_Data_b+1729)
    .addr .loword(ScriptedObj_Data_b+1733)
    .addr .loword(ScriptedObj_Data_b+1739)
    .addr .loword(ScriptedObj_Data_b+1745)
    .addr .loword(ScriptedObj_Data_b+1773)
    .addr .loword(ScriptedObj_Data_b+1778)
    .addr .loword(ScriptedObj_Data_b+1731)
    .addr .loword(ScriptedObj_Data_b+1736)
    .addr .loword(ScriptedObj_Data_b+1770)
    .addr .loword(ScriptedObj_Data_b+2349)
    .addr .loword(ScriptedObj_Data_b+2347)
    .addr .loword(ScriptedObj_Data_b+2351)
    .addr .loword(ScriptedObj_Data_b+2345)
    .addr .loword(ScriptedObj_Data_b+2332)
    .addr .loword(ScriptedObj_Data_b+2326)
    .addr .loword(ScriptedObj_Data_b+2330)
    .addr .loword(ScriptedObj_Data_b+2328)
    .addr .loword(ScriptedObj_Data_b+2340)
    .addr .loword(ScriptedObj_Data_b+2334)
    .addr .loword(ScriptedObj_Data_b+2338)
    .addr .loword(ScriptedObj_Data_b+2336)
    .addr .loword(ScriptedObj_Data_b+2342)
    .addr .loword(ScriptedObj_Data_b+2342)
    .addr .loword(ScriptedObj_Data_b+2342)
    .addr .loword(ScriptedObj_Data_b+2342)
    .addr .loword(ScriptedObj_Data_b+2366)
    .addr .loword(ScriptedObj_Data_b+2357)
    .addr .loword(ScriptedObj_Data_b+2363)
    .addr .loword(ScriptedObj_Data_b+2360)
    .addr .loword(ScriptedObj_Data_b+2313)
    .addr .loword(ScriptedObj_Data_b+2315)
    .addr .loword(ScriptedObj_Data_b+2317)
    .incbin "assets/setup/boss_pool.bin", $2A8, $1
    .addr .loword(ScriptedObj_Data_b+2941)
    .addr .loword(ScriptedObj_Data_b+2943)
    .addr .loword(ScriptedObj_Data_b+2937)
    .addr .loword(ScriptedObj_Data_b+2939)
    .addr .loword(ScriptedObj_Data_b+2945)
    .addr .loword(ScriptedObj_Data_b+2947)
    .addr .loword(ScriptedObj_Data_b+2964)
    .addr .loword(ScriptedObj_Data_b+2955)
    .addr .loword(ScriptedObj_Data_b+2952)
    .addr .loword(ScriptedObj_Data_b+2949)
    .addr .loword(ScriptedObj_Data_b+2958)
    .addr .loword(ScriptedObj_Data_b+2960)
    .addr .loword(ScriptedObj_Data_b+2962)
    .incbin "assets/setup/boss_pool.bin", $2C3, $51
    .addr .loword(ScriptedObj_Data_b+3313)
    .addr .loword(ScriptedObj_Data_b+3309)
    .addr .loword(ScriptedObj_Data_b+3315)
    .addr .loword(ScriptedObj_Data_b+3311)
    .addr .loword(ScriptedObj_Data_b+3315)
    .addr .loword(ScriptedObj_Data_b+3311)
    .addr .loword(ScriptedObj_Data_b+3313)
    .addr .loword(ScriptedObj_Data_b+3309)
    .addr .loword(ScriptedObj_Data_b+3319)
    .addr .loword(ScriptedObj_Data_b+3321)
    .addr .loword(ScriptedObj_Data_b+3323)
    .addr .loword(ScriptedObj_Data_b+3325)
    .addr .loword(ScriptedObj_Data_b+3327)
    .addr .loword(ScriptedObj_Data_b+3329)
    .addr .loword(ScriptedObj_Data_b+3359)
    .addr .loword(ScriptedObj_Data_b+3335)
    .addr .loword(ScriptedObj_Data_b+3343)
    .addr .loword(ScriptedObj_Data_b+3353)
    .addr .loword(ScriptedObj_Data_b+3333)
    .addr .loword(ScriptedObj_Data_b+3341)
    .addr .loword(ScriptedObj_Data_b+3350)
    .addr .loword(ScriptedObj_Data_b+3331)
    .addr .loword(ScriptedObj_Data_b+3339)
    .addr .loword(ScriptedObj_Data_b+3347)
    .addr .loword(ScriptedObj_Data_b+3337)
    .addr .loword(ScriptedObj_Data_b+3345)
    .addr .loword(ScriptedObj_Data_b+3356)
    .incbin "assets/setup/boss_pool.bin", $34A, $C
    .addr .loword(ScriptedObj_Data_b+3780)
    .addr .loword(ScriptedObj_Data_b+3780)
    .addr .loword(ScriptedObj_Data_b+3780)
    .addr .loword(ScriptedObj_Data_b+3778)
    .addr .loword(ScriptedObj_Data_b+3778)
    .addr .loword(ScriptedObj_Data_b+3778)
    .addr .loword(ScriptedObj_Data_b+3778)
    .addr .loword(ScriptedObj_Data_b+3780)
    .addr .loword(ScriptedObj_Data_b+3782)
    .addr .loword(ScriptedObj_Data_b+3786)
    .addr .loword(ScriptedObj_Data_b+3790)
    .addr .loword(ScriptedObj_Data_b+3794)
    .addr .loword(ScriptedObj_Data_b+3798)
    .addr .loword(ScriptedObj_Data_b+3802)
    .addr .loword(ScriptedObj_Data_b+3806)
    .addr .loword(ScriptedObj_Data_b+3810)
    .addr .loword(ScriptedObj_Data_b+3814)
    .addr .loword(ScriptedObj_Data_b+3818)
    .addr .loword(ScriptedObj_Data_b+3822)
    .addr .loword(ScriptedObj_Data_b+3826)
    .addr .loword(ScriptedObj_Data_b+3834)
    .addr .loword(ScriptedObj_Data_b+3840)
    .addr .loword(ScriptedObj_Data_b+3852)
    .addr .loword(ScriptedObj_Data_b+3860)
    .addr .loword(ScriptedObj_Data_b+3836)
    .addr .loword(ScriptedObj_Data_b+3838)
    .addr .loword(ScriptedObj_Data_b+3842)
    .addr .loword(ScriptedObj_Data_b+3844)
    .addr .loword(ScriptedObj_Data_b+3846)
    .addr .loword(ScriptedObj_Data_b+3848)
    .addr .loword(ScriptedObj_Data_b+3850)
    .addr .loword(ScriptedObj_Data_b+3868)
    .addr .loword(ScriptedObj_Data_b+3876)
    .incbin "assets/setup/boss_pool.bin", $398, $48
    .addr .loword(ScriptedObj_Data_b+4479)
    .addr .loword(ScriptedObj_Data_b+4473)
    .addr .loword(ScriptedObj_Data_b+4476)
    .addr .loword(ScriptedObj_Data_b+4482)
    .addr .loword(ScriptedObj_Data_b+4495)
    .addr .loword(ScriptedObj_Data_b+4507)
    .addr .loword(ScriptedObj_Data_b+4493)
    .addr .loword(ScriptedObj_Data_b+4497)
    .addr .loword(ScriptedObj_Data_b+4499)
    .addr .loword(ScriptedObj_Data_b+4516)
    .addr .loword(ScriptedObj_Data_b+4499)
    .addr .loword(ScriptedObj_Data_b+4501)
    .addr .loword(ScriptedObj_Data_b+4520)
    .addr .loword(ScriptedObj_Data_b+4503)
    .addr .loword(ScriptedObj_Data_b+4518)
    .addr .loword(ScriptedObj_Data_b+4505)
    .incbin "assets/setup/boss_pool.bin", $400, $61
    .addr .loword(ScriptedObj_Data_b+5121)
    .addr .loword(ScriptedObj_Data_b+5117)
    .addr .loword(ScriptedObj_Data_b+5119)
    .addr .loword(ScriptedObj_Data_b+5117)
    .addr .loword(ScriptedObj_Data_b+5129)
    .addr .loword(ScriptedObj_Data_b+5123)
    .addr .loword(ScriptedObj_Data_b+5127)
    .addr .loword(ScriptedObj_Data_b+5125)
    .addr .loword(ScriptedObj_Data_b+5139)
    .addr .loword(ScriptedObj_Data_b+5143)
    .addr .loword(ScriptedObj_Data_b+5145)
    .addr .loword(ScriptedObj_Data_b+5149)
    .incbin "assets/setup/boss_pool.bin", $479, $E
    .addr .loword(ScriptedObj_Data_b+5153)
    .addr .loword(ScriptedObj_Data_b+5155)
    .addr .loword(ScriptedObj_Data_b+5157)
    .addr .loword(ScriptedObj_Data_b+5159)
    .addr .loword(ScriptedObj_Data_b+5161)
    .addr .loword(ScriptedObj_Data_b+5163)
    .addr .loword(ScriptedObj_Data_b+5165)
    .addr .loword(ScriptedObj_Data_b+5167)
    .addr .loword(ScriptedObj_Data_b+5169)
    .addr .loword(ScriptedObj_Data_b+5171)
    .addr .loword(ScriptedObj_Data_b+5173)
    .addr .loword(ScriptedObj_Data_b+5175)
    .addr .loword(ScriptedObj_Data_b+5177)
    .addr .loword(ScriptedObj_Data_b+5179)
    .addr .loword(ScriptedObj_Data_b+5181)
    .addr .loword(ScriptedObj_Data_b+5183)
    .addr .loword(ScriptedObj_Data_b+5185)
    .incbin "assets/setup/boss_pool.bin", $4A9, $50
    .addr .loword(ScriptedObj_Data_b+5930)
    .addr .loword(ScriptedObj_Data_b+5933)
    .addr .loword(ScriptedObj_Data_b+5936)
    .addr .loword(ScriptedObj_Data_b+5943)
    .addr .loword(ScriptedObj_Data_b+5930)
    .addr .loword(ScriptedObj_Data_b+5950)
    .addr .loword(ScriptedObj_Data_b+5954)
    .addr .loword(ScriptedObj_Data_b+5933)
    .addr .loword(ScriptedObj_Data_b+5952)
    .addr .loword(ScriptedObj_Data_b+5957)
    .addr .loword(ScriptedObj_Data_b+5936)
    .addr .loword(ScriptedObj_Data_b+5924)
    .addr .loword(ScriptedObj_Data_b+5943)
    .addr .loword(ScriptedObj_Data_b+5924)
    .addr .loword(ScriptedObj_Data_b+5950)
    .addr .loword(ScriptedObj_Data_b+5954)
    .addr .loword(ScriptedObj_Data_b+5952)
    .addr .loword(ScriptedObj_Data_b+5957)
    .addr .loword(ScriptedObj_Data_b+5924)
    .addr .loword(ScriptedObj_Data_b+5927)
    .addr .loword(ScriptedObj_Data_b+5924)
    .addr .loword(ScriptedObj_Data_b+5927)
    .incbin "assets/setup/boss_pool.bin", $525, $42
    .addr .loword(ScriptedObj_Data_b+6364)
    .addr .loword(ScriptedObj_Data_b+6366)
    .addr .loword(ScriptedObj_Data_b+6368)
    .addr .loword(ScriptedObj_Data_b+6370)
    .addr .loword(ScriptedObj_Data_b+6372)
    .addr .loword(ScriptedObj_Data_b+6374)
    .addr .loword(ScriptedObj_Data_b+6376)
    .addr .loword(ScriptedObj_Data_b+6378)
    .addr .loword(ScriptedObj_Data_b+6380)
    .addr .loword(ScriptedObj_Data_b+6382)
    .addr .loword(ScriptedObj_Data_b+6384)
    .addr .loword(ScriptedObj_Data_b+6386)
    .addr .loword(ScriptedObj_Data_b+6388)
    .addr .loword(ScriptedObj_Data_b+6390)
    .addr .loword(ScriptedObj_Data_b+6392)
    .addr .loword(ScriptedObj_Data_b+6394)
    .addr .loword(ScriptedObj_Data_b+6397)
    .addr .loword(ScriptedObj_Data_b+6400)
    .addr .loword(ScriptedObj_Data_b+6403)
    .addr .loword(ScriptedObj_Data_b+6406)
    .addr .loword(ScriptedObj_Data_b+6409)
    .addr .loword(ScriptedObj_Data_b+6412)
    .addr .loword(ScriptedObj_Data_b+6415)
    .incbin "assets/setup/boss_pool.bin", $595, $20
    .addr .loword(Dragon_Record+32)
    .addr .loword(Dragon_Record+32)
    .addr .loword(Dragon_Record+34)
    .addr .loword(Dragon_Record+34)
    .addr .loword(Dragon_Record+34)
    .addr .loword(Dragon_Record+34)
    .addr .loword(Dragon_Record+32)
    .addr .loword(Dragon_Record+32)
    .addr .loword(Dragon_Record+46)
    .addr .loword(Dragon_Record+55)
    .addr .loword(Dragon_Record+64)
    .addr .loword(Dragon_Record+49)
    .addr .loword(Dragon_Record+58)
    .addr .loword(Dragon_Record+66)
    .addr .loword(Dragon_Record+52)
    .addr .loword(Dragon_Record+61)
    .addr .loword(Dragon_Record+68)
    .addr .loword(Dragon_Record+70)
    .addr .loword(Dragon_Record+72)
    .incbin "assets/setup/boss_pool.bin", $5DB, $225

data_DCE800:
    .incbin "assets/lz/lz_DCE800.lz"
    .incbin "rom/DCF02F.bin"

data_DCF240:
    .incbin "assets/lz/lz_DCF240.lz"
    .incbin "rom/DCF7FA.bin", $0, $6

data_DCF800:
    .incbin "rom/DCF7FA.bin", $6, $1

data_DCF801:
    .incbin "rom/DCF7FA.bin", $7, $1

data_DCF802:
    .incbin "rom/DCF7FA.bin", $8, $1

data_DCF803:
    .incbin "rom/DCF7FA.bin", $9, $1

data_DCF804:
    .incbin "rom/DCF7FA.bin", $A, $2

data_DCF806:
    .incbin "rom/DCF7FA.bin", $C, $1

data_DCF807:
    .incbin "rom/DCF7FA.bin", $D, $1

data_DCF808:
    .incbin "rom/DCF7FA.bin", $E, $2

data_DCF80A:
    .incbin "rom/DCF7FA.bin", $10, $1

data_DCF80B:
    .incbin "rom/DCF7FA.bin", $11, $1

data_DCF80C:
    .incbin "rom/DCF7FA.bin", $12, $2

data_DCF80E:
    .incbin "rom/DCF7FA.bin", $14, $10

data_DCF81E:
    .incbin "rom/DCF7FA.bin", $24, $1A

data_DCF838:
    .incbin "rom/DCF7FA.bin", $3E, $5

data_DCF83D:
    .incbin "rom/DCF7FA.bin", $43, $5

data_DCF842:
    .incbin "rom/DCF7FA.bin", $48, $4D

data_DCF88F:
    .incbin "rom/DCF7FA.bin", $95, $A

data_DCF899:
    .incbin "rom/DCF7FA.bin", $9F, $A

data_DCF8A3:
    .incbin "rom/DCF7FA.bin", $A9, $34

data_DCF8D7:
    .incbin "rom/DCF7FA.bin", $DD, $30
    .res 32, $FF
