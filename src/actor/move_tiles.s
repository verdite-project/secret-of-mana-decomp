; actor/move_tiles.s
; C0:D74F-C0:D962  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Actor_CheckTargetTile, Actor_ApplyMove

; Collision test for the step of actor moveActor. Runs Map_TestActorStep (for a character not when
; eventFlags+1 bit 0, a door walk below mode 5, partyScriptControl / eventGatherPending bit 7, or an
; event while a character has displayFlags bit 7); for a character whose step was deflected
; (moveDeflectedX/Y) it re-runs Party_LimitToScreen on the single-axis step. Then reads the target
; cell from the layer map (7F:0000, or 7F:4000 for moveLayerFlags bit 7) and its 4 property bytes
; (layer1TileProps / layer2TileProps), and updates moveLayerFlags (props bit 3: layer switch, bits
; 0-2: level). Out: carry set = blocked (after a Party_LimitToScreen refusal with both speeds zeroed and A 16-bit); clear = targetCellIndex, targetTileNumber, targetTileProps(2)
; set.
Actor_CheckTargetTile:
    sep #$20
    .a8
    rep #$10
    .i16
    lda #$7F
    sta z:moveTileProps+2
    sta z:moveLayerCells+2
    lda z:moveLayerFlags
    bmi @layer2
    ldx #$0000
    stx z:moveLayerCells
    ldx #$B800
    stx z:moveTileProps
    bra @setUp
@layer2:
    ldx #$4000
    stx z:moveLayerCells
    ldx #$BC00
    stx z:moveTileProps
@setUp:
    ldx #$0000
    stx z:moveDeflectedY
    sep #$20
    lda z:moveActor+1
    cmp #$06
    bcs @testStep
    lda a:.loword(eventFlags+1)
    lsr a
    bcs @skipStepTest
    lda z:mapChangeState
    bit #MAP_STATE_DOOR_WALK
    beq @checkScriptControl
    lda z:doorWalkMode
    cmp #$05
    bcc @skipStepTest
@checkScriptControl:
    lda z:partyScriptControl
    ora z:eventGatherPending
    bmi @skipStepTest
    lda z:eventState
    beq @testStep
    lda a:.loword(actors+Actor::displayFlags)
    ora a:.loword(actors+1*.sizeof(Actor)+Actor::displayFlags)
    ora a:.loword(actors+2*.sizeof(Actor)+Actor::displayFlags)
    bpl @testStep
@skipStepTest:
    brl @readTile
@testStep:
    jsl Map_TestActorStep
    bcc @stepOpen
    rts
@cancelStep:
    rep #$20
    .a16
    stz z:moveSpeedX
    sec
    rts
@stepOpen:
    sep #$20
    .a8
    lda z:moveActor+1
    cmp #$06
    bcs @readTile
    lda z:moveDeflectedY
    beq @testDeflectX
    lda z:moveSpeedX
    beq @readTile
    lda z:moveSpeedY
    sta z:moveDeflectedY
    stz z:moveSpeedY
    jsr Party_LimitToScreen
    bcs @cancelStep
    sep #$20
    lda z:moveDeflectedY
    sta z:moveSpeedY
    bra @readTile
@testDeflectX:
    lda z:moveDeflectedX
    beq @readTile
    lda z:moveSpeedY
    beq @readTile
    lda z:moveSpeedX
    sta z:moveDeflectedX
    stz z:moveSpeedX
    jsr Party_LimitToScreen
    bcs @cancelStep
    sep #$20
    lda z:moveDeflectedX
    sta z:moveSpeedX
@readTile:
    sep #$20
    rep #$10
    lda z:moveSpeedX
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @stepLeft
    clc
    adc z:moveX
    cmp z:layer1PixelWidth
    bcc @storeColumn
    sbc z:layer1PixelWidth
    bra @storeColumn
@stepLeft:
    eor #$FFFF
    sec
    adc z:moveX
    bpl @storeColumn
    clc
    adc z:layer1PixelWidth
@storeColumn:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:targetCellIndex
    sep #$20
    .a8
    lda z:moveSpeedY
    cmp #$80
    rep #$20
    .a16
    and #$007F
    bcs @stepUp
    clc
    adc z:moveY
    cmp z:layer1PixelHeight
    bcc @makeIndex
    sbc z:layer1PixelHeight
    bra @makeIndex
@stepUp:
    eor #$FFFF
    sec
    adc z:moveY
    bpl @makeIndex
    clc
    adc z:layer1PixelHeight
@makeIndex:
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:targetCellIndex
    sta z:targetCellIndex
    tay
    lda [moveLayerCells],y
    and #$00FF
    sta z:targetTileNumber
    asl a
    asl a
    tay
    lda [moveTileProps],y
    sta z:targetTileProps
    iny
    iny
    lda [moveTileProps],y
    sta z:targetTileProps2
    sep #$20
    .a8
    lda z:targetTileProps
    and #$08
    beq @notLayerSwitch
    and z:moveLayerFlags
    bne @done
    lda z:moveLayerFlags
    eor #$88
    and #$F8
    sta z:moveLayerFlags
    bra @done
@notLayerSwitch:
    lda z:targetTileProps
    and #$07
    cmp #$03
    bcc @setLayerLevel
    lda z:moveLayerFlags
    and #$F7
    bra @storeLayerFlags
@setLayerLevel:
    sta z:targetLayerLevel
    lda z:moveLayerFlags
    and #$F0
    ora z:targetLayerLevel
@storeLayerFlags:
    sta z:moveLayerFlags
@done:
    clc
    rts

; Commits the step of actor X: stores moveLayerFlags in layerFlags (an uncontrolled character on a
; bit-3 tile takes bit 7 from the leader's), records a changed ground effect (targetTileProps2 into
; lastGroundEffect, groundEffect, +$49), and adds the sign-magnitude speeds to xPos/yPos wrapped
; at the layer 1 size (also for an actor on layer 2). For a character (slot 0-2) cameraStepX/Y = the speed when the new screen
; position is past the scroll margin in the move direction (x $38/$C8, y $48/$B0), else 0; for an
; object they are 0. In: X = actor, move scratch. A returns 8- or 16-bit depending on the path.
Actor_ApplyMove:
    sep #$20
    .a8
    .i16
    cpx #3*.sizeof(Actor)
    bcs @storeLayerFlags
    lda z:moveLayerFlags
    and #$08
    beq @storeLayerFlags
    lda a:.loword(actors+Actor::controllerMask),x
    bne @storeLayerFlags
    phx
    ldx z:leaderActor
    asl z:moveLayerFlags
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    ror z:moveLayerFlags
    plx
@storeLayerFlags:
    lda z:moveLayerFlags
    sta a:.loword(actors+Actor::layerFlags),x
    lda z:targetTileProps2
    cmp a:.loword(actors+Actor::lastGroundEffect),x
    beq @stepX
    sta a:.loword(actors+Actor::lastGroundEffect),x
    sta a:.loword(actors+Actor::groundEffect),x
    lda z:targetTileProps2+1
    sta a:.loword(actors+Actor::groundEventHigh),x
@stepX:
    lda z:moveSpeedX
    sta z:cameraStepX
    beq @stepY
    bmi @stepLeft
    rep #$20
    .a16
    and #$007F
    clc
    adc a:.loword(actors+Actor::xPos),x
    cmp z:layer1PixelWidth
    bcc @storeX
    sbc z:layer1PixelWidth
    bra @storeX
@stepLeft:
    rep #$20
    and #$007F
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::xPos),x
    bpl @storeX
    clc
    adc z:layer1PixelWidth
@storeX:
    sta a:.loword(actors+Actor::xPos),x
    cpx #3*.sizeof(Actor)
    bcs @noScrollX
    sec
    sbc z:moveCameraX
    bcs @testMarginX
    adc z:layer1PixelWidth
@testMarginX:
    bit z:moveSpeedX-1                  ; 16-bit bit of $1D-$1E: N = moveSpeedX sign
    bpl @movingRight
    cmp #$0038
    bcs @noScrollX
    bcc @stepY
@movingRight:
    cmp #$00C8
    bcs @stepY
@noScrollX:
    sep #$20
    .a8
    stz z:cameraStepX
@stepY:
    sep #$20
    lda z:moveSpeedY
    sta z:cameraStepY
    beq @done
    bmi @stepUp
    rep #$20
    .a16
    and #$007F
    clc
    adc a:.loword(actors+Actor::yPos),x
    cmp z:layer1PixelHeight
    bcc @storeY
    sbc z:layer1PixelHeight
    bra @storeY
@stepUp:
    rep #$20
    and #$007F
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::yPos),x
    bpl @storeY
    clc
    adc z:layer1PixelHeight
@storeY:
    sta a:.loword(actors+Actor::yPos),x
    cpx #3*.sizeof(Actor)
    bcs @done
    sec
    sbc z:moveCameraY
    bcs @testMarginY
    adc z:layer1PixelHeight
@testMarginY:
    bit z:moveSpeedY-1                  ; 16-bit bit of $1E-$1F: N = moveSpeedY sign
    bpl @movingDown
    cmp #$0048
    bcs @noScrollY
    bcc @done
@movingDown:
    cmp #$00B0
    bcs @done
@noScrollY:
    sep #$20
    .a8
    stz z:cameraStepY
@done:
    rts
