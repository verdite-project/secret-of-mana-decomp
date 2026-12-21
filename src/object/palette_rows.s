; object/palette_rows.s
; C2:F19C-C3:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2_2"

.export Setup_PaletteRowData

; Palette rows, 32 bytes each, addressed by the word table SetupGfx_PaletteAddrs (palette ids; readers
; Setup_LoadPaletteRow / Setup_CopyPaletteRow); 114 rows, up to Unused_GreyRampColours. Graphics content: stays an .incbin.
Setup_PaletteRowData:
    .incbin "assets/setup/palettes.bin"

Unused_GreyRampColours:
    .incbin "assets/gfx/sprites/unused_colours_C2FFDC.bin"
