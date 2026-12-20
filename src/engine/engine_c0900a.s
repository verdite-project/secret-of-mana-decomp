; engine/engine_c0900a.s
; C0:900A-C0:A462  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export WorldMap_AimAtTarget, WorldMap_UpdateMode7, WorldMap_SetRotationMatrix
.export WorldMap_SetQuadrantSigns, WorldMap_LookupSinCos, Joy_PollSaveRegs, Joy_Poll
.export WorldMap_InitShadowWindow, WorldMap_UpdateShadowWindow, WorldMap_PrepareLineUploads
.export WorldMap_NmiUploadLines, WorldMap_InstallUnpacker, WorldMap_DrawInitialView
.export WorldMap_UnpackRowAt, WorldMap_DrawFlammie, WorldMap_InitFlammieSprite
.export WorldMap_SetFlammiePoseNow, WorldMap_SelectFlammiePose

; Heading toward the target from |dx| and |dy| (ratio on the divider, table
; WorldMap_ArctanTable), mirrored by the quadrant in flightHeading+1.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_AimAtTarget:
    rep #$20
    .a16
    lda z:autoFlightX
    sta z:ram_7E0000
    lda z:flightHeading+1
    lsr a
    lda z:autoFlightY
    bcc @loc_C0901B
    sta z:ram_7E0000
    lda z:autoFlightX
@loc_C0901B:
    sta z:ram_7E0002
    stz z:ram_7E0004
@loc_C0901F:
    lda z:ram_7E0000
    cmp #$0100
    bcs @loc_C0902D
    lda z:ram_7E0002
    cmp #$0100
    bcc @loc_C09033
@loc_C0902D:
    lsr z:ram_7E0000
    lsr z:ram_7E0002
    bra @loc_C0901F
@loc_C09033:
    lda z:ram_7E0000
    cmp z:ram_7E0002
    bcc @loc_C09043
    pha
    lda z:ram_7E0002
    sta z:ram_7E0000
    pla
    sta z:ram_7E0002
    dec z:ram_7E0004
@loc_C09043:
    lda z:ram_7E0000
    asl a
    asl a
    asl a
    asl a
    sta a:WRDIVL
    sep #$20
    .a8
    lda z:ram_7E0002
    sta a:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    cmp #$11
    bcc @loc_C09064
    lda #$10
@loc_C09064:
    sep #$10
    .i8
    tax
    lda f:WorldMap_ArctanTable,x
    bit z:ram_7E0004
    bpl @loc_C09071
    eor #$FF
@loc_C09071:
    sta z:autoFlightHeading
    sta z:flightHeading
    lda z:flightHeading+1
    sta z:autoFlightHeading+1
    rts

; 17 angle bytes: heading offset for a dy/dx ratio of n/16.
WorldMap_ArctanTable:
    .incbin "rom/C0907A.bin"

; Builds the Mode 7 parameters for the frame: sin/cos of the heading, quadrant
; signs; overhead view: rotation matrix (WorldMap_CalcFlatScale); perspective
; view: per-line scale tables for the HDMA, into the buffer not on screen
; (hdmaState bit 2 selects $1000-$13FF/$0C00 or $1400-$17FF/$0D00).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UpdateMode7:
    rep #$20
    .a16
    lda z:flightHeading
    jsr WorldMap_LookupSinCos
    jsr WorldMap_SetQuadrantSigns
    sep #$30
    .a8
    .i8
    bit z:flightView
    bpl @loc_C0909E
    jmp WorldMap_CalcFlatScale
@loc_C0909E:
    lda #$00
    sta a:WRDIVL
    lda #$0F
    sta a:WRDIVH
    lda z:flightAltitude
    lsr a
    lsr a
    sta a:WRDIVB
    stz z:ram_7E0006
    lda z:flightY
    sec
    sbc #$28
    sta z:ram_7E0007
    lda z:flightY+1
    and #$03
    sbc #$01
    sta z:ram_7E0008
    lda a:RDDIVL
    sta z:ram_7E0004
    lda a:RDDIVH
    sta z:ram_7E0005
    lda z:flightAltitude
    lsr a
    lsr a
    stz a:WRDIVL
    sta a:WRDIVH
    inc a
    sta z:ram_7E0000
    sta a:WRDIVB
    sec
    sbc #$18
    bcs @loc_C090E1
    lda #$00
@loc_C090E1:
    sta z:ram_7E0010
    ldy #$00
    ldx #$02
    lda #$04
    bit z:hdmaState
    rep #$20
    .a16
    bne @loc_C090F2
    jmp WorldMap_FillPerspectiveTables1Done
@loc_C090F2:
    jsr WorldMap_FillPerspectiveTables0
    ldx #$80
    stx z:hdmaState
    rts

; Fills perspective HDMA buffer 0: per scan line the Mode 7 matrix values
; (sin/cos scaled by 1 / distance from the hardware divider) at $1000-$1300 and
; $0C00-$0CC0. In: X = 2, $04-$08 line step, $10 = last line.
WorldMap_FillPerspectiveTables0:
    lda z:ram_7E0007
    sta a:ram_7E1300
@loc_C090FF:
    lda z:ram_7E0004
    adc z:ram_7E0006
    sta z:ram_7E0006
    bcc @loc_C09109
    inc z:ram_7E0008
@loc_C09109:
    lda z:ram_7E0007
    sta a:ram_7E1300,x
    ldy a:RDDIVL
    sty a:WRMPYA
    ldy z:cosScaled
    sty a:WRMPYB
    inc z:ram_7E0000
    ldy z:sinScaled
    lda a:RDMPYL
    sty a:WRMPYB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:ram_7E004B
    bpl @loc_C09130
    .a16
    eor #$FFFF
@loc_C09130:
    sta a:ram_7E1000,x
    lda a:RDMPYL
    ldy z:ram_7E0000
    sty a:WRDIVB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:ram_7E004B
    bvc @loc_C09154
    sta a:ram_7E1100,x
    eor #$FFFF
    sta a:ram_7E1200,x
    inx
    inx
    bne @loc_C090FF
    beq @loc_C09161
@loc_C09154:
    sta a:ram_7E1200,x
    eor #$FFFF
    sta a:ram_7E1100,x
    inx
    inx
    bne @loc_C090FF
@loc_C09161:
    lda z:ram_7E0004
    adc z:ram_7E0006
    sta z:ram_7E0006
    bcc @loc_C0916B
    inc z:ram_7E0008
@loc_C0916B:
    lda z:ram_7E0007
    sta a:tileStreamList+192,x
    ldy a:RDDIVL
    sty a:WRMPYA
    ldy z:cosScaled
    sty a:WRMPYB
    inc z:ram_7E0000
    ldy z:sinScaled
    lda a:RDMPYL
    sty a:WRMPYB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:ram_7E004B
    bpl @loc_C09192
    eor #$FFFF
@loc_C09192:
    sta a:tileStreamList,x
    lda a:RDMPYL
    ldy z:ram_7E0000
    sty a:WRDIVB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:ram_7E004B
    bvc @loc_C091B7
    sta a:tileStreamList+64,x
    eor #$FFFF
    sta a:tileStreamList+128,x
    inx
    inx
    cpx z:ram_7E0010
    bcc @loc_C09161
    rts
@loc_C091B7:
    sta a:tileStreamList+128,x
    eor #$FFFF
    sta a:tileStreamList+64,x
    inx
    inx
    cpx z:ram_7E0010
    bcc @loc_C09161
    rts

; Fills buffer 1 and marks it ready (hdmaState = $84).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_FillPerspectiveTables1Done:
    jsr WorldMap_FillPerspectiveTables1
    .i8
    ldx #$84
    stx z:hdmaState
    rts

; Fills perspective HDMA buffer 1 ($1400-$1700, $0D00-$0DC0); see buffer 0.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_FillPerspectiveTables1:
    lda z:ram_7E0007
    sta a:ram_7E1700
@loc_C091D4:
    lda z:ram_7E0004
    adc z:ram_7E0006
    sta z:ram_7E0006
    bcc @loc_C091DE
    inc z:ram_7E0008
@loc_C091DE:
    lda z:ram_7E0007
    sta a:ram_7E1700,x
    ldy a:RDDIVL
    sty a:WRMPYA
    ldy z:cosScaled
    sty a:WRMPYB
    inc z:ram_7E0000
    ldy z:sinScaled
    lda a:RDMPYL
    sty a:WRMPYB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:ram_7E004B
    bpl @loc_C09205
    .a16
    eor #$FFFF
@loc_C09205:
    sta a:ram_7E1400,x
    lda a:RDMPYL
    ldy z:ram_7E0000
    sty a:WRDIVB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:ram_7E004B
    bvc @loc_C09229
    sta a:ram_7E1500,x
    eor #$FFFF
    sta a:ram_7E1600,x
    inx
    inx
    bne @loc_C091D4
    beq @loc_C09236
@loc_C09229:
    sta a:ram_7E1600,x
    eor #$FFFF
    sta a:ram_7E1500,x
    inx
    inx
    bne @loc_C091D4
@loc_C09236:
    lda z:ram_7E0004
    adc z:ram_7E0006
    sta z:ram_7E0006
    bcc @loc_C09240
    inc z:ram_7E0008
@loc_C09240:
    lda z:ram_7E0007
    sta a:tileStreamList+448,x
    ldy a:RDDIVL
    sty a:WRMPYA
    ldy z:cosScaled
    sty a:WRMPYB
    inc z:ram_7E0000
    ldy z:sinScaled
    lda a:RDMPYL
    sty a:WRMPYB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:ram_7E004B
    bpl @loc_C09267
    eor #$FFFF
@loc_C09267:
    sta a:tileStreamList+256,x
    lda a:RDMPYL
    ldy z:ram_7E0000
    sty a:WRDIVB
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    bit z:ram_7E004B
    bvc @loc_C0928C
    sta a:tileStreamList+320,x
    eor #$FFFF
    sta a:tileStreamList+384,x
    inx
    inx
    cpx z:ram_7E0010
    bcc @loc_C09236
    rts
@loc_C0928C:
    sta a:tileStreamList+384,x
    eor #$FFFF
    sta a:tileStreamList+320,x
    inx
    inx
    cpx z:ram_7E0010
    bcc @loc_C09236
    rts

; Overhead view scale: during scripted flight from autoFlightScale (then x1.5),
; during the spin from its counter, else altitude + 4; then the matrix.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_SetRotationMatrix.
WorldMap_CalcFlatScale:
    sep #$30
    .a8
    .i8
    lda #$00
    xba
    stz z:ram_7E0000
    stz z:ram_7E0001
    lda z:autoFlightActive
    beq @loc_C092CB
    lda z:flightMode
    bit #$06
    bne @loc_C092CB
    lda z:autoFlightScale
    jsr WorldMap_SetRotationMatrix
    rep #$20
    .a16
    lda z:m7Cos
    cmp #$8000
    ror a
    adc z:m7Cos
    sta z:m7Cos
    lda z:m7Sin
    cmp #$8000
    ror a
    adc z:m7Sin
    sta z:m7Sin
    rts
@loc_C092CB:
    lda z:flightSpin
    .a8
    and #$3F
    bne @loc_C092D8
    lda z:flightAltitude
    clc
    adc #$04
    bra WorldMap_SetRotationMatrix
@loc_C092D8:
    eor #$3F
    bit z:flightSpin
    bvs WorldMap_SetRotationMatrix
    lsr a
    lsr a
    sta z:ram_7E0002
    lsr a
    sec
    adc z:ram_7E0002
    bra WorldMap_SetRotationMatrix

; Rotation matrix for scale A: m7Cos = cos * A, m7Sin = sin * A (8x8 multiply,
; signs from matrixSigns); hdmaState = $80 (new data for the NMI).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_SetRotationMatrix:
    tay
    sty a:WRMPYA
    ldx z:cosValue
    stx a:WRMPYB
    nop
    ldx z:cosValue+1
    beq @loc_C092F8
    sty z:ram_7E0000
@loc_C092F8:
    ldx a:RDMPYH
    txa
    ldx z:sinValue
    stx a:WRMPYB
    rep #$20
    .a16
    clc
    adc z:ram_7E0000
    bit z:ram_7E004B
    bpl @loc_C0930E
    eor #$FFFF
    inc a
@loc_C0930E:
    asl a
    sta z:m7Cos
    .i8
    ldx #$00
    stx z:ram_7E0000
    ldx z:sinValue+1
    beq @loc_C0931B
    sty z:ram_7E0000
@loc_C0931B:
    ldx a:RDMPYH
    txa
    clc
    adc z:ram_7E0000
    bit z:ram_7E004B
    bvs @loc_C0932A
    eor #$FFFF
    inc a
@loc_C0932A:
    asl a
    sta z:m7Sin
    ldx #$80
    stx z:hdmaState
    rts

; Sets matrixSigns ($4C) and $4D from the heading quadrant in $01 (bits 0-1).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_SetQuadrantSigns:
    sep #$30
    .a8
    .i8
    lda #$02
    bit z:ram_7E0001
    beq @loc_C09340
    lsr z:ram_7E0001
    bcc @loc_C09356
    bcs @loc_C0935F
@loc_C09340:
    lsr z:ram_7E0001
    bcs @loc_C0934D
    lda #$40
    sta z:matrixSigns
    lda #$00
    sta z:matrixSigns2
    rts
@loc_C0934D:
    lda #$C0
    sta z:matrixSigns
    lda #$80
    sta z:matrixSigns2
    rts
@loc_C09356:
    lda #$80
    sta z:matrixSigns
    lda #$C0
    sta z:matrixSigns2
    rts
@loc_C0935F:
    lda #$00
    sta z:matrixSigns
    lda #$40
    sta z:matrixSigns2
    rts

; Sine and cosine of a 10-bit angle from the quarter-wave table at C0:FD22.
; In: A = angle (16-bit A, X). Out: sinValue/cosValue, x0.625 in sinScaled/
; cosScaled; $01 = quadrant.
WorldMap_LookupSinCos:
    rep #$30
    .a16
    .i16
    sta z:ram_7E0000
    and #$00FF
    asl a
    tay
    eor #$01FE
    inc a
    inc a
    tax
    lda #$0100
    bit z:ram_7E0000
    beq @loc_C09382
    phy
    phx
    ply
    plx
@loc_C09382:
    lda a:$FD22,y
    sta z:sinValue
    lsr a
    lsr a
    adc z:sinValue
    lsr a
    tay
    lda a:$FD22,x
    sta z:cosValue
    lsr a
    lsr a
    adc z:cosValue
    lsr a
    tax
    sep #$10
    .i8
    sty z:sinScaled
    stx z:cosScaled
    rts

; Joy_Poll with D = 0 and DB = 0, saving P, D and DB.
; Entered with A 16-bit, X/Y 16-bit (traced); falls through into the next routine.
Joy_PollSaveRegs:
    php
    phd
    phb
    rep #$20
    .a16
    lda #$0000
    tcd
    sep #$20
    .a8
    pha
    plb
    jsr Joy_Poll
    plb
    pld
    plp
    rts

; Soft reset (L + R + Select + Start on any controller): jsl to the boot code.
Joy_SoftReset:
    clc
    jsl Boot_ResetFar
    .byte $60

; Reads the pads (Joy_ReadHardware) into joypadHeld; a pad word with any of bits
; 0-3 set (not a standard pad) is zeroed; L+R+Select+Start resets. Applies the
; button configs, then packs each pad as A X L R B Y Select Start and ORs the
; newly pressed bits into controllerNewButtons (kept until consumed).
; In: D = 0, 8-bit A. Uses joypadPrevious.
Joy_Poll:
    sep #$20
    .a8
    jsr Joy_ReadHardware
    rep #$20
    .a16
    lda z:joypadHeld
    bit #$000F
    beq @loc_C093C9
    stz z:joypadHeld
@loc_C093C9:
    cmp #$3030
    beq Joy_SoftReset
    lda z:joypadHeld+2
    bit #$000F
    beq @loc_C093D7
    stz z:joypadHeld+2
@loc_C093D7:
    cmp #$3030
    beq Joy_SoftReset
    lda z:joypadHeld+4
    bit #$000F
    beq @loc_C093E5
    stz z:joypadHeld+4
@loc_C093E5:
    cmp #$3030
    beq Joy_SoftReset
    jsr Joy_ApplyButtonConfigs
    lda z:joypadHeld+5
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:joypadHeld+4
    sta z:ram_7E0002
    lda z:joypadHeld+3
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:joypadHeld+2
    sta z:ram_7E0001
    lda z:joypadHeld+1
    lsr a
    lsr a
    lsr a
    lsr a
    ora z:joypadHeld
    sta z:ram_7E0000
    eor z:joypadPrevious
    and z:ram_7E0000
    ora z:controllerNewButtons
    sta z:controllerNewButtons
    lda z:ram_7E0001
    eor z:joypadPrevious+1
    and z:ram_7E0001
    ora z:controllerNewButtons+1
    sta z:controllerNewButtons+1
    lda z:ram_7E0002
    eor z:joypadPrevious+2
    and z:ram_7E0002
    ora z:controllerNewButtons+2
    sta z:controllerNewButtons+2
    lda z:ram_7E0000
    sta z:joypadPrevious
    lda z:ram_7E0001
    sta z:joypadPrevious+1
    lda z:ram_7E0002
    sta z:joypadPrevious+2
    rts

; Applies controllerConfig to each pad that is held (Joy_RemapButtons).
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts.
Joy_ApplyButtonConfigs:
    sep #$30
    .a8
    .i8
    ldx z:controllerConfig
    beq @loc_C0944B
    lda z:joypadHeld+1
    ora z:joypadHeld
    beq @loc_C0944B
    lda z:joypadHeld+1
    ldy z:joypadHeld
    jsr Joy_RemapButtons
    sta z:joypadHeld+1
    sty z:joypadHeld
@loc_C0944B:
    ldx z:controllerConfig+1
    beq @loc_C09460
    lda z:joypadHeld+3
    ora z:joypadHeld+2
    beq @loc_C09460
    lda z:joypadHeld+3
    ldy z:joypadHeld+2
    jsr Joy_RemapButtons
    sta z:joypadHeld+3
    sty z:joypadHeld+2
@loc_C09460:
    ldx z:controllerConfig+2
    beq @loc_C09475
    lda z:joypadHeld+5
    ora z:joypadHeld+4
    beq @loc_C09475
    lda z:joypadHeld+5
    ldy z:joypadHeld+4
    jsr Joy_RemapButtons
    sta z:joypadHeld+5
    sty z:joypadHeld+4
@loc_C09475:
    rts

; Rearranges one pad word by its config byte. In: A = high byte, Y = low byte,
; X = config (bits 6-7, 4-5, 2-3, 0-1 each select a swap). Out: A = high, Y = low.
Joy_RemapButtons:
    sta z:remapPadHigh
    txa
    .a8
    and #$C0
    beq @loc_C0948E
    sta z:remapSwapMask
    tya
    eor z:remapPadHigh
    and z:remapSwapMask
    sta z:remapSwapMask
    eor z:remapPadHigh
    sta z:remapPadHigh
    tya
    eor z:remapSwapMask
    tay
@loc_C0948E:
    txa
    and #$30
    beq @loc_C094B9
    bit #$20
    beq @loc_C094AC
    lda z:remapPadHigh
    and #$C0
    beq @loc_C094A7
    cmp #$C0
    beq @loc_C094A7
    lda z:remapPadHigh
    eor #$C0
    sta z:remapPadHigh
@loc_C094A7:
    txa
    bit #$10
    beq @loc_C094B9
@loc_C094AC:
    tya
    and #$C0
    beq @loc_C094B9
    cmp #$C0
    beq @loc_C094B9
    tya
    eor #$C0
    tay
@loc_C094B9:
    txa
    and #$0C
    beq @loc_C094F8
    bit #$08
    beq @loc_C094E0
    tya
    bit #$40
    beq @loc_C094CD
    bit z:remapPadHigh
    bmi @loc_C094DB
    bpl @loc_C094D1
@loc_C094CD:
    bit z:remapPadHigh
    bpl @loc_C094DB
@loc_C094D1:
    lda z:remapPadHigh
    eor #$80
    sta z:remapPadHigh
    tya
    eor #$40
    tay
@loc_C094DB:
    txa
    bit #$04
    beq @loc_C094F8
@loc_C094E0:
    lda z:remapPadHigh
    bit #$40
    beq @loc_C094EB
    tya
    bmi @loc_C094F8
    bpl @loc_C094EE
@loc_C094EB:
    tya
    bpl @loc_C094F8
@loc_C094EE:
    lda z:remapPadHigh
    eor #$40
    sta z:remapPadHigh
    tya
    eor #$80
    tay
@loc_C094F8:
    txa
    and #$03
    beq @loc_C09519
    lsr a
    bcc @loc_C0950A
    lda z:remapPadHigh
    bit #$03
    beq @loc_C0950A
    eor #$03
    sta z:remapPadHigh
@loc_C0950A:
    txa
    bit #$02
    beq @loc_C09519
    lda z:remapPadHigh
    bit #$0C
    beq @loc_C09519
    eor #$0C
    sta z:remapPadHigh
@loc_C09519:
    lda z:remapPadHigh
    rts

; Reads the pads through CF:FE00 (multitap aware). Without a multitap, a third
; controller that had characters is dropped: controllerCharMask+2 = 0, the first
; actor's controllerMask / $8C cleared, and C0:BDBB if no controller drives any.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Joy_ReadHardware:
    php
    jsl Joy_ReadMultitap
    plp
    .a8
    and #$FF
    beq @loc_C09527
@loc_C09526:
    rts
@loc_C09527:
    lda z:controllerCharMask+2
    beq @loc_C09526
    stz z:controllerCharMask+2
    and #$06
    xba
    phb
    lda #$7E
    pha
    plb
    rep #$10
    .i16
    lda #$00
    tax
    stz a:.loword(actors+Actor::controllerMask),x
    stz a:.loword(actors+Actor::heldControllerMask),x
    plb
    lda z:controllerCharMask+1
    ora z:controllerCharMask
    bne @loc_C09526
    sep #$30
    .i8
    ldx #$00
    jsl Controller_ToggleCharacterFar
    rts

; Shadow window set-up: builds the 16-line shape at $1832 from the table at
; C0:96E2, list headers at $1830/$1850, DMA channel 7 from C0:9594.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_InitShadowWindow:
    sep #$30
    .a8
    .i8
    lda #$00
    sta z:shadowWindowState
    sta a:W12SEL
    ldx #$00
    ldy #$00
@loc_C0955D:
    lda a:.loword(WorldMap_ShadowScaleTables),y
    sta z:ram_7E0000
    ora #$80
    sta a:shadowWindowLines+3,x
    lda #$80
    sec
    sbc z:ram_7E0000
    sta a:shadowWindowLines+2,x
    inx
    inx
    iny
    cpx #$20
    bcc @loc_C0955D
    lda #$01
    sta a:shadowWindowLines
    sta a:shadowWindowLines+32
    lda #$00
    sta a:shadowWindowLines+1
    sta a:shadowWindowLines+33
    ldx #$00
@loc_C09588:
    lda a:.loword(WorldMap_ShadowHdmaParams),x
    sta a:DMAP7,x
    inx
    cpx #$08
    bcc @loc_C09588
    rts

; DMA channel 7 register values for the shadow window (8 bytes).
WorldMap_ShadowHdmaParams:
    .byte $41, $26, $20, $18, $00, $00, $00, $00

WorldMap_UnusedBytes2:
    .byte $00, $00, $00, $00

; Shadow under Flammie in the perspective view: window table sized by the
; altitude (none above $70), wobbling with Up/Down, from the shape tables at
; C0:96B2-983A; sets shadowWindowState = 1. Skipped overhead, in scripted flight.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UpdateShadowWindow:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:flightView
    bpl @loc_C095A9
@loc_C095A8:
    rts
@loc_C095A9:
    lda z:autoFlightActive
    bne @loc_C095A8
    ldx z:shadowWindowState
    bne @loc_C095A8
    lda #shadowWindowLines
    sta a:shadowHdmaTable+1
    sta a:shadowHdmaTable+4
    lda #shadowWindowLines+2
    sta a:shadowHdmaTable+7
    lda #.loword(WorldMap_ShadowScaleTables)
    sta z:ram_7E0012
    sep #$20
    .a8
    lda z:joypadHeld+1
    and #$03
    bne @loc_C095E3
    lda z:joypadHeld+1
    and #$0C
    beq @loc_C095E3
    rep #$20
    .a16
    lda z:frameCounter
    asl a
    asl a
    and #$0020
    clc
    adc z:ram_7E0012
    sta z:ram_7E0012
    sep #$20
    .a8
@loc_C095E3:
    lda z:flightAltitude
    cmp #$70
    bcs @loc_C095A8
    lsr a
    lsr a
    sec
    sbc #$04
    tax
    cpx #$18
    bcc @loc_C095F5
    ldx #$17
@loc_C095F5:
    lda a:.loword(WorldMap_ShadowLineByAltitude),x
    sta z:shadowLine
    txa
    cmp #$10
    bcc @loc_C09602
    lda #$0F
    tax
@loc_C09602:
    asl a
    asl a
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    adc #.loword(WorldMap_ShadowWidthTables)
    sta z:ram_7E000E
    sep #$20
    .a8
    lda #$00
    sta z:shadowLineHigh
    lda #$00
    sta a:shadowHdmaTable+9
    lda #$91
    sta a:shadowHdmaTable+6
    lda #$7F
    sta a:shadowHdmaTable
    lda z:shadowLine
    sec
    sbc #$8F
    sta a:shadowHdmaTable+3
    lda #$20
    sta a:A1TL7
    lda #$01
    sta z:shadowWindowState
    sep #$30
    lda z:joypadHeld+1
    tay
    and #$03
    tax
    lda z:moveDirection
    cmp #$04
    bne @loc_C0964E
    rep #$20
    .a16
    lda z:ram_7E0012
    clc
    adc #$0010
    sta z:ram_7E0012
@loc_C0964E:
    rep #$20
    lda #.loword(WorldMap_ShadowCentreTables)
    cpx #$00
    beq @loc_C09661
    lda #.loword(WorldMap_ShadowCentreTables+$10)
    cpx #$02
    beq @loc_C09661
    lda #.loword(WorldMap_ShadowCentreTables+$20)
@loc_C09661:
    sta z:ram_7E0010
    lda #shadowWindowLines+2
    sta z:ram_7E000C
    lda #$0001
    ldy #$20
@loc_C0966D:
    sta (ram_7E000C),y
    dey
    dey
    bpl @loc_C0966D
    stz z:ram_7E0006
    sep #$20
    .a8
@loc_C09677:
    ldy z:ram_7E0006
    lda (ram_7E000E),y
    beq @loc_C096A9
    tax
    lda (ram_7E0012),y
    sta a:WRMPYA
    stx a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYL
    asl a
    lda a:RDMPYH
    rol a
    sta z:ram_7E0000
    clc
    adc (ram_7E0010),y
    xba
    lda (ram_7E0010),y
    sec
    sbc z:ram_7E0000
    rep #$20
    .a16
    ldy #$00
    sta (ram_7E000C),y
    sep #$20
    .a8
    inc z:ram_7E000C
    inc z:ram_7E000C
@loc_C096A9:
    inc z:ram_7E0006
    lda z:ram_7E0006
    cmp #$10
    bcc @loc_C09677
    rts

WorldMap_ShadowCentreTables:
    .byte $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80
    .byte $70, $72, $74, $76, $78, $7A, $7C, $7E, $80, $82, $84, $85, $87, $88, $89, $8A
    .byte $90, $8E, $8C, $8A, $88, $86, $84, $82, $80, $7E, $7D, $7B, $7A, $78, $77, $75

WorldMap_ShadowScaleTables:
    .byte $02, $03, $05, $04, $07, $0A, $05, $08, $0A, $0C, $0E, $03, $03, $02, $02, $01
    .byte $01, $02, $02, $03, $03, $0E, $0C, $0A, $08, $05, $0A, $07, $04, $05, $03, $02
    .byte $01, $03, $05, $04, $05, $08, $05, $06, $08, $0A, $0B, $03, $03, $02, $02, $01
    .byte $01, $02, $02, $03, $03, $0B, $0A, $08, $06, $05, $08, $05, $04, $05, $03, $01

WorldMap_ShadowLineByAltitude:
    .byte $97, $A6, $AC, $B1, $B5, $B9, $BD, $C1, $C4, $C8, $CB, $CF
    .byte $D2, $D5, $D7, $D9, $DB, $DD, $DF, $E1, $E3, $E5, $E7, $E9

WorldMap_ShadowWidthTables:
    .byte $A4, $00, $00, $AA, $00, $00, $B0, $00, $B4, $00, $B8, $00, $BC, $00, $C0, $C4
    .byte $A0, $00, $00, $A6, $00, $00, $AC, $00, $B0, $00, $B4, $B6, $00, $BA, $BD, $C0
    .byte $9C, $00, $00, $A2, $00, $A6, $00, $AB, $AE, $00, $B3, $B5, $00, $B8, $B9, $BA
    .byte $98, $00, $9C, $00, $A0, $00, $A2, $A4, $00, $A8, $AA, $00, $AE, $B0, $B2, $B5
    .byte $94, $96, $00, $9A, $9C, $00, $A0, $A3, $00, $A6, $A8, $00, $AB, $AC, $AE, $B0
    .byte $90, $92, $00, $96, $98, $00, $9C, $9E, $00, $A1, $A2, $00, $A6, $A8, $AA, $AC
    .byte $8C, $00, $90, $91, $00, $95, $97, $9A, $00, $9E, $A0, $A2, $A3, $A4, $A6, $A8
    .byte $8A, $00, $8E, $90, $00, $94, $96, $98, $00, $9B, $9D, $9F, $A0, $A1, $A3, $A4
    .byte $88, $89, $00, $8C, $8D, $8F, $90, $00, $96, $98, $99, $9C, $9D, $9E, $9F, $A0
    .byte $86, $87, $00, $8A, $8B, $8C, $8E, $00, $92, $93, $95, $97, $98, $9A, $9B, $9C
    .byte $83, $84, $85, $00, $88, $89, $8A, $8B, $8C, $8E, $90, $91, $92, $94, $95, $96
    .byte $80, $81, $82, $00, $84, $85, $86, $87, $88, $89, $8A, $8B, $8C, $8D, $8E, $90
    .byte $7C, $7D, $7D, $7E, $7F, $7F, $80, $81, $82, $82, $83, $84, $85, $85, $86, $88
    .byte $78, $79, $7A, $7B, $7C, $7D, $7E, $7E, $7F, $7F, $80, $80, $81, $82, $83, $84
    .byte $70, $71, $72, $73, $74, $75, $76, $77, $78, $79, $7A, $7B, $7C, $7D, $7E, $7F
    .byte $70, $71, $72, $73, $74, $75, $76, $77, $78, $79, $7A, $7B, $7C, $7D, $7E, $7F

; Unpacks the world map row and column requested this frame (for the NMI).
; Entered with A 16-bit, X/Y 8-bit (traced); ends with jmp WorldMap_PrepareColumn.
WorldMap_PrepareLineUploads:
    jsr WorldMap_PrepareRow
    jmp WorldMap_PrepareColumn

; NMI part: when the frame is finished (nmiRequest bit 7), uploads the prepared
; Mode 7 column and row.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_NmiUploadLines:
    sep #$20
    .a8
    bit z:nmiRequest
    bpl @loc_C0984C
    jsr WorldMap_UploadColumn
    jmp WorldMap_UploadRow
@loc_C0984C:
    rts

; Uploads the prepared column ($0B80, 128 bytes, VRAM increment 128) to
; columnUploadVram when columnDrawRequest = $FF.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UploadColumn:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:columnDrawRequest
    bmi @loc_C09856
    rts
@loc_C09856:
    ldx #$00
    stx z:columnDrawRequest
    ldx #$03
    stx a:VMAIN
    lda #$1800
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0B80
    sta a:A1TL7
    lda z:columnUploadVram
    sta a:VMADDL
    lda #$0080
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    rts

; Uploads the prepared row from bank $7F (rowUploadSource) to rowUploadVram,
; in two parts where it wraps at 128 tiles, when rowDrawRequest = $FF.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_UploadRow:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:rowDrawRequest
    bmi @loc_C0988A
    rts
@loc_C0988A:
    ldx #$00
    stx z:rowDrawRequest
    ldx #$00
    stx a:VMAIN
    lda #$1800
    sta a:DMAP7
    ldx #$7F
    stx a:A1B7
    lda z:rowUploadSource
    sta a:A1TL7
    lda z:rowUploadVram
    sta a:VMADDL
    and #$007F
    eor #$007F
    inc a
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    cmp #$0080
    bne @loc_C098BD
    rts
@loc_C098BD:
    eor #$007F
    inc a
    sta a:DASL7
    lda z:rowUploadVram
    and #$3F80
    sta a:VMADDL
    lda z:rowUploadSource
    and #$01FF
    cmp #$0180
    bcc @loc_C098DE
    lda z:rowUploadSource
    and #$FE00
    sta a:A1TL7
@loc_C098DE:
    ldx #$80
    stx a:MDMAEN
    rts

; Row request 1/2: unpacks the world map row 63 below / 64 above the position
; into the ring at 7F:0000, sets rowUploadSource/Vram, rowDrawRequest = $FF.
; Entered with A 16-bit, X/Y 8-bit (traced); ends with bra @loc_C098FC.
WorldMap_PrepareRow:
    sep #$10
    .i8
    rep #$20
    .a16
    ldx z:rowDrawRequest
    bne @loc_C098ED
@loc_C098EC:
    rts
@loc_C098ED:
    bmi @loc_C098EC
    cpx #$01
    bne @loc_C09931
    lda z:flightY
    lsr a
    lsr a
    lsr a
    clc
    adc #$003F
@loc_C098FC:
    pha
    jsr WorldMap_UnpackRow
    rep #$20
    pla
    xba
    asl a
    and #$FE00
    sta z:rowUploadSource
    lda z:flightX
    lsr a
    lsr a
    lsr a
    sec
    sbc #$0040
    and #$01FF
    ora z:rowUploadSource
    sta z:rowUploadSource
    and #$007F
    sta z:rowUploadVram
    lda z:rowUploadSource
    lsr a
    lsr a
    and #$3F80
    ora z:rowUploadVram
    sta z:rowUploadVram
    sep #$10
    ldx #$FF
    stx z:rowDrawRequest
    rts
@loc_C09931:
    lda z:flightY
    lsr a
    lsr a
    lsr a
    sec
    sbc #$0040
    bra @loc_C098FC

; Column request 1/2: gathers the 128 tiles of the column 63 right / 64 left
; from the ring (stride $200) into $0B80, columnUploadVram, columnDrawRequest = $FF.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_PrepareColumn:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx z:columnDrawRequest
    bne @loc_C09945
@loc_C09944:
    rts
@loc_C09945:
    bmi @loc_C09944
    cpx #$01
    bne @loc_C09956
    lda z:flightX
    lsr a
    lsr a
    lsr a
    clc
    adc #$003F
    bra @loc_C0995F
@loc_C09956:
    lda z:flightX
    lsr a
    lsr a
    lsr a
    sec
    sbc #$0040
@loc_C0995F:
    and #$01FF
    sta z:ram_7E0000
    and #$007F
    sta z:columnUploadVram
    sep #$30
    .a8
    lda #$7F
    sta z:ram_7E0002
    ldx #$00
@loc_C09971:
    lda [ram_7E0000]
    sta a:ram_7E0B80,x
    lda z:ram_7E0001
    clc
    adc #$02
    sta z:ram_7E0001
    inx
    bpl @loc_C09971
    ldx #$FF
    stx z:columnDrawRequest
    rts

; Copies WorldMap_RowUnpacker (64 bytes) to RAM $0B00.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_InstallUnpacker:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx #$3E
@loc_C0998B:
    lda a:.loword(WorldMap_RowUnpacker),x
    sta a:ram_7E0B00,x
    dex
    dex
    bpl @loc_C0998B
    rts

; Draws the first view: installs the unpacker, unpacks and uploads 128 rows
; around the position, then scrolls the sky 64 steps to fill both sky layers.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
WorldMap_DrawInitialView:
    rep #$20
    .a16
    sep #$10
    .i8
    jsr WorldMap_InstallUnpacker
    ldx #$80
    lda z:flightY
    pha
@loc_C099A2:
    phx
    ldy #$02
    sty z:rowDrawRequest
    jsr WorldMap_PrepareRow
    jsr WorldMap_UploadRow
    rep #$20
    sep #$10
    plx
    lda z:flightY
    clc
    adc #$0008
    sta z:flightY
    dex
    bne @loc_C099A2
    pla
    sta z:flightY
    lda z:flightHeading
    sec
    sbc #$0100
    and #$03FF
    sta z:flightHeading
    ldx #$40
    stx z:ram_7E0011
@loc_C099CF:
    rep #$20
    sep #$10
    lda #$0004
    clc
    adc z:flightHeading
    and #$03FF
    sta z:flightHeading
    ldy #$04
    ldx #$00
    jsr WorldMap_ScrollSky
    rep #$20
    sep #$10
    jsr WorldMap_UploadSkyColumns
    sep #$20
    .a8
    dec z:ram_7E0011
    bne @loc_C099CF
    rts

; Unpacks world map row A (9 bits) into the ring at 7F:(row & $7F) << 9 and
; falls into WorldMap_UnpackRowAt. Sets D = $0B00; returns with D = 0.
; Entered with A 16-bit, X/Y 8-bit (traced); falls through into the next routine.
WorldMap_UnpackRow:
    rep #$30
    .a16
    .i16
    and #$01FF
    tay
    lda #$0B00
    tcd
    tya
    xba
    asl a
    and #$FE00
    sta a:WMADDL

; Unpacks world map row Y through WMDATA: source pointer from C6:8000 + 2 * row,
; bank $C6/$C7 from the bit table at C6:7FC0, patches the two lda operands of
; the RAM unpacker (D = $0B00) and calls it with X = 511.
; In: D = $0B00, WMADDL set, 16-bit A/X/Y. Out: D = 0.
WorldMap_UnpackRowAt:
    tya
    asl a
    tax
    lda f:WorldMap_RowPointers,x
    tax
    .a16
    and #$FF00
    sta z:<ram_7E0B01
    sta z:<ram_7E0B17
    txa
    and #$00FF
    sta z:<ram_7E0B3A
    tya
    lsr a
    lsr a
    lsr a
    tax
    sep #$30
    .a8
    .i8
    lda #$01
    sta a:WMADDH
    lda f:WorldMap_RowBanks,x
    sta z:<ram_7E0B3C
    tya
    and #$07
    tax
    bne @loc_C09A37
    lda z:<ram_7E0B3C
    bra @loc_C09A3D
@loc_C09A37:
    lda z:<ram_7E0B3C
@loc_C09A39:
    lsr a
    dex
    bne @loc_C09A39
@loc_C09A3D:
    and #$01
    ora #$C6
    sta z:<ram_7E0B3E
    sep #$30
    lda z:<ram_7E0B3E
    phb
    pha
    plb
    rep #$10
    .i16
    ldy z:<ram_7E0B3A
    ldx #$01FF
    stz z:<ram_7E0B3B
    jsr $0B00
    sep #$20
    plb
    rep #$20
    .a16
    lda #$0000
    tcd
    rts

; World map row unpacker; this copy is never run, it runs at RAM $0B00. Byte
; < $C0 = literal, else (b & $3F) + 1 copies of the next byte, to WMDATA.
; The two lda operands ($8400) are patched by WorldMap_UnpackRowAt.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
WorldMap_RowUnpacker:
    lda a:$8400,y
    .a8
    cmp #$C0
    bcs @loc_C09A71
    sta f:WMDATA
    iny
    dex
    bpl WorldMap_RowUnpacker
    bmi @loc_C09A90
@loc_C09A71:
    and #$3F
    sta z:$3A
    iny
    lda a:$8400,y
    iny
    phy
    ldy z:$3A
@loc_C09A7D:
    sta f:WMDATA
    dey
    bpl @loc_C09A7D
    ply
    rep #$20
    .a16
    txa
    clc
    sbc z:$3A
    tax
    sep #$20
    .a8
    bpl WorldMap_RowUnpacker
@loc_C09A90:
    rts

; DMA of the OAM buffer ($0800, 544 bytes) to OAM.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Oam_UploadAll:
    sep #$10
    .i8
    rep #$20
    .a16
    lda #$0000
    sta a:OAMADDL
    lda #$0800
    sta a:A1TL7
    lda #$0400
    sta a:DMAP7
    ldx #$00
    stx a:A1B7
    lda #$0220
    sta a:DASL7
    ldx #$80
    stx a:MDMAEN
    rts

; Draws Flammie in the perspective view (6 sprite blocks, half on even and half
; on odd frames so each block gets the same OAM slots) from the pose and turn;
; overhead view -> WorldMap_DrawFlammieOverhead; party draw while flying to a
; target; hidden when flightFrozen.
; Entered with A 16-bit, X/Y 8-bit (traced); ends with jmp Oam_HideRest.
WorldMap_DrawFlammie:
    sep #$30
    .a8
    .i8
    lda z:autoFlightActive
    beq @loc_C09AD0
    lda z:flightMode
    bit #$06
    bne @loc_C09AD0
    lsr a
    bcs @loc_C09ACA
    jmp WorldMap_DrawPartyFlying
@loc_C09ACA:
    rts
@loc_C09ACB:
    stz z:oamIndex
    brl Oam_HideRest
@loc_C09AD0:
    lda z:flightFrozen
    bne @loc_C09ACB
    ldx z:turnDirection
    cpx z:shownTurnDirection
    beq @loc_C09AE1
    stx z:shownTurnDirection
    jsr WorldMap_SelectFlammiePose
    bra @loc_C09AE4
@loc_C09AE1:
    jsr WorldMap_AnimateFlammie
@loc_C09AE4:
    lda z:flightView
    bpl @loc_C09AEB
    jmp WorldMap_DrawFlammieOverhead
@loc_C09AEB:
    lda z:moveDirection
    and #$04
    beq @loc_C09AF3
    bra @loc_C09B27
@loc_C09AF3:
    lda z:turnDirection
    beq @loc_C09AFB
    bpl @loc_C09B03
    bmi @loc_C09AFF
@loc_C09AFB:
    lda #$00
    bra @loc_C09B05
@loc_C09AFF:
    lda #$02
    bra @loc_C09B05
@loc_C09B03:
    lda #$04
@loc_C09B05:
    sta z:ram_7E0010
    lda z:frameCounter
    lsr a
    bcs @loc_C09B1E
    lda #$00
    sta z:oamIndex
    sta z:oamIndex+1
    jsr WorldMap_DrawFlammiePart5
    jsr WorldMap_DrawFlammiePart4
    jsr WorldMap_DrawFlammiePart3
    jmp WorldMap_DrawFlammiePart2
@loc_C09B1E:
    jsr WorldMap_DrawFlammiePart1
    jsr WorldMap_DrawFlammiePart0
    jmp Oam_HideRest
@loc_C09B27:
    lda #$06
    sta z:ram_7E0010
    lda z:frameCounter
    lsr a
    bcc @loc_C09B3C
    lda #$00
    sta z:oamIndex
    sta z:oamIndex+1
    jsr WorldMap_DrawFlammiePart0
    jmp WorldMap_DrawFlammiePart1
@loc_C09B3C:
    jsr WorldMap_DrawFlammiePart2
    jsr WorldMap_DrawFlammiePart3
    jsr WorldMap_DrawFlammiePart4
    jsr WorldMap_DrawFlammiePart5
    jmp Oam_HideRest

; Flammie sprite block 0 (animation slot $0A40). In: $10 = pose offset.
WorldMap_DrawFlammiePart0:
    rep #$20
    .a16
    lda #$F0F4
    sta z:ram_7E0008
    ldy z:ram_7E0010
    lda a:.loword(WorldMap_FlammieFramePtrs),y
    .i8
    ldy #$00
    bra WorldMap_DrawFlammiePartAt

; Flammie sprite block 3.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawFlammiePartAt.
WorldMap_DrawFlammiePart3:
    rep #$20
    .a16
    lda #$F8F8
    sta z:ram_7E0008
    ldy z:ram_7E0010
    lda a:.loword(WorldMap_FlammieFramePtrs+$18),y
    .i8
    ldy #$03
    bra WorldMap_DrawFlammiePartAt

; Flammie sprite block 4.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawFlammiePartAt.
WorldMap_DrawFlammiePart4:
    rep #$20
    .a16
    lda #$F8F8
    sta z:ram_7E0008
    ldy z:ram_7E0010
    lda a:.loword(WorldMap_FlammieFramePtrs+$20),y
    .i8
    ldy #$04
    bra WorldMap_DrawFlammiePartAt

; Flammie sprite block 1 (two frames, alternating every 4 frames).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_PickFlammieFrame.
WorldMap_DrawFlammiePart1:
    rep #$20
    .a16
    lda #$F6F0
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @loc_C09B89
    lda #$F0F0
@loc_C09B89:
    sta z:ram_7E0008
    ldy z:ram_7E0010
    lda a:.loword(WorldMap_FlammieFramePtrs+$08),y
    ldx #$01
    sta z:ram_7E0000
    lda z:frameCounter
    lsr a
    lsr a
    bra WorldMap_PickFlammieFrame

; Flammie sprite block 2 (alternates every 4 frames while Up/Down is held).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp WorldMap_PutSpriteBlock.
WorldMap_DrawFlammiePart2:
    rep #$20
    .a16
    lda #$F0F0
    sta z:ram_7E0008
    ldy z:ram_7E0010
    lda a:.loword(WorldMap_FlammieFramePtrs+$10),y
    .i8
    ldx #$02
    sta z:ram_7E0000
    txy
    lda z:joypadHeld+1
    and #$000C
    beq WorldMap_LoadFlammieFrame
    lda z:frameCounter
    lsr a
    lsr a

; Shared tail: Y = A & 2 (picks the first or second frame word), then WorldMap_LoadFlammieFrame.
WorldMap_PickFlammieFrame:
    .a16
    and #$0002
    tay

; Shared tail: A = frame word ($00),y, Y = slot (from X), then WorldMap_DrawFlammiePartAt.
WorldMap_LoadFlammieFrame:
    lda (ram_7E0000),y
    txy

; Common tail: position from the slot's frame (C0:9CD9) and offset ($0A46+Y),
; then WorldMap_PutSpriteBlock. In: A = frame data pointer, Y = slot.
WorldMap_DrawFlammiePartAt:
    sta z:ram_7E0000
    sep #$20
    .a8
    ldx a:flammieAnim,y
    lda a:.loword(WorldMap_FlammieBobTable),x
    clc
    adc #$50
    sec
    sbc z:roamerContact
    clc
    adc z:ram_7E0009
    sta z:ram_7E0009
    lda a:flammieOffset,y
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @loc_C09BE4
    sec
    sbc #$80
    cmp #$80
    ror a
    clc
    adc #$80
@loc_C09BE4:
    clc
    adc z:ram_7E0008
    sta z:ram_7E0008
    stz z:ram_7E0012
    jmp WorldMap_PutSpriteBlock

; Flammie sprite block 5 (frame chosen by the slot-5 counter, table C0:9C1B).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawFlammiePartAt.
WorldMap_DrawFlammiePart5:
    rep #$20
    .a16
    ldy z:ram_7E0010
    lda a:.loword(WorldMap_FlammieFramePtrs+$28),y
    sta z:ram_7E0000
    ldx a:flammieAnim+5
    lda a:.loword(WorldMap_FlammiePart5Frames),x
    asl a
    and #$0007
    tay
    lda #$F4FC
    .i8
    cpy #$00
    beq @loc_C09C13
    lda #$FCFC
    cpy #$02
    beq @loc_C09C13
    lda #$FCFC
@loc_C09C13:
    sta z:ram_7E0008
    lda (ram_7E0000),y
    ldy #$05
    bra WorldMap_DrawFlammiePartAt

WorldMap_FlammiePart5Frames:
    .byte $02, $01, $01, $01, $00, $00, $00, $00, $00, $01, $01, $01, $02, $02, $02, $02

; Writes a block of 8x8 sprites to oamBuffer at oamIndex. In: ($00) = block data
; (first byte: width in the low nibble, rows in the high nibble; then 2-byte
; tile/attribute words), $08/$09 = x/y of the top left. Width 4 skews rows by $12.
WorldMap_PutSpriteBlock:
    sep #$30
    .a8
    .i8
    stz z:ram_7E0013
    ldy #$00
    lda z:ram_7E0008
    sta z:ram_7E000D
    lda z:ram_7E0009
    sta z:ram_7E000E
    lda (ram_7E0000),y
    pha
    and #$0F
    sta z:ram_7E000A
    sta z:ram_7E000C
    cmp #$04
    bne @loc_C09C54
    lda z:ram_7E0012
    sta z:ram_7E0013
    asl a
    eor #$FF
    sec
    adc z:ram_7E0009
    sta z:ram_7E0009
    sta z:ram_7E000E
@loc_C09C54:
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:ram_7E000B
    iny
    ldx z:oamIndex
@loc_C09C5E:
    rep #$20
    .a16
    lda z:ram_7E0008
    sta a:oamBuffer,x
    lda (ram_7E0000),y
    sta a:oamBuffer+2,x
    inx
    inx
    inx
    inx
    sep #$20
    .a8
    iny
    iny
    lda z:ram_7E0008
    clc
    adc #$08
    sta z:ram_7E0008
    lda z:ram_7E0013
    beq @loc_C09C8F
    clc
    adc z:ram_7E0009
    sta z:ram_7E0009
    lda z:ram_7E000C
    cmp #$03
    bne @loc_C09C8F
    lda z:ram_7E0013
    clc
    adc z:ram_7E0009
    sta z:ram_7E0009
@loc_C09C8F:
    dec z:ram_7E000C
    bne @loc_C09C5E
    lda z:ram_7E000D
    sta z:ram_7E0008
    lda z:ram_7E000A
    sta z:ram_7E000C
    lda z:ram_7E000E
    clc
    adc #$08
    sta z:ram_7E000E
    sta z:ram_7E0009
    dec z:ram_7E000B
    bne @loc_C09C5E
    stx z:oamIndex
    rts

; Hides all 128 sprites, clears the high table, uploads OAM, oamIndex = 0 and sets
; the Flammie pose.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp WorldMap_SetFlammiePoseNow.
Oam_ClearAndUpload:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$E0FF
@loc_C09CB3:
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    cpx #$0200
    bcc @loc_C09CB3
    sep #$30
    .a8
    .i8
    ldx #$3F
    lda #$00
@loc_C09CC5:
    sta a:oamHighBuffer,x
    dex
    bpl @loc_C09CC5
    jsr Oam_UploadAll
    sep #$20
    lda #$00
    sta z:oamIndex
    sta z:oamIndex+1
    jmp WorldMap_SetFlammiePoseNow

WorldMap_FlammieBobTable:
    .byte $00, $04, $06, $08, $09, $08, $06, $04, $00, $FC, $FA, $F8, $F7, $F8, $FA, $FC

WorldMap_FlammieAnimStart:
    .byte $00, $09, $0A, $0B, $0C, $0D

; Sprite set-up: clears OAM, initial animation counters $0A40-$0A45, no turn.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_InitFlammieSprite:
    jsr Oam_ClearAndUpload
    sep #$10
    .i8
    rep #$20
    .a16
    ldx #$00
@loc_C09CF8:
    lda a:.loword(WorldMap_FlammieAnimStart),x
    sta a:flammieAnim,x
    inx
    inx
    cpx #$06
    bcc @loc_C09CF8
    lda #$0000
    sta z:turnDirection
    rts

; Moves the six sprite block offsets ($0A46) 2 px a step toward the pose's targets
; ($0A4C); every 4 (6 when not moving) frames advances the animation counters.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_AnimateFlammie:
    sep #$30
    .a8
    .i8
    lda z:frameCounter
    sta a:WRDIVL
    stz a:WRDIVH
    ldx #$04
    lda z:joypadHeld+1
    and #$0C
    bne @loc_C09D1E
    ldx #$06
@loc_C09D1E:
    stx a:WRDIVB
    ldx #$05
@loc_C09D23:
    lda a:flammieOffset,x
    cmp a:flammieTarget,x
    beq @loc_C09D46
    bcc @loc_C09D39
    sbc #$02
    cmp a:flammieTarget,x
    bcs @loc_C09D43
    lda a:flammieTarget,x
    bra @loc_C09D43
@loc_C09D39:
    adc #$02
    cmp a:flammieTarget,x
    bcc @loc_C09D43
    lda a:flammieTarget,x
@loc_C09D43:
    sta a:flammieOffset,x
@loc_C09D46:
    dex
    bpl @loc_C09D23
    lda a:RDMPYL
    beq @loc_C09D4F
    rts
@loc_C09D4F:
    lda a:flammieAnim
    inc a
    and #$0F
    sta a:flammieAnim
    ldx #$05
@loc_C09D5A:
    lda a:flammieAnim,x
    dec a
    and #$0F
    sta a:flammieAnim,x
    dex
    bne @loc_C09D5A
    rts

; Selects the pose and puts the blocks there at once.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_SetFlammiePoseNow:
    jsr WorldMap_SelectFlammiePose
    sep #$30
    .a8
    .i8
    ldx #$05
@loc_C09D6E:
    lda a:flammieTarget,x
    sta a:flammieOffset,x
    dex
    bpl @loc_C09D6E
    rts

; Selects the pose targets ($0A4C-$0A51) from the table at C0:9DC5 by view and
; turn direction (straight, left, right); the overhead view also moves the blocks.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra @loc_C09D99.
WorldMap_SelectFlammiePose:
    sep #$30
    .a8
    .i8
    ldx z:shownTurnDirection
    cpx #$00
    beq @loc_C09D8F
    lda z:moveDirection
    and #$04
    cmp #$04
    txa
    bcc @loc_C09D8B
    eor #$FE
@loc_C09D8B:
    bmi @loc_C09DB9
    bra @loc_C09DAD
@loc_C09D8F:
    sep #$30
    ldx #$05
    lda z:flightView
    bpl @loc_C09D99
    ldx #$17
@loc_C09D99:
    ldy #$05
@loc_C09D9B:
    lda a:.loword(WorldMap_FlammiePoseTable),x
    sta a:flammieTarget,y
    bit z:flightView
    bpl @loc_C09DA8
    sta a:flammieOffset,y
@loc_C09DA8:
    dex
    dey
    bpl @loc_C09D9B
    rts
@loc_C09DAD:
    sep #$30
    ldx #$0B
    lda z:flightView
    bpl @loc_C09D99
    ldx #$1D
    bra @loc_C09D99
@loc_C09DB9:
    sep #$30
    ldx #$11
    lda z:flightView
    bpl @loc_C09D99
    ldx #$23
    bra @loc_C09D99

WorldMap_FlammiePoseTable:
    .byte $80, $80, $80, $80, $80, $80
    .byte $8C, $80, $7C, $7A, $78, $76
    .byte $74, $80, $84, $86, $88, $8A
    .byte $80, $80, $80, $80, $80, $80
    .byte $82, $81, $80, $80, $81, $82
    .byte $7E, $7F, $80, $80, $7F, $7E

; Hides the sprites from oamIndex to the end of oamBuffer (Y = $E0).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
Oam_HideRest:
    rep #$20
    .a16
    sep #$10
    .i8
    ldx z:oamIndex
@loc_C09DEF:
    lda #$E0FF
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    bne @loc_C09DEF
    rts

; Flying to a target with the party drawn: advances the party frame every 4
; frames (partyFlyFrame 0, $30, $60, $90) and draws the members (DB = $7E).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_DrawPartyFlying:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda z:frameCounter
    and #$03
    bne @loc_C09E18
    lda z:partyFlyFrame
    clc
    adc #$30
    cmp #$C0
    bcc @loc_C09E16
    lda #$00
@loc_C09E16:
    sta z:partyFlyFrame
@loc_C09E18:
    lda #$E7
    sta z:$9D
    stz z:oamIndex
    stz z:oamIndex+1
    jsr WorldMap_DrawPartyMembers
    plb
    rts

; Draws the party members that are present (actor byte 0 positive) around the
; screen centre: one centred, two side by side, or three.
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
WorldMap_DrawPartyMembers:
    lda a:.loword(actors+Actor::slotState)
    beq @loc_C09E45
    bmi @loc_C09E45
    lda a:.loword(actors+$200+Actor::slotState)
    beq @loc_C09E3C
    bmi @loc_C09E3C
    lda a:.loword(actors+$400+Actor::slotState)
    beq @loc_C09E61
    bmi @loc_C09E61
    bra @loc_C09E76
@loc_C09E3C:
    lda a:.loword(actors+$400+Actor::slotState)
    beq @loc_C09E55
    bmi @loc_C09E55
    bra @loc_C09E68
@loc_C09E45:
    lda a:.loword(actors+$200+Actor::slotState)
    beq @loc_C09E5D
    bmi @loc_C09E5D
    lda a:.loword(actors+$400+Actor::slotState)
    beq @loc_C09E59
    bmi @loc_C09E59
    bra @loc_C09E6F
@loc_C09E55:
    .a8
    lda #$00
    bra WorldMap_DrawPartyMemberCentre
@loc_C09E59:
    lda #$10
    bra WorldMap_DrawPartyMemberCentre
@loc_C09E5D:
    lda #$20
    bra WorldMap_DrawPartyMemberCentre
@loc_C09E61:
    lda #$10
    xba
    lda #$00
    bra @loc_C09E78
@loc_C09E68:
    lda #$20
    xba
    lda #$00
    bra @loc_C09E78
@loc_C09E6F:
    lda #$20
    xba
    lda #$10
    bra @loc_C09E78
@loc_C09E76:
    bra WorldMap_DrawThreePartyMembers
@loc_C09E78:
    rep #$20
    .a16
    pha
    jsr WorldMap_DrawPartyMemberCentre
    rep #$20
    pla
    xba
    and #$00FF
    clc
    adc z:partyFlyFrame
    .i16
    ldx #$0080
    ldy #$0090
    jsr WorldMap_DrawPartySprite
    sep #$20
    .a8
    lda a:oamHighBuffer+1
    ora #$AA
    sta a:oamHighBuffer+1
    rts

; Draws one party sprite at (128, 112). In: A = character offset (0, $10, $20).
WorldMap_DrawPartyMemberCentre:
    rep #$20
    .a16
    and #$00FF
    clc
    adc z:partyFlyFrame
    .i16
    ldx #$0080
    ldy #$0070
    jsr WorldMap_DrawPartySprite
    sep #$20
    .a8
    lda a:oamHighBuffer
    ora #$AA
    sta a:oamHighBuffer
    rts

; Draws three party sprites at (128, 112), (96, 128), (160, 128).
; Entered with A 8-bit, X/Y 16-bit (traced); returns with rts.
WorldMap_DrawThreePartyMembers:
    rep #$20
    .a16
    lda #$0000
    jsr WorldMap_DrawPartyMemberCentre
    rep #$20
    lda z:partyFlyFrame
    clc
    adc #$0010
    .i16
    ldx #$0060
    ldy #$0080
    jsr WorldMap_DrawPartySprite
    rep #$20
    lda z:partyFlyFrame
    clc
    adc #$0020
    ldx #$00A0
    ldy #$0080
    jsr WorldMap_DrawPartySprite
    sep #$20
    .a8
    lda a:oamHighBuffer+1
    ora #$AA
    sta a:oamHighBuffer+1
    lda a:oamHighBuffer+2
    ora #$AA
    sta a:oamHighBuffer+2
    rts

; Draws a 4-tile party sprite at X, Y with frame A (C0:E640).
; Entered with A 16-bit, X/Y 16-bit (traced); ends with jmp Oam_AddPieces.
WorldMap_DrawPartySprite:
    stx z:ram_7E0004
    sty z:ram_7E0006
    tax
    .a16
    lda #$0004
    sta z:ram_7E0002
    jmp Oam_AddPieces

; Draws Flammie in the overhead view (6 sprite blocks, alternating frames).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra @loc_C09F28.
WorldMap_DrawFlammieOverhead:
    sep #$30
    .a8
    .i8
    stz z:ram_7E0012
    lda z:moveDirection
    and #$04
    beq @loc_C09F0E
    bra @loc_C09F4A
@loc_C09F0E:
    lda z:turnDirection
    beq @loc_C09F16
    bpl @loc_C09F22
    bmi @loc_C09F1A
@loc_C09F16:
    lda #$00
    bra @loc_C09F28
@loc_C09F1A:
    lda #$FF
    sta z:ram_7E0012
    lda #$02
    bra @loc_C09F28
@loc_C09F22:
    lda #$01
    sta z:ram_7E0012
    lda #$04
@loc_C09F28:
    sta z:ram_7E0010
    lda z:frameCounter
    lsr a
    bcs @loc_C09F41
    lda #$00
    sta z:oamIndex
    sta z:oamIndex+1
    jsr WorldMap_DrawOverheadPart5
    jsr WorldMap_DrawOverheadPart4
    jsr WorldMap_DrawOverheadPart3
    jmp WorldMap_DrawOverheadPart2
@loc_C09F41:
    jsr WorldMap_DrawOverheadPart1
    jsr WorldMap_DrawOverheadPart0
    jmp Oam_HideRest
@loc_C09F4A:
    lda #$06
    bra @loc_C09F28

; Overhead Flammie block 0.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with brl WorldMap_DrawOverheadPartAt.
WorldMap_DrawOverheadPart0:
    rep #$20
    .a16
    lda #$E0F8
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @loc_C09F5C
    lda #$08F8
@loc_C09F5C:
    sta z:ram_7E0008
    ldy z:ram_7E0010
    lda a:.loword(WorldMap_OverheadFramePtrs),y
    ldy #$00
    brl WorldMap_DrawOverheadPartAt

; Overhead Flammie block 3.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawOverheadPartAt.
WorldMap_DrawOverheadPart3:
    rep #$20
    .a16
    lda #$08FC
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @loc_C09F76
    lda #$F0FC
@loc_C09F76:
    sta z:ram_7E0008
    ldy z:ram_7E0010
    lda a:.loword(WorldMap_OverheadFramePtrs+$18),y
    ldy #$03
    bra WorldMap_DrawOverheadPartAt

; Overhead Flammie block 4 (shifted by the turn).
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawOverheadPartAt.
WorldMap_DrawOverheadPart4:
    rep #$20
    .a16
    lda #$0CFC
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @loc_C09F91
    lda #$ECFC
    bra @loc_C09F9B
@loc_C09F91:
    ldx z:turnDirection
    beq @loc_C09F9B
    bmi @loc_C09F9A
    inc a
    bra @loc_C09F9B
@loc_C09F9A:
    dec a
@loc_C09F9B:
    sta z:ram_7E0008
    ldy z:ram_7E0010
    lda a:.loword(WorldMap_OverheadFramePtrs+$20),y
    ldy #$04
    bra WorldMap_DrawOverheadPartAt

; Overhead Flammie block 1.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_PickOverheadFrame.
WorldMap_DrawOverheadPart1:
    rep #$20
    .a16
    lda #$00F0
    ldx z:moveDirection
    .i8
    cpx #$04
    beq @loc_C09FC2
    lda #$F0F0
    ldx z:turnDirection
    beq @loc_C09FC2
    bmi @loc_C09FBF
    lda #$F0F1
    bra @loc_C09FC2
@loc_C09FBF:
    lda #$F0EF
@loc_C09FC2:
    sta z:ram_7E0008
    ldy z:ram_7E0010
    lda a:.loword(WorldMap_OverheadFramePtrs+$08),y
    ldx #$01
    sta z:ram_7E0000
    lda z:frameCounter
    lsr a
    lsr a
    bra WorldMap_PickOverheadFrame

; Overhead Flammie block 2.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with jmp WorldMap_PutSpriteBlock.
WorldMap_DrawOverheadPart2:
    rep #$20
    .a16
    lda #$FCF0
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @loc_C09FE1
    lda #$F4F0
@loc_C09FE1:
    sta z:ram_7E0008
    ldy z:ram_7E0010
    lda a:.loword(WorldMap_OverheadFramePtrs+$10),y
    ldx #$02
    sta z:ram_7E0000
    txy
    lda z:joypadHeld+1
    and #$000C
    beq WorldMap_LoadOverheadFrame
    lda z:frameCounter
    lsr a
    lsr a

; Shared tail: Y = A & 2 (picks the first or second frame word), then WorldMap_LoadOverheadFrame.
WorldMap_PickOverheadFrame:
    .a16
    and #$0002
    tay

; Shared tail: A = frame word ($00),y, Y = slot (from X), then WorldMap_DrawOverheadPartAt.
WorldMap_LoadOverheadFrame:
    lda (ram_7E0000),y
    txy

; Common tail: position from the slot's frame (C0:A072), mirrored for a left turn,
; plus the offset, then WorldMap_PutSpriteBlock.
WorldMap_DrawOverheadPartAt:
    sta z:ram_7E0000
    sep #$20
    .a8
    ldx a:flammieAnim,y
    lda a:.loword(WorldMap_OverheadSwayTable),x
    ldx z:moveDirection
    .i8
    cpx #$04
    beq @loc_C0A018
    ldx z:turnDirection
    beq @loc_C0A018
    bpl @loc_C0A018
    eor #$FF
    inc a
@loc_C0A018:
    clc
    adc a:flammieOffset,y
    clc
    adc z:ram_7E0008
    sta z:ram_7E0008
    lda #$70
    clc
    adc z:ram_7E0009
    sta z:ram_7E0009
    clc
    jmp WorldMap_PutSpriteBlock

; Overhead Flammie block 5.
; Entered with A 8-bit, X/Y 8-bit (traced); ends with bra WorldMap_DrawOverheadPartAt.
WorldMap_DrawOverheadPart5:
    rep #$20
    .a16
    ldy z:ram_7E0010
    lda a:.loword(WorldMap_OverheadFramePtrs+$28),y
    sta z:ram_7E0000
    ldx a:flammieAnim+5
    lda a:.loword(WorldMap_OverheadPart5Frames),x
    asl a
    and #$0007
    tay
    lda #$10FC
    ldx z:moveDirection
    .i8
    cpx #$04
    bne @loc_C0A04E
    lda #$E8FC
    bra @loc_C0A05A
@loc_C0A04E:
    ldx z:turnDirection
    beq @loc_C0A05A
    bmi @loc_C0A058
    inc a
    inc a
    bra @loc_C0A05A
@loc_C0A058:
    dec a
    dec a
@loc_C0A05A:
    sta z:ram_7E0008
    lda (ram_7E0000),y
    ldy #$05
    bra WorldMap_DrawOverheadPartAt

WorldMap_OverheadPart5Frames:
    .byte $01, $01, $01, $00, $00, $00, $00, $01, $01, $01, $01, $02, $02, $02, $02, $01

WorldMap_OverheadSwayTable:
    .byte $00, $02, $03, $04, $04, $04, $03, $02, $00, $FE, $FD, $FC, $FC, $FC, $FD, $FE

WorldMap_FlammieFramePtrs:
    .addr .loword(WorldMap_FlammieFrames)
    .addr .loword(data_C0A1B0)
    .addr .loword(data_C0A146)
    .addr .loword(data_C0A21A)
    .addr .loword(data_C0A0C5)
    .addr .loword(data_C0A1C3)
    .addr .loword(data_C0A159)
    .addr .loword(data_C0A22D)
    .addr .loword(data_C0A0EB)
    .addr .loword(data_C0A1D8)
    .addr .loword(data_C0A16E)
    .addr .loword(data_C0A263)
    .addr .loword(data_C0A121)
    .addr .loword(data_C0A1F5)
    .addr .loword(data_C0A18B)
    .addr .loword(data_C0A299)
    .addr .loword(data_C0A12A)
    .addr .loword(data_C0A1FE)
    .addr .loword(data_C0A194)
    .addr .loword(data_C0A2A2)
    .addr .loword(data_C0A133)
    .addr .loword(data_C0A207)
    .addr .loword(data_C0A19D)
    .addr .loword(data_C0A2AB)

WorldMap_FlammieFrames:
    .incbin "rom/C0A0B2.bin", $0, $13

data_C0A0C5:
    .incbin "rom/C0A0B2.bin", $13, $26

data_C0A0EB:
    .incbin "rom/C0A0B2.bin", $39, $36

data_C0A121:
    .incbin "rom/C0A0B2.bin", $6F, $9

data_C0A12A:
    .incbin "rom/C0A0B2.bin", $78, $9

data_C0A133:
    .incbin "rom/C0A0B2.bin", $81, $13

data_C0A146:
    .incbin "rom/C0A0B2.bin", $94, $13

data_C0A159:
    .incbin "rom/C0A0B2.bin", $A7, $15

data_C0A16E:
    .incbin "rom/C0A0B2.bin", $BC, $1D

data_C0A18B:
    .incbin "rom/C0A0B2.bin", $D9, $9

data_C0A194:
    .incbin "rom/C0A0B2.bin", $E2, $9

data_C0A19D:
    .incbin "rom/C0A0B2.bin", $EB, $13

data_C0A1B0:
    .incbin "rom/C0A0B2.bin", $FE, $13

data_C0A1C3:
    .incbin "rom/C0A0B2.bin", $111, $15

data_C0A1D8:
    .incbin "rom/C0A0B2.bin", $126, $1D

data_C0A1F5:
    .incbin "rom/C0A0B2.bin", $143, $9

data_C0A1FE:
    .incbin "rom/C0A0B2.bin", $14C, $9

data_C0A207:
    .incbin "rom/C0A0B2.bin", $155, $13

data_C0A21A:
    .incbin "rom/C0A0B2.bin", $168, $13

data_C0A22D:
    .incbin "rom/C0A0B2.bin", $17B, $36

data_C0A263:
    .incbin "rom/C0A0B2.bin", $1B1, $36

data_C0A299:
    .incbin "rom/C0A0B2.bin", $1E7, $9

data_C0A2A2:
    .incbin "rom/C0A0B2.bin", $1F0, $9

data_C0A2AB:
    .incbin "rom/C0A0B2.bin", $1F9, $13

WorldMap_OverheadFramePtrs:
    .addr .loword(WorldMap_OverheadFrames)
    .addr .loword(data_C0A3A8)
    .addr .loword(data_C0A35C)
    .addr .loword(data_C0A3F4)
    .addr .loword(data_C0A2FB)
    .addr .loword(data_C0A3B5)
    .addr .loword(data_C0A369)
    .addr .loword(data_C0A401)
    .addr .loword(data_C0A321)
    .addr .loword(data_C0A3CA)
    .addr .loword(data_C0A37E)
    .addr .loword(data_C0A427)
    .addr .loword(data_C0A347)
    .addr .loword(data_C0A3DF)
    .addr .loword(data_C0A393)
    .addr .loword(data_C0A44D)
    .addr .loword(data_C0A34A)
    .addr .loword(data_C0A3E2)
    .addr .loword(data_C0A396)
    .addr .loword(data_C0A450)
    .addr .loword(data_C0A34D)
    .addr .loword(data_C0A3E5)
    .addr .loword(data_C0A399)
    .addr .loword(data_C0A453)

WorldMap_OverheadFrames:
    .incbin "rom/C0A2EE.bin", $0, $D

data_C0A2FB:
    .incbin "rom/C0A2EE.bin", $D, $26

data_C0A321:
    .incbin "rom/C0A2EE.bin", $33, $26

data_C0A347:
    .incbin "rom/C0A2EE.bin", $59, $3

data_C0A34A:
    .incbin "rom/C0A2EE.bin", $5C, $3

data_C0A34D:
    .incbin "rom/C0A2EE.bin", $5F, $F

data_C0A35C:
    .incbin "rom/C0A2EE.bin", $6E, $D

data_C0A369:
    .incbin "rom/C0A2EE.bin", $7B, $15

data_C0A37E:
    .incbin "rom/C0A2EE.bin", $90, $15

data_C0A393:
    .incbin "rom/C0A2EE.bin", $A5, $3

data_C0A396:
    .incbin "rom/C0A2EE.bin", $A8, $3

data_C0A399:
    .incbin "rom/C0A2EE.bin", $AB, $F

data_C0A3A8:
    .incbin "rom/C0A2EE.bin", $BA, $D

data_C0A3B5:
    .incbin "rom/C0A2EE.bin", $C7, $15

data_C0A3CA:
    .incbin "rom/C0A2EE.bin", $DC, $15

data_C0A3DF:
    .incbin "rom/C0A2EE.bin", $F1, $3

data_C0A3E2:
    .incbin "rom/C0A2EE.bin", $F4, $3

data_C0A3E5:
    .incbin "rom/C0A2EE.bin", $F7, $F

data_C0A3F4:
    .incbin "rom/C0A2EE.bin", $106, $D

data_C0A401:
    .incbin "rom/C0A2EE.bin", $113, $26

data_C0A427:
    .incbin "rom/C0A2EE.bin", $139, $26

data_C0A44D:
    .incbin "rom/C0A2EE.bin", $15F, $3

data_C0A450:
    .incbin "rom/C0A2EE.bin", $162, $3

data_C0A453:
    .incbin "rom/C0A2EE.bin", $165, $F
