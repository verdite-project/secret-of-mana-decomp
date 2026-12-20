; data/bank_d0_4ed0.s
; D0:4ED0-D0:C68F
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D0"

.export Ai_ReactionScripts, Ai_Scripts, SetupGfx_Sets, SetupGfx_PaletteAddrs, ScriptedObj_Records
.export SetupGfx_Entries, Stats_SpecialAttacks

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
    .addr .loword(ScriptedObj_Data)
    .addr .loword(Minotaur_Record)
    .addr .loword(Kilroy_Record)
    .addr .loword(Gigas_Record)
    .addr .loword(Vampire_Record)
    .addr .loword(BitingLizard_Record)
    .addr .loword(ScriptedObj_Data_b)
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
    .addr .loword(Pieces_Caster+176)
    .addr .loword(Pieces_Caster+193)
    .addr .loword(Pieces_Caster+210)
    .addr .loword(Pieces_Caster+227)
    .addr .loword(Pieces_Caster+245)
    .addr .loword(Pieces_Caster+263)
    .addr .loword(Pieces_Caster+278)
    .addr .loword(Pieces_Caster+301)
    .addr .loword(Pieces_Caster+320)
    .addr .loword(Pieces_Caster+342)

Pieces_Spirit1:
    .addr .loword(Pieces_Caster+359)
    .addr .loword(Pieces_Caster+376)
    .addr .loword(Pieces_Caster+395)
    .addr .loword(Pieces_Caster+408)
    .addr .loword(Pieces_Caster+421)
    .addr .loword(Pieces_Caster+430)
    .addr .loword(Pieces_Caster+455)
    .addr .loword(Pieces_Caster+478)
    .addr .loword(Pieces_Caster+499)
    .addr .loword(Pieces_Caster+524)
    .addr .loword(Pieces_Caster+544)

Pieces_Spirit2:
    .addr .loword(Pieces_Caster+568)
    .addr .loword(Pieces_Caster+587)
    .addr .loword(Pieces_Caster+606)
    .addr .loword(Pieces_Caster+625)
    .addr .loword(Pieces_Caster+644)
    .addr .loword(Pieces_Caster+669)
    .addr .loword(Pieces_Caster+692)
    .addr .loword(Pieces_Caster+709)
    .addr .loword(Pieces_Caster+734)
    .addr .loword(Pieces_Caster+759)
    .addr .loword(Pieces_Caster+778)
    .addr .loword(Pieces_Caster+797)

Pieces_Spirit3:
    .addr .loword(Pieces_Caster+818)
    .addr .loword(Pieces_Caster+827)
    .addr .loword(Pieces_Caster+848)
    .addr .loword(Pieces_Caster+867)
    .addr .loword(Pieces_Caster+889)
    .addr .loword(Pieces_Caster+910)
    .addr .loword(Pieces_Caster+931)
    .addr .loword(Pieces_Caster+952)
    .addr .loword(Pieces_Caster+975)
    .addr .loword(Pieces_Caster+998)
    .addr .loword(Pieces_Caster+1021)
    .addr .loword(Pieces_Caster+1044)
    .addr .loword(Pieces_Caster+1055)
    .addr .loword(Pieces_Caster+1066)

Pieces_Spirit4:
    .addr .loword(Pieces_Caster+1077)
    .addr .loword(Pieces_Caster+1098)
    .addr .loword(Pieces_Caster+1119)
    .addr .loword(Pieces_Caster+1142)
    .addr .loword(Pieces_Caster+1159)
    .addr .loword(Pieces_Caster+1176)
    .addr .loword(Pieces_Caster+1197)
    .addr .loword(Pieces_Caster+1222)
    .addr .loword(Pieces_Caster+1243)

Pieces_Spirit5:
    .addr .loword(Pieces_Caster+1264)
    .addr .loword(Pieces_Caster+1271)
    .addr .loword(Pieces_Caster+1276)
    .addr .loword(Pieces_Caster+1285)
    .addr .loword(Pieces_Caster+1302)
    .addr .loword(Pieces_Caster+1317)
    .addr .loword(Pieces_Caster+1334)
    .addr .loword(Pieces_Caster+1355)
    .addr .loword(Pieces_Caster+1376)
    .addr .loword(Pieces_Caster+1397)

Pieces_Spirit6:
    .addr .loword(Pieces_Caster+1418)
    .addr .loword(Pieces_Caster+1431)
    .addr .loword(Pieces_Caster+1444)
    .addr .loword(Pieces_Caster_b+18)
    .addr .loword(Pieces_Caster_b+43)
    .addr .loword(Pieces_Caster_b+68)
    .addr .loword(Pieces_Caster_b+85)
    .addr .loword(Pieces_Caster_b+102)
    .addr .loword(Pieces_Caster_b+123)
    .addr .loword(Pieces_Caster_b+148)
    .addr .loword(Pieces_Caster_b+173)
    .addr .loword(Pieces_Caster_b+198)
    .addr .loword(Pieces_Caster_b+223)

Pieces_Spirit7:
    .addr .loword(Pieces_Caster_b+248)
    .addr .loword(Pieces_Caster_b+255)
    .addr .loword(Pieces_Caster_b+271)
    .addr .loword(Pieces_Caster_b+289)
    .addr .loword(Pieces_Caster_b+305)
    .addr .loword(Pieces_Caster_b+310)
    .addr .loword(Pieces_Caster_b+319)
    .addr .loword(Pieces_Caster_b+330)
    .addr .loword(Pieces_Caster_b+347)
    .incbin "assets/anim/pieces_d0.bin", $B0, $4F9
