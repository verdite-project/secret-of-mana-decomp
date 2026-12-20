; fx/util.s
; C1:46B0-C1:4C06
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C1"

.export Fx_RandomBelow, Fx_HighestSetBit, Fx_FillBytes, Fx_CopyBytes, Fx_StartLucentBeamThunk
.export Fx_FreeLucentBeamThunk, Fx_StepLucentBeamThunk, Fx_FreeStreaksThunk, Fx_StepStreaksThunk
.export Fx_InitFieldEffect, Fx_UpdateFieldEffect, Fx_ScaleByteBySine, Fx_ScaleByteByCosine
.export Fx_ScaleBySine, Fx_ScaleByCosine, Lz_TypeMasks

; Returns a random byte (Stub_Random_Next with DB = $7E). Out: A low byte.
Fx_RandomByte:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    jsl Stub_Random_Next
    plb
    plp
    pld
    rts

; Returns a random number below A (A = 0 means 256): masks random bytes to the next power of two
; and retries until the value is below the limit. In: A low byte = limit. Out: A low byte (0 for
; limit 1).
Fx_RandomBelow:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0002
    tcd
    tcs
    lda $03,s
    and #$00FF
    bne @haveLimit
    lda #$0100
@haveLimit:
    sta z:$01
    dec a
    beq @return
    tax
    jsr Fx_HighestSetBit
    sec
    sbc #$0008
    eor #$FFFF
    inc a
    tay
    lda #$01FF
@loop1:
    lsr a
    dey
    bne @loop1
    sta z:$03
@loop2:
    jsr Fx_RandomByte
    and z:$03
    cmp z:$01
    bcs @loop2
@return:
    sep #$20
    .a8
    sta $04,s
    pla
    pla
    pla
    pla
    plp
    pld
    rts

; Out: A = X = 1 << (A & 15).
Fx_BitMask:
    phd
    php
    rep #$30
    .a16
    .i16
    and #$000F
    tax
    lda #$0001
    cpx #$0000
    beq @return
@loop:
    asl a
    dex
    bne @loop
@return:
    tax
    plp
    pld
    rts

; Returns the index (0-15) of the highest set bit of X, or $FFFF if X = 0. Out: A.
Fx_HighestSetBit:
    phd
    php
    rep #$20
    .a16
    txa
    .i16
    ldx #$0010
@loop:
    asl a
    bcs @found
    dex
    bne @loop
    lda #$FFFF
    bra @return
@found:
    txa
    dec a
@return:
    plp
    pld
    rts

; Fills memory. In: X = address, Y = count, A = byte.
Fx_FillBytes:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    pha
    sta a:$0000,x
    tya
    and #$01
    beq @fillWords
    inx
    dey
    beq @done
@fillWords:
    lda $01,s
    xba
    lda $01,s
    rep #$20
    .a16
@loop:
    sta a:$0000,x
    inx
    inx
    dey
    dey
    bne @loop
@done:
    sep #$20
    .a8
    pla
    plp
    pld
    rts

; Copies A bytes from X to Y in bank DB, low addresses first (one byte if A is odd, then words).
Fx_CopyBytes:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    cmp #$0000
    beq @done
    bit #$0001
    beq @copyWords
    pha
    sep #$20
    .a8
    lda a:$0000,x
    sta a:$0000,y
    rep #$20
    .a16
    inx
    iny
    pla
    dec a
    beq @done
@copyWords:
    lsr a
    sta z:$01
@loop:
    lda a:$0000,x
    sta a:$0000,y
    inx
    inx
    iny
    iny
    dec z:$01
    bne @loop
@done:
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Unreferenced: copies a count of bytes between two 24-bit addresses passed on the stack (destination
; at S+$0C after the frame, source at +$0F, count at +$12): one byte first if the count is odd, then
; words, through [dp],y. Own 6-byte frame; DB = 0.
Unused_Fx_CopyBytesLong:
    phd
    php
    rep #$20
    .a16
    tsc
    sec
    sbc #$0006
    tcd
    tcs
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    rep #$20
    .a16
    ldx z:$12
    beq @done
    lda z:$0C
    sta z:$01
    lda z:$0E
    sta z:$03
    lda z:$10
    sta z:$05
    .i16
    ldy #$0000
    txa
    bit #$0001
    beq @copyWords
    sep #$20
    .a8
    lda [$04],y
    sta [$01],y
    rep #$20
    .a16
    iny
    txa
    dec a
    beq @done
@copyWords:
    lsr a
    tax
@wordLoop:
    lda [$04],y
    sta [$01],y
    iny
    iny
    dex
    bne @wordLoop
@done:
    plb
    tsc
    clc
    adc #$0006
    tcs
    plp
    pld
    rts

; Out: A = X = the low byte of A sign-extended to 16 bits.
Fx_SignExtendByte:
    phd
    php
    rep #$30
    .a16
    .i16
    bit #$0080
    beq @positive
    ora #$FF00
    bra @return
@positive:
    and #$00FF
@return:
    tax
    plp
    pld
    rts

; JSL Fx_StartLucentBeamFar, RTS: a bank-C1 entry for the effect code; Fx_SpellKindHandlers kind 6.
Fx_StartLucentBeamThunk:
    jsl Fx_StartLucentBeamFar
    rts

; JSL Fx_FreeLucentBeamFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartLucentBeam.
Fx_FreeLucentBeamThunk:
    jsl Fx_FreeLucentBeamFar
    rts

; JSL Fx_StepLucentBeamFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartLucentBeam.
Fx_StepLucentBeamThunk:
    jsl Fx_StepLucentBeamFar
    rts

; JSL Fx_StartStreaksFar, RTS. Unreferenced: Fx_StartEvilGate calls Fx_StartStreaksFar directly.
Fx_StartStreaksThunk:
    jsl Fx_StartStreaksFar
    rts

; JSL Fx_FreeStreaksFar, RTS: a bank-C1 entry for the effect code; end handler stored by Fx_StartStreaks.
Fx_FreeStreaksThunk:
    jsl Fx_FreeStreaksFar
    rts

; JSL Fx_StepStreaksFar, RTS: a bank-C1 entry for the effect code; step handler stored by Fx_StartStreaks.
Fx_StepStreaksThunk:
    jsl Fx_StepStreaksFar
    rts

; Starts the field effect (Fx_InitFieldEffectFar): heap with $238 engine bytes, sprite pool
; (single sprites, group priority $0F) and Fx_InitFieldParticles, whose record goes to fxFieldEffect.
Fx_InitFieldEffect:
    phd
    php
    rep #$20
    .a16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda #$8438
    sec
    sbc #$8200
    tax
    jsr Fx_InitHeap
    lda #$0F03
    jsr Fx_InitSprites
    jsl Fx_InitFieldParticles
    stx a:.loword(fxFieldEffect)
    plb
    plp
    pld
    rts

; Hides the first 24 OAM entries (oamBuffer bytes $0000-$0061 = $F0, 6 bytes of oamHighBuffer = 0)
; and sets oamIndex = $60 / oamHighIndex = 6 so the game's own sprites come after them.
Fx_ResetOamBuffer:
    phd
    php
    rep #$20
    .a16
    phx
    tsc
    tcd
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    rep #$20
    .a16
    lda #$F0F0
    sta a:oamBuffer
    .i16
    ldx #$0800
    ldy #$0801
    lda #$005E
    mvn $000000,$000000
    lda #$0000
    sta a:oamHighBuffer
    ldx #$0A00
    ldy #$0A01
    lda #$0004
    mvn $000000,$000000
    lda #$0060
    sta f:oamIndex
    lda #$0006
    sta f:oamHighIndex
    plb
    sep #$20
    .a8
    pla
    pla
    plp
    pld
    rts

; Updates the field effect each frame (Fx_UpdateFieldEffectFar) while eventFlags+$F7 bits 0-3 = n
; is non-zero: interval (+$10E) = Fx_FieldSpawnIntervals[n - 1], the countdown (+$10C) is capped to
; it, then Fx_ResetOamBuffer, Fx_UpdateFieldParticles and nmiRequest bit 3. n = 0: nothing.
Fx_UpdateFieldEffect:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    lda f:eventFlags+247
    and #$000F
    beq @return
    dec a
    asl a
    tax
    lda f:Fx_FieldSpawnIntervals,x
    ldx a:.loword(fxFieldEffect)
    sta a:$010E,x
    cmp a:$010C,x
    bcs @intervalSet
    sta a:$010C,x
@intervalSet:
    sep #$20
    .a8
    jsr Fx_ResetOamBuffer
    ldx a:.loword(fxFieldEffect)
    jsl Fx_UpdateFieldParticles
    lda f:nmiRequest
    ora #$08
    sta f:nmiRequest
@return:
    plb
    plp
    pld
    rts

; Sine of angle A (256 steps) from Fx_SineTable (a quarter wave), in sign-magnitude 8.8: low byte =
; |sine| * 256, high byte $00 positive / $FF negative ($0100 / $FF00 = +1 / -1).
; In: A low byte = angle. Out: A. X is not kept.
Fx_Sine:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    stz z:$01
    and #$00FF
    bit #$0080
    beq @testQuarter
    sec
    sbc #$0080
    beq @testQuarter
    dec z:$01
@testQuarter:
    bit #$0040
    beq @lookup
    sec
    sbc #$0080
    eor #$FFFF
    inc a
@lookup:
    asl a
    tax
    lda f:Fx_SineTable,x
    asl z:$01
    bcc @positive
    ora #$FF00
@positive:
    plb
    sep #$20
    .a8
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Cosine of angle A (Fx_Sine of A + $40); same format.
Fx_Cosine:
    phd
    php
    rep #$30
    .a16
    .i16
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    clc
    adc #$40
    jsr Fx_Sine
    plb
    plp
    pld
    rts

; Multiplies a byte by the sine of an angle. In: A low byte = angle, A high byte = value (0-255).
; Out: A = value * sine as signed 8.8 (high byte = whole part).
Fx_ScaleByteBySine:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    xba
    sta z:$02
    xba
    jsr Fx_Sine
    cmp #$00
    beq @wholeSine
    xba
    sta z:$01
    xba
    xba
    lda z:$02
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$01
    bcc @return
    rep #$20
    .a16
    eor #$FFFF
    inc a
    sep #$20
    .a8
    bra @return
@wholeSine:
    xba
    bmi @minusOne
    beq @return
    lda z:$02
    xba
    bra @return
@minusOne:
    lda z:$02
    eor #$FF
    inc a
    xba
@return:
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Multiplies a byte by the cosine of an angle. In: A low byte = angle, A high byte = value (0-255).
; Out: A = value * cosine as signed 8.8 (high byte = whole part).
Fx_ScaleByteByCosine:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    tcd
    pla
    phx
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    xba
    sta z:$02
    xba
    jsr Fx_Cosine
    cmp #$00
    beq @wholeCosine
    xba
    sta z:$01
    xba
    xba
    lda z:$02
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$01
    bcc @return
    rep #$20
    .a16
    eor #$FFFF
    inc a
    sep #$20
    .a8
    bra @return
@wholeCosine:
    xba
    bmi @minusOne
    beq @return
    lda z:$02
    xba
    bra @return
@minusOne:
    lda z:$02
    eor #$FF
    inc a
    xba
@return:
    plb
    sta $02,s
    pla
    pla
    plp
    pld
    rts

; Multiplies a signed 16-bit value by the sine of an angle. In: A low byte = angle, X = value.
; Out: X = whole part of the product, A low byte = fraction. At sine +1 / -1 it returns
; +|value| / -|value|: the value's own sign is dropped.
Fx_ScaleBySine:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    lda $08,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:$01
    stz z:$02
    txa
    bpl @storeMagnitude
    eor #$FFFF
    inc a
    dec z:$02
@storeMagnitude:
    sta z:$04
    sep #$20
    .a8
    lda z:$01
    jsr Fx_Sine
    cmp #$00
    beq @wholeSine
    xba
    eor z:$02
    sta z:$02
    xba
    sta z:$09
    xba
    lda z:$04
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$02
    rep #$20
    .a16
    bcc @storeLowProduct
    eor #$FFFF
    inc a
@storeLowProduct:
    sta z:$06
    sep #$20
    .a8
    stz z:$08
    xba
    and #$80
    beq @highProduct
    dec z:$08
@highProduct:
    ldx z:$07
    lda z:$05
    beq @loadLow
    xba
    lda z:$09
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$02
    rep #$20
    .a16
    bcc @addHigh
    eor #$FFFF
    inc a
@addHigh:
    clc
    adc z:$07
    tax
    sep #$20
    .a8
@loadLow:
    lda z:$06
    bra @return
@wholeSine:
    xba
    bmi @minusOne
    beq @zero
    ldx z:$04
    lda #$00
    bra @return
@minusOne:
    rep #$20
    .a16
    lda z:$04
    eor #$FFFF
    inc a
    tax
    sep #$20
    .a8
    lda #$00
    bra @return
@zero:
    ldx #$0000
@return:
    plb
    rep #$20
    .a16
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts

; Multiplies a signed 16-bit value by the cosine of an angle. In: A low byte = angle, X = value.
; Out: X = whole part of the product, A low byte = fraction. At cosine +1 / -1 it returns
; +|value| / -|value|: the value's own sign is dropped.
Fx_ScaleByCosine:
    phd
    php
    rep #$30
    .a16
    .i16
    pha
    tsc
    sec
    sbc #$0007
    tcd
    tcs
    lda $08,s
    sep #$20
    .a8
    phb
    pha
    lda #$7E
    pha
    plb
    pla
    rep #$20
    .a16
    sta z:$01
    stz z:$02
    txa
    bpl @storeMagnitude
    eor #$FFFF
    inc a
    dec z:$02
@storeMagnitude:
    sta z:$04
    sep #$20
    .a8
    lda z:$01
    jsr Fx_Cosine
    cmp #$00
    beq @wholeCosine
    xba
    eor z:$02
    sta z:$02
    xba
    sta z:$09
    xba
    lda z:$04
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$02
    rep #$20
    .a16
    bcc @storeLowProduct
    eor #$FFFF
    inc a
@storeLowProduct:
    sta z:$06
    sep #$20
    .a8
    stz z:$08
    xba
    and #$80
    beq @highProduct
    dec z:$08
@highProduct:
    ldx z:$07
    lda z:$05
    beq @loadLow
    xba
    lda z:$09
    xba
    rep #$20
    .a16
    sta f:WRMPYA
    pha
    pla
    lda f:RDMPYL
    sep #$20
    .a8
    asl z:$02
    rep #$20
    .a16
    bcc @addHigh
    eor #$FFFF
    inc a
@addHigh:
    clc
    adc z:$07
    tax
    sep #$20
    .a8
@loadLow:
    lda z:$06
    bra @return
@wholeCosine:
    xba
    bmi @minusOne
    beq @zero
    ldx z:$04
    lda #$00
    bra @return
@minusOne:
    rep #$20
    .a16
    lda z:$04
    eor #$FFFF
    inc a
    tax
    sep #$20
    .a8
    lda #$00
    bra @return
@zero:
    ldx #$0000
@return:
    plb
    rep #$20
    .a16
    sta $08,s
    tsc
    clc
    adc #$0007
    tcs
    pla
    plp
    pld
    rts
    .res 156, $FF

; Masks for the token types of the LZ stream.
Lz_TypeMasks:
    .byte $1F, $0F, $07, $03, $01, $00
