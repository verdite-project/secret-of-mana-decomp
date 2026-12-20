; data/boot_program.s
; C7:7C00-C7:C4F5
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C7"

.export BootProgram_Lz, BootData_Lz, TitleFont_Lz

BootProgram_Lz:
    .incbin "assets/lz/boot_program.lz"
    .incbin "rom/C7B464.bin"

BootData_Lz:
    .incbin "assets/lz/boot_data.lz"
    .incbin "rom/C7C1BD.bin"

; LZ blob: 64 2bpp tiles, the text font of the title and of the staff roll (Credits_LoadFont).
TitleFont_Lz:
    .incbin "assets/lz/lz_C7C1C0.lz"
