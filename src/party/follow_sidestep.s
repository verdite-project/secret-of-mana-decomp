; party/follow_sidestep.s
; C1:B729-C1:B93E  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Party_SteerFollowerAroundObstacle

; Party follower blocked by a wall: moveActor = Y, picks the layer's cell and tile-property maps
; (layerFlags bit 7: layer 2) and the cell under the actor (sidestepCell), then by its speeds:
; only x -> Party_FollowerSidestepVertically, only y -> Party_FollowerSidestepHorizontally, both ->
; Party_FollowerReverseVerticalSpeed, none -> nothing. In: Y = actor. Entered with jsl; D = $0000; RTL.
Party_SteerFollowerAroundObstacle:
    tyx
    stx z:moveActor
    sep #$20
    .a8
    lda a:.loword(actors+Actor::layerFlags),x
    cmp #$80
    and #$03
    sta z:sidestepLayerBits
    rep #$20
    .a16
    bcs @layer2
    lda #$0000
    sta z:moveLayerCells
    lda #$B800
    sta z:moveTileProps
    bra @haveLayer
@layer2:
    lda #$4000
    sta z:moveLayerCells
    lda #$BC00
    sta z:moveTileProps
@haveLayer:
    lda a:.loword(actors+Actor::xSpeed),x
    sta z:sidestepSpeedX
    beq @notMoving
    lda a:.loword(actors+Actor::xPos),x
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:sidestepCell
    lda a:.loword(actors+Actor::yPos),x
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:sidestepCell
    sta z:sidestepCell
    sep #$20
    .a8
    lda #$7F
    sta z:moveLayerCells+2
    sta z:moveTileProps+2
    lda z:sidestepSpeedX
    beq @onlyVertical
    lda z:sidestepSpeedY
    beq @onlyHorizontal
    bne @diagonal
@notMoving:
    rtl
@onlyHorizontal:
    jsr Party_FollowerSidestepVertically
    rtl
@onlyVertical:
    jsr Party_FollowerSidestepHorizontally
    rtl
@diagonal:
    jsr Party_FollowerReverseVerticalSpeed
    rtl

; Follower moving only vertically: sidestepSideCell = the cell one row ahead in its y direction
; (wrapping at layer1Height). Toggles trailHitMask bit 0 to pick one side per call (alternating right
; and left) and tests up to 4 columns that way; at the first free one sets xSpeed = 3 (right) or $83
; (left) and moveTimer = 6 * columns + 2. All 4 blocked: nothing. In: X = actor, sidestepCell.
Party_FollowerSidestepHorizontally:
    sep #$20
    .a8
    lda z:sidestepCell
    asl a
    sta z:sidestepSideCell
    lda z:sidestepCell+1
    rol a
    bit z:sidestepSpeedY
    bmi @rowAbove
    inc a
    cmp z:layer1Height
    bcc @haveSideRow
    sbc z:layer1Height
    bra @haveSideRow
@rowAbove:
    dec a
    bpl @haveSideRow
    clc
    adc z:layer1Height
@haveSideRow:
    lsr a
    sta z:sidestepSideCell+1
    ror z:sidestepSideCell
    lda #$01
    sta z:sidestepTiles
    lda a:.loword(actors+Actor::trailHitMask),x
    eor #$01
    sta a:.loword(actors+Actor::trailHitMask),x
    lsr a
    bcs @tryLeft
    jsr Map_TestSidestepRight
    bcc @rightFree
    inc z:sidestepTiles
    jsr Map_TestSidestepRight
    bcc @rightFree
    inc z:sidestepTiles
    jsr Map_TestSidestepRight
    bcc @rightFree
    inc z:sidestepTiles
    jsr Map_TestSidestepRight
    bcc @rightFree
    rts
@rightFree:
    sep #$20
    lda #$03
    bra @setSpeed
@tryLeft:
    jsr Map_TestSidestepLeft
    bcc @leftFree
    inc z:sidestepTiles
    jsr Map_TestSidestepLeft
    bcc @leftFree
    inc z:sidestepTiles
    jsr Map_TestSidestepLeft
    bcc @leftFree
    inc z:sidestepTiles
    jsr Map_TestSidestepLeft
    bcc @leftFree
    rts
@leftFree:
    sep #$20
    lda #$83
@setSpeed:
    sta a:.loword(actors+Actor::xSpeed),x
    lda z:sidestepTiles
    asl a
    sta z:sidestepTiles
    asl a
    adc z:sidestepTiles
    clc
    adc #$02
    sta a:.loword(actors+Actor::moveTimer),x
    rts

; Moves sidestepCell and sidestepSideCell one column left (wrapping at layer1Width) and tests both
; (Map_TestSidestepColumn). Out: carry set = blocked.
Map_TestSidestepLeft:
    sep #$20
    .a8
    lda z:sidestepCell
    and #$7F
    dec a
    bpl Map_TestSidestepColumn
    clc
    adc z:layer1Width
    bra Map_TestSidestepColumn

; Moves sidestepCell and sidestepSideCell one column right (wrapping) and tests both. Out: carry set
; = blocked.
Map_TestSidestepRight:
    sep #$20
    .a8
    lda z:sidestepCell
    and #$7F
    inc a
    cmp z:layer1Width
    bcc Map_TestSidestepColumn
    sbc z:layer1Width

; Stores column A into sidestepCell and sidestepSideCell (each keeps its row), then falls into
; Map_TestSidestepTiles.
Map_TestSidestepColumn:
    bit z:sidestepCell
    bpl @storeCell
    .a8
    ora #$80
@storeCell:
    sta z:sidestepCell
    and #$7F
    bit z:sidestepSideCell
    bpl @storeSideCell
    ora #$80
@storeSideCell:
    sta z:sidestepSideCell

; Tests sidestepSideCell, then sidestepCell (falling into Map_IsTileSolid with Y = sidestepCell).
; Out: carry set = either is solid.
Map_TestSidestepTiles:
    rep #$20
    .a16
    ldy z:sidestepSideCell
    jsr Map_IsTileSolid
    bcc @sideFree
    rts
@sideFree:
    rep #$20
    ldy z:sidestepCell

; Tests whether the cell Y of [moveLayerCells] is solid for the sidestep: tile properties at
; [moveTileProps] + tile * 4: shape (byte 0 & 7) 3, or 1/2 when shape ^ sidestepLayerBits = 3, or
; byte 2 high nibble $1 = solid. Out: carry set = solid; A 8-bit.
Map_IsTileSolid:
    lda [moveLayerCells],y
    .a16
    and #$00FF
    asl a
    asl a
    tay
    sep #$20
    .a8
    lda [moveTileProps],y
    and #$07
    beq @testSolidNibble
    cmp #$04
    bcs @testSolidNibble
    cmp #$03
    beq @solid
    eor z:sidestepLayerBits
    cmp #$03
    beq @solid
@testSolidNibble:
    iny
    iny
    lda [moveTileProps],y
    and #$F0
    cmp #$10
    beq @solid
    clc
    rts
@solid:
    sec
    rts

; Follower moving only horizontally: sidestepSideCell = the cell one column ahead in its x
; direction. Toggles trailHitMask bit 0 to pick down or up (alternating) and tests up to 4 rows that way;
; at the first free one sets ySpeed = 3 (down) or $83 (up) and moveTimer = 6 * rows + 8. All 4
; blocked: nothing. In: X = actor, sidestepCell.
Party_FollowerSidestepVertically:
    sep #$20
    .a8
    lda z:sidestepCell
    and #$7F
    bit z:sidestepSpeedX
    bmi @columnLeft
    inc a
    cmp z:layer1Width
    bcc @haveSideColumn
    sbc z:layer1Width
    bra @haveSideColumn
@columnLeft:
    dec a
    bpl @haveSideColumn
    clc
    adc z:layer1Width
@haveSideColumn:
    bit z:sidestepCell
    bpl @storeSideCell
    ora #$80
@storeSideCell:
    sta z:sidestepSideCell
    lda #$01
    sta z:sidestepTiles
    lda a:.loword(actors+Actor::trailHitMask),x
    eor #$01
    sta a:.loword(actors+Actor::trailHitMask),x
    lsr a
    bcs @tryUp
    jsr Map_TestSidestepDown
    bcc @downFree
    inc z:sidestepTiles
    jsr Map_TestSidestepDown
    bcc @downFree
    inc z:sidestepTiles
    jsr Map_TestSidestepDown
    bcc @downFree
    inc z:sidestepTiles
    jsr Map_TestSidestepDown
    bcc @downFree
    rts
@downFree:
    sep #$20
    lda #$03
    bra @setSpeed
@tryUp:
    jsr Map_TestSidestepUp
    bcc @upFree
    inc z:sidestepTiles
    jsr Map_TestSidestepUp
    bcc @upFree
    inc z:sidestepTiles
    jsr Map_TestSidestepUp
    bcc @upFree
    inc z:sidestepTiles
    jsr Map_TestSidestepUp
    bcc @upFree
    rts
@upFree:
    sep #$20
    lda #$83
@setSpeed:
    sta a:.loword(actors+Actor::ySpeed),x
    lda z:sidestepTiles
    asl a
    sta z:sidestepTiles
    asl a
    adc z:sidestepTiles
    clc
    adc #$08
    sta a:.loword(actors+Actor::moveTimer),x
    rts

; Moves sidestepCell and sidestepSideCell one row up (wrapping at layer1Height) and tests both
; (Map_TestSidestepRow). Out: carry set = blocked.
Map_TestSidestepUp:
    sep #$20
    .a8
    asl z:sidestepSideCell
    asl z:sidestepCell
    lda z:sidestepCell+1
    rol a
    dec a
    bpl Map_TestSidestepRow
    clc
    adc z:layer1Height
    bra Map_TestSidestepRow

; Moves sidestepCell and sidestepSideCell one row down (wrapping) and tests both. Out: carry set =
; blocked.
Map_TestSidestepDown:
    sep #$20
    .a8
    asl z:sidestepSideCell
    asl z:sidestepCell
    lda z:sidestepCell+1
    rol a
    inc a
    cmp z:layer1Height
    bcc Map_TestSidestepRow
    sbc z:layer1Height

; Stores row A into sidestepCell and sidestepSideCell (each keeps its column), then
; Map_TestSidestepTiles (brl).
Map_TestSidestepRow:
    lsr a
    sta z:sidestepCell+1
    sta z:sidestepSideCell+1
    ror z:sidestepCell
    lda z:sidestepCell
    asl a
    ror z:sidestepSideCell
    brl Map_TestSidestepTiles

; Follower moving diagonally: clears blockedStepCount, flips the sign of ySpeed (bit 7) and sets
; moveTimer = $20. In: X = actor.
Party_FollowerReverseVerticalSpeed:
    sep #$20
    .a8
    lda #$00
    sta a:.loword(actors+Actor::blockedStepCount),x
    lda a:.loword(actors+Actor::ySpeed),x
    eor #$80
    sta a:.loword(actors+Actor::ySpeed),x
    lda #$20
    sta a:.loword(actors+Actor::moveTimer),x
    rts
