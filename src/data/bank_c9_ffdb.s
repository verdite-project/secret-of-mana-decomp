; data/bank_c9_ffdb.s
; C9:FFDB-CA:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C9"

.export CreditsDup_Colours, CreditsDup_StepHandlers, CreditsDup_CharHandlers

CreditsDup_Colours:
    .incbin "assets/gfx/ui/credits_colours_C9FFDB.bin"

; Step handlers by creditsStep of the duplicate credits engine (CreditsDup_Update).
CreditsDup_StepHandlers:
    .addr .loword(CreditsDup_LoadFont)
    .addr .loword(CreditsDup_ClearScreen)
    .addr .loword(CreditsDup_PrintLine)
    .addr .loword(CreditsDup_ScrollLine)
    .addr .loword(CreditsDup_ScrollOut)
    .addr .loword(CreditsDup_Finish)
    .addr .loword(CreditsDup_LoadTiles)

; Text code handlers of the duplicate credits engine (CreditsDup_PrintLine).
CreditsDup_CharHandlers:
    .addr .loword(CreditsDup_CharColumn)
    .addr .loword(CreditsDup_CharSkip)
    .addr .loword(CreditsDup_CharEndBlock)
    .addr .loword(CreditsDup_CharEndRow)
    .addr .loword(CreditsDup_CharGlyph)
    .incbin "rom/C9FFF9.bin"
