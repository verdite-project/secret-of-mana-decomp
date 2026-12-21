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
@copyLength = $01                       ; length word of the current run; the copied loop stores its low byte
@backRefDistance = $03                  ; Lz_FetchToken: back-reference distance + 1 (token bits under distanceHighMask : next byte); the copied loop subtracts it from Y for the source
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    .a8
    adc #$02
    sta z:@copyLength
    rep #$20
    .a16
    tya
    sec
    sbc z:@backRefDistance
    phx
    tax
    lda z:@copyLength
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
@copyLength = $01                       ; length word of the current run; the copied loop stores its low byte
@sourceAddress = $01                    ; stack: X at entry
@destAddress = $03                      ; stack: Y at entry
@destinationEnd = $05                   ; destination address + unpacked size; Lz_FetchToken stops at it
@distanceHighMask = $07                 ; Lz_TypeMasks entry for the stream type; Lz_FetchToken ands the token with it
@backRefDestBank = $1D                  ; first MVN of the copy (back-reference): destination bank operand
@backRefSourceBank = $1E                ; first MVN: source bank operand, also the destination bank
@lengthShiftBranch = $2A                ; displacement of the copied BNE; + type skips that many LSR A
@literalDestBank = $2C                  ; second MVN of the copy (literal run): destination bank operand
@literalSourceBank = $2D                ; second MVN: source bank operand
@bankPair = $32                         ; stack: A at entry: source bank (low byte), destination bank (high byte)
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
    lda @bankPair,s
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
    sta z:@literalSourceBank
    xba
    sta z:@literalDestBank
    sta z:@backRefDestBank
    sta z:@backRefSourceBank
    stz z:@copyLength+1
    rep #$20
    .a16
    lda @sourceAddress,s
    tax
    lda a:$0002,x
    xba
    clc
    adc @destAddress,s
    sta z:@destinationEnd
    sep #$20
    .a8
    lda a:$0000,x
    clc
    adc z:@lengthShiftBranch
    sta z:@lengthShiftBranch
    lda #$00
    xba
    lda a:$0000,x
    tax
    lda f:Lz_TypeMasks,x
    sta z:@distanceHighMask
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
; backRefDistance = offset + 1 (token bits under distanceHighMask : that byte), A = token & $7F, Z clear.
; Once Y has reached the end (destinationEnd) it drops its return address and its RTL goes to Lz_Exit.
Lz_FetchToken:
@backRefDistance = $03                  ; Lz_FetchToken: back-reference distance + 1 (token bits under distanceHighMask : next byte); the copied loop subtracts it from Y for the source
@destinationEnd = $05                   ; destination address + unpacked size; Lz_FetchToken stops at it
@distanceHighMask = $07                 ; Lz_TypeMasks entry for the stream type; Lz_FetchToken ands the token with it
    lda a:$0000,x
    inx
    cpy z:@destinationEnd
    bcs @finished
    .a8
    bit #$80
    beq @return
    and #$7F
    pha
    and z:@distanceHighMask
    xba
    lda a:$0000,x
    inx
    rep #$20
    .a16
    inc a
    sta z:@backRefDistance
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
    lda #INIDISP_FORCE_BLANK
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
