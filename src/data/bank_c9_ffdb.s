; data/bank_c9_ffdb.s
; C9:FFDB-CA:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C9"

.export data_C9FFDB, data_C9FFE1, data_C9FFEF

data_C9FFDB:
    .incbin "assets/gfx/ui/credits_colours_C9FFDB.bin"

data_C9FFE1:
    .addr .loword(CreditsDup_LoadFont)
    .addr .loword(CreditsDup_ClearScreen)
    .addr .loword(CreditsDup_PrintLine)
    .addr .loword(CreditsDup_ScrollLine)
    .addr .loword(CreditsDup_ScrollOut)
    .addr .loword(CreditsDup_Finish)
    .addr .loword(sub_C9FF21)

data_C9FFEF:
    .addr .loword(CreditsDup_CharColumn)
    .addr .loword(CreditsDup_CharSkip)
    .addr .loword(CreditsDup_CharEndBlock)
    .addr .loword(CreditsDup_CharEndRow)
    .addr .loword(CreditsDup_CharGlyph)
    .incbin "rom/C9FFF9.bin"
