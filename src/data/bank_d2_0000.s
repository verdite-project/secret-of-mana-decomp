; data/bank_d2_0000.s
; D2:0000-D3:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_D2"

.export data_D27E00, data_D27E02, data_D27E04, data_D27E06, data_D27E28, data_D27E2A, data_D27E30
.export data_D27E70, Gfx_MenuIcons, data_D2C600, data_D2C602, data_D2C604, data_D2C606, data_D2C900
.export data_D2D080, data_D2D081, data_D2D480, data_D2D880, data_D2DA30, data_D2DB80, data_D2DB82
.export data_D2DBC0, Gfx_DialogueFont

SpriteFrames_D2:
    .incbin "assets/gfx/frames/D20000.bin"
    .incbin "rom/D27D0C.bin", $0, $F4

data_D27E00:
    .incbin "rom/D27D0C.bin", $F4, $2

data_D27E02:
    .incbin "rom/D27D0C.bin", $F6, $2

data_D27E04:
    .incbin "rom/D27D0C.bin", $F8, $2

data_D27E06:
    .incbin "rom/D27D0C.bin", $FA, $22

data_D27E28:
    .incbin "rom/D27D0C.bin", $11C, $2

data_D27E2A:
    .incbin "rom/D27D0C.bin", $11E, $6

data_D27E30:
    .incbin "rom/D27D0C.bin", $124, $40

data_D27E70:
    .incbin "rom/D27D0C.bin", $164, $52A
    .res 102, $FF

Gfx_MenuIcons:
    .incbin "assets/gfx/ui/icons.bin"

data_D2C600:
    .incbin "rom/D2C600.bin", $0, $2

data_D2C602:
    .incbin "rom/D2C600.bin", $2, $2

data_D2C604:
    .incbin "rom/D2C600.bin", $4, $2

data_D2C606:
    .incbin "rom/D2C600.bin", $6, $D0
    .res 52, $00
    .incbin "rom/D2C70A.bin", $0, $1F6

data_D2C900:
    .incbin "rom/D2C70A.bin", $1F6, $780

data_D2D080:
    .incbin "assets/gfx/ui/D2D080_2bpp.bin", $0, $1

data_D2D081:
    .incbin "assets/gfx/ui/D2D080_2bpp.bin", $1, $3FF

data_D2D480:
    .incbin "assets/gfx/ui/D2D480_2bpp.bin"

data_D2D880:
    .incbin "assets/gfx/ui/D2D880_2bpp.bin", $0, $1B0

data_D2DA30:
    .incbin "assets/gfx/ui/D2D880_2bpp.bin", $1B0, $10
    .incbin "rom/D2DA40.bin"
    .res 49, $00
    .res 256, $FF

data_D2DB80:
    .incbin "assets/gfx/ui/D2DB80.bin", $0, $2

data_D2DB82:
    .incbin "assets/gfx/ui/D2DB80.bin", $2, $2E
    .res 16, $FF

data_D2DBC0:
    .incbin "assets/gfx/ui/D2DBC0.bin"
    .res 10, $FF

Gfx_DialogueFont:
    .incbin "assets/gfx/ui/font_dialogue.bin"
    .incbin "rom/D2DFE4.bin"

Gfx_TitlePictureStream:
    .incbin "assets/gfx/title/picture_stream.bin"
    .incbin "rom/D2FDFE.bin"
