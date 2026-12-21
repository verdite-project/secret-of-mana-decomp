; data/map_pieces_cc.s
; CC:0B5B-CD:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CC"

.export Credits_Colours, Credits_StepHandlers, Credits_CharHandlers, MapPieces_Data_CC, Pal_Maps
.export Map_TileGraphicsLists, MapPieces_Data_CC_Added, Pal_StatusFlagSprites, Gfx_StatusFlagSprites

Credits_Colours:
    .incbin "assets/gfx/ui/credits_colours_CC0B5B.bin"

; Step handlers by creditsStep (Credits_Update): font, clear, print, scroll, scroll out, finish,
; Credits_LoadTiles.
Credits_StepHandlers:
    .addr .loword(Credits_LoadFont)
    .addr .loword(Credits_ClearScreen)
    .addr .loword(Credits_PrintLine)
    .addr .loword(Credits_ScrollLine)
    .addr .loword(Credits_ScrollOut)
    .addr .loword(Credits_Finish)
    .addr .loword(Credits_LoadTiles)

; Handlers of the text codes $7C-$7F and of a glyph (Credits_PrintLine).
Credits_CharHandlers:
    .addr .loword(Credits_CharColumn)
    .addr .loword(Credits_CharSkip)
    .addr .loword(Credits_CharEndBlock)
    .addr .loword(Credits_CharEndRow)
    .addr .loword(Credits_CharGlyph)

Unused_OldNamingHelp:
    .incbin "assets/misc/old_naming_help.bin"
    .incbin "rom/CC0BF3.bin"

MapPieces_Data_CC:
    .incbin "assets/maps/pieces_CC_low.bin"

Pal_Maps:
    .incbin "assets/gfx/bg/palettes_CC93B0.bin"

Map_TileGraphicsLists:
    .faraddr $3FFFFF & Gfx_MapTile2bpp
    .faraddr $3FFFFF & Gfx_MapTiles3bpp
    .faraddr $3FFFFF & Gfx_ObjTiles_TypeDB
    .faraddr $3FFFFF & Gfx_MapTiles4bppPart2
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

Pal_StatusFlagSprites:
    .incbin "assets/gfx/ui/status_flag_colours_CCFD80.bin"

Gfx_StatusFlagSprites:
    .incbin "assets/gfx/ui/status_flag_sprites_CCFE00.bin"
