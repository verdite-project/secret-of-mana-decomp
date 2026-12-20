; data/ai_scripts.s
; D0:4ED0-D0:C800
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Ai_ReactionScripts, Ai_Scripts, SetupGfx_Sets, SetupGfx_PaletteAddrs, ScriptedObj_Records
.export SetupGfx_Entries, Stats_SpecialAttacks, Pieces_Caster, Pieces_Spirit1, Pieces_Spirit2
.export Pieces_Spirit3, Pieces_Spirit4, Pieces_Spirit5, Pieces_Spirit6, Pieces_Spirit7

    .incbin "rom/D04ED0.bin"

Ai_ReactionScripts:
    .incbin "assets/vm/ai_reactions.bin"

Ai_Scripts:
    .incbin "assets/vm/ai_scripts.bin"

SetupGfx_Sets:
    .incbin "assets/setup/gfx_sets.bin", $0, $4C
    .addr .loword(SetupGfx_Block00)
    .addr .loword(SetupGfx_Block01)
    .addr .loword(SetupGfx_Block02)
    .addr .loword(SetupGfx_Block03)
    .addr .loword(SetupGfx_Block04)
    .addr .loword(SetupGfx_Block05)
    .addr .loword(SetupGfx_Block06)
    .addr .loword(SetupGfx_Block07)
    .addr .loword(SetupGfx_Block08)
    .addr .loword(SetupGfx_Block09)
    .addr .loword(SetupGfx_Block10)
    .addr .loword(SetupGfx_Block11)

SetupGfx_PaletteAddrs:
    .addr .loword(Setup_PaletteRowData)
    .addr .loword(Setup_PaletteRowData+32)
    .addr .loword(Setup_PaletteRowData)
    .addr .loword(Setup_PaletteRowData)
    .addr .loword(Setup_PaletteRowData)
    .addr .loword(Setup_PaletteRowData)
    .addr .loword(Setup_PaletteRowData)
    .addr .loword(Setup_PaletteRowData)
    .addr .loword(Setup_PaletteRowData)
    .addr .loword(Setup_PaletteRowData)
    .addr .loword(Setup_PaletteRowData)
    .addr .loword(Setup_PaletteRowData)
    .addr .loword(Setup_PaletteRowData+64)
    .addr .loword(Setup_PaletteRowData+96)
    .addr .loword(Setup_PaletteRowData+128)
    .addr .loword(Setup_PaletteRowData)
    .addr .loword(Setup_PaletteRowData+160)
    .addr .loword(Setup_PaletteRowData+192)
    .addr .loword(Setup_PaletteRowData+224)
    .addr .loword(Setup_PaletteRowData+256)
    .addr .loword(Setup_PaletteRowData+288)
    .addr .loword(Setup_PaletteRowData+288)
    .addr .loword(Setup_PaletteRowData+320)
    .addr .loword(Setup_PaletteRowData+352)
    .addr .loword(Setup_PaletteRowData+384)
    .addr .loword(Setup_PaletteRowData+384)
    .addr .loword(Setup_PaletteRowData+416)
    .addr .loword(Setup_PaletteRowData+448)
    .addr .loword(Setup_PaletteRowData+480)
    .addr .loword(Setup_PaletteRowData+512)
    .addr .loword(Setup_PaletteRowData+544)
    .addr .loword(Setup_PaletteRowData+576)
    .addr .loword(Setup_PaletteRowData+608)
    .addr .loword(Setup_PaletteRowData+640)
    .addr .loword(Setup_PaletteRowData+672)
    .addr .loword(Setup_PaletteRowData+704)
    .addr .loword(Setup_PaletteRowData+736)
    .addr .loword(Setup_PaletteRowData+768)
    .addr .loword(Setup_PaletteRowData+800)
    .addr .loword(Setup_PaletteRowData+800)
    .addr .loword(Setup_PaletteRowData+800)
    .addr .loword(Setup_PaletteRowData+800)
    .addr .loword(Setup_PaletteRowData+800)
    .addr .loword(Setup_PaletteRowData+832)
    .addr .loword(Setup_PaletteRowData+832)
    .addr .loword(Setup_PaletteRowData+832)
    .addr .loword(Setup_PaletteRowData+864)
    .addr .loword(Setup_PaletteRowData+896)
    .addr .loword(Setup_PaletteRowData+928)
    .addr .loword(Setup_PaletteRowData+960)
    .addr .loword(Setup_PaletteRowData+992)
    .addr .loword(Setup_PaletteRowData+1024)
    .addr .loword(Setup_PaletteRowData+1056)
    .addr .loword(Setup_PaletteRowData+1088)
    .addr .loword(Setup_PaletteRowData+1120)
    .addr .loword(Setup_PaletteRowData+1184)
    .addr .loword(Setup_PaletteRowData+1216)
    .addr .loword(Setup_PaletteRowData+1248)
    .addr .loword(Setup_PaletteRowData+1280)
    .addr .loword(Setup_PaletteRowData+1312)
    .addr .loword(Setup_PaletteRowData+1344)
    .addr .loword(Setup_PaletteRowData+1376)
    .addr .loword(Setup_PaletteRowData+1408)
    .addr .loword(Setup_PaletteRowData+1440)
    .addr .loword(Setup_PaletteRowData+1472)
    .addr .loword(Setup_PaletteRowData+1504)
    .addr .loword(Setup_PaletteRowData+1536)
    .addr .loword(Setup_PaletteRowData+1568)
    .addr .loword(Setup_PaletteRowData+1600)
    .addr .loword(Setup_PaletteRowData+1632)
    .addr .loword(Setup_PaletteRowData+1664)
    .addr .loword(Setup_PaletteRowData)
    .addr .loword(Setup_PaletteRowData+2912)
    .addr .loword(Setup_PaletteRowData+2944)
    .addr .loword(Setup_PaletteRowData+2976)
    .addr .loword(Setup_PaletteRowData+3008)
    .addr .loword(Setup_PaletteRowData+3040)
    .addr .loword(Setup_PaletteRowData+3072)
    .addr .loword(Setup_PaletteRowData+3104)
    .addr .loword(Setup_PaletteRowData+3136)
    .addr .loword(Setup_PaletteRowData+3168)
    .addr .loword(Setup_PaletteRowData+3200)
    .addr .loword(Setup_PaletteRowData+3232)
    .addr .loword(Setup_PaletteRowData+3264)
    .addr .loword(Setup_PaletteRowData+3296)
    .addr .loword(Setup_PaletteRowData+3328)
    .addr .loword(Setup_PaletteRowData+1696)
    .addr .loword(Setup_PaletteRowData+1728)
    .addr .loword(Setup_PaletteRowData+1760)
    .addr .loword(Setup_PaletteRowData+1792)
    .addr .loword(Setup_PaletteRowData+1824)
    .addr .loword(Setup_PaletteRowData+1856)
    .addr .loword(Setup_PaletteRowData+1888)
    .addr .loword(Setup_PaletteRowData+1920)
    .addr .loword(Setup_PaletteRowData+1952)
    .addr .loword(Setup_PaletteRowData+1984)
    .addr .loword(Setup_PaletteRowData+1984)
    .addr .loword(Setup_PaletteRowData+2016)
    .addr .loword(Setup_PaletteRowData+2016)
    .addr .loword(Setup_PaletteRowData+2048)
    .addr .loword(Setup_PaletteRowData+2080)
    .addr .loword(Setup_PaletteRowData+2112)
    .addr .loword(Setup_PaletteRowData+2144)
    .addr .loword(Setup_PaletteRowData+2208)
    .addr .loword(Setup_PaletteRowData+2240)
    .addr .loword(Setup_PaletteRowData+2272)
    .addr .loword(Setup_PaletteRowData+2304)
    .addr .loword(Setup_PaletteRowData+2336)
    .addr .loword(Setup_PaletteRowData+2368)
    .addr .loword(Setup_PaletteRowData+2400)
    .addr .loword(Setup_PaletteRowData+2432)
    .addr .loword(Setup_PaletteRowData+2464)
    .addr .loword(Setup_PaletteRowData+2496)
    .addr .loword(Setup_PaletteRowData+2528)
    .addr .loword(Setup_PaletteRowData+2560)
    .addr .loword(Setup_PaletteRowData+2592)
    .addr .loword(Setup_PaletteRowData+2624)
    .addr .loword(Setup_PaletteRowData+2656)
    .addr .loword(Setup_PaletteRowData+2688)
    .addr .loword(Setup_PaletteRowData+2720)
    .addr .loword(Setup_PaletteRowData+2752)
    .addr .loword(Setup_PaletteRowData+2784)
    .addr .loword(Setup_PaletteRowData+2816)
    .addr .loword(Setup_PaletteRowData+2848)
    .addr .loword(Setup_PaletteRowData+2880)
    .addr .loword(Setup_PaletteRowData+1152)
    .addr .loword(Setup_PaletteRowData+3360)
    .addr .loword(Setup_PaletteRowData+3392)
    .addr .loword(Setup_PaletteRowData+3424)
    .addr .loword(Setup_PaletteRowData+3456)
    .addr .loword(Setup_PaletteRowData+3488)
    .addr .loword(Setup_PaletteRowData+3520)
    .addr .loword(Setup_PaletteRowData+3552)
    .addr .loword(Setup_PaletteRowData+3584)
    .addr .loword(Setup_PaletteRowData+2176)
    .addr .loword(Setup_PaletteRowData+3616)

ScriptedObj_Records:
    .addr .loword(Mantis_Record)
    .addr .loword(Minotaur_Record)
    .addr .loword(Kilroy_Record)
    .addr .loword(Gigas_Record)
    .addr .loword(Vampire_Record)
    .addr .loword(BitingLizard_Record)
    .addr .loword(KettleKin_Record)
    .addr .loword(MechRider_Record)
    .addr .loword(DarkLich_Record)
    .addr .loword(Hexas_Record)
    .addr .loword(GreatViper_Record)
    .addr .loword(Dragon_Record)
    .addr .loword(SpikeyTiger_Record)
    .addr .loword(SpringBeak_Record)
    .addr .loword(Aegagropilon_Record)

SetupGfx_Entries:
    .incbin "assets/setup/gfx_entries.bin", $0, $2
    .addr .loword(SetupGfx_Entry00)
    .incbin "assets/setup/gfx_entries.bin", $4, $6
    .addr .loword(SetupGfx_Entry01)
    .incbin "assets/setup/gfx_entries.bin", $C, $6
    .addr .loword(SetupGfx_Entry02)
    .incbin "assets/setup/gfx_entries.bin", $14, $6
    .addr .loword(SetupGfx_Entry03)
    .incbin "assets/setup/gfx_entries.bin", $1C, $6
    .addr .loword(SetupGfx_Entry04)
    .incbin "assets/setup/gfx_entries.bin", $24, $6
    .addr .loword(SetupGfx_Entry05)
    .incbin "assets/setup/gfx_entries.bin", $2C, $6
    .addr .loword(SetupGfx_Entry06)
    .incbin "assets/setup/gfx_entries.bin", $34, $6
    .addr .loword(SetupGfx_Entry07)
    .incbin "assets/setup/gfx_entries.bin", $3C, $6
    .addr .loword(SetupGfx_Entry08)
    .incbin "assets/setup/gfx_entries.bin", $44, $6
    .addr .loword(SetupGfx_Entry09)
    .incbin "assets/setup/gfx_entries.bin", $4C, $6
    .addr .loword(SetupGfx_Entry10)
    .incbin "assets/setup/gfx_entries.bin", $54, $6
    .addr .loword(SetupGfx_Entry11)
    .incbin "assets/setup/gfx_entries.bin", $5C, $6
    .addr .loword(SetupGfx_Entry12)
    .incbin "assets/setup/gfx_entries.bin", $64, $6
    .addr .loword(SetupGfx_Entry13)
    .incbin "assets/setup/gfx_entries.bin", $6C, $6
    .addr .loword(SetupGfx_Entry14)
    .incbin "assets/setup/gfx_entries.bin", $74, $6
    .addr .loword(SetupGfx_Entry15)
    .incbin "assets/setup/gfx_entries.bin", $7C, $6
    .addr .loword(SetupGfx_Entry16)
    .incbin "assets/setup/gfx_entries.bin", $84, $6
    .addr .loword(SetupGfx_Entry17)
    .incbin "assets/setup/gfx_entries.bin", $8C, $6
    .addr .loword(SetupGfx_Entry11)
    .incbin "assets/setup/gfx_entries.bin", $94, $6
    .addr .loword(SetupGfx_Entry19)
    .incbin "assets/setup/gfx_entries.bin", $9C, $6
    .addr .loword(SetupGfx_Entry20)
    .incbin "assets/setup/gfx_entries.bin", $A4, $6
    .addr .loword(SetupGfx_Entry21)
    .incbin "assets/setup/gfx_entries.bin", $AC, $6
    .addr .loword(SetupGfx_Entry22)
    .incbin "assets/setup/gfx_entries.bin", $B4, $6
    .addr .loword(SetupGfx_Entry23)
    .incbin "assets/setup/gfx_entries.bin", $BC, $6
    .addr .loword(SetupGfx_Entry24)
    .incbin "assets/setup/gfx_entries.bin", $C4, $6
    .addr .loword(SetupGfx_Entry25)
    .incbin "assets/setup/gfx_entries.bin", $CC, $6
    .addr .loword(SetupGfx_Entry26)
    .incbin "assets/setup/gfx_entries.bin", $D4, $6
    .addr .loword(SetupGfx_Entry27)
    .incbin "assets/setup/gfx_entries.bin", $DC, $6
    .addr .loword(SetupGfx_Entry28)
    .incbin "assets/setup/gfx_entries.bin", $E4, $6
    .addr .loword(SetupGfx_Entry29)
    .incbin "assets/setup/gfx_entries.bin", $EC, $6
    .addr .loword(SetupGfx_Entry30)
    .incbin "assets/setup/gfx_entries.bin", $F4, $6
    .addr .loword(SetupGfx_Entry24)
    .incbin "assets/setup/gfx_entries.bin", $FC, $6
    .addr .loword(SetupGfx_Entry25)
    .incbin "assets/setup/gfx_entries.bin", $104, $6
    .addr .loword(SetupGfx_Entry17)
    .incbin "assets/setup/gfx_entries.bin", $10C, $6
    .addr .loword(SetupGfx_Entry34)
    .incbin "assets/setup/gfx_entries.bin", $114, $6
    .addr .loword(SetupGfx_Entry35)
    .incbin "assets/setup/gfx_entries.bin", $11C, $6
    .addr .loword(SetupGfx_Entry36)
    .incbin "assets/setup/gfx_entries.bin", $124, $6
    .addr .loword(SetupGfx_Entry37)
    .incbin "assets/setup/gfx_entries.bin", $12C, $6
    .addr .loword(SetupGfx_Entry23)
    .incbin "assets/setup/gfx_entries.bin", $134, $6
    .addr .loword(SetupGfx_Entry39)
    .incbin "assets/setup/gfx_entries.bin", $13C, $6
    .addr .loword(SetupGfx_Entry25)
    .incbin "assets/setup/gfx_entries.bin", $144, $6
    .addr .loword(SetupGfx_Entry17)
    .incbin "assets/setup/gfx_entries.bin", $14C, $6
    .addr .loword(SetupGfx_Entry34)
    .incbin "assets/setup/gfx_entries.bin", $154, $6
    .addr .loword(SetupGfx_Entry35)
    .incbin "assets/setup/gfx_entries.bin", $15C, $6
    .addr .loword(SetupGfx_Entry36)
    .incbin "assets/setup/gfx_entries.bin", $164, $B

Stats_SpecialAttacks:
    .byte $00, $00, $63
    .incbin "assets/tables/attacks.bin", $3, $322

Pieces_Caster:
    .addr .loword(Pieces_Spirit7+18)
    .addr .loword(Pieces_Spirit7+35)
    .addr .loword(Pieces_Spirit7+52)
    .addr .loword(Pieces_Spirit7+69)
    .addr .loword(Pieces_Spirit7+87)
    .addr .loword(Pieces_Spirit7+105)
    .addr .loword(Pieces_Spirit7+120)
    .addr .loword(Pieces_Spirit7+143)
    .addr .loword(Pieces_Spirit7+162)
    .addr .loword(Pieces_Spirit7+184)

Pieces_Spirit1:
    .addr .loword(Pieces_Spirit7+201)
    .addr .loword(Pieces_Spirit7+218)
    .addr .loword(Pieces_Spirit7+237)
    .addr .loword(Pieces_Spirit7+250)
    .addr .loword(Pieces_Spirit7+263)
    .addr .loword(Pieces_Spirit7+272)
    .addr .loword(Pieces_Spirit7+297)
    .addr .loword(Pieces_Spirit7+320)
    .addr .loword(Pieces_Spirit7+341)
    .addr .loword(Pieces_Spirit7+366)
    .addr .loword(Pieces_Spirit7+386)

Pieces_Spirit2:
    .addr .loword(Pieces_Spirit7+410)
    .addr .loword(Pieces_Spirit7+429)
    .addr .loword(Pieces_Spirit7+448)
    .addr .loword(Pieces_Spirit7+467)
    .addr .loword(Pieces_Spirit7+486)
    .addr .loword(Pieces_Spirit7+511)
    .addr .loword(Pieces_Spirit7+534)
    .addr .loword(Pieces_Spirit7+551)
    .addr .loword(Pieces_Spirit7+576)
    .addr .loword(Pieces_Spirit7+601)
    .addr .loword(Pieces_Spirit7+620)
    .addr .loword(Pieces_Spirit7+639)

Pieces_Spirit3:
    .addr .loword(Pieces_Spirit7+660)
    .addr .loword(Pieces_Spirit7+669)
    .addr .loword(Pieces_Spirit7+690)
    .addr .loword(Pieces_Spirit7+709)
    .addr .loword(Pieces_Spirit7+731)
    .addr .loword(Pieces_Spirit7+752)
    .addr .loword(Pieces_Spirit7+773)
    .addr .loword(Pieces_Spirit7+794)
    .addr .loword(Pieces_Spirit7+817)
    .addr .loword(Pieces_Spirit7+840)
    .addr .loword(Pieces_Spirit7+863)
    .addr .loword(Pieces_Spirit7+886)
    .addr .loword(Pieces_Spirit7+897)
    .addr .loword(Pieces_Spirit7+908)

Pieces_Spirit4:
    .addr .loword(Pieces_Spirit7+919)
    .addr .loword(Pieces_Spirit7+940)
    .addr .loword(Pieces_Spirit7+961)
    .addr .loword(Pieces_Spirit7+984)
    .addr .loword(Pieces_Spirit7+1001)
    .addr .loword(Pieces_Spirit7+1018)
    .addr .loword(Pieces_Spirit7+1039)
    .addr .loword(Pieces_Spirit7+1064)
    .addr .loword(Pieces_Spirit7+1085)

Pieces_Spirit5:
    .addr .loword(Pieces_Spirit7+1106)
    .addr .loword(Pieces_Spirit7+1113)
    .addr .loword(Pieces_Spirit7+1118)
    .addr .loword(Pieces_Spirit7+1127)
    .addr .loword(Pieces_Spirit7+1144)
    .addr .loword(Pieces_Spirit7+1159)
    .addr .loword(Pieces_Spirit7+1176)
    .addr .loword(Pieces_Spirit7+1197)
    .addr .loword(Pieces_Spirit7+1218)
    .addr .loword(Pieces_Spirit7+1239)

Pieces_Spirit6:
    .addr .loword(Pieces_Spirit7+1260)
    .addr .loword(Pieces_Spirit7+1273)
    .addr .loword(Pieces_Spirit7+1286)
    .addr .loword(Pieces_Spirit7+1309)
    .addr .loword(Pieces_Spirit7+1334)
    .addr .loword(Pieces_Spirit7+1359)
    .addr .loword(Pieces_Spirit7+1376)
    .addr .loword(Pieces_Spirit7+1393)
    .addr .loword(Pieces_Spirit7+1414)
    .addr .loword(Pieces_Spirit7+1439)
    .addr .loword(Pieces_Spirit7+1464)
    .addr .loword(Pieces_Spirit7+1489)
    .addr .loword(Pieces_Spirit7+1514)

Pieces_Spirit7:
    .addr .loword(Pieces_Spirit7+1539)
    .addr .loword(Pieces_Spirit7+1546)
    .addr .loword(Pieces_Spirit7+1562)
    .addr .loword(Pieces_Spirit7+1580)
    .addr .loword(Pieces_Spirit7+1596)
    .addr .loword(Pieces_Spirit7+1601)
    .addr .loword(Pieces_Spirit7+1610)
    .addr .loword(Pieces_Spirit7+1621)
    .addr .loword(Pieces_Spirit7+1638)
    .incbin "assets/anim/pieces_d0.bin", $B0, $66A
