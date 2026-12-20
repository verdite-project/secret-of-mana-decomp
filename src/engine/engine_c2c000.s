; engine/engine_c2c000.s
; C2:C000-C2:D057  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export WeaponTrail_CopyRecord, WeaponTrail_InitRecord, WeaponTrail_UpdateAll, WeaponTrail_DrawAll
.export Object_CheckFlagCondition, Dialogue_RunFrame, Palette_SwapFadeCopy, Palette_SaveForFade
.export Palette_StepTint, IrisEffect_Run, SplitScreen_Setup, Field_FlashMarkerTiles

; Copies the first trail record to the other two.
WeaponTrail_CopyRecord:
    rep #$20
    .a16
    lda a:.loword(weaponTrails+1),y
    sta a:.loword(weaponTrails+17),y
    sta a:.loword(weaponTrails+33),y
    phy
    phx
    .i16
    ldx #$0007
@copyLoop:
    lda a:.loword(weaponTrails+2),y
    sta a:.loword(weaponTrails+18),y
    sta a:.loword(weaponTrails+34),y
    iny
    iny
    dex
    bne @copyLoop
    plx
    ply
    rts

; Initialises a trail record from the actor.
WeaponTrail_InitRecord:
    sta a:.loword(weaponTrails),y
    lda a:.loword(actors+Actor::facing),x
    bpl @storeFacing
    .a8
    lda #$03
@storeFacing:
    sta a:.loword(weaponTrails+1),y
    lda a:.loword(actors+Actor::layerFlags),x
    and #$80
    ora a:.loword(weaponTrails+1),y
    sta a:.loword(weaponTrails+1),y
    lda #$00
    sta a:.loword(weaponTrails+8),y
    sta a:.loword(weaponTrails+9),y
    jsr WeaponTrail_SetPosition
    jsr WeaponTrail_AddTileHeight
    jsr WeaponTrail_SetSpeed
    sep #$20
    rts

; Places a trail record at the actor's weapon position for its facing.
WeaponTrail_SetPosition:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::framePieces+2),x
    and #$3000
    ora a:.loword(actors+Actor::effectTileWord),x
    clc
    adc #$0020
    sta a:.loword(weaponTrails+14),y
    lda a:.loword(actors+Actor::xPos),x
    sta a:.loword(weaponTrails+2),y
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    sta a:.loword(weaponTrails+6),y
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::yPos),x
    bpl @storeBaseY
    clc
    adc z:layer1PixelHeight
@storeBaseY:
    sta a:.loword(weaponTrails+4),y
    sep #$20
    .a8
    lda a:.loword(weaponTrails+6),y
    sta a:.loword(weaponTrails+11),y
    lda a:.loword(weaponTrails),y
    xba
    lda a:.loword(weaponTrails+1),y
    and #$03
    cmp #$02
    bcc @vertical
    xba
    cmp #$01
    beq @kind1
    cmp #$02
    beq @kind2
    lda #$FC
    sta a:.loword(weaponTrails+13),y
    lda #$F8
    bra @storeOffsets
@kind2:
    lda #$F4
    sta a:.loword(weaponTrails+13),y
    lda #$F0
    bra @storeOffsets
@kind1:
    lda #$F8
    sta a:.loword(weaponTrails+13),y
    lda #$00
@storeOffsets:
    pha
    eor #$FF
    sec
    adc a:.loword(weaponTrails+6),y
    sta a:.loword(weaponTrails+6),y
    lda #$F8
    sta a:.loword(weaponTrails+12),y
    pla
    xba
    lsr a
    lda #$0A
    bcc @applyOffsets
    lda a:.loword(weaponTrails+15),y
    eor #$40
    sta a:.loword(weaponTrails+15),y
    lda #$F6
    bra @applyOffsets
@vertical:
    lsr a
    lda #$F8
    sta a:.loword(weaponTrails+12),y
    sta a:.loword(weaponTrails+13),y
    lda #$F6
    bcc @haveOffset
    lda a:.loword(weaponTrails+15),y
    eor #$C0
    sta a:.loword(weaponTrails+15),y
    lda #$0A
@haveOffset:
    xba
    cmp #$01
    bne @noXOffset
    lda a:.loword(weaponTrails+15),y
    eor #$40
    sta a:.loword(weaponTrails+15),y
@noXOffset:
    lda #$00
@applyOffsets:
    sep #$20
    pha
    xba
    cmp #$80
    rep #$20
    .a16
    and #$00FF
    bcc @addY
    ora #$FF00
@addY:
    clc
    adc a:.loword(weaponTrails+4),y
    bpl @testWrapY
    adc z:layer1PixelHeight
    bra @storeTrailY
@testWrapY:
    cmp z:layer1PixelHeight
    bcc @storeTrailY
    sbc z:layer1PixelHeight
@storeTrailY:
    sta a:.loword(weaponTrails+4),y
    sep #$20
    .a8
    pla
    cmp #$80
    rep #$20
    .a16
    and #$00FF
    bcc @addX
    ora #$FF00
@addX:
    clc
    adc a:.loword(weaponTrails+2),y
    bpl @testWrapX
    adc z:layer1PixelWidth
    bra @storeTrailX
@testWrapX:
    cmp z:layer1PixelWidth
    bcc @storeTrailX
    sbc z:layer1PixelWidth
@storeTrailX:
    sta a:.loword(weaponTrails+2),y
    sep #$20
    .a8
    rts

; Sets a trail record's speed from its direction.
WeaponTrail_SetSpeed:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::attackLevel),x
    eor #$FF
    sec
    adc #$0E
    sta a:.loword(weaponTrails+10),y
    lda #$00
    sta a:.loword(weaponTrails+8),y
    lda a:.loword(weaponTrails),y
    dec a
    beq @kind1
    dec a
    beq @kind2
    lda #$00
    bra @storeSpeed
@kind1:
    lda #$50
    bra @storeSpeed
@kind2:
    lda #$30
@storeSpeed:
    sta a:.loword(weaponTrails+9),y
    rts

; Adds the tile property under the trail to its height (+6).
WeaponTrail_AddTileHeight:
    jsr WeaponTrail_ReadTilePropertyKeepX
    sep #$20
    .a8
    clc
    adc a:.loword(weaponTrails+6),y
    sta a:.loword(weaponTrails+6),y
    lda #$00
    sta a:.loword(weaponTrails+7),y
    rts

; Starts the event of a trigger tile the trail touches (property $F0, Event_TriggerFar).
WeaponTrail_CheckTileTrigger:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::controllerMask),x
    phx
    php
    jsr WeaponTrail_ReadTileProperty
    xba
    plp
    beq @noTrigger
    lda z:eventState
    bne @noTrigger
    lda f:$7F0002,x
    and #$F0
    cmp #$F0
    beq @trigger
@noTrigger:
    plx
    lda a:.loword(weaponTrails),y
    cmp #$03
    xba
    bcc @return
    lda #$00
@return:
    rts
@trigger:
    lda f:$7F0003,x
    xba
    lda f:$7F0002,x
    asl a
    asl a
    asl a
    asl a
    rep #$20
    .a16
    lsr a
    lsr a
    lsr a
    lsr a
    plx
    stx z:eventTriggerActor
    phy
    jsl Event_TriggerFar
    ply
    sep #$20
    .a8
    lda #$00
    sta a:.loword(weaponTrails),y
    lda #$FF
    rts

; WeaponTrail_ReadTileProperty keeping X.
WeaponTrail_ReadTilePropertyKeepX:
    phx
    jsr WeaponTrail_ReadTileProperty
    plx
    rts

; Reads the tile property under a trail record (layer from +1 bit 7). Out: A.
WeaponTrail_ReadTileProperty:
    sep #$20
    .a8
    .i16
    ldx #$B800
    stx z:trailPropTable
    ldx #$0000
    lda a:.loword(weaponTrails+1),y
    asl a
    bcc @storeCellPtr
    ldx #$BC00
    stx z:trailPropTable
    ldx #$4000
@storeCellPtr:
    stx z:trailLayerCells
    rep #$20
    .a16
    lda a:.loword(weaponTrails+2),y
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:trailCellColumn
    lda a:.loword(weaponTrails+4),y
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:trailCellColumn
    clc
    adc z:trailLayerCells
    tax
    lda f:$7F0000,x
    and #$00FF
    asl a
    asl a
    clc
    adc z:trailPropTable
    tax
    sep #$20
    .a8
    lda f:$7F0000,x
    and #$30
    rts

; Updates an actor's three trail records; when none is left clears weaponTrailActive and
; attackLevel and sets attackRecoveryTimer = 50 + (100 - agility) / 2. RTL.
WeaponTrail_UpdateAll:
    rep #$20
    .a16
    txa
    lsr a
    lsr a
    lsr a
    tay
    sep #$20
    .a8
    lda a:.loword(weaponTrails),y
    ora a:.loword(weaponTrails+16),y
    ora a:.loword(weaponTrails+32),y
    beq @endTrails
    lda a:.loword(actors+Actor::effectState),x
    bpl @updateRecords
@endTrails:
    stz a:.loword(actors+Actor::weaponTrailActive),x
    stz a:.loword(actors+Actor::attackLevel),x
    lda #$64
    sec
    sbc a:.loword(actors+Actor::agility),x
    lsr a
    clc
    adc #$32
    sta a:.loword(actors+Actor::attackRecoveryTimer),x
    rtl
@updateRecords:
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    pha
    jsr WeaponTrail_Update
    rep #$20
    pla
    tay
    clc
    adc #$0010
    pha
    jsr WeaponTrail_Update
    rep #$20
    ply
    jsr WeaponTrail_Update
    rtl

; Moves one trail record, tests hits and tiles.
WeaponTrail_Update:
    sep #$20
    .a8
    lda a:.loword(weaponTrails),y
    bne @active
    rts
@active:
    bit #$F8
    beq @delayOver
    sec
    sbc #$08
    sta a:.loword(weaponTrails),y
    rts
@delayOver:
    lda a:.loword(weaponTrails+7),y
    beq @move
    dec a
    sta a:.loword(weaponTrails+7),y
    bne @return
    sta a:.loword(weaponTrails),y
@return:
    rts
@move:
    jsr WeaponTrail_CheckHits
    bcs @blocked
    jsr WeaponTrail_CheckTileTrigger
    cmp a:.loword(weaponTrails+6),y
    bcc @advance
@blocked:
    brl @startLinger
@advance:
    lda a:.loword(weaponTrails+8),y
    clc
    adc a:.loword(weaponTrails+10),y
    bcc @storeStep
    lda #$00
    sta a:.loword(weaponTrails+10),y
    lda #$FF
@storeStep:
    sta a:.loword(weaponTrails+8),y
    lda a:.loword(weaponTrails+9),y
    clc
    adc a:.loword(weaponTrails+10),y
    bcc @storePhase
    lda #$FF
@storePhase:
    sta a:.loword(weaponTrails+9),y
    phx
    rep #$20
    .a16
    and #$00FF
    cmp #$0080
    bcc @halfWave
    eor #$00FF
@halfWave:
    asl a
    asl a
    tax
    lda f:SineQuarterTable,x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:trailRise
    lda a:.loword(weaponTrails+8),y
    and #$00FF
    asl a
    tax
    lda f:SineQuarterTable,x
    plx
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    eor #$FF
    sec
    adc #$08
    sta z:trailAdvance
    lda #$04
    sec
    sbc z:trailRise
    sta z:trailRise
    lda a:.loword(weaponTrails),y
    cmp #$03
    bcs @moveOnLayer
    lda a:.loword(weaponTrails+9),y
    bpl @phasePositive
    lda a:.loword(weaponTrails+6),y
    sec
    sbc z:trailRise
    bcs @storeHeight
@startLinger:
    lda #$08
    sta a:.loword(weaponTrails+7),y
    lda a:.loword(weaponTrails+14),y
    clc
    adc #$02
    sta a:.loword(weaponTrails+14),y
    rts
@phasePositive:
    lda z:trailRise
    lsr a
    clc
    adc z:trailRise
    sta z:trailRise
    adc a:.loword(weaponTrails+6),y
@storeHeight:
    sta a:.loword(weaponTrails+6),y
    bcs @moveOnLayer
    lda z:trailRise
    eor #$FF
    inc a
    sta z:trailRise
@moveOnLayer:
    lda a:.loword(weaponTrails+1),y
    and #$03
    cmp #$02
    bcc @vertical
    lda a:.loword(weaponTrails),y
    cmp #$03
    lda z:trailRise
    rep #$20
    .a16
    bcs @stepX
    bpl @wobbleDown
    ora #$FF00
    clc
    adc a:.loword(weaponTrails+4),y
    bpl @storeWobbleY
    adc z:layer1PixelHeight
    bra @storeWobbleY
@wobbleDown:
    and #$00FF
    clc
    adc a:.loword(weaponTrails+4),y
    cmp z:layer1PixelHeight
    bcc @storeWobbleY
    sbc z:layer1PixelHeight
@storeWobbleY:
    sta a:.loword(weaponTrails+4),y
@stepX:
    lda a:.loword(weaponTrails+1),y
    lsr a
    bcc @stepRight
    lda z:trailAdvance
    and #$00FF
    eor #$FFFF
    adc a:.loword(weaponTrails+2),y
    bpl @storeX
    adc z:layer1PixelWidth
    bra @storeX
@stepRight:
    lda z:trailAdvance
    and #$00FF
    clc
    adc a:.loword(weaponTrails+2),y
    cmp z:layer1PixelWidth
    bcc @storeX
    sbc z:layer1PixelWidth
@storeX:
    sta a:.loword(weaponTrails+2),y
    rts
@vertical:
    lda a:.loword(weaponTrails+1),y
    lsr a
    rep #$20
    bcs @stepDown
    lda z:trailAdvance
    and #$00FF
    eor #$FFFF
    adc a:.loword(weaponTrails+4),y
    bpl @storeY
    adc z:layer1PixelHeight
    bra @storeY
@stepDown:
    lda z:trailAdvance
    and #$00FF
    clc
    adc a:.loword(weaponTrails+4),y
    cmp z:layer1PixelHeight
    bcc @storeY
    sbc z:layer1PixelHeight
@storeY:
    sta a:.loword(weaponTrails+4),y
    rts

; Draws an actor's trail records (Object_UpdateScreenPos). RTL.
WeaponTrail_DrawAll:
    phx
    rep #$20
    .a16
    txa
    lsr a
    lsr a
    lsr a
    tay
    clc
    adc #$0010
    pha
    jsr WeaponTrail_Draw
    rep #$20
    pla
    tay
    clc
    adc #$0010
    pha
    jsr WeaponTrail_Draw
    rep #$20
    ply
    jsr WeaponTrail_Draw
    plx
    rtl

; Draws one trail record through Oam_AddPiecesFar.
WeaponTrail_Draw:
    sep #$20
    .a8
    lda a:.loword(weaponTrails),y
    bne @active
@return:
    rts
@active:
    bit #$F8
    bne @return
    cmp #$02
    beq @drawDouble
    lda a:.loword(weaponTrails+7),y
    bne @drawSingle
    bcc @drawSingle
    lda z:frameCounter
    bit #$03
    bne @drawSingle
    jsr WeaponTrail_AnimateTile
@drawSingle:
    jsr WeaponTrail_ToScreen
    .a16
    lda #$0001
    sta z:drawPieceCount
    tya
    clc
    adc #$000C
    ora #$D000
    tax
    jsl Oam_AddPiecesFar
    rts
@drawDouble:
    jsr WeaponTrail_ToScreen
    lda #$0002
    sta z:drawPieceCount
    tya
    and #$03C0
    ora #$D038
    tax
    lda a:.loword(weaponTrails+12),y
    sta a:$0000,x
    sta a:$0004,x
    lda a:.loword(weaponTrails+14),y
    sta a:$0002,x
    sta a:$0006,x
    sep #$20
    .a8
    lda a:.loword(weaponTrails+1),y
    and #$03
    beq @secondBelow
    dec a
    beq @secondAbove
    dec a
    beq @secondRight
    lda a:$0004,x
    sec
    sbc #$10
    bra @storeSecondX
@secondRight:
    lda a:$0004,x
    clc
    adc #$10
@storeSecondX:
    sta a:$0004,x
    lda a:$0007,x
    eor #$40
    sta a:$0007,x
    bra @addPieces
@secondBelow:
    lda a:$0005,x
    clc
    adc #$10
    bra @storeSecondY
@secondAbove:
    lda a:$0005,x
    sec
    sbc #$10
@storeSecondY:
    sta a:$0005,x
    lda a:$0007,x
    eor #$80
    sta a:$0007,x
@addPieces:
    jsl Oam_AddPiecesFar
    rts

; Rotates the trail tile's flip bits every 4 frames.
WeaponTrail_AnimateTile:
    lda a:.loword(weaponTrails+15),y
    xba
    lda a:.loword(weaponTrails+14),y
    .a8
    and #$FC
    pha
    lda z:frameCounter
    lsr a
    lsr a
    and #$03
    beq @plain
    dec a
    beq @flipV
    dec a
    beq @flipH
    pla
    rep #$20
    .a16
    and #$3FFC
    bra @nextTile
@flipH:
    pla
    rep #$20
    and #$3FFC
    ora #$4000
    bra @store
@flipV:
    pla
    rep #$20
    and #$3FFC
    ora #$8000
@nextTile:
    clc
    adc #$0002
@store:
    sta a:.loword(weaponTrails+14),y
    rts
@plain:
    pla
    rep #$20
    and #$3FFC
    bra @store

; Screen position of a trail record ($04 / $06) from the camera of its layer.
WeaponTrail_ToScreen:
    rep #$20
    .a16
    lda a:.loword(weaponTrails+1),y
    bit #$0080
    beq @layer1
    rep #$20
    lda a:.loword(weaponTrails+2),y
    sec
    sbc z:cameraX2
    sta z:trailScreenX
    bcs @layer2Y
    adc z:layer1PixelWidth
    cmp #$0180
    bcs @layer2Y
    sta z:trailScreenX
@layer2Y:
    lda a:.loword(weaponTrails+4),y
    sec
    sbc z:cameraY2
    sta z:trailScreenY
    bcs @done
    adc z:layer1PixelHeight
    cmp #$0140
    bcs @done
    sta z:trailScreenY
    bra @done
@layer1:
    rep #$20
    lda a:.loword(weaponTrails+2),y
    sec
    sbc z:cameraX1
    sta z:trailScreenX
    bcs @layer1Y
    adc z:layer1PixelWidth
    cmp #$0180
    bcs @layer1Y
    sta z:trailScreenX
@layer1Y:
    lda a:.loword(weaponTrails+4),y
    sec
    sbc z:cameraY1
    sta z:trailScreenY
    bcs @done
    adc z:layer1PixelHeight
    cmp #$0140
    bcs @done
    sta z:trailScreenY
@done:
    rts

; Hit test of a trail record; homing records steer to their target (WeaponTrail_SteerToTarget).
WeaponTrail_CheckHits:
    jsr WeaponTrail_ToScreen
    sep #$20
    .a8
    lda a:.loword(weaponTrails),y
    cmp #$03
    bcc WeaponTrail_HitTargets
    lda a:.loword(weaponTrails+8),y
    cmp #$FF
    bne @testHits
    pla
    pla
    jsr WeaponTrail_IsNearTarget
    bcs @steer
    lda #$00
    sta a:.loword(weaponTrails),y
    rts
@steer:
    brl WeaponTrail_SteerToTarget
@testHits:
    jsr WeaponTrail_HitTargets
    clc
    rts

; Tests the trail against the other side: objects test characters 0-2, characters test
; slots 3-5; hits are ORed into the target's pendingHits.
WeaponTrail_HitTargets:
    stx z:trailOwner
    lda a:.loword(actors+46),x
    .i16
    cpx #$0600
    bcc @testEnemySlots
    lsr a
    bcs @testChar1
    ldx #$0000
    pha
    jsr WeaponTrail_TestHit
    pla
    bcs @recordHit
@testChar1:
    lsr a
    bcs @testChar2
    ldx #$0200
    pha
    jsr WeaponTrail_TestHit
    pla
    bcs @recordHit
@testChar2:
    lsr a
    bcs @noHit
    ldx #$0400
    jsr WeaponTrail_TestHit
    bcs @recordHit
@noHit:
    ldx z:trailOwner
    clc
    rts
@recordHit:
    ldx z:trailOwner
    xba
    ora a:.loword(actors+46),x
    sta a:.loword(actors+46),x
    rts
@testEnemySlots:
    lsr a
    bcs @testSlot4
    ldx #$0600
    pha
    jsr WeaponTrail_TestHit
    pla
    bcs @recordHit
@testSlot4:
    lsr a
    bcs @testSlot5
    ldx #$0800
    pha
    jsr WeaponTrail_TestHit
    pla
    bcs @recordHit
@testSlot5:
    lsr a
    bcs @noEnemyHit
    ldx #$0A00
    jsr WeaponTrail_TestHit
    bcs @recordHit
@noEnemyHit:
    ldx z:trailOwner
    clc
    rts

; Box test of a trail against one actor (screen position, height). Out: carry set = hit.
WeaponTrail_TestHit:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @miss
    bpl @alive
@miss:
    sep #$20
    clc
    rts
@alive:
    lda a:.loword(actors+Actor::layerFlags),x
    eor a:.loword(weaponTrails+1),y
    bmi @miss
    lda a:.loword(weaponTrails),y
    cmp #$02
    bne @singleSize
    lda #$20
    bra @storeBox
@singleSize:
    lda #$10
@storeBox:
    sta z:trailHitWidth
    sta z:trailHitHeight
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hurtBoxSize),x
    beq @miss
    clc
    adc z:trailHitWidth
    sta z:trailHitWidth
    lda a:.loword(actors+Actor::screenX),x
    sec
    sbc z:trailScreenX
    bpl @absDx
    eor #$FFFF
    inc a
@absDx:
    cmp #$0060
    bcs @miss
    sep #$20
    .a8
    asl a
    cmp z:trailHitWidth
    bcs @miss
    rep #$20
    .a16
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    clc
    adc a:.loword(actors+Actor::screenY),x
    sec
    sbc z:trailScreenY
    bpl @absDy
    eor #$FFFF
    inc a
@absDy:
    cmp #$0060
    bcs @miss
    sep #$20
    .a8
    asl a
    cmp z:trailHitHeight
    bcs @miss
    sep #$20
    phx
    pla
    pla
    cmp #$06
    bcc @targetBit
    sbc #$06
@targetBit:
    and #$0F
    bne @haveTargetBit
    lda #$01
@haveTargetBit:
    xba
    lda z:trailOwner+1
    cmp #$06
    bcc @ownerBit
    sbc #$06
@ownerBit:
    and #$0F
    bne @haveOwnerBit
    lda #$01
@haveOwnerBit:
    ora a:.loword(actors+Actor::pendingHits),x
    sta a:.loword(actors+Actor::pendingHits),x
    sec
    rts

; Tests whether the trail is within 8 pixels of the target. Out: carry.
WeaponTrail_IsNearTarget:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::screenX),x
    sec
    sbc z:trailScreenX
    bpl @absDx
    eor #$FFFF
    inc a
@absDx:
    cmp #$0008
    bcs @done
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    clc
    adc a:.loword(actors+Actor::screenY),x
    sec
    sbc z:trailScreenY
    bpl @absDy
    eor #$FFFF
    inc a
@absDy:
    cmp #$0008
@done:
    sep #$20
    .a8
    rts

; Moves the trail toward its target with a sine-scaled step, wrapping at the layer size.
WeaponTrail_SteerToTarget:
    sep #$20
    .a8
    lda a:.loword(weaponTrails+10),y
    clc
    adc #$08
    bcc @storeTurn
    sbc #$08
@storeTurn:
    sta a:.loword(weaponTrails+10),y
    rep #$20
    .a16
    and #$00FF
    asl a
    phx
    tax
    lda f:SineQuarterTable,x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:trailStepY
    plx
    lda a:.loword(actors+Actor::screenX),x
    sec
    sbc z:trailScreenX
    bpl @targetRight
    cmp #$FFF8
    bcs @storeStepX
    lda z:trailStepY
    eor #$FFFF
    inc a
    bra @storeStepX
@targetRight:
    cmp #$0008
    bcc @storeStepX
    lda z:trailStepY
@storeStepX:
    sta z:trailStepX
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY),x
    sec
    sbc z:trailScreenY
    bpl @targetBelow
    cmp #$FFF8
    bcs @storeStepY
    lda z:trailStepY
    eor #$FFFF
    inc a
    bra @storeStepY
@targetBelow:
    cmp #$0008
    bcc @storeStepY
    lda z:trailStepY
@storeStepY:
    sta z:trailStepY
    lda a:.loword(weaponTrails+1),y
    and #$0003
    beq @forceDown
    dec a
    beq @forceUp
    dec a
    beq @forceLeft
    lda z:trailStepX
    bpl @applyStep
    eor #$FFFF
    inc a
    sta z:trailStepX
    bra @applyStep
@forceLeft:
    lda z:trailStepX
    bmi @applyStep
    eor #$FFFF
    inc a
    sta z:trailStepX
    bra @applyStep
@forceDown:
    lda z:trailStepY
    bpl @applyStep
    eor #$FFFF
    inc a
    sta z:trailStepY
    bra @applyStep
@forceUp:
    lda z:trailStepY
    bmi @applyStep
    eor #$FFFF
    inc a
    sta z:trailStepY
@applyStep:
    lda z:trailStepY
    clc
    adc a:.loword(weaponTrails+4),y
    bpl @wrapHeight
    clc
    adc z:layer1PixelHeight
    bra @storeY
@wrapHeight:
    cmp z:layer1PixelHeight
    bcc @storeY
    sbc z:layer1PixelHeight
@storeY:
    sta a:.loword(weaponTrails+4),y
    lda z:trailStepX
    clc
    adc a:.loword(weaponTrails+2),y
    bpl @wrapWidth
    clc
    adc z:layer1PixelWidth
    bra @storeX
@wrapWidth:
    cmp z:layer1PixelWidth
    bcc @storeX
    sbc z:layer1PixelWidth
@storeX:
    sta a:.loword(weaponTrails+2),y
    rts

; Tests an entity's flag condition: eventFlags byte (record +8) between the low and high
; nibbles of record +9. In: Y = entityTable offset. Out: carry set = true. RTL.
Object_CheckFlagCondition:
    sep #$20
    .a8
    lda #$00
    xba
    lda a:.loword(entityTable+8),y
    phx
    tax
    lda a:.loword(eventFlags),x
    plx
    sta z:condFlagValue
    lda a:.loword(entityTable+9),y
    pha
    and #$0F
    sta z:condFlagMax
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:condFlagMin
    lda z:condFlagValue
    cmp z:condFlagMin
    bcc @false
    cmp z:condFlagMax
    beq @true
    bcs @false
@true:
    sec
    rtl
@false:
    clc
    rtl

; Per-frame dialogue call (Field_RunFrame): runs C0:005D when no text and no event, else
; Stub_Dialogue_Update and clears textBusy when dialogueRequests bit 0 is clear. RTL.
Dialogue_RunFrame:
    sep #$20
    .a8
    rep #$10
    .i16
    lda z:textBusy
    bne @textActive
    lda z:eventState
    bne @return
    jsl Stub_BattleMsg_Update
@return:
    rtl
@textActive:
    ldx z:eventTriggerActor
    phb
    jsl Stub_Dialogue_Update
    plb
    rep #$20
    .a16
    lda a:lastDoor
    bne @checkRequest                   ; original: branch to the next instruction
@checkRequest:
    sep #$20
    .a8
    lda a:dialogueRequests
    lsr a
    bcc @clearTextBusy
    rtl
@clearTextBusy:
    stz z:textBusy
    rtl

; DMA channels 2 / 3 for the split-screen HDMA (window from 7E:EF00, BG mode from 7E:EF20).
SplitScreen_SetupDma:
    rep #$20
    .a16
    lda #$2641
    sta a:DMAP3
    lda #.loword(splitWindowHdma)
    sta a:A1TL3
    lda #$007E
    sta a:A1B3
    xba
    sta a:DASH3
    lda #$0500
    sta a:DMAP2
    lda #.loword(splitBgModeHdma)
    sta a:A1TL2
    lda #$007E
    sta a:A1B2
    rts

; Swaps bgPaletteShadow with tintedPalette while paletteAltSource is set (Menu_CallAndApply).
Palette_SwapFadeCopy:
    sep #$20
    .a8
    lda z:paletteAltSource
    bne @swap
    rtl
@swap:
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    phy
    ldy #$01FE
@swapLoop:
    lda a:.loword(tintedPalette),y
    pha
    lda a:bgPaletteShadow,y
    sta a:.loword(tintedPalette),y
    pla
    sta a:bgPaletteShadow,y
    dey
    dey
    bpl @swapLoop
    ply
    sep #$20
    .a8
    plb
    rtl

; Copies bgPaletteShadow to tintedPalette before a tint fade (C1:ED35). RTL.
Palette_SaveForFade:
    rep #$10
    .i16
    ldx #$01FE
    rep #$20
    .a16
@copyLoop:
    lda a:bgPaletteShadow,x
    sta a:.loword(tintedPalette),x
    dex
    dex
    bpl @copyLoop
    lda a:bgPaletteShadow
    sta a:bgPaletteShadow+32
    sep #$30
    .a8
    .i8
    rtl

; Field phase task: builds tintedPalette = bgPaletteShadow + tintColour (or minus, when
; fadeTargetColour bit 15) for colours 16-127 (16-255 when paletteAltSource bit 6); colours
; 1-15 are copied untinted and colour 0 takes tinted colour 16. Steps tintColour toward
; fadeTargetColour; with paletteAltSource bit 7 it steps back to 0 and clears paletteAltSource there. RTL.
Palette_StepTint:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$10
    .i16
    ldx #$01FE
    bit z:paletteAltSource
    bvs @computeTint
    ldx #$00FE
@computeTint:
    rep #$20
    .a16
    lda a:tintColour
    and #$001F
    sta z:tintRed
    lda a:tintColour
    and #$03E0
    sta z:tintGreen
    lda a:tintColour
    and #$7C00
    sta z:tintBlue
    lda a:fadeTargetColour
    bpl @addLoop
    brl @subtractLoop
@addLoop:
    lda a:bgPaletteShadow,x
    pha
    sep #$20
    .a8
    and #$1F
    clc
    adc z:tintRed
    cmp #$20
    bcc @redClamped
    lda #$1F
@redClamped:
    xba
    and #$7C
    clc
    adc z:tintBlue+1
    bpl @blueClamped
    lda #$7C
@blueClamped:
    xba
    rep #$20
    .a16
    sta z:tintRedBlue
    pla
    and #$03E0
    clc
    adc z:tintGreen
    cmp #$0400
    bcc @greenClamped
    lda #$03E0
@greenClamped:
    ora z:tintRedBlue
    sta a:.loword(tintedPalette),x
    dex
    dex
    cpx #$0020
    bcs @addLoop
    bra @copyLowColours
@subtractLoop:
    lda a:bgPaletteShadow,x
    pha
    sep #$20
    .a8
    and #$1F
    sec
    sbc z:tintRed
    bpl @redFloored
    lda #$00
@redFloored:
    xba
    and #$7C
    sec
    sbc z:tintBlue+1
    bpl @blueFloored
    lda #$00
@blueFloored:
    xba
    rep #$20
    .a16
    sta z:tintRedBlue
    pla
    and #$03E0
    sec
    sbc z:tintGreen
    bpl @greenFloored
    lda #$0000
@greenFloored:
    ora z:tintRedBlue
    sta a:.loword(tintedPalette),x
    dex
    dex
    cpx #$0020
    bcs @subtractLoop
@copyLowColours:
    lda a:bgPaletteShadow,x
    sta a:.loword(tintedPalette),x
    dex
    dex
    bne @copyLowColours
    lda a:.loword(tintedPalette+32)
    sta a:.loword(tintedPalette)
    sep #$20
    .a8
    bit z:paletteAltSource
    bmi @fadeBack
    rep #$20
    .a16
    lda a:fadeTargetColour
    and #$03E0
    beq @stepRed
    sta z:tintTargetPart
    lda a:tintColour
    and #$03E0
    cmp z:tintTargetPart
    beq @stepRed
    lda a:tintColour
    clc
    adc #$0020
    sta a:tintColour
@stepRed:
    sep #$20
    .a8
    lda a:fadeTargetColour
    and #$1F
    beq @stepBlue
    sta z:tintTargetPart
    lda a:tintColour
    and #$1F
    cmp z:tintTargetPart
    beq @stepBlue
    lda a:tintColour
    inc a
    sta a:tintColour
@stepBlue:
    lda a:fadeTargetColour+1
    and #$7C
    beq @return
    sta z:tintTargetPart
    lda a:tintColour+1
    and #$7C
    cmp z:tintTargetPart
    beq @return
    lda a:tintColour+1
    clc
    adc #$04
    sta a:tintColour+1
@return:
    plb
    rtl
@fadeBack:
    sep #$20
    lda a:tintColour
    ora a:tintColour+1
    bne @lowerRed
    stz z:paletteAltSource
@lowerRed:
    lda a:tintColour
    and #$1F
    beq @lowerBlue
    lda a:tintColour
    dec a
    sta a:tintColour
@lowerBlue:
    lda a:tintColour+1
    and #$7C
    beq @lowerGreen
    lda a:tintColour+1
    sec
    sbc #$04
    sta a:tintColour+1
@lowerGreen:
    rep #$20
    .a16
    lda a:tintColour
    and #$03E0
    beq @fadeBackDone
    lda a:tintColour
    sec
    sbc #$0020
    sta a:tintColour
@fadeBackDone:
    plb
    rtl

; Circle window effect around character 0 with 20 sparkle sprites (Event_OpIncFlag):
; the circle grows to full size and shrinks again, then the window is switched off. RTL.
IrisEffect_Run:
    phb
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    jsr IrisEffect_InitHdma
    jsr IrisEffect_Init
    jsr IrisEffect_BuildCircleTable
    jsr IrisEffect_Animate
    plb
    rtl

; Runs the effect frames: radius ($18) up from 0 to 255, then down to 0.
IrisEffect_Animate:
    rep #$30
    .a16
    .i16
    stz z:irisRadius
@growLoop:
    jsr IrisEffect_Step
    sep #$20
    .a8
    lda z:irisRadius
    clc
    adc #$01
    bcs @shrink
    sta z:irisRadius
    bra @growLoop
@shrink:
    dec z:irisShrinking
@shrinkLoop:
    jsr IrisEffect_Step
    sep #$20
    lda z:irisRadius
    sec
    sbc #$01
    bcc @finish
    sta z:irisRadius
    bra @shrinkLoop
@finish:
    jsr IrisEffect_HideSparkles
    sep #$20
    stz z:hdmaenShadow
    lda #$00
    sta f:WOBJSEL
    lda z:tmShadow
    sta f:TM
    lda #$02
    sta f:CGWSEL
    lda z:cgadsubShadow
    sta f:CGADSUB
    lda #$E0
    sta f:COLDATA
    rts

; One frame: window table, hide sparkles, draw sparkles.
IrisEffect_Step:
    jsr IrisEffect_BuildWindowTable
    jsr IrisEffect_HideSparkles
    brl IrisEffect_DrawSparkles

; Scales the circle table by the radius into the HDMA window table (7E:F020), waits for
; the NMI and sets the window / colour math registers.
IrisEffect_BuildWindowTable:
    sep #$30
    .a8
    .i8
    lda #$00
    sta f:WRDIVL
    lda #$FF
    sta f:WRDIVH
    lda z:irisRadius
    bne @divide
    lda #$01
@divide:
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda f:RDDIVL
    sta z:irisRowFraction
    sta z:irisStepFraction
    lda f:RDDIVH
    sta z:irisStepWhole
    stz z:ram_7E0009
    lda z:irisRadius
    sta f:WRMPYA
    ldx #$00
    txy
    lda a:.loword(irisCircleTable),y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta a:.loword(irisRowHalfWidths),x
    inx
    inx
    ldy z:irisStepWhole
    rep #$10
    .i16
    lda #$00
    xba
@rowLoop:
    lda a:.loword(irisCircleTable),y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta a:.loword(irisRowHalfWidths),x
    clc
    adc a:.loword(irisRowHalfWidths-2),x
    ror a
    sta a:.loword(irisRowHalfWidths-1),x
    inx
    inx
    cpx #$00E0
    bcs @mirror
    lda z:irisRowFraction
    clc
    adc z:irisStepFraction
    sta z:irisRowFraction
    tya
    adc z:irisStepWhole
    bcs @pastEdge
    tay
    bra @rowLoop
@pastEdge:
    dex
@clearRowLoop:
    stz a:.loword(irisRowHalfWidths),x
    inx
    cpx #$00E0
    bcc @clearRowLoop
@mirror:
    rep #$30
    .a16
    lda z:irisCenterY
    and #$00FF
    asl a
    tay
    ldx #$0000
    phy
    sep #$20
    .a8
@upperLoop:
    lda z:irisCenterX
    sec
    sbc a:.loword(irisRowHalfWidths),x
    bcs @storeLeft
    lda #$00
@storeLeft:
    sta a:.loword(irisWindowBuffer),y
    cmp z:irisCenterX
    bne @rightEdge
    dec a
    bra @storeRight
@rightEdge:
    lda z:irisCenterX
    clc
    adc a:.loword(irisRowHalfWidths),x
    bcc @storeRight
    lda #$FF
@storeRight:
    sta a:.loword(irisWindowBuffer+1),y
    inx
    dey
    dey
    bpl @upperLoop
    ply
    lda #$E0
    sec
    sbc z:irisCenterY
    sta z:irisRowsLeft
    ldx #$0000
@lowerLoop:
    lda z:irisCenterX
    sec
    sbc a:.loword(irisRowHalfWidths),x
    bcs @storeLeftLower
    lda #$00
@storeLeftLower:
    sta a:.loword(irisWindowBuffer),y
    cmp z:irisCenterX
    bne @rightEdgeLower
    dec a
    bra @storeRightLower
@rightEdgeLower:
    lda z:irisCenterX
    clc
    adc a:.loword(irisRowHalfWidths),x
    bcc @storeRightLower
    lda #$FF
@storeRightLower:
    sta a:.loword(irisWindowBuffer+1),y
    iny
    iny
    inx
    dec z:irisRowsLeft
    bne @lowerLoop
    lda #$04
    sta z:hdmaenShadow
    lda z:irisRadius
    lsr a
    lsr a
    lsr a
    ora #$E0
    pha
    lda #$0C
    sta z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    pla
    sta f:COLDATA
    lda #$30
    sta f:WOBJSEL
    lda #$20
    sta f:CGWSEL
    lda #$13
    sta f:TM
    lda #$33
    sta f:CGADSUB
    ldx #$0000
    rep #$20
    .a16
@copyLoop:
    lda a:.loword(irisWindowBuffer),x
    sta a:.loword(irisWindowTable),x
    inx
    inx
    cpx #$01C0
    bcc @copyLoop
    rts

; HDMA channel 2 (indirect, WH0 / WH1) and the centre (character 0's screen position).
IrisEffect_InitHdma:
    rep #$20
    .a16
    lda #$2641
    sta f:DMAP2
    lda #.loword(irisHdmaTable)
    sta f:A1TL2
    lda #$007E
    sta f:A1B2
    lda #$7E00
    sta f:DASH2
    lda #.loword(irisWindowTable)
    sta a:.loword(irisHdmaTable+1)
    lda #.loword(irisWindowTable+$FE)
    sta a:.loword(irisHdmaTable+4)
    lda #$0000
    sta a:.loword(irisHdmaTable+6)
    lda a:.loword(actors+Actor::screenX)
    sta z:irisCenterX
    lda a:.loword(actors+Actor::typeRecord+4)
    and #$007F
    clc
    adc a:.loword(actors+Actor::height)
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY)
    sep #$20
    .a8
    sta z:irisCenterY
    lda #$FF
    sta a:.loword(irisHdmaTable)
    lda #$E0
    sta a:.loword(irisHdmaTable+3)
    rts

; Builds the half-width table of the unit circle (7E:F700) from SineQuarterTable.
IrisEffect_BuildCircleTable:
    rep #$30
    .a16
    .i16
    ldy #$0000
@angleLoop:
    rep #$20
    tyx
    lda f:SineQuarterTable,x
    sta z:circleSine
    tya
    eor #$01FE
    inc a
    inc a
    tax
    lda f:SineQuarterTable,x
    sta z:circleCosine
    sep #$20
    .a8
    lda #$FF
    sta f:WRMPYA
    lda z:circleSine+1
    beq @scaleSine
    lda #$FF
    bra @storeSine
@scaleSine:
    lda z:circleSine
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
@storeSine:
    sta z:circleSine
    lda z:circleCosine+1
    beq @scaleCosine
    lda #$FF
    bra @storeCosine
@scaleCosine:
    lda z:circleCosine
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
@storeCosine:
    sta z:circleCosine
    lda #$00
    xba
    lda z:circleSine
    tax
    lda z:circleCosine
    sta a:.loword(irisCircleTable),x
    iny
    iny
    cpy #$0200
    bcc @angleLoop
    ldx #$0000
    ldy #$00D0
    lda #$FF
    sta z:circleFillValue
@fillLoop:
    lda a:.loword(irisCircleTable),x
    bne @keepValue
    lda z:circleFillValue
    sta a:.loword(irisCircleTable),x
@keepValue:
    sta z:circleFillValue
    inx
    dey
    bne @fillLoop
    rts

; Draws the 20 sparkles.
IrisEffect_DrawSparkles:
    rep #$10
    .i16
    ldy #$0000
    sty z:sparkleOamIndex
@sparkleLoop:
    jsr IrisEffect_DrawSparkle
    rep #$20
    .a16
    tya
    clc
    adc #$0008
    tay
    cpy #$00A0
    bcc @sparkleLoop
    rts

; Moves one sparkle around the circle and adds it to OAM (sprites 64 on).
IrisEffect_DrawSparkle:
    sep #$20
    .a8
    lda z:irisRadius
    bit #$03
    bne @pulse
    tya
    lda a:.loword(irisSparkles+IrisSparkle::animCounter),y
    clc
    adc #$55
    sta a:.loword(irisSparkles+IrisSparkle::animCounter),y
    and #$03
    asl a
    ora #$20
    sta a:.loword(irisSparkles+IrisSparkle::oamTileAttr),y
@pulse:
    lda a:.loword(irisSparkles+IrisSparkle::pulsePhase),y
    clc
    adc a:.loword(irisSparkles+IrisSparkle::pulseSpeed),y
    bcc @storePhase
    lda a:.loword(irisSparkles+IrisSparkle::angle),y
    eor #$08
    sta a:.loword(irisSparkles+IrisSparkle::angle),y
    lda a:.loword(irisSparkles+IrisSparkle::radius),y
    eor #$10
    sta a:.loword(irisSparkles+IrisSparkle::radius),y
    lda #$00
    bit z:irisShrinking
    bpl @storePhase
    bit z:irisRadius
    bmi @storePhase
    sta a:.loword(irisSparkles+IrisSparkle::pulseSpeed),y
    lda #$FF
    sta a:.loword(irisSparkles+IrisSparkle::radius),y
@storePhase:
    sta a:.loword(irisSparkles+IrisSparkle::pulsePhase),y
    rep #$20
    .a16
    and #$00FF
    eor #$00FF
    asl a
    tax
    lda #$0100
    sec
    sbc f:SineQuarterTable,x
    cmp #$0100
    sep #$20
    .a8
    bcc @scaleRadius
    lda a:.loword(irisSparkles+IrisSparkle::radius),y
    bra @storeRadius
@scaleRadius:
    sta f:WRMPYA
    lda a:.loword(irisSparkles+IrisSparkle::radius),y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
@storeRadius:
    sta z:sparkleRadius
    lda a:.loword(irisSparkles+IrisSparkle::angle),y
    and #$40
    cmp #$40
    rep #$20
    .a16
    lda a:.loword(irisSparkles+IrisSparkle::angle),y
    and #$003F
    bcc @haveQuarterAngle
    eor #$003F
@haveQuarterAngle:
    asl a
    asl a
    asl a
    tax
    lda f:SineQuarterTable,x
    cmp #$0100
    bcc @storeX
    lda #$00FF
@storeX:
    sta z:sparkleX
    txa
    eor #$01FE
    inc a
    inc a
    tax
    lda f:SineQuarterTable,x
    cmp #$0100
    bcc @storeY
    lda #$00FF
@storeY:
    sta z:sparkleY
    sep #$20
    .a8
    lda z:sparkleRadius
    sta f:WRMPYA
    lda z:sparkleX
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta z:sparkleX
    lda z:sparkleY
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta z:sparkleY
    lda a:.loword(irisSparkles+IrisSparkle::angle),y
    bmi @leftHalf
    cmp #$40
    bcc @position
    lda z:sparkleY
    eor #$FF
    sta z:sparkleY
    lda z:sparkleY+1
    eor #$FF
    sta z:sparkleY+1
    bra @position
@leftHalf:
    cmp #$C0
    bcs @negateX
    lda z:sparkleY
    eor #$FF
    sta z:sparkleY
    lda z:sparkleY+1
    eor #$FF
    sta z:sparkleY+1
@negateX:
    lda z:sparkleX
    eor #$FF
    sta z:sparkleX
    lda z:sparkleX+1
    eor #$FF
    sta z:sparkleX+1
@position:
    rep #$20
    .a16
    lda z:irisCenterX
    and #$00FF
    sec
    sbc #$0004
    clc
    adc z:sparkleX
    cmp #$0100
    bcs @offScreen
    sta z:sparkleX
    lda z:irisCenterY
    sec
    sbc #$0004
    and #$00FF
    clc
    adc z:sparkleY
    cmp #$0100
    bcc @addSprite
@offScreen:
    rts
@addSprite:
    sta z:sparkleX+1
    ldx z:sparkleOamIndex
    lda z:sparkleX
    sta a:oamBuffer+256,x
    lda a:.loword(irisSparkles+IrisSparkle::oamTileAttr),y
    sta a:oamBuffer+258,x
    inx
    inx
    inx
    inx
    stx z:sparkleOamIndex
    rts

; Hides OAM sprites 64-83.
IrisEffect_HideSparkles:
    rep #$30
    .a16
    .i16
    ldx #$004C
    lda #$E0FF
@hideLoop:
    sta a:oamBuffer+256,x
    dex
    dex
    dex
    dex
    bpl @hideLoop
    rts

; Sparkle graphics and records.
IrisEffect_Init:
    rep #$10
    .i16
    jsr IrisEffect_LoadSparkleGraphics
    jsr IrisEffect_InitSparkles
    rts

; Loads the sparkle tiles to VRAM $7200 / $7300 (DMA, DB = $00) and their colours.
IrisEffect_LoadSparkleGraphics:
    .i16
    ldy #$0200
    sty z:effectActor
    sep #$20
    .a8
    lda #$83
    sta a:.loword(actors+Actor::effectColorSet),y
    jsl Effect_LoadCommonTilesFar
    rep #$20
    .a16
    lda a:spritePaletteShadow+140
    sta a:.loword(tintedPalette+396)
    lda a:spritePaletteShadow+142
    sta a:.loword(tintedPalette+398)
    lda a:spritePaletteShadow+144
    sta a:.loword(tintedPalette+400)
    lda a:spritePaletteShadow+146
    sta a:.loword(tintedPalette+402)
    lda a:spritePaletteShadow+148
    sta a:.loword(tintedPalette+404)
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    ldy #$1801
    sty a:DMAP7
    sty a:DMAP6
    lda #$7E
    sta a:A1B7
    sta a:A1B6
    lda #$02
    sta z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    ldy #$39E0
    sty a:A1TL7
    lda #$80
    sta a:VMAIN
    ldy #$7200
    sty a:VMADDL
    lda #$04
@copyFirstTiles:
    pha
    ldy #$0020
    sty a:DASL7
    sty a:DASL6
    lda #$80
    sta a:MDMAEN
    ldy #$CB00
    sty a:A1TL6
    lda #$40
    sta a:MDMAEN
    pla
    dec a
    bne @copyFirstTiles
    ldy #$7300
    sty a:VMADDL
    lda #$08
@copySecondTiles:
    pha
    ldy #$CB00
    sty a:A1TL6
    ldy #$0020
    sty a:DASL6
    lda #$40
    sta a:MDMAEN
    pla
    dec a
    bne @copySecondTiles
    plb
    rts

; Copies IrisEffect_SparkleRecords to 7E:F640.
IrisEffect_InitSparkles:
    rep #$20
    .a16
    .i16
    ldx #$009E
@copyLoop:
    lda f:IrisEffect_SparkleRecords,x
    sta a:.loword(irisSparkles),x
    dex
    bpl @copyLoop
    rts

IrisEffect_SparkleRecords:
    .byte $74, $00, $02, $00, $00, $01, $20, $39
    .byte $74, $10, $03, $10, $00, $01, $20, $39
    .byte $90, $28, $03, $20, $00, $03, $22, $39
    .byte $90, $18, $04, $30, $00, $03, $22, $39
    .byte $80, $0F, $02, $40, $00, $02, $24, $39
    .byte $80, $1F, $04, $50, $00, $02, $24, $39
    .byte $90, $27, $03, $60, $00, $00, $26, $39
    .byte $90, $17, $02, $70, $00, $00, $26, $39
    .byte $70, $16, $03, $80, $00, $03, $20, $39
    .byte $70, $26, $04, $90, $00, $03, $20, $39
    .byte $90, $18, $02, $A0, $00, $02, $22, $39
    .byte $90, $28, $04, $B0, $00, $02, $22, $39
    .byte $80, $00, $02, $C0, $00, $01, $24, $39
    .byte $80, $20, $03, $D0, $00, $01, $24, $39
    .byte $90, $16, $02, $E0, $00, $00, $26, $39
    .byte $90, $26, $02, $F0, $00, $00, $26, $39
    .byte $74, $40, $01, $08, $00, $01, $20, $39
    .byte $90, $48, $01, $48, $00, $03, $22, $39
    .byte $70, $46, $01, $88, $00, $03, $20, $39
    .byte $80, $40, $01, $C8, $00, $01, $24, $39

; Split-screen set-up at map load (Map_Load, when lastDoor = 0): tiles from C8:0380,
; tilemap rows at $5800, HDMA tables in 7E:EF00-EFFF, windows on BG1. RTL.
SplitScreen_Setup:
    rep #$20
    .a16
    lda z:bg2ScrollX
    dec a
    dec a
    sta z:bg2ScrollX
    lda z:bg2ScrollY
    dec a
    sta z:bg2ScrollY
    sep #$10
    .i8
    lda #.loword(SplitScreen_Tiles)
    sta a:A1TL7
    ldx #^SplitScreen_Tiles
    stx a:A1B7
    lda #$1801
    sta a:DMAP7
    lda #$0060
    sta a:DASL7
    ldx #$80
    stx a:VMAIN
    lda #$4100
    sta a:VMADDL
    ldx #$80
    stx a:MDMAEN
    lda f:SplitScreen_Tables
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    ora #$5800
    sta a:VMADDL
    ldx #$10
@upperRowLoop:
    lda #$3020
    sta a:VMDATAL
    lda #$3021
    sta a:VMDATAL
    dex
    bne @upperRowLoop
    ldx #$10
@middleRowLoop:
    lda #$3022
    sta a:VMDATAL
    lda #$3023
    sta a:VMDATAL
    dex
    bne @middleRowLoop
    ldx #$10
@lowerRowLoop:
    lda #$3424
    sta a:VMDATAL
    lda #$3425
    sta a:VMDATAL
    dex
    bne @lowerRowLoop
    ldx #$00
@copyTableLoop:
    lda f:SplitScreen_Tables,x
    sta f:splitWindowValues,x
    inx
    inx
    cpx #$80
    bcc @copyTableLoop
    lda #$0001
    sta f:splitWindowValues
    lda #.loword(splitWindowValues)
    sta f:splitWindowHdma+1
    sta f:splitWindowHdma+4
    sta f:splitWindowHdma+10
    lda #.loword(splitWindowValues+2)
    sta f:splitWindowHdma+7
    lda #$0960
    sta f:splitBgModeHdma
    lda #$0160
    sta f:splitBgModeHdma+2
    lda #$0000
    sta f:splitBgModeHdma+4
    jsr SplitScreen_SetupDma
    sep #$20
    .a8
    lda #$00
    sta f:splitWindowHdma+12
    lda f:SplitScreen_Tables
    asl a
    asl a
    sta f:splitWindowHdma
    dec a
    sta f:splitWindowHdma+3
    lda #$9F
    sta f:splitWindowHdma+6
    lda #$40
    sta f:splitWindowHdma+9
    lda #$0C
    sta z:hdmaenShadow
    lda #$22
    sta a:W12SEL
    lda #$03
    sta a:W34SEL
    lda #$01
    sta a:TMW
    rtl

; Shows Field_FlashTileGraphics in two VRAM tiles for 64 frames, then the normal tiles
; (Field_UpdateMapChange). RTL.
Field_FlashMarkerTiles:
    sep #$20
    .a8
    phb
    lda #$00
    pha
    plb
    lda #$01
    jsr Field_UploadMarkerTiles
    lda #$40
@waitLoop:
    xba
    jsr Field_WaitFrame
    xba
    dec a
    bne @waitLoop
    lda #$00
    jsr Field_UploadMarkerTiles
    plb
    rtl

; Waits for the next NMI (nmiRequest = 2).
Field_WaitFrame:
    sep #$20
    .a8
    lda #$02
    sta z:nmiRequest
@wait:
    bit z:nmiRequest
    bne @wait
    rts

; Uploads two 16-byte tiles to VRAM $40B8 / $4140: A = 1 Field_FlashTileGraphics,
; A = 0 the normal tiles from D2:7FF0 / D2:8100.
Field_UploadMarkerTiles:
    xba
    jsr Field_WaitFrame
    .a8
    lda #$80
    sta a:VMAIN
    rep #$10
    .i16
    ldy #$1801
    sty a:DMAP7
    xba
    lsr a
    bcs @flashTiles
    ldy #$40B8
    sty a:VMADDL
    ldy #.loword(Gfx_Bg3Tiles+240)
    sty a:A1TL7
    lda #^(Gfx_Bg3Tiles+240)
    sta a:A1B7
    ldy #$0010
    sty a:DASL7
    lda #$80
    sta a:MDMAEN
    ldy #$4140
    sty a:VMADDL
    ldy #.loword(Gfx_Bg3Tiles+512)
    sty a:A1TL7
    ldy #$0010
    sty a:DASL7
    lda #$80
    sta a:MDMAEN
    rts
@flashTiles:
    ldy #$40B8
    sty a:VMADDL
    ldy #.loword(Field_FlashTileGraphics)
    sty a:A1TL7
    lda #^Field_FlashTileGraphics
    sta a:A1B7
    ldy #$0010
    sty a:DASL7
    lda #$80
    sta a:MDMAEN
    ldy #$4140
    sty a:VMADDL
    ldy #$0010
    sty a:DASL7
    lda #$80
    sta a:MDMAEN
    rts
