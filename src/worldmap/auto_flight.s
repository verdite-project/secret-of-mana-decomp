; worldmap/auto_flight.s
; C0:8C78-C0:900A  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export WorldMap_RunAutoFlight, WorldMap_StartAutoFlight

; Scripted flight, once per frame (autoFlightActive). Arriving from the field (flightMode bits
; 1-2): heading + 1 per frame, the sky every other frame, WorldMap_OrbitStep until the 16-bit
; autoFlightTimer runs out; then flightMode = $80 (bit 1 was set) or $40, eventFlags+2 =
; flightMode >> 6, autoFlightActive = 0, sound command 1 and (for $40) World_LoadPaletteFar.
; Flying to a target (bit 0): heading = autoFlightHeading plus a sine sway, altitude from the
; timer, WorldMap_AutoFlightStep, fades out over the last $40 frames (INIDISP = timer / 4); at 0 flightView = $80 and
; jmp WorldMap_LandAndEnterField. Neither: spins (heading - 4), sets autoFlightScale and lands
; when the timer underflows; while the timer is $100 or more it falls through into
; WorldMap_AutoFlightStep.
; Entered with A 8-bit, X/Y 8-bit (traced).
WorldMap_RunAutoFlight:
    sep #$20
    .a8
    lda z:autoFlightActive
    bne @active
    rts
@active:
    lda z:flightMode
    bit #$06
    beq @notArriving
    bit #$04
    beq @orbit
    lda #$0C
    sta z:fadeTarget
@orbit:
    rep #$20
    .a16
    lda z:flightHeading
    inc a
    and #$03FF
    sta z:flightHeading
    lda z:frameCounter
    lsr a
    bcs @timer
    sep #$10
    .i8
    ldx #$00
    ldy #$02
    jsr WorldMap_ScrollSky
@timer:
    sep #$10
    lda z:autoFlightTimer
    dec a
    sta z:autoFlightTimer
    sep #$20
    .a8
    bne @orbitStep
    lda #$0D
    stz a:soundOperands+1
    lda z:flightMode
    stz z:flightMode
    and #$02
    cmp #$02
    bcs @setSound
    lda #$03
@setSound:
    sta a:soundOperands
    ror z:flightMode
    bmi @endArrival
    lda #$0B
    sta a:soundOperands+1
    lda #$40
    tsb z:flightMode
@endArrival:
    stz z:autoFlightActive
    lda z:flightMode
    asl a
    rol a
    rol a
    and #$03
    sta f:eventFlags+2
    lda #SOUND_CMD_PLAY_SONG
    sta a:soundCommand
    lda #$0F
    sta a:soundOperands+2
    stz a:NMITIMEN
    bit z:flightMode
    bvc @playSound
    jsl World_LoadPaletteFar
@playSound:
    jsl Sound_Command
    sep #$20
    lda #NMITIMEN_GAME
    sta a:NMITIMEN
    rts
@orbitStep:
    jmp WorldMap_OrbitStep
@notArriving:
    lsr a
    bcs @flyingToTarget
    brl @spinDown
@flyingToTarget:
    rep #$20
    .a16
    lda z:autoFlightTimer
    dec a
    sta z:autoFlightTimer
    sep #$20
    .a8
    bne @stepToTarget
    lda #$80
    sta z:flightView
    jmp WorldMap_LandAndEnterField
@stepToTarget:
    lda z:autoFlightTimer+1
    lsr a
    lda z:autoFlightTimer
    bcs @altitude
    cmp #$40
    bcs @altitude
    lsr a
    lsr a
    sta a:INIDISP
@altitude:
    lda z:autoFlightTimer+1
    lsr a
    lda z:autoFlightTimer
    ror a
    sta a:WRMPYA
    lda #$D0
    sta a:WRMPYB
    lda #$10
    clc
    nop
    nop
    adc a:RDMPYH
    sta z:flightAltitude
    rep #$30
    .a16
    .i16
    lda z:autoFlightTimer
    stz z:headingSwaySign
    bit #$0100
    beq @sineIndex
    dec z:headingSwaySign
@sineIndex:
    bit #$0080
    beq @sine
    eor #$007F
@sine:
    and #$007F
    asl a
    asl a
    tax
    lda a:.loword(SineQuarterTable),x
    lsr a
    bit z:headingSwaySign
    bpl @addHeading
    eor #$FFFF
@addHeading:
    clc
    adc z:autoFlightHeading
    and #$03FF
    sta z:flightHeading
    jsr WorldMap_AutoFlightStep
    sep #$30
    .a8
    .i8
    lda z:autoFlightTimer+1
    lsr a
    ror a
    eor z:autoFlightTimer
    eor #$80
    lsr a
    lsr a
    and #$20
    tax
    ldy #$02
    lda z:frameCounter
    bit #$01
    beq @scrollSky
    rts
@scrollSky:
    jmp WorldMap_ScrollSky
@spinDown:
    rep #$20
    .a16
    sep #$10
    lda z:flightHeading
    sec
    sbc #$0004
    sta z:flightHeading
    lda z:autoFlightTimer
    sec
    sbc #$0001
    sta z:autoFlightTimer
    bcs @spinning
    ldx #$00
    stx z:autoFlightActive
    jmp WorldMap_LandAndEnterField
@return:
    rts
@spinning:
    sta z:autoFlightTimer
    cmp #$0100
    sep #$20
    .a8
    bcc @lowTimer
    eor #$FF
    bra @scale
@lowTimer:
    cmp #$40
    bcs @scale
    pha
    lsr a
    lsr a
    sta a:INIDISP
    pla
@scale:
    rep #$30
    .a16
    .i16
    and #$00FF
    asl a
    tax
    lda a:.loword(SineQuarterTable),x
    cmp #$0100
    sep #$30
    .a8
    .i8
    bne @setScale
    lda #$FF
@setScale:
    sta a:WRMPYA
    lda #$F8
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
    ora #$01
    sta z:autoFlightScale
    lda z:autoFlightTimer+1
    beq @return

; One step of the straight scripted flight: adds the 8.8 steps autoFlightX / autoFlightY to the
; fraction bytes autoFlightRadius / autoFlightFracY; the whole parts (& 15) become velocityX /
; velocityY, negated by autoFlightSigns bit 7 / bit 6; then X = Y = 0 and jmp
; WorldMap_AddVelocity.
; Entered with A 8-bit, X/Y 8-bit (traced).
WorldMap_AutoFlightStep:
    rep #$30
    .a16
    .i16
    lda z:autoFlightX
    clc
    adc z:autoFlightRadius
    tax
    lda z:autoFlightY
    clc
    adc z:autoFlightFracY
    sep #$20
    .a8
    sta z:autoFlightFracY
    xba
    sta z:autoStepWholeY
    rep #$20
    .a16
    txa
    sep #$30
    .a8
    .i8
    sta z:autoFlightRadius
    lda #$00
    xba
    and #$0F
    bit z:autoFlightSigns
    rep #$20
    .a16
    bpl @storeVelocityX
    eor #$FFFF
    inc a
@storeVelocityX:
    sta z:velocityX
    lda #$0000
    sep #$20
    .a8
    lda z:autoStepWholeY
    and #$0F
    bit z:autoFlightSigns
    rep #$20
    .a16
    bvc @storeVelocityY
    eor #$FFFF
    inc a
@storeVelocityY:
    sta z:velocityY
    sep #$10
    rep #$20
    lda #$0000
    tax
    tay
    jmp WorldMap_AddVelocity

; Starts a scripted flight (autoFlightActive = 1, autoFlightSigns = 0). Arriving (flightMode bits
; 1-2): orbit of radius $80 around the current position, altitude $E0, flightView = 0, timer
; $3FF. Flying to a target (bit 0): WorldMap_CalcTargetDistance, flightView = 0, heading quadrant
; from the signs, jmp WorldMap_AimAtTarget. Otherwise WorldMap_StartDirectFlight (branch).
; Entered with A 8-bit, X/Y 8-bit (traced).
WorldMap_StartAutoFlight:
    sep #$20
    .a8
    lda #$01
    sta z:autoFlightActive
    stz z:autoFlightSigns
    lda z:flightMode
    bit #$06
    beq @notArriving
    lda #$03
    sta z:autoFlightTimer+1
    lda #$FF
    sta z:autoFlightTimer
    lda #$E0
    sta z:flightAltitude
    stz z:flightView
    lda #$80
    sta z:autoFlightRadius
    rep #$20
    .a16
    lda z:flightX
    sta z:autoFlightX
    lda z:flightY
    sta z:autoFlightY
    stz z:autoFlightFracY
    rts
@notArriving:
    lsr a
    bcc WorldMap_StartDirectFlight
    jsr WorldMap_CalcTargetDistance
    sep #$20
    .a8
    stz z:flightView
    bit z:autoFlightSigns
    bmi @signXSet
    bvc @quadrant2
    bvs @quadrant3
@signXSet:
    bvc @quadrant1
    bvs @quadrant0
@quadrant3:
    lda #$03
    bra @storeQuadrant
@quadrant2:
    lda #$02
    bra @storeQuadrant
@quadrant1:
    lda #$01
    bra @storeQuadrant
@quadrant0:
    lda #$00
@storeQuadrant:
    sta z:flightHeading+1
    jmp WorldMap_AimAtTarget

WorldMap_UnusedRts3:
    .byte $60

; Entry: distance to the target, used whole as the step.
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts.
WorldMap_StartDirectFlight:
    jsr WorldMap_CalcTargetDistance
    lda z:targetDistX
    sta z:autoFlightX
    lda z:targetDistY
    sta z:autoFlightY
    rts

; Distance from the position to the target cell flightTargetCellX/Y (x16 pixels) on the wrapping
; 4096-pixel world, the shortest way. Out: targetDistX/Y = |dx| / |dy|, autoFlightX/Y = half of
; each, autoFlightSigns bit 7 / 6 toggled when the target lies toward smaller x / y (the caller
; clears the signs first), autoFlightRadius = autoFlightFracY = 0, autoFlightTimer = $1FF.
; Entered with 8-bit index; A is set 16-bit.
WorldMap_CalcTargetDistance:
    rep #$20
    .a16
    lda a:flightTargetCellX
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:targetPixelX
    lda a:flightTargetCellY
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta z:targetPixelY
    lda z:flightX
    sec
    sbc z:targetPixelX
    bcs @dxPositive
    eor #$FFFF
    inc a
    cmp #$0800
    bcc @storeDx
    eor #$0FFF
    inc a
    bra @storeDxFlipSign
@dxPositive:
    cmp #$0800
    bcc @storeDxFlipSign
    eor #$0FFF
    inc a
@storeDx:
    sta z:targetDistX
    bra @dy
@storeDxFlipSign:
    sta z:targetDistX
    lda z:autoFlightSigns
    eor #$0080
    sta z:autoFlightSigns
@dy:
    lda z:flightY
    sec
    sbc z:targetPixelY
    bcs @dyPositive
    eor #$FFFF
    inc a
    cmp #$0800
    bcc @storeDy
    eor #$0FFF
    inc a
    bra @storeDyFlipSign
@dyPositive:
    cmp #$0800
    bcc @storeDyFlipSign
    eor #$0FFF
    inc a
@storeDy:
    sta z:targetDistY
    bra @halve
@storeDyFlipSign:
    sta z:targetDistY
    lda z:autoFlightSigns
    eor #$0040
    sta z:autoFlightSigns
@halve:
    lda z:targetDistX
    lsr a
    sta z:autoFlightX
    lda z:targetDistY
    lsr a
    sta z:autoFlightY
    stz z:autoFlightRadius
    stz z:autoFlightFracY
    lda #$01FF
    sta z:autoFlightTimer
    rts

; One orbit step: position = autoFlightX/Y + autoFlightRadius * (sin, cos) of flightHeading, signs
; from the quadrant; every 8 timer frames the altitude drops by 1 and the radius by 1, and when it
; reaches $10 the view fade starts (flightView = 1, viewFadeBrightness = 14). Then reveals one
; more byte of the arrival tiles (WorldMap_RevealArrivalByte, DB = $7E).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts, 16-bit index.
WorldMap_OrbitStep:
    rep #$30
    .a16
    .i16
    lda z:flightHeading
    and #$00FF
    asl a
    tax
    eor #$01FE
    inc a
    inc a
    tay
    lda z:flightHeading
    bit #$0100
    beq @readSine
    phy
    phx
    ply
    plx
@readSine:
    lda a:.loword(SineQuarterTable),x
    sta z:orbitOffsetX
    lda a:.loword(SineQuarterTable),y
    sta z:orbitOffsetY
    sep #$20
    .a8
    lda z:autoFlightTimer
    and #$07
    bne @shrinkRadius
    dec z:flightAltitude
@shrinkRadius:
    lda z:autoFlightTimer
    and #$07
    bne @scale
    lda z:autoFlightRadius
    beq @scale
    dec a
    sta z:autoFlightRadius
    cmp #$10
    bne @scale
    lda #$01
    sta z:flightView
    lda #$0E
    sta z:viewFadeBrightness
@scale:
    lda z:autoFlightRadius
    sta a:WRMPYA
    lda z:orbitOffsetX+1
    beq @multiplyX
    lda z:autoFlightRadius
    bra @storeX
@multiplyX:
    lda z:orbitOffsetX
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
@storeX:
    sta z:orbitOffsetX
    lda z:orbitOffsetY+1
    beq @multiplyY
    lda z:autoFlightRadius
    bra @storeY
@multiplyY:
    lda z:orbitOffsetY
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
@storeY:
    sta z:orbitOffsetY
    stz z:orbitOffsetX+1
    stz z:orbitOffsetY+1
    rep #$20
    .a16
    lda z:flightHeading
    and #$0300
    beq @addCentre
    cmp #$0100
    bne @notQuadrant1
    lda z:orbitOffsetY
    eor #$FFFF
    inc a
    sta z:orbitOffsetY
    bra @addCentre
@notQuadrant1:
    cmp #$0300
    bne @quadrant2
    lda z:orbitOffsetX
    eor #$FFFF
    inc a
    sta z:orbitOffsetX
    bra @addCentre
@quadrant2:
    lda z:orbitOffsetY
    eor #$FFFF
    inc a
    sta z:orbitOffsetY
    lda z:orbitOffsetX
    eor #$FFFF
    inc a
    sta z:orbitOffsetX
@addCentre:
    lda z:autoFlightX
    clc
    adc z:orbitOffsetX
    sta z:flightX
    lda z:autoFlightY
    clc
    adc z:orbitOffsetY
    sta z:flightY
    sep #$20
    .a8
    rep #$10
    phb
    lda #$7E
    pha
    plb
    jsr WorldMap_RevealArrivalByte
    plb
    rts

; Arrival reveal: steps autoFlightFracY by $2D (mod $400, so every offset comes up once in 1024
; calls) and copies that byte of arrivalTiles to arrivalTilesShown, which the NMI uploads while
; arriving (revealTileSource). Called once per orbit step: 1022 times in an arrival (timer $3FF),
; so offsets 0 and $3D3 are not reached.
; In: DB = $7E (the absolute operands are bank $7E). Out: A 8-bit, X = offset.
WorldMap_RevealArrivalByte:
    rep #$20
    .a16
    lda z:autoFlightFracY
    clc
    adc #$002D
    and #$03FF
    sta z:autoFlightFracY
    tax
    sep #$20
    .a8
    lda a:.loword(arrivalTiles),x
    sta a:.loword(arrivalTilesShown),x
    rts
