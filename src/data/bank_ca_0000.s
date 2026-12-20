; data/bank_ca_0000.s
; CA:0000-CB:0000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_CA"

.export EventScripts_High, data_CA0A9E, data_CA0B2E, data_CA0B82, Setup_PaletteLists

EventScripts_High:
    .incbin "assets/event/event_ca.bin", $0, $A9E

data_CA0A9E:
    .incbin "assets/event/event_ca.bin", $A9E, $90

data_CA0B2E:
    .incbin "assets/event/event_ca.bin", $B2E, $54

data_CA0B82:
    .incbin "assets/event/event_ca.bin", $B82, $A9FA
    .incbin "rom/CAB57C.bin"

Setup_PaletteLists:
    .incbin "assets/vm/setup_palettes.bin"
    .incbin "rom/CABE58.bin"
    .res 144, $FF
