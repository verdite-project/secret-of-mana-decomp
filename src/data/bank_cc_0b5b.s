; data/bank_cc_0b5b.s
; CC:0B5B-CD:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CC"

.export data_CC0B5B, data_CC0B61, data_CC0B6F, data_CC8000, Map_TileGraphicsLists, data_CCE272
.export data_CCE27E, data_CCE280, data_CCFD80

data_CC0B5B:
    .incbin "rom/CC0B5B.bin"

data_CC0B61:
    .addr .loword(Credits_LoadFont)
    .addr .loword(Credits_ClearScreen)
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
    .incbin "assets/maps/pieces_CC_low.bin", $0, $7400

data_CC8000:
    .incbin "assets/maps/pieces_CC_low.bin", $7400, $13B0

Pal_Maps:
    .incbin "assets/gfx/bg/palettes_CC93B0.bin"

Map_TileGraphicsLists:
    .incbin "assets/maps/tile_graphics.bin", $0, $2

data_CCE272:
    .incbin "assets/maps/tile_graphics.bin", $2, $C

data_CCE27E:
    .incbin "assets/maps/tile_graphics.bin", $E, $2

data_CCE280:
    .incbin "assets/maps/tile_graphics.bin", $10, $D80

MapPieces_Data_CC_Added:
    .incbin "assets/maps/pieces_CC_high.bin"

data_CCFD80:
    .incbin "rom/CCFD80.bin"
