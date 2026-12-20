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
    sta a:ram_7E0104
    sta a:nmiVector
    .i16
    ldx #$4200
    ldy #$000E
    lda #$00
@clearRegisters:
    sta a:ram_7E0000,x
    inx
    dey
    bne @clearRegisters
    lda #$FF
    sta a:WRIO
    lda #$7E
    ldy #$8000
    xba
    lda #^BootProgram_Lz
    ldx #.loword(BootProgram_Lz)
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
    .incbin "assets/vm/setup_scripts.bin", $0, $3D
    .addr .loword(Jabberwocky_Start)
    .incbin "assets/vm/setup_scripts.bin", $3F, $F
    .addr .loword(Jabberwocky_Start)
    .incbin "assets/vm/setup_scripts.bin", $50, $12
    .addr .loword(BlinkTask_Update)
    .incbin "assets/vm/setup_scripts.bin", $64, $3
    .addr .loword(ColorRotateTask_Update)
    .incbin "assets/vm/setup_scripts.bin", $69, $17
    .addr .loword(ColorPulseTask_Update)
    .incbin "assets/vm/setup_scripts.bin", $82, $3
    .addr .loword(ColorRotateTask_Update)
    .incbin "assets/vm/setup_scripts.bin", $87, $3B
    .addr .loword(Tropicallo_Update)
    .incbin "assets/vm/setup_scripts.bin", $C4, $21
    .addr .loword(Tropicallo_Update)
    .incbin "assets/vm/setup_scripts.bin", $E7, $B3
    .addr .loword(WallFace_Update)
    .incbin "assets/vm/setup_scripts.bin", $19C, $1C
    .addr .loword(WallFace_Update)
    .incbin "assets/vm/setup_scripts.bin", $1BA, $CA
    .addr .loword(LimeSlime_Update)
    .incbin "assets/vm/setup_scripts.bin", $286, $22
    .addr .loword(LimeSlime_Update)
    .incbin "assets/vm/setup_scripts.bin", $2AA, $99
    .addr .loword(ManaBeast_Update)
    .incbin "assets/vm/setup_scripts.bin", $345, $2
    .addr .loword(ManaBeast_UnpackPhase2Graphics)
    .incbin "assets/vm/setup_scripts.bin", $349, $17
    .res 47, $FF
    .incbin "rom/C16549.bin"
