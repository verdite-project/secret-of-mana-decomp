; data/bank_cc_0b5b.s
; CC:0B5B-CD:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CC"

.export data_CC0B5B, data_CC0B61, data_CC0B66, data_CC0B6F, MapPieces_Data_CC, Pal_Maps
.export Map_TileGraphicsLists, MapPieces_Data_CC_Added, data_CCFD80, data_CCFD99, data_CCFF1A
.export data_CCFFFF

data_CC0B5B:
    .incbin "rom/CC0B5B.bin"

data_CC0B61:
    .addr .loword(Credits_LoadFont)
    .addr .loword(Credits_ClearScreen)
data_CC0B66 = * + 1
    .addr .loword(Credits_PrintLine)
    .addr .loword(Credits_ScrollLine)
    .addr .loword(Credits_ScrollOut)
    .addr .loword(Credits_Finish)
    .addr .loword(sub_CC0AA1)

data_CC0B6F:
    .addr .loword(Credits_CharColumn)
    .addr .loword(Credits_CharSkip)
    .addr .loword(Credits_CharEndBlock)
    .addr .loword(Credits_CharEndRow)
    .addr .loword(Credits_CharGlyph)
    .incbin "rom/CC0B79.bin"

MapPieces_Data_CC:
    .incbin "assets/maps/pieces_CC_low.bin"

Pal_Maps:
    .incbin "assets/gfx/bg/palettes_CC93B0.bin"

Map_TileGraphicsLists:
    .faraddr $3FFFFF & data_DFE7E0
    .faraddr $3FFFFF & data_DF6000
    .faraddr $3FFFFF & data_DC0000
    .faraddr $3FFFFF & data_DD0000
    .incbin "assets/maps/tile_graphics.bin", $C, $2
    .addr .loword(Map_TileGraphicsLists+144)
    .addr .loword(Map_TileGraphicsLists+240)
    .addr .loword(Map_TileGraphicsLists+330)
    .addr .loword(Map_TileGraphicsLists+405)
    .addr .loword(Map_TileGraphicsLists+432)
    .addr .loword(Map_TileGraphicsLists+465)
    .addr .loword(Map_TileGraphicsLists+552)
    .addr .loword(Map_TileGraphicsLists+582)
    .addr .loword(Map_TileGraphicsLists+639)
    .addr .loword(Map_TileGraphicsLists+687)
    .addr .loword(Map_TileGraphicsLists+732)
    .addr .loword(Map_TileGraphicsLists+774)
    .addr .loword(Map_TileGraphicsLists+858)
    .addr .loword(Map_TileGraphicsLists+930)
    .addr .loword(Map_TileGraphicsLists+990)
    .addr .loword(Map_TileGraphicsLists+1089)
    .addr .loword(Map_TileGraphicsLists+1137)
    .addr .loword(Map_TileGraphicsLists+1185)
    .addr .loword(Map_TileGraphicsLists+1257)
    .addr .loword(Map_TileGraphicsLists+1296)
    .addr .loword(Map_TileGraphicsLists+1317)
    .addr .loword(Map_TileGraphicsLists+1341)
    .addr .loword(Map_TileGraphicsLists+1356)
    .addr .loword(Map_TileGraphicsLists+1413)
    .addr .loword(Map_TileGraphicsLists+1470)
    .addr .loword(Map_TileGraphicsLists+1569)
    .addr .loword(Map_TileGraphicsLists+1647)
    .addr .loword(Map_TileGraphicsLists+1704)
    .addr .loword(Map_TileGraphicsLists+1746)
    .addr .loword(Map_TileGraphicsLists+1761)
    .addr .loword(Map_TileGraphicsLists+1761)
    .addr .loword(Map_TileGraphicsLists+1824)
    .addr .loword(Map_TileGraphicsLists+1887)
    .addr .loword(Map_TileGraphicsLists+1947)
    .addr .loword(Map_TileGraphicsLists+1992)
    .addr .loword(Map_TileGraphicsLists+2046)
    .addr .loword(Map_TileGraphicsLists+2097)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .addr .loword(Map_TileGraphicsLists+2154)
    .incbin "assets/maps/tile_graphics.bin", $90, $D00

MapPieces_Data_CC_Added:
    .incbin "assets/maps/pieces_CC_high.bin"

data_CCFD80:
    .incbin "rom/CCFD80.bin", $0, $19

data_CCFD99:
    .incbin "rom/CCFD80.bin", $19, $181

data_CCFF1A:
    .incbin "rom/CCFD80.bin", $19A, $E5

data_CCFFFF:
    .incbin "rom/CCFD80.bin", $27F, $1
