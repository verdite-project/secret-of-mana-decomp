; engine/engine_c2afe3.s
; C2:AFE3-C2:C000  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export Actor_ClearBarrelStatus, Actor_ResetAttackCharge, Party_StopIfIdle
.export WorldMap_PushRoamingSprite, WorldMap_OrbitRoamingSprite, WorldMap_DrawRoamingSprite
.export Item_BeginUseEffect, Map_AddTriggerTileLayer1, Map_AddTriggerTileLayer2
.export Controller_CanTakeCharacter, Controller_CanKeepCharacter, Ppu_ResetRegisters
.export Party_HandleDashInput, World_LoadMarkerGraphics, PaletteAnim_Update, PaletteAnim_Setup
.export WeaponTrail_Start

; Ends the Barrel status of an active character: when status+1 bit 2 (STATUS_BARREL) is set and none of
; $C1, clears it; then, with effectState = 0, cancels actionKind and animId (unless actionKind is 0 or
; $20), sets animKey = $FF and reloads the weapon graphics (Actor_LoadWeaponGraphicsFar).
; In: X = actor (16-bit). Leaves 8-bit A. RTS.
Actor_ClearBarrelStatus:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @done
    bmi @done
    lda a:.loword(actors+Actor::status+1),x
    bit #$C1
    beq @testBarrel
@done:
    rts
@testBarrel:
    bit #$04
    beq @done
    eor #$04
    sta a:.loword(actors+Actor::status+1),x
    lda a:.loword(actors+Actor::effectState),x
    bne @done
    lda a:.loword(actors+Actor::actionKind),x
    beq @reloadGraphics
    cmp #$20
    beq @reloadGraphics
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::animId),x
@reloadGraphics:
    lda #$FF
    sta f:actors+Actor::animKey,x
    phx
    jsl Actor_LoadWeaponGraphicsFar
    plx
    rts

; Ends an attack charge (Ai_RunAndApplyAction action 7, Actor_ApplyRefreshFlags): clears Actor +$85
; (the AI hold-charge flag), chargeGauge and attackLevel; for a character with attackRecoveryTimer = 0
; also resets its hudCharacters entry (+0..+4 = 0, +6 = $2817). In: X = actor, 8-bit A,
; 16-bit X. Y preserved. RTL.
Actor_ResetAttackCharge:
    stz a:.loword(actors+Actor::aiHoldCharge),x
    stz a:.loword(actors+Actor::chargeGauge),x
    stz a:.loword(actors+Actor::chargeGauge+1),x
    stz a:.loword(actors+Actor::attackLevel),x
    .i16
    cpx #$0600
    bcs @done
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    bne @done
    rep #$20
    .a16
    txa
    xba
    asl a
    asl a
    asl a
    phy
    tay
    lda #$2817
    sta a:hudCharacters+6,y
    lda #$0000
    sta a:hudCharacters,y
    sta a:hudCharacters+2,y
    sta a:hudCharacters+3,y
    ply
    sep #$20
    .a8
@done:
    rtl

; Stops the party if all are idle. Out: carry set when any character is busy (effectState
; nonzero); otherwise zeroes their speeds and +$1D. RTL.
Party_StopIfIdle:
    rep #$10
    .i16
    ldx #$0400
@nextCharacter:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @skipCharacter
    bmi @skipCharacter
    lda a:.loword(actors+Actor::effectState),x
    bne @busy
@skipCharacter:
    rep #$20
    .a16
    txa
    sec
    sbc #$0200
    tax
    bpl @nextCharacter
    stz a:.loword(actors+Actor::xSpeed)
    stz a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+Actor::zSpeed)
    stz a:.loword(actors+1*.sizeof(Actor)+Actor::zSpeed)
    stz a:.loword(actors+2*.sizeof(Actor)+Actor::zSpeed)
    sep #$20
    .a8
    stz a:.loword(actors+29)
    stz a:.loword(actors+541)
    stz a:.loword(actors+1053)
    clc
    rtl
@busy:
    sec
    rtl

; Pushes the roaming sprite 128 units away when Flammie comes within 128 in x.
WorldMap_PushRoamingSprite:
    rep #$20
    .a16
    lda z:flightX
    and #$0FFF
    sec
    sbc a:roamerX
    bpl @positiveGap
    cmp #$F801
    bcc @wrapNegativeGap
    cmp #$FF80
    bcc @done
    bra @placeRight
@wrapNegativeGap:
    adc #$1000
    cmp #$0080
    bcs @done
@placeRight:
    lda z:flightX
    clc
    adc #$0080
    bra @storeRoamerX
@positiveGap:
    cmp #$0800
    bcc @testGap
    sbc #$1000
    eor #$FFFF
@testGap:
    cmp #$0080
    bcs @done
    lda z:flightX
    sec
    sbc #$0080
@storeRoamerX:
    and #$0FFF
    sta a:roamerX
@done:
    rtl

; Places the roaming sprite relative to Flammie: roamerPhase += $37 (plus the carry on entry); with
; p = its low byte, roamerX = flightX + p (p < $80) or - (p - $80), roamerY = flightY - $101 - (p & $7F)
; + the carry of the x addition (both wrapped to $FFF). Leaves 16-bit A. RTL.
WorldMap_OrbitRoamingSprite:
    rep #$20
    .a16
    lda a:roamerPhase
    adc #$0037
    sta a:roamerPhase
    and #$00FF
    cmp #$0080
    bcc @addFlightX
    eor #$FF7F
@addFlightX:
    adc z:flightX
    and #$0FFF
    sta a:roamerX
    lda a:roamerPhase
    and #$007F
    ora #$0100
    eor #$FFFF
    adc z:flightY
    and #$0FFF
    sta a:roamerY
    rtl

; Draws the roaming sprite (World_BuildOam) when flightMode bit 6 and not autoFlightActive: every 512
; frames without contact a new drift (roamerDriftSeed += $4B, roamerDriftTimer = seed & $3F; 6 units a
; frame, way by seed bits 6/7); WorldMap_ProjectPoint at height $D0; off screen it clears
; flightNoViewSwitch / flightFrozen and lowers roamerContact. On screen: piece list by distance
; (WorldMap_RoamerPieceLists, Oam_AddPieceList), flightNoViewSwitch bit 7, and in the overhead view
; controllerNewButtons bit 4. Within $40 of Flammie in x and y at flightAltitude >= $B8, roamerContact counts
; to $5C, then flightFrozen counts up each frame (while non-zero a second 2-piece list is drawn, from $80
; on brightness fades); when it wraps to 0: mapChangeFlags = 1, flightView bit 7, stack reset to $01FF and
; jml WorldMap_EnterFieldAtDestination with A = $0A. In: Y = oamBuffer offset. Out: Y past the added
; sprites. RTL.
WorldMap_DrawRoamingSprite:
    rep #$10
    .i16
    sep #$20
    .a8
    lda z:autoFlightActive
    bne @return
    lda z:flightMode
    bit #$40
    bne @active
@return:
    rtl
@active:
    lda z:frameCounter
    and #$FF
    bne @drift
    lda z:frameCounter+1
    lsr a
    bcs @drift
    lda z:roamerContact
    bne @drift
    lda z:roamerDriftSeed
    clc
    adc #$4B
    sta z:roamerDriftSeed
    and #$3F
    sta z:roamerDriftTimer
@drift:
    lda z:roamerDriftTimer
    beq @project
    dec z:roamerDriftTimer
    rep #$20
    .a16
    lda a:roamerX
    bit z:roamerDriftTimer
    bvc @driftLeft
    clc
    adc #$0006
    bra @storeX
@driftLeft:
    sec
    sbc #$0006
@storeX:
    and #$0FFF
    sta a:roamerX
    lda a:roamerY
    bit z:roamerDriftTimer
    bmi @driftUp
    clc
    adc #$0006
    bra @storeY
@driftUp:
    sec
    sbc #$0006
@storeY:
    and #$0FFF
    sta a:roamerY
    sep #$20
    .a8
@project:
    phy
    lda #$D0
    sta z:projPointHeight
    rep #$20
    .a16
    lda a:roamerX
    sta z:projPointX
    lda a:roamerY
    sta z:projPointY
    jsr WorldMap_ProjectPoint
    ply
    bcc @visible
    sep #$20
    .a8
    stz z:flightNoViewSwitch
    stz z:flightFrozen
    lda z:roamerContact
    beq @offScreenDone
    dec z:roamerContact
@offScreenDone:
    rtl
@visible:
    rep #$20
    .a16
    and #$0007
    asl a
    tax
    lda f:WorldMap_RoamerPieceLists,x
    tax
    lda z:projPointX
    bpl @compareX
    eor #$FFFF
@compareX:
    cmp #$0040
    bcs @noContact
    lda z:projPointY
    bpl @compareY
    eor #$FFFF
@compareY:
    cmp #$0040
    bcs @noContact
    sep #$20
    .a8
    lda z:flightAltitude
    cmp #$B8
    bcc @noContact
    lda z:roamerContact
    inc a
    cmp #$5C
    bcc @countContact
    lda z:flightFrozen
    adc #$00
    sta z:flightFrozen
    bne @drawPieces
    lda #$01
    sta z:mapChangeFlags
    lda #$80
    tsb z:flightView
    ldx #$01FF
    txs                                 ; resets the stack: the world map loop is left for good
    rep #$30
    .a16
    lda #$000A
    jml WorldMap_EnterFieldAtDestination
@countContact:
    inc z:roamerContact
    bra @drawPieces
@noContact:
    sep #$20
    .a8
    lda z:roamerContact
    beq @drawPieces
    dec z:roamerContact
@drawPieces:
    lda #$80
    tsb z:flightNoViewSwitch
    bit z:flightView
    bpl @addPieces
    lda #$10
    tsb z:controllerNewButtons
@addPieces:
    sep #$20
    lda f:$C20000,x
    inx
    sta z:pieceListLeft
    sta z:roamerPieceCountCopy
    stz z:roamerPieceZero
    jsr Oam_AddPieceList
    sep #$20
    lda z:flightFrozen
    beq @done
    bpl @drawShadow
    lsr a
    lsr a
    lsr a
    and #$0F
    eor #$0F
    sta z:brightness
    lda #$7F
@drawShadow:
    asl a
    sta a:WRMPYA
    lda z:projScreenY
    adc #$20
    sta a:WRMPYB
    nop
    nop
    nop
    nop
    lda a:RDMPYH
    adc #$E4
    sta z:projScreenY
    rep #$20
    .a16
    lda z:frameCounter
    lsr a
    and #$0006
    tax
    lda f:WorldMap_RoamerBlinkLists,x
    tax
    lda #$0002
    sta z:pieceListLeft
    jsr Oam_AddPieceList
@done:
    rtl

; Adds a piece list (4 bytes a piece: y offset, x offset, tile / attribute word; bank $C2) to oamBuffer
; at Y around the screen point projScreenX / projScreenY; a piece whose position leaves 0-255 is dropped.
; In: X = list, Y = oamBuffer offset, pieceListLeft = count. Out: Y past the added sprites. RTS.
Oam_AddPieceList:
    sep #$20
    .a8
    lda f:$C20000,x
    bpl @positiveY
    clc
    adc z:projScreenY
    bcc @nextPiece
    bcs @addX
@positiveY:
    clc
    adc z:projScreenY
    bcs @nextPiece
@addX:
    xba
    lda f:$C20001,x
    bpl @positiveX
    clc
    adc z:projScreenX
    bcc @nextPiece
    bcs @storePiece
@positiveX:
    clc
    adc z:projScreenX
    bcs @nextPiece
@storePiece:
    rep #$20
    .a16
    sta a:oamBuffer,y
    lda f:$C20002,x
    sta a:oamBuffer+2,y
    iny
    iny
    iny
    iny
@nextPiece:
    inx
    inx
    inx
    inx
    dec z:pieceListLeft
    bne Oam_AddPieceList
    rts

; Projects a world point for the roaming sprite with the current heading. In: projPointX / projPointY
; (replaced by the distances from flightX / flightY, wrapped to -$800..$7FF), projPointHeight.
; Visible when 8 <= depth in front < $200, |lateral| < $150, the scaled x stays within 128 of the
; centre and the height (flightAltitude - projPointHeight, scaled, off perspM7AdHdma) lands on screen
; below line $20. Out: carry set = not visible; else carry clear, projScreenX / projScreenY set and
; A = size index 7 - distance / 32 (0-7, near = 7). 8-bit A. RTS.
WorldMap_ProjectPoint:
    rep #$30
    .a16
    .i16
    lda z:flightX
    and #$0FFF
    sta z:projFlightX
    lda z:flightY
    and #$0FFF
    sta z:projFlightY
    lda z:projPointX
    sec
    sbc z:projFlightX
    bpl @dxPositive
    cmp #$F801
    bcs @storeDx
    adc #$1000
    bra @storeDx
@dxPositive:
    cmp #$0800
    bcc @storeDx
    sbc #$1000
@storeDx:
    sta z:projPointX
    lda z:projPointY
    sec
    sbc z:projFlightY
    bpl @dyPositive
    cmp #$F801
    bcs @storeDy
    adc #$1000
    bra @storeDy
@dyPositive:
    cmp #$0800
    bcc @storeDy
    sbc #$1000
@storeDy:
    sta z:projPointY
    lda z:flightHeading
    and #$00FF
    asl a
    tay
    eor #$01FE
    inc a
    inc a
    tax
    lda #$0100
    bit z:flightHeading
    beq @readSine
    phy
    phx
    ply
    plx
@readSine:
    lda a:.loword(SineQuarterTable),y
    sta z:projSine
    lda a:.loword(SineQuarterTable),x
    sta z:projCosine
    sep #$20
    .a8
    lda z:projSine+1
    beq @testCosineOne
    lda z:projCosine
    sta a:WRMPYA
    jsr WorldMap_RotateTermsB
    ldx z:projPointX
    stx z:projDxSin
    ldx z:projPointY
    stx z:projDySin
    bra @rotate
@testCosineOne:
    lda z:projCosine+1
    beq @bothFractional
    lda z:projSine
    sta a:WRMPYA
    jsr WorldMap_RotateTermsA
    ldx z:projPointX
    stx z:projDxCos
    ldx z:projPointY
    stx z:projDyCos
    bra @rotate
@bothFractional:
    lda z:projCosine
    sta a:WRMPYA
    ldy z:projSine
    jsr WorldMap_RotateTermsB
    tya
    sta a:WRMPYA
    jsr WorldMap_RotateTermsA
@rotate:
    rep #$20
    .a16
    lda z:flightHeading+1
    lsr a
    bcc @quadrants0And2
    lsr a
    bcs @quadrant3
    lda z:projDxCos
    clc
    adc z:projDySin
    eor #$FFFF
    inc a
    sta z:projLateral
    lda z:projDxSin
    sec
    sbc z:projDyCos
    bra @storeDepth
@quadrant3:
    lda z:projDxCos
    clc
    adc z:projDySin
    sta z:projLateral
    lda z:projDyCos
    sec
    sbc z:projDxSin
    bra @storeDepth
@quadrants0And2:
    lsr a
    bcc @quadrant0
    lda z:projDySin
    sec
    sbc z:projDxCos
    sta z:projLateral
    lda z:projDyCos
    clc
    adc z:projDxSin
    eor #$FFFF
    inc a
    bra @storeDepth
@quadrant0:
    lda z:projDxCos
    sec
    sbc z:projDySin
    sta z:projLateral
    lda z:projDyCos
    clc
    adc z:projDxSin
@storeDepth:
    sta z:projDepth
    bmi @inFront
@notVisible:
    sec
    rts
@inFront:
    eor #$FFFF
    inc a
    cmp #$0200
    bcs @notVisible
    cmp #$0008
    bcc @notVisible
    lsr a
    sta z:projDistance
    lda z:projLateral
    bpl @testLateral
    eor #$FFFF
    inc a
@testLateral:
    cmp #$0150
    bcs @notVisible
    lsr a
    sta z:projLateralHalf
    lsr a
    lsr a
    eor #$FFFF
    sec
    adc z:projLateralHalf
    xba
    sta a:WRDIVL
    sep #$20
    .a8
    lda z:projDistance
    eor #$FF
    inc a
    lsr a
    lsr a
    lsr a
    adc z:projDistance
    sta a:WRDIVB
    rep #$20
    .a16
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    cmp #$0080
    bcs @notVisible
    sep #$20
    .a8
    clc
    bit z:projLateral+1
    bpl @centreX
    eor #$FF
@centreX:
    adc #$80
    sta z:projScreenX
    stz z:projAboveFlag
    lda z:flightAltitude
    sec
    sbc z:projPointHeight
    bcs @divideHeight
    eor #$FF
    inc a
    dec z:projAboveFlag
@divideHeight:
    stz a:WRDIVL
    lsr a
    lsr a
    lsr a
    sta a:WRDIVH
    lda z:projDistance
    sta a:WRDIVB
    rep #$20
    .a16
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda a:RDDIVL
    cmp #$0080
    bcc @scaleY
@offScreenY:
    sec
    rts
@scaleY:
    sep #$20
    .a8
    bit z:projAboveFlag
    bpl @below
    eor #$FF
    clc
    adc a:perspM7AdHdma
    bmi @offScreenY
    bra @testTop
@below:
    clc
    adc a:perspM7AdHdma
    bcs @offScreenY
@testTop:
    sec
    sbc #$20
    bcc @offScreenY
    xba
    lda z:projDistance
    xba
    sta z:projScreenY
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    eor #$07
    clc
    rts

; Sine terms of the rotation: projDySin = projPointY * WRMPYA / 256, projDxSin = projPointX * WRMPYA / 256
; (Math_MultiplySigned). In: WRMPYA = sine fraction. 8-bit A, 16-bit X. RTS.
WorldMap_RotateTermsA:
    ldx z:projPointY
    jsr Math_MultiplySigned
    stx z:projDySin
    ldx z:projPointX
    jsr Math_MultiplySigned
    stx z:projDxSin
    rts

; Cosine terms of the rotation: projDxCos = projPointX * WRMPYA / 256, projDyCos = projPointY * WRMPYA
; / 256 (Math_MultiplySigned). In: WRMPYA = cosine fraction. 8-bit A, 16-bit X. RTS.
WorldMap_RotateTermsB:
    ldx z:projPointX
    jsr Math_MultiplySigned
    stx z:projDxCos
    ldx z:projPointY
    jsr Math_MultiplySigned
    stx z:projDyCos
    rts

; Signed multiply by a fraction: X = X * WRMPYA / 256. In: X (16-bit, signed), WRMPYA (unsigned byte);
; the sign is taken from the N flag of the caller's ldx. 8-bit A. RTS.
Math_MultiplySigned:
    bpl @positive
    txa
    .a8
    eor #$FF
    clc
    adc #$01
    sta a:WRMPYB
    phx
    pla
    stz z:mulHighPartial+1
    lda a:RDMPYH
    sta z:mulHighPartial
    pla
    eor #$FF
    adc #$00
    sta a:WRMPYB
    clc
    rep #$20
    .a16
    lda z:mulHighPartial
    adc a:RDMPYL
    eor #$FFFF
    inc a
    tax
    sep #$20
    .a8
    rts
@positive:
    txa
    sta a:WRMPYB
    phx
    pla
    stz z:mulHighPartial+1
    lda a:RDMPYH
    sta z:mulHighPartial
    pla
    sta a:WRMPYB
    clc
    rep #$20
    .a16
    lda z:mulHighPartial
    adc a:RDMPYL
    tax
    sep #$20
    .a8
    rts

; Starts the effect of an item used on a character (Menu_StartItemEffect). In: X = item record offset in
; Stats_Items, Y = actor. effectColorSet = record byte 7, effectScriptPtr = word 12, weaponPieceTable =
; word 10; effectState = $C0; actionKind = $40 after saving it, animCallActive, colorCycle2 (4 bytes),
; animReturnPos, xSpeed and zSpeed in the saved* fields; clears pieceAnimFlags, animCallActive, animDelay,
; frameChanged, weaponOffset, effectPieceCount, colorCycle2, speeds, effectY, effectSpeedX,
; effectMoveDelay; effectX = 1. Needs DB = $7E. Leaves 16-bit A. RTL.
Item_BeginUseEffect:
    sep #$20
    .a8
    lda f:Stats_Items+7,x
    sta a:.loword(actors+Actor::effectColorSet),y
    lda #$C0
    sta a:.loword(actors+Actor::effectState),y
    lda a:.loword(actors+Actor::actionKind),y
    sta a:.loword(actors+Actor::savedActionKind),y
    lda a:.loword(actors+Actor::animCallActive),y
    sta a:.loword(actors+Actor::savedAnimCallActive),y
    lda #$40
    sta a:.loword(actors+Actor::actionKind),y
    lda #$00
    sta a:.loword(actors+Actor::pieceAnimFlags),y
    sta a:.loword(actors+Actor::animCallActive),y
    sta a:.loword(actors+Actor::animDelay),y
    sta a:.loword(actors+Actor::frameChanged),y
    sta a:.loword(actors+Actor::weaponOffset),y
    sta a:.loword(actors+Actor::effectPieceCount),y
    rep #$20
    .a16
    lda a:.loword(actors+Actor::colorCycle2),y
    sta a:.loword(actors+Actor::savedColorCycle2),y
    lda a:.loword(actors+Actor::colorCycle2+2),y
    sta a:.loword(actors+Actor::savedColorCycle2Hi),y
    lda a:.loword(actors+Actor::animReturnPos),y
    sta a:.loword(actors+Actor::savedAnimReturnPos),y
    lda a:.loword(actors+Actor::xSpeed),y
    sta a:.loword(actors+Actor::savedSpeeds),y
    lda a:.loword(actors+Actor::zSpeed),y
    sta a:.loword(actors+Actor::savedZSpeed),y
    lda f:Stats_Items+12,x
    sta a:.loword(actors+Actor::effectScriptPtr),y
    lda f:Stats_Items+10,x
    sta a:.loword(actors+Actor::weaponPieceTable),y
    lda #$0000
    sta a:.loword(actors+Actor::colorCycle2),y
    sta a:.loword(actors+Actor::xSpeed),y
    sta a:.loword(actors+Actor::zSpeed),y
    sta a:.loword(actors+Actor::effectY),y
    sta a:.loword(actors+Actor::effectSpeedX),y
    sta a:.loword(actors+Actor::effectMoveDelay),y
    inc a
    sta a:.loword(actors+Actor::effectX),y
    rtl

; Gives a layer 1 trigger tile its own number for Map_NumberTriggerTiles: copies the 4-byte property entry
; (layer1TileProps + X) and the 8-byte metatile (layer1Metatiles + 2X) to entry $C0 + n (n =
; triggerCopyOffset / 4), writes $C0 + n to the map cell (triggerRowPtr),Y and adds 4 to triggerCopyOffset.
; In: X = tile number * 4 (16-bit), Y = cell; DB = $7F. Leaves 16-bit A. RTL.
Map_AddTriggerTileLayer1:
    phy
    ldy z:triggerCopyOffset
    lda a:.loword(layer1TileProps),x
    sta a:.loword(layer1TileProps+768),y
    lda a:.loword(layer1TileProps+2),x
    sta a:.loword(layer1TileProps+770),y
    txa
    asl a
    tax
    tya
    asl a
    tay
    lda a:.loword(layer1Metatiles),x
    sta a:.loword(layer1Metatiles+1536),y
    lda a:.loword(layer1Metatiles+2),x
    sta a:.loword(layer1Metatiles+1538),y
    lda a:.loword(layer1Metatiles+4),x
    sta a:.loword(layer1Metatiles+1540),y
    lda a:.loword(layer1Metatiles+6),x
    sta a:.loword(layer1Metatiles+1542),y
    ply
    sep #$20
    .a8
    lda z:triggerCopyOffset
    lsr a
    lsr a
    ora #$C0
    sta (triggerRowPtr),y
    rep #$20
    .a16
    lda z:triggerCopyOffset
    clc
    adc #$0004
    sta z:triggerCopyOffset
    rtl

; Layer 2 version of Map_AddTriggerTileLayer1 (layer2TileProps, layer2Metatiles). RTL.
Map_AddTriggerTileLayer2:
    phy
    ldy z:triggerCopyOffset
    lda a:.loword(layer2TileProps),x
    sta a:.loword(layer2TileProps+768),y
    lda a:.loword(layer2TileProps+2),x
    sta a:.loword(layer2TileProps+770),y
    txa
    asl a
    tax
    tya
    asl a
    tay
    lda a:.loword(layer2Metatiles),x
    sta a:.loword(layer2Metatiles+1536),y
    lda a:.loword(layer2Metatiles+2),x
    sta a:.loword(layer2Metatiles+1538),y
    lda a:.loword(layer2Metatiles+4),x
    sta a:.loword(layer2Metatiles+1540),y
    lda a:.loword(layer2Metatiles+6),x
    sta a:.loword(layer2Metatiles+1542),y
    ply
    sep #$20
    .a8
    lda z:triggerCopyOffset
    lsr a
    lsr a
    ora #$C0
    sta (triggerRowPtr),y
    rep #$20
    .a16
    lda z:triggerCopyOffset
    clc
    adc #$0004
    sta z:triggerCopyOffset
    rtl

; Tests whether a controller can take character A (actor offset high byte: 0, 2, 4): present and not
; switched off (slotState), no status of status+1 & $C1 or status & $60, no controllerMask or
; heldControllerMask. Out: carry clear = yes. X (8-bit) preserved. RTL.
Controller_CanTakeCharacter:
    phx
    xba
    .a8
    lda #$00
    rep #$10
    .i16
    tax
    lda a:.loword(actors+Actor::slotState),x
    beq Controller_RefuseCharacter
    bmi Controller_RefuseCharacter
    lda a:.loword(actors+Actor::status+1),x
    and #$C1
    bne Controller_RefuseCharacter
    lda a:.loword(actors+Actor::status),x
    and #$60
    bne Controller_RefuseCharacter
    lda a:.loword(actors+Actor::controllerMask),x
    ora a:.loword(actors+Actor::heldControllerMask),x
    bne Controller_RefuseCharacter
    clc
    bra Controller_ReturnCharacterTest

; Shared ends of the controller tests: carry set (refused), then restores X and returns (RTL).
Controller_RefuseCharacter:
    sec

Controller_ReturnCharacterTest:
    sep #$10
    .i8
    plx
    rtl

; Tests whether a controller may keep character A (actor offset high byte): present and not switched off,
; no controllerMask or heldControllerMask, status+1 bit 7 clear. Out: carry clear = yes. X preserved. RTL.
Controller_CanKeepCharacter:
    phx
    xba
    .a8
    lda #$00
    rep #$10
    .i16
    tax
    lda a:.loword(actors+Actor::slotState),x
    beq Controller_RefuseCharacter
    bmi Controller_RefuseCharacter
    lda a:.loword(actors+Actor::controllerMask),x
    ora a:.loword(actors+Actor::heldControllerMask),x
    bne Controller_RefuseCharacter
    lda a:.loword(actors+Actor::status+1),x
    bmi Controller_RefuseCharacter
    clc
    bra Controller_ReturnCharacterTest

; Resets the PPU / CPU I/O at start-up: forced blank, NMITIMEN = 0, OBSEL / OAM address 0, BGMODE ..
; BG34NBA and all scroll registers 0, VMAIN $80 with VRAM address $8080, CGADD 0, window registers and
; $4202-$420D (multiply / divide, DMA / HDMA enable, timers, MEMSEL) 0, CGADSUB / SETINI / M7B / M7C / M7X 0,
; M7A / M7D = $0001, CGWSEL = $30, COLDATA = $E0, WRIO = $FF. Leaves 8-bit A/X/Y. RTL.
Ppu_ResetRegisters:
    sep #$30
    .a8
    .i8
    lda #$8F
    sta a:INIDISP
    stz a:NMITIMEN
    stz a:OBSEL
    stz a:OAMADDL
    stz a:OAMADDH
    ldx #$00
    txa
@clearBgRegs:
    sta a:BGMODE,x
    inx
    cpx #$08
    bne @clearBgRegs
    ldx #$00
@clearScroll:
    sta a:BG1HOFS,x
    sta a:BG1HOFS,x
    inx
    cpx #$08
    bcc @clearScroll
    ldx #$80
    stx a:VMAIN
    stx a:VMADDL
    stx a:VMADDH
    sta a:CGADD
    ldx #$00
@clearWindowRegs:
    sta a:W12SEL,x
    sta a:WRMPYA,x
    inx
    cpx #$0C
    bcc @clearWindowRegs
    ldx #$00
    sta a:CGADSUB
    sta a:SETINI
    sta a:M7B
    sta a:M7B
    sta a:M7C
    sta a:M7C
    sta a:M7X
    sta a:M7X
    lda #$01
    sta a:M7A
    stx a:M7A
    sta a:M7D
    stx a:M7D
    lda #$30
    sta a:CGWSEL
    lda #$E0
    sta a:COLDATA
    lda #$FF
    sta a:WRIO
    rtl

; Dash button: for each controller (0-2) driving a character (controllerCharMask non-zero, bit 7 clear),
; Party_TryStartDash with X = that actor, dashNewButtons = its controllerNewButtons and dashHeldButtons =
; its joypadHeld word, both written back afterwards (the dash may use them up). DB = $7E while it runs.
; Leaves 8-bit A, 16-bit X/Y. RTL.
Party_HandleDashInput:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda z:controllerCharMask
    beq @controller1
    bmi @controller1
    and #$06
    xba
    lda #$00
    tax
    ldy z:joypadHeld
    sty z:dashHeldButtons
    lda z:controllerNewButtons
    sta z:dashNewButtons
    jsr Party_TryStartDash
    lda z:dashNewButtons
    sta z:controllerNewButtons
    ldy z:dashHeldButtons
    sty z:joypadHeld
@controller1:
    lda z:controllerCharMask+1
    beq @controller2
    bmi @controller2
    and #$06
    xba
    lda #$00
    tax
    ldy z:joypadHeld+2
    sty z:dashHeldButtons
    lda z:controllerNewButtons+1
    sta z:dashNewButtons
    jsr Party_TryStartDash
    lda z:dashNewButtons
    sta z:controllerNewButtons+1
    ldy z:dashHeldButtons
    sty z:joypadHeld+2
@controller2:
    lda z:controllerCharMask+2
    beq @done
    bmi @done
    and #$06
    xba
    lda #$00
    tax
    ldy z:joypadHeld+4
    sty z:dashHeldButtons
    lda z:controllerNewButtons+2
    sta z:dashNewButtons
    jsr Party_TryStartDash
    lda z:dashNewButtons
    sta z:controllerNewButtons+2
    ldy z:dashHeldButtons
    sty z:joypadHeld+4
@done:
    plb
    rtl

; Dash for one controller's character (Party_HandleDashInput). In: X = actor (16-bit), dashNewButtons,
; dashHeldButtons. Status & $C160 or effectState: all new buttons but bits 1 and 6 and all held buttons
; cleared. attackRecoveryTimer, actionKind or moveTimer non-zero: Actor +$63 low nibble cleared and bit 7
; of the new and held buttons cleared. Otherwise, when new-button bit 7 was set (taken) and chargeGauge
; = 0: Actor +$63 bit 0, animId = 2, and each non-zero speed byte becomes 3 with its sign; standing
; still, xSpeed / ySpeed from facing (0: y -3, 1: y +3, 2: x +3, 3: x -3). 8-bit A. RTS.
Party_TryStartDash:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #$C160
    sep #$20
    .a8
    bne @blocked
    lda a:.loword(actors+Actor::effectState),x
    bne @blocked
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    ora a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::moveTimer),x
    bne @busy
    lda #$80
    trb z:dashNewButtons
    beq @done
    lda a:.loword(actors+Actor::chargeGauge),x
    ora a:.loword(actors+Actor::chargeGauge+1),x
    bne @done
    lda a:.loword(actors+99),x
    ora #$01
    sta a:.loword(actors+99),x
    lda #$02
    sta a:.loword(actors+Actor::animId),x
    lda a:.loword(actors+Actor::xSpeed),x
    beq @testYSpeed
    and #$80
    ora #$03
    sta a:.loword(actors+Actor::xSpeed),x
@testYSpeed:
    lda a:.loword(actors+Actor::ySpeed),x
    beq @testMoving
    and #$80
    ora #$03
    sta a:.loword(actors+Actor::ySpeed),x
@testMoving:
    ora a:.loword(actors+Actor::xSpeed),x
    bne @return
    .i16
    ldy #$8300
    lda a:.loword(actors+Actor::facing),x
    beq @setDashSpeed
    ldy #$0300
    dec a
    beq @setDashSpeed
    ldy #$0003
    dec a
    beq @setDashSpeed
    ldy #$0083
@setDashSpeed:
    phy
    pla
    sta a:.loword(actors+Actor::xSpeed),x
    pla
    sta a:.loword(actors+Actor::ySpeed),x
@done:
    rts
@busy:
    lda a:.loword(actors+99),x
    and #$F0
    sta a:.loword(actors+99),x
    lda #$80
    trb z:dashNewButtons
    lda #$80
    trb z:dashHeldButtons
    rts
@blocked:
    lda #$42
    eor #$FF
    trb z:dashNewButtons
    stz z:dashHeldButtons
    stz z:dashHeldButtons+1
@return:
    rts

; Loads the world-map marker sprite graphics unless autoFlightActive with flightMode bits 1-2 clear:
; DMA of World_MarkerTiles ($200 bytes) to VRAM word $7800 (channel 7), and 16 words from
; World_MarkerPalette to spritePaletteShadow+$E2 (colours 1-15 of sprite palette 7; the 16th word,
; the first word after the palette, lands on oamBuffer+0). Leaves 16-bit X. RTL.
World_LoadMarkerGraphics:
    sep #$20
    .a8
    lda z:autoFlightActive
    beq @load
    lda z:flightMode
    and #$06
    beq @done
@load:
    rep #$10
    .i16
    lda #$80
    sta a:VMAIN
    ldx #$7800
    stx a:VMADDL
    ldx #$1801
    stx a:DMAP7
    ldx #.loword(World_MarkerTiles)
    stx a:A1TL7
    lda #$C2
    sta a:A1B7
    ldx #$0200
    stx a:DASL7
    lda #$80
    sta a:MDMAEN
    ldx #$001E
    rep #$20
    .a16
@copyPalette:
    lda f:World_MarkerPalette,x
    sta a:spritePaletteShadow+226,x
    dex
    dex
    bpl @copyPalette
@done:
    rtl

WorldMap_RoamerPieceLists:
    .addr .loword(WorldMap_RoamerPieceData)
    .addr .loword(WorldMap_RoamerPieceData+5)
    .addr .loword(WorldMap_RoamerPieceData+22)
    .addr .loword(WorldMap_RoamerPieceData+39)
    .addr .loword(WorldMap_RoamerPieceData+56)
    .addr .loword(WorldMap_RoamerPieceData+97)
    .addr .loword(WorldMap_RoamerPieceData+138)
    .addr .loword(WorldMap_RoamerPieceData+179)

WorldMap_RoamerBlinkLists:
    .addr .loword(WorldMap_RoamerPieceData+220)
    .addr .loword(WorldMap_RoamerPieceData+228)
    .addr .loword(WorldMap_RoamerPieceData+236)
    .addr .loword(WorldMap_RoamerPieceData+244)

World_MarkerPalette:
    .word $001C, $31CA, $2907, $1CC8, $4F5C, $42B6, $3A30, $31AB
    .word $02B7, $5B35, $466F, $2DAC, $18A6, $7761, $267B

; Piece records of the roaming world-map sprites, addressed by WorldMap_RoamerPieceLists and
; WorldMap_RoamerBlinkLists (WorldMap_DrawRoamingSprite).
WorldMap_RoamerPieceData:
    .byte $01, $FC, $FC, $80
    .byte $3F, $04, $FA, $FF
    .byte $8C, $3F, $FA, $FA
    .byte $8B, $3F, $FF, $FE
    .byte $8E, $3F, $FF, $FA
    .byte $8D, $3F, $04, $F9
    .byte $FF, $8C, $3F, $F9
    .byte $F9, $8B, $3F, $FF
    .byte $FF, $8E, $3F, $FF
    .byte $F9, $8D, $3F, $04
    .byte $00, $00, $8E, $3F
    .byte $00, $F8, $8D, $3F
    .byte $F8, $00, $8C, $3F
    .byte $F8, $F8, $8B, $3F
    .byte $0A, $FA, $FA, $84
    .byte $3F, $FA, $FF, $85
    .byte $3F, $FF, $02, $8A
    .byte $3F, $FF, $F6, $87
    .byte $3F, $FA, $F6, $83
    .byte $3F, $FA, $02, $86
    .byte $3F, $FF, $FA, $88
    .byte $3F, $FF, $FF, $89
    .byte $3F, $F5, $00, $82
    .byte $3F, $F5, $F8, $81
    .byte $3F, $0A, $00, $04
    .byte $8A, $3F, $00, $F4
    .byte $87, $3F, $FA, $04
    .byte $86, $3F, $FA, $F4
    .byte $83, $3F, $00, $FA
    .byte $88, $3F, $00, $FF
    .byte $89, $3F, $FA, $FF
    .byte $85, $3F, $FA, $FA
    .byte $84, $3F, $F4, $00
    .byte $82, $3F, $F4, $F8
    .byte $81, $3F, $0A, $F9
    .byte $06, $86, $3F, $F9
    .byte $FE, $85, $3F, $F9
    .byte $FA, $84, $3F, $F9
    .byte $F2, $83, $3F, $00
    .byte $06, $8A, $3F, $00
    .byte $FE, $89, $3F, $00
    .byte $FA, $88, $3F, $00
    .byte $F2, $87, $3F, $F2
    .byte $00, $82, $3F, $F2
    .byte $F8, $81, $3F, $0A
    .byte $F0, $00, $82, $3F
    .byte $F0, $F8, $81, $3F
    .byte $F8, $08, $86, $3F
    .byte $F8, $00, $85, $3F
    .byte $F8, $F8, $84, $3F
    .byte $F8, $F0, $83, $3F
    .byte $00, $08, $8A, $3F
    .byte $00, $00, $89, $3F
    .byte $00, $F8, $88, $3F
    .byte $00, $F0, $87, $3F
    .byte $F8, $00, $8F, $7F
    .byte $F8, $F8, $8F, $3F
    .byte $F9, $F8, $8F, $3F
    .byte $F9, $00, $8F, $7F
    .byte $F9, $F8, $8F, $BF
    .byte $F9, $00, $8F, $FF
    .byte $F8, $F8, $8F, $BF
    .byte $F8, $00, $8F, $FF

World_MarkerTiles:
    .incbin "assets/gfx/sprites/unused_C2B8D6.bin"

; Steps the map palette animations on even frames: for each of the paletteAnimCount entries in
; paletteAnimEntries (16 bytes each), the delay byte (+2) counts down; below 0 it is reloaded from +3
; and PaletteAnim_StepEntry runs with A = the kind (+0). DB = $7E while it runs. RTL.
PaletteAnim_Update:
    sep #$30
    .a8
    .i8
    lda z:frameCounter
    lsr a
    bcs @done
    lda z:paletteAnimCount
    bne @start
@done:
    rtl
@start:
    sta z:paletteAnimLeft
    stz z:paletteAnimOffset
    phb
    lda #$7E
    pha
    plb
@nextEntry:
    sep #$30
    ldx z:paletteAnimOffset
    dec a:.loword(paletteAnimEntries+2),x
    bpl @advance
    lda a:.loword(paletteAnimEntries+3),x
    sta a:.loword(paletteAnimEntries+2),x
    lda a:.loword(paletteAnimEntries),x
    jsr PaletteAnim_StepEntry
    sep #$30
@advance:
    lda z:paletteAnimOffset
    clc
    adc #$10
    sta z:paletteAnimOffset
    dec z:paletteAnimLeft
    bne @nextEntry
    plb
    rtl

; Steps one palette animation entry. In: A = kind, X = entry offset, DB = $7E; +4 = palette row
; (byte offset), +6 = step, +8 = table / blend buffer address. Kind 0 / 1: rotates colours +10 .. +11 of
; the row up / down by one (+12 = count; 0 = nothing). 2: the same, +1 giving the way and flipping every
; +12 steps. 3 = 4: copies blend step +6 (15 colours from the buffer) to colours 1-15, +6 going 0-15
; and back (+1 = way). 5: colour 15 of the row from the table (bank $C8, step 0-14), step 15 restores it
; from bgPaletteCopy. 7: colours 1-15 from the table row of step 0-14, step 15 restores them; 6 and 8+:
; the same with steps 0-6 and 7. Width of A on return varies. RTS.
PaletteAnim_StepEntry:
    .a8
    cmp #$04
    bcs @kind4Up
    cmp #$03
    bne @notKind3
    lda #$04
    bra @kind4Up
@notKind3:
    cmp #$02
    bne @toRotate
    lda a:.loword(paletteAnimEntries+1),x
    tay
    lda a:.loword(paletteAnimEntries+6),x
    inc a
    cmp a:.loword(paletteAnimEntries+12),x
    bcc @storePingPongStep
    lda a:.loword(paletteAnimEntries+1),x
    eor #$01
    sta a:.loword(paletteAnimEntries+1),x
    lda #$00
@storePingPongStep:
    sta a:.loword(paletteAnimEntries+6),x
    tya
@toRotate:
    jmp @rotate
@kind4Up:
    cmp #$05
    bne @notKind5
    inc a:.loword(paletteAnimEntries+6),x
    rep #$30
    .a16
    .i16
    lda a:.loword(paletteAnimEntries+4),x
    ora #$001E
    tay
    lda a:.loword(paletteAnimEntries+6),x
    asl a
    and #$001E
    cmp #$001E
    bne @tableColour
    lda a:.loword(bgPaletteCopy),y
    sta a:bgPaletteShadow,y
    rts
@tableColour:
    clc
    adc a:.loword(paletteAnimEntries+8),x
    phx
    tax
    lda f:$C80000,x
    sta a:bgPaletteShadow,y
    plx
    rts
@notKind5:
    .a8
    cmp #$04
    bne @notKind4
    lda a:.loword(paletteAnimEntries+1),x
    bne @fadeDown
    lda a:.loword(paletteAnimEntries+6),x
    tay
    inc a
    cmp #$0F
    bcc @storeBlendStep
    lda a:.loword(paletteAnimEntries+1),x
    eor #$01
    sta a:.loword(paletteAnimEntries+1),x
    lda #$0F
    bra @storeBlendStep
@fadeDown:
    lda a:.loword(paletteAnimEntries+6),x
    tay
    dec a
    bpl @storeBlendStep
    lda a:.loword(paletteAnimEntries+1),x
    eor #$01
    sta a:.loword(paletteAnimEntries+1),x
    lda #$00
@storeBlendStep:
    sta a:.loword(paletteAnimEntries+6),x
    tya
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    rep #$30
    .a16
    lda a:.loword(paletteAnimEntries+4),x
    inc a
    inc a
    ora #$0600
    tay
    lda a:.loword(paletteAnimEntries+8),x
    clc
    adc f:RDMPYL
    phx
    tax
    lda #$001D
    mvn $7E0000,$7E0000
    plx
    sep #$30
    .a8
    .i8
    rts
@notKind4:
    cmp #$07
    bne @cycle8
    lda a:.loword(paletteAnimEntries+6),x
    inc a
    cmp #$10
    bcc @storeKind7Step
    lda #$00
@storeKind7Step:
    sta a:.loword(paletteAnimEntries+6),x
    cmp #$0F
    beq @restoreRow
@copyTableRow:
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    rep #$30
    .a16
    .i16
    lda a:.loword(paletteAnimEntries+4),x
    inc a
    inc a
    ora #$0600
    tay
    lda a:.loword(paletteAnimEntries+8),x
    clc
    adc f:RDMPYL
    phx
    tax
    lda #$001D
    mvn $C80000,$7E0000
    plx
    rts
@cycle8:
    lda a:.loword(paletteAnimEntries+6),x
    inc a
    .a8
    cmp #$08
    bcc @storeCycle8Step
    lda #$00
@storeCycle8Step:
    sta a:.loword(paletteAnimEntries+6),x
    cmp #$07
    bne @copyTableRow
@restoreRow:
    lda a:.loword(paletteAnimEntries+4),x
    tay
    phx
    .i8
    ldx #$0F
    rep #$20
    .a16
@restoreLoop:
    lda a:.loword(bgPaletteCopy+2),y
    sta a:bgPaletteShadow+2,y
    iny
    iny
    dex
    bne @restoreLoop
    sep #$20
    .a8
    plx
    rts
@rotate:
    cmp #$01
    lda a:.loword(paletteAnimEntries+12),x
    bne @haveCount
    rts
@haveCount:
    pha
    rep #$20
    .a16
    lda a:.loword(paletteAnimEntries+10),x
    sta z:rotateFirstColour
    lda a:.loword(paletteAnimEntries+4),x
    plx
    rep #$10
    .i16
    bcs @rotateDown
    sep #$20
    .a8
    ora z:rotateLastColour
    rep #$20
    .a16
    tay
    lda a:bgPaletteShadow,y
    pha
@rotateUpLoop:
    lda a:bgPaletteShadow-2,y
    sta a:bgPaletteShadow,y
    dey
    dey
    dex
    bne @rotateUpLoop
    pla
    sta a:bgPaletteShadow,y
    rts
@rotateDown:
    sep #$20
    .a8
    ora z:rotateFirstColour
    rep #$20
    .a16
    tay
    lda a:bgPaletteShadow,y
    pha
@rotateDownLoop:
    lda a:bgPaletteShadow+2,y
    sta a:bgPaletteShadow,y
    iny
    iny
    dex
    bne @rotateDownLoop
    pla
    sta a:bgPaletteShadow,y
    rts

; Sets up the map's palette animations (Map_LoadHeader): paletteAnimCount = 0; when mapHeaderArg bit 7
; is set: copies bgPaletteShadow / spritePaletteShadow to bgPaletteCopy / spritePaletteCopy, blend
; buffers start at 7E:D300, and each entry byte of PaletteAnim_Entries from the offset of animation
; set n (mapHeaderArg & $7F; PaletteAnim_Offsets) up to that of n + 1 goes through
; PaletteAnim_SetupEntry into the next 16-byte paletteAnimEntries slot. DB = $7E while it runs. RTL.
PaletteAnim_Setup:
    sep #$30
    .a8
    .i8
    stz z:paletteAnimCount
    lda z:mapHeaderArg
    bmi @enabled
    rtl
@enabled:
    phb
    lda #$7E
    pha
    plb
    lda z:mapHeaderArg
    and #$7F
    tax
    rep #$20
    .a16
    ldy #$00
@copyPalettes:
    lda a:bgPaletteShadow,y
    sta a:.loword(bgPaletteCopy),y
    lda a:spritePaletteShadow,y
    sta a:.loword(spritePaletteCopy),y
    iny
    iny
    bne @copyPalettes
    sep #$20
    .a8
    lda f:PaletteAnim_Offsets+1,x
    sta z:paletteAnimEnd
    stz z:paletteAnimEnd+1
    lda f:PaletteAnim_Offsets,x
    tax
    rep #$20
    .a16
    lda #$D300
    sta z:blendBufferNext
    sep #$20
    .a8
    rep #$10
    .i16
@nextEntry:
    lda f:PaletteAnim_Entries,x
    jsr PaletteAnim_SetupEntry
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    tay
    sep #$20
    .a8
    inc z:paletteAnimCount
    inx
    cpx z:paletteAnimEnd
    bcc @nextEntry
    plb
    rtl

; Sets up one palette animation entry from the byte A (X = its index in PaletteAnim_Entries, Y = entry
; offset): bit 7 = a second byte follows (X + 1), times $1E = table row offset; bits 0-2 * 32 = palette row
; (+4); bits 3-4 = delay (+2, +3); bits 5-6 = kind (+0); +8 = row offset + the table base (first word of
; PaletteAnim_Data; with bit 7 clear the multiplier still holds the previous product). Kinds 0-2:
; PaletteAnim_FindColourRange. 3 / 4: blend buffer (Palette_BuildBlendSteps for colours 1-15) toward the
; 15 words at 01:BEFD (kind 3; that address lies inside Map_TestTileShapeHorizontal) or the table row in
; bank $C8 (kind 4); +8 = the buffer, blendBufferNext + $1E0. RTS.
PaletteAnim_SetupEntry:
    pha
    bpl @decode
    inx
    lda f:PaletteAnim_Entries,x
    sta f:WRMPYA
    .a8
    lda #$1E
    sta f:WRMPYB
@decode:
    pla
    pha
    and #$07
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:.loword(paletteAnimEntries+4),y
    lda #$00
    sta a:.loword(paletteAnimEntries+5),y
    pla
    lsr a
    lsr a
    lsr a
    pha
    and #$03
    sta a:.loword(paletteAnimEntries+2),y
    sta a:.loword(paletteAnimEntries+3),y
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(paletteAnimEntries+6),y
    lda f:RDMPYL
    clc
    adc f:PaletteAnim_Data
    sta a:.loword(paletteAnimEntries+8),y
    sep #$20
    .a8
    lda #$00
    sta a:.loword(paletteAnimEntries+1),y
    pla
    lsr a
    lsr a
    sta a:.loword(paletteAnimEntries),y
    cmp #$04
    beq @kind4Target
    cmp #$03
    beq @kind3Target
    bcs @done
    jmp PaletteAnim_FindColourRange
@done:
    rts
@kind3Target:
    phx
    phy
    rep #$20
    .a16
    lda #$BEFD
    sta z:blendTargetPtr
    lda #$0001
    sta z:blendTargetPtr+2
    bra @buildSteps
@kind4Target:
    phx
    phy
    rep #$20
    lda a:.loword(paletteAnimEntries+8),y
    sta z:blendTargetPtr
    lda #$00C8
    sta z:blendTargetPtr+2
@buildSteps:
    ldx a:.loword(paletteAnimEntries+4),y
    inx
    inx
    .i16
    ldy #$0000
@nextColour:
    lda [blendTargetPtr],y
    sta z:blendTargetColour
    lda a:bgPaletteShadow,x
    sta z:blendColour
    phy
    phx
    tya
    clc
    adc z:blendBufferNext
    sta z:blendOutPtr
    jsr Palette_BuildBlendSteps
    rep #$30
    plx
    ply
    inx
    inx
    iny
    iny
    cpy #$001E
    bcc @nextColour
    ply
    plx
    lda z:blendBufferNext
    sta a:.loword(paletteAnimEntries+8),y
    clc
    adc #$01E0
    sta z:blendBufferNext
    rts

; Builds the 16 blend steps of one colour, a row apart ($1E bytes) from blendOutPtr: step f (0, $11 ..
; $FF) mixes each component as (target * (f + 1) + start * (255 - f)) / 256; step 0 = blendColour, last =
; blendTargetColour. A colour with bit 15 set is stored unchanged in all 16. In: blendTargetColour,
; blendColour, blendOutPtr. Leaves 8-bit A/X/Y. RTS.
Palette_BuildBlendSteps:
    lda z:blendTargetColour
    asl a
    asl a
    asl a
    xba
    sep #$30
    .a8
    .i8
    and #$1F
    sta z:blendTargetGreen
    lda z:blendTargetColour
    and #$1F
    sta z:blendTargetRed
    lda z:blendTargetColour+1
    lsr a
    lsr a
    and #$1F
    sta z:blendTargetBlue
    rep #$20
    .a16
    lda z:blendColour
    asl a
    asl a
    asl a
    xba
    sep #$20
    .a8
    and #$1F
    sta z:blendStartGreen
    lda z:blendColour
    and #$1F
    sta z:blendStartRed
    lda z:blendColour+1
    lsr a
    lsr a
    and #$1F
    sta z:blendStartBlue
    lda #$00
    sta z:blendFraction
@nextStep:
    lda z:blendColour+1
    bpl @blendChannels
    jmp @storeStep
@blendChannels:
    ldx z:blendTargetRed
    lda z:blendFraction
    bne @interpolateRed
    ldx z:blendStartRed
    bra @storeRed
@interpolateRed:
    inc a
    beq @storeRed
    xba
    txa
    sta f:WRMPYA
    xba
    sta f:WRMPYB
    eor #$FF
    inc a
    tax
    ldy z:blendStartRed
    rep #$20
    .a16
    lda f:RDMPYL
    pha
    sep #$20
    .a8
    txa
    xba
    tya
    rep #$20
    .a16
    sta f:WRMPYA
    pla
    nop
    clc
    adc f:RDMPYL
    xba
    sep #$20
    .a8
    tax
@storeRed:
    stx z:blendColour
    ldx z:blendTargetBlue
    lda z:blendFraction
    bne @interpolateBlue
    ldx z:blendStartBlue
    bra @storeBlue
@interpolateBlue:
    inc a
    beq @storeBlue
    xba
    txa
    sta f:WRMPYA
    xba
    sta f:WRMPYB
    eor #$FF
    inc a
    tax
    ldy z:blendStartBlue
    rep #$20
    .a16
    lda f:RDMPYL
    pha
    sep #$20
    .a8
    txa
    xba
    tya
    rep #$20
    .a16
    sta f:WRMPYA
    pla
    nop
    nop
    clc
    adc f:RDMPYL
    xba
    sep #$20
    .a8
    tax
@storeBlue:
    stx z:blendColour+1
    ldx z:blendTargetGreen
    lda z:blendFraction
    bne @interpolateGreen
    ldx z:blendStartGreen
    bra @packColour
@interpolateGreen:
    inc a
    beq @packColour
    xba
    txa
    sta f:WRMPYA
    xba
    sta f:WRMPYB
    eor #$FF
    inc a
    tax
    ldy z:blendStartGreen
    rep #$20
    .a16
    lda f:RDMPYL
    pha
    sep #$20
    .a8
    txa
    xba
    tya
    rep #$20
    .a16
    sta f:WRMPYA
    pla
    nop
    clc
    adc f:RDMPYL
    xba
    sep #$20
    .a8
    tax
@packColour:
    txa
    asl a
    asl a
    asl a
    asl a
    rol z:blendColour+1
    asl a
    rol z:blendColour+1
    ora z:blendColour
    sta z:blendColour
    ldy #$00
@storeStep:
    rep #$20
    .a16
    lda z:blendColour
    sta (blendOutPtr),y
    lda z:blendOutPtr
    clc
    adc #$001E
    sta z:blendOutPtr
    sep #$20
    .a8
    lda z:blendFraction
    clc
    adc #$11
    sta z:blendFraction
    bcs @done
    jmp @nextStep
@done:
    rts

; Finds the colours a rotating entry works on: in colours 1-15 of the row (+4), the first with bit 15
; clear up to the one before the next with bit 15 set (else up to 15; no such colour = 1-15).
; In: Y = entry offset. Out: +10 / +11 = byte offsets of the first / last colour, +12 = last - first.
; X, Y preserved. 8-bit A. RTS.
PaletteAnim_FindColourRange:
    phx
    phy
    .a8
    lda #$00
    xba
    lda a:.loword(paletteAnimEntries+4),y
    inc a
    inc a
    tax
    .i16
    ldy #$0001
@findFirst:
    lda a:bgPaletteShadow+1,x
    bpl @foundFirst
    inx
    inx
    iny
    cpy #$0010
    bcc @findFirst
    lda #$01
    xba
    lda #$03
    bra @storeRange
@foundFirst:
    tya
    xba
    inx
    inx
    iny
@findEnd:
    lda a:bgPaletteShadow+1,x
    bmi @storeRange
    inx
    inx
    iny
    cpy #$0010
    bcc @findEnd
@storeRange:
    tya
    dec a
    xba
    ply
    plx
    rep #$20
    .a16
    sta z:colourRangeFirst
    asl a
    sta a:.loword(paletteAnimEntries+10),y
    sep #$20
    .a8
    lda z:colourRangeEnd
    sec
    sbc z:colourRangeFirst
    sta a:.loword(paletteAnimEntries+12),y
    rts
    .res 32, $00

; Starts the weapon trail of an attack (AnimScript_Run) unless weaponTrailActive, when the actor's trail
; kind (weaponTrails + X/8 + $30) is non-zero: Actor +$2E = 0, weaponTrailActive + 1, record 0 from
; WeaponTrail_InitRecord, copied to records 1-2; attackLevel 3-5 starts record 1 (kind | $50, 10 frames
; later), 6+ also record 2 (kind | $A0); trail kind 2 gives records 1 / 2 speed +2 / +4. Then Actor +$8D
; + 1 and WeaponTrail_LoadTiles. In: X = actor (16-bit). RTL.
WeaponTrail_Start:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::weaponTrailActive),x
    beq @idle
@return:
    rtl
@idle:
    rep #$20
    .a16
    txa
    lsr a
    lsr a
    lsr a
    tay
    sep #$20
    .a8
    lda a:.loword(weaponTrails+48),y
    beq @return
    stz a:.loword(actors+Actor::trailHitMask),x
    inc a:.loword(actors+Actor::weaponTrailActive),x
    jsr WeaponTrail_InitRecord
    jsr WeaponTrail_CopyRecord
    sep #$20
    lda a:.loword(actors+Actor::attackLevel),x
    cmp #$06
    bcc @testLevel3
    lda a:.loword(weaponTrails),y
    pha
    ora #$50
    sta a:.loword(weaponTrails+16),y
    pla
    ora #$A0
    sta a:.loword(weaponTrails+32),y
    bra @testKind2
@testLevel3:
    cmp #$03
    bcc @loadTiles
    lda a:.loword(weaponTrails),y
    ora #$50
    sta a:.loword(weaponTrails+16),y
@testKind2:
    lda a:.loword(weaponTrails),y
    and #$07
    cmp #$02
    bne @loadTiles
    lda a:.loword(weaponTrails+10),y
    clc
    adc #$02
    sta a:.loword(weaponTrails+26),y
    adc #$02
    sta a:.loword(weaponTrails+42),y
@loadTiles:
    inc a:.loword(actors+Actor::trailRestream),x
    jsr WeaponTrail_LoadTiles
    rtl

; Fills the trail's 8 tile-stream words at [effectStreamPtr] + $40 (bank DB) from an 8-byte row of
; WeaponTrail_TileRows chosen by trail kind (kinds 1 / 2 also by facing 0-1 or 2-3): byte $FF gives $CB00,
; other bytes n * 32 + actor * 8 + $2000. In: X = actor, Y = record offset. X, Y preserved. RTS.
WeaponTrail_LoadTiles:
    phx
    stx z:trailActor
    lda a:.loword(weaponTrails),y
    phy
    ldy a:.loword(actors+Actor::effectStreamPtr),x
    .a8
    cmp #$01
    bne @notKind1
    lda a:.loword(actors+Actor::facing),x
    .i16
    ldx #.loword(WeaponTrail_TileRows)
    cmp #$02
    bcs @haveRows
    ldx #.loword(WeaponTrail_TileRows+8)
    bra @haveRows
@notKind1:
    cmp #$02
    bne @kind3Up
    lda a:.loword(actors+Actor::facing),x
    ldx #.loword(WeaponTrail_TileRows+16)
    cmp #$02
    bcs @haveRows
    ldx #.loword(WeaponTrail_TileRows+24)
    bra @haveRows
@kind3Up:
    ldx #.loword(WeaponTrail_TileRows+32)
    cmp #$03
    beq @haveRows
    ldx #.loword(WeaponTrail_TileRows+40)
    cmp #$04
    beq @haveRows
    ldx #.loword(WeaponTrail_TileRows+48)
@haveRows:
    rep #$20
    .a16
    tya
    clc
    adc #$0040
    tay
    lda z:trailActor
    asl a
    asl a
    asl a
    clc
    adc #$2000
    sta z:trailTileBase
    lda #$0008
@nextTile:
    pha
    lda f:$D40000,x
    and #$00FF
    cmp #$00FF
    bne @tileNumber
    lda #$CB00
    bra @storeTile
@tileNumber:
    asl a
    asl a
    asl a
    asl a
    asl a
    adc z:trailTileBase
@storeTile:
    sta a:$0000,y
    iny
    iny
    inx
    pla
    dec a
    bne @nextTile
    ply
    plx
    rts
