; module_e/module_e_c14d0f.s
; C1:4D0F-C1:8000
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Boot_LoadProgram

; Disables NMI, forces blank, points the NMI/IRQ vector bytes at RTI ($40),
; clears $4200-$420D, sets WRIO and decompresses the boot program C7:7C00 to
; 7E:8000.
Boot_LoadProgram:
    .a8
    lda #$00
    sta a:NMITIMEN
    lda #$80
    sta a:INIDISP
    lda #$40
    sta a:$0104
    sta a:nmiVector
    .i16
    ldx #$4200
    ldy #$000E
    lda #$00
@clearRegisters:
    sta a:$0000,x
    inx
    dey
    bne @clearRegisters
    lda #$FF
    sta a:WRIO
    lda #$7E
    ldy #$8000
    xba
    lda #$C7
    ldx #$7C00
    jsr Lz_Decompress
    rts
    .res 60, $FF
    .incbin "rom/C14D80.bin"
    .res 63, $00
    .incbin "rom/C158CF.bin"
    .res 32, $00
    .incbin "rom/C15A25.bin"
    .res 38, $00
    .incbin "rom/C15B9C.bin"
    .res 33, $00
    .incbin "rom/C15E0A.bin"
    .res 127, $00

Setup_Scripts:
    .incbin "assets/vm/setup_scripts.bin"
    .res 47, $FF
    .incbin "rom/C16549.bin"
