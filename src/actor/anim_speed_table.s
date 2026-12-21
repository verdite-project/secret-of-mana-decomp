; actor/anim_speed_table.s
; C2:AEF4-C2:AF7D  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export AnimScript_LoadSpeedTable, WorldMap_HorizonHdmaHead

; Copies AnimScript_SpeedTableRom ($70 bytes) to animSpeedTable with MVN (Party_InitForMap).
; DB preserved. Leaves 16-bit A/X/Y. RTL.
AnimScript_LoadSpeedTable:
    phb
    rep #$30
    .a16
    .i16
    ldx #.loword(AnimScript_SpeedTableRom)
    ldy #$C700
    lda #$006F
    mvn AnimScript_SpeedTableRom,$7E0000
    plb
    rtl

; Speeds for animation-script commands $8F-$AA, 4 bytes each: x, y, z, unused. The x
; speed is mirrored by facing; $80 leaves a speed unchanged.
AnimScript_SpeedTableRom:
    .byte $00, $00, $00, $00
    .byte $01, $80, $80, $00
    .byte $02, $80, $80, $00
    .byte $03, $80, $80, $00
    .byte $04, $80, $80, $00
    .byte $81, $80, $80, $00
    .byte $82, $80, $80, $00
    .byte $83, $80, $80, $00
    .byte $84, $80, $80, $00
    .byte $80, $01, $80, $00
    .byte $80, $02, $80, $00
    .byte $80, $03, $80, $00
    .byte $80, $04, $80, $00
    .byte $80, $81, $80, $00
    .byte $80, $82, $80, $00
    .byte $80, $83, $80, $00
    .byte $80, $84, $80, $00
    .byte $80, $80, $01, $00
    .byte $80, $80, $02, $00
    .byte $80, $80, $03, $00
    .byte $80, $80, $04, $00
    .byte $80, $80, $FF, $00
    .byte $80, $80, $FE, $00
    .byte $80, $80, $FD, $00
    .byte $80, $80, $FC, $00
    .byte $00, $80, $80, $00
    .byte $80, $00, $80, $00
    .byte $80, $80, $00, $00

WorldMap_HorizonHdmaHead:
    .byte $60, $07, $0F, $C2, $08, $0F, $00, $E0
