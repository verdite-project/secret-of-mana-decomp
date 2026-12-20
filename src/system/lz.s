; system/lz.s
; C1:4C06-C1:4D80
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Lz_Decompress, Boot_Reset, Boot_ResetToAlternate

; The copy loop of the decompressor; Lz_Decompress copies it to its stack frame and patches the
; MVN bank operands and the displacement of the bne (by the stream's type byte, which picks how
; many of the five lsr run, i.e. how many token bits give the length) at run time. Never runs
; from the ROM.
Lz_CopyLoopTemplate:
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    .a8
    adc #$02
    sta z:$01
    rep #$20
    .a16
    tya
    sec
    sbc z:$03
    phx
    tax
    lda z:$01
    mvn $000000,$000000
    plx
    inc a
    sep #$20
    .a8
@loop:
    plb
    jsl Lz_FetchToken
    phb
    bne Lz_CopyLoopTemplate
    mvn $000000,$000000
    inc a
    xba
    bra @loop

; Decompresses an LZ stream (Lz_DecompressFar; format in docs/formats/lz.md). Reads the 4-byte
; header (byte 0 = type: patches the loop and picks Lz_TypeMasks; bytes 2-3 = unpacked size, big
; endian), copies Lz_CopyLoopTemplate into the frame and enters it by RTL; ends through Lz_Exit.
; In: X = source address, A low byte = source bank, A high byte = destination bank, Y =
; destination address.
Lz_Decompress:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0031
    tcd
    tcs
    lda $32,s
    sep #$20
    .a8
    phb
    pha
    lda #$7F
    pha
    plb
    pla
    rep #$20
    .a16
    phy
    phx
    pha
    tdc
    clc
    adc #$0008
    tay
    ldx #.loword(Lz_CopyLoopTemplate)
    lda #$0029
    mvn Lz_CopyLoopTemplate,$000000
    pla
    sep #$20
    .a8
    pha
    plb
    sta z:$2D
    xba
    sta z:$2C
    sta z:$1D
    sta z:$1E
    stz z:$02
    rep #$20
    .a16
    lda $01,s
    tax
    lda a:$0002,x
    xba
    clc
    adc $03,s
    sta z:$05
    sep #$20
    .a8
    lda a:$0000,x
    clc
    adc z:$2A
    sta z:$2A
    lda #$00
    xba
    lda a:$0000,x
    tax
    lda f:Lz_TypeMasks,x
    sta z:$07
    plx
    ply
    lda #$C1
    pha
    rep #$20
    .a16
    clc
    txa
    adc #$0004
    tax
    lda #.loword(Lz_Exit)-1
    pha
    sep #$20
    .a8
    lda #$00
    pha
    rep #$20
    .a16
    tdc
    clc
    adc #$0023
    pha
    sep #$20
    .a8
    lda #$00
    xba
    rtl

; Return point of the decompressor: Lz_FetchToken's end path drops its own return address, so its
; RTL lands here; restores DB, P and D and returns (rts) to Lz_Decompress's caller.
Lz_Exit:
    plb
    rep #$20
    .a16
    tsc
    clc
    adc #$0033
    tcs
    plp
    pld
    rts

; Reads the next token byte at X (DB = source bank, D = Lz_Decompress's frame); JSL from the stack
; copy of the loop. Bit 7 clear: Z set, A = literal count - 1. Bit 7 set: also reads the next byte,
; z:$03 = offset + 1 (token bits under the type mask : that byte), A = token & $7F, Z clear.
; Once Y has reached the end (z:$05) it drops its return address and its RTL goes to Lz_Exit.
Lz_FetchToken:
    lda a:$0000,x
    inx
    cpy z:$05
    bcs @finished
    .a8
    bit #$80
    beq @return
    and #$7F
    pha
    and z:$07
    xba
    lda a:$0000,x
    inx
    rep #$20
    .a16
    inc a
    sta z:$03
    sep #$20
    .a8
    pla
    rep #$02
@return:
    rtl
@finished:
    pla
    pla
    pla
    rtl

; Reset path (Boot_ResetFar): S = $01FF, DB = 0, Boot_LoadProgram, then jumps to Boot_Main.
Boot_Reset:
    rep #$10
    .i16
    rep #$20
    .a16
    lda #$01FF
    tcs
    sep #$20
    .a8
    lda #$00
    pha
    plb
    jsr Boot_LoadProgram
    jml Boot_Main

; As Boot_Reset (Boot_ResetToAlternateFar), but enters Boot_MainAlternate.
Boot_ResetToAlternate:
    rep #$10
    .i16
    rep #$20
    .a16
    lda #$01FF
    tcs
    sep #$20
    .a8
    lda #$00
    pha
    plb
    jsr Boot_LoadProgram
    jml Boot_MainAlternate

; Disables NMI, forces blank, sets the NMI/IRQ vector bytes to RTI ($40), clears $4200-$420D,
; sets WRIO = $FF and decompresses BootProgram_Lz to 7E:8000. In: DB = 0.
Boot_LoadProgram:
    .a8
    lda #$00
    sta a:NMITIMEN
    lda #$80
    sta a:INIDISP
    lda #$40
    sta a:irqVector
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
    lda #^BootProgram_Lz
    ldx #.loword(BootProgram_Lz)
    jsr Lz_Decompress
    rts
    .res 60, $FF
