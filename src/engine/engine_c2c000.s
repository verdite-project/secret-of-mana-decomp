; engine/engine_c2c000.s
; C2:C000-C2:D057  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export WeaponTrail_CopyRecord, WeaponTrail_InitRecord, WeaponTrail_UpdateAll, WeaponTrail_DrawAll
.export Object_CheckFlagCondition, Dialogue_RunFrame, Palette_SwapFadeCopy, Palette_SaveForFade
.export Palette_StepTint, IrisEffect_Run, SplitScreen_Setup, Field_FlashMarkerTiles

; Copies bytes 1-15 of trail record 0 to records 1 and 2 (byte 0, kind and delay, stays). In: Y = record
; offset. Leaves 16-bit A. RTS.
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

; Initialises trail record Y from actor X: byte 0 = A (kind), +1 = facing (negative = 3) | layerFlags
; bit 7, +8 / +9 = 0; then WeaponTrail_SetPosition, WeaponTrail_AddTileHeight, WeaponTrail_SetSpeed.
; Leaves 8-bit A. RTS.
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

; Places trail record Y at actor X: +$0E = tile word (effectTileWord | priority bits of the first frame
; piece, + $20); +2 = xPos; +6 = height (typeRecord+4 & $7F + height), +$0B = its low byte; +4 = yPos -
; height. Facing left / right: +6 raised by 0 / 8 / 16 (kind 1 / other / 2), y moved by the same, x by
; +-10 (left also flips the tile), +12 = $F8, +13 by kind. Facing up / down: y by -+10 (down flips v+h),
; kind 1 flips h, +12 = +13 = $F8. Positions wrap at layer1PixelWidth / Height. Leaves 8-bit A. RTS.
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

; Sets trail record Y's motion: +10 = 14 - attackLevel, +8 = 0, +9 = $50 (kind 1), $30 (kind 2) or 0.
; In: X = actor. 8-bit A. RTS.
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

; Adds the tile height under the trail (WeaponTrail_ReadTilePropertyKeepX, property bits 4-5) to +6 and
; clears +7. In: Y = record offset. 8-bit A. RTS.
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

; Tile test for a moving trail record: when the actor has a controller and no event runs, a tile whose
; property byte 2 has high nibble $F starts its event (byte 3 << 4 | byte 2 & $0F, Event_TriggerFar with
; eventTriggerActor = X), ends the record and returns A = $FF. Otherwise A = the tile height
; (property bits 4-5), 0 for trail kind 3+. In: X = actor, Y = record offset. X preserved. RTS.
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

; WeaponTrail_ReadTileProperty with X preserved. RTS.
WeaponTrail_ReadTilePropertyKeepX:
    phx
    jsr WeaponTrail_ReadTileProperty
    plx
    rts

; Reads the property of the map cell under trail record Y (layer 2 when +1 bit 7: cells 7F:4000,
; properties layer2TileProps; else 7F:0000 and layer1TileProps; 128 cells a row, 16 pixels a cell).
; Out: A = property byte 0 & $30, X = address of the 4-byte property entry (bank $7F). RTS.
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

; Updates an actor's three trail records (WeaponTrail_Update with Y = X/8, + $10, + $20); when all three
; have ended or effectState bit 7 is set, clears weaponTrailActive and attackLevel and sets
; attackRecoveryTimer = 50 + (100 - agility) / 2 instead. In: X = actor (16-bit). RTL.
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

; Moves one trail record. Byte 0 = 0: nothing; bits 3-7 set: count them down by 8 (start delay); +7
; non-zero: linger count, at 0 the record ends. Else WeaponTrail_CheckHits (carry = blocked) and
; WeaponTrail_CheckTileTrigger (height at or above +6 = blocked); blocked starts lingering (+7 = 8,
; tile +2). Moving: +8 / +9 grow by +10 (capped); the advance (8 - sine of +8 / 32) moves it along
; its facing; for kinds 1-2 a rise from the sine of +9 lifts / lowers +6 (ground hit lingers) and wobbles
; y when moving sideways. Positions wrap at layer1PixelWidth / Height. In: X = actor, Y = record. RTS.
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

; Draws an actor's three trail records (WeaponTrail_Draw with Y = X/8, + $10, + $20) for
; Object_UpdateScreenPos. In: X = actor (16-bit), preserved. RTL.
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

; Draws one trail record (nothing while byte 0 = 0 or a start delay runs). Trail kind 2: two pieces built
; at weaponTrails + (Y & $3C0) + $38 from the record's piece (+12..+15), the second 16 pixels behind
; the facing and flipped. Other kinds: the record's piece itself; kinds 3+ that are not lingering
; first get WeaponTrail_AnimateTile every 4 frames. WeaponTrail_ToScreen, then Oam_AddPiecesFar with
; drawPieceCount = 1 / 2. In: Y = record offset. RTS.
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

; Animates the trail tile (+14): flips cleared and tile bits 0-1 dropped, then by frameCounter bits 2-3:
; 0 plain, 1 v flip and tile + 2, 2 h flip, 3 tile + 2. In: Y = record offset. Leaves 16-bit A. RTS.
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

; Screen position of trail record Y: trailScreenX / trailScreenY = x / y minus the camera of its layer
; (+1 bit 7: cameraX2 / cameraY2, else cameraX1 / cameraY1); a negative result gets layer1PixelWidth /
; Height added when that lands below $180 / $140. Leaves 16-bit A. RTS.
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

; Hit test of a moving trail record (WeaponTrail_ToScreen first). Kinds 1-2: WeaponTrail_HitTargets,
; carry = hit. Kinds 3+: while +8 < $FF hits are recorded (WeaponTrail_HitTargets) but carry is clear;
; at +8 = $FF the trail returns to its owner: pla pla drops WeaponTrail_Update's return (control goes
; back to WeaponTrail_UpdateAll), the record ends within 8 pixels of actor X (WeaponTrail_IsNearTarget),
; else WeaponTrail_SteerToTarget. In: X = owner, Y = record. RTS.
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

; Tests the trail against the other side, first hit only: an object's trail tests characters 0-2, a
; character's slots 3-5, skipping those whose bit (0-2) is set in the owner's Actor +$2E (targets already
; hit). A hit sets the target's bit in owner +$2E and the owner's bit in the target's pendingHits
; (WeaponTrail_TestHit). In: X = owner (kept in trailOwner, restored), Y = record. Out: carry set = hit. RTS.
WeaponTrail_HitTargets:
    stx z:trailOwner
    lda a:.loword(actors+Actor::trailHitMask),x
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
    ora a:.loword(actors+Actor::trailHitMask),x
    sta a:.loword(actors+Actor::trailHitMask),x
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

; Box test of trail record Y against actor X: misses a free or switched-off slot, another layer (layerFlags
; bit 7 against +1 bit 7) or hurtBoxSize 0; hit when twice |screenX - trailScreenX| and twice
; |screenY - height - trailScreenY| (each under $60) are below hurtBoxSize + 16 (32 for kind 2). On a hit:
; target pendingHits |= owner bit (1 / 2 / 4 by slot mod 3; trailOwner). Out: carry set = hit,
; A = owner bit, B = target bit. 8-bit A. RTS.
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

; Tests whether the trail (trailScreenX / Y) is within 8 pixels of actor X (screenX, screenY - height; the
; trail's owner when called from WeaponTrail_CheckHits). Out: carry clear = near. 8-bit A. RTS.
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

; Steers a returning trail toward actor X (its owner): +10 += 8 (unless it would wrap), step = sine of +10
; / 32; x / y each move by the step toward screenX / screenY - height (0 when within 8), the axis of the
; facing forced to point back (facing 0: down, 1: up, 2: left, 3: right). Positions wrap at
; layer1PixelWidth / Height. In: Y = record. Leaves 16-bit A. RTS.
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

; Tests an entity's flag condition: eventFlags byte (entityTable record +8) between the high nibble (min)
; and the low nibble (max) of record +9, inclusive. In: Y = entityTable offset, DB = $7E.
; Out: carry set = true. X preserved. RTL.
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

; Per-frame dialogue call (Field_RunFrame): no text (textBusy = 0): Stub_BattleMsg_Update when no event
; runs; text: Stub_Dialogue_Update with X = eventTriggerActor (DB kept), then textBusy = 0 when
; dialogueRequests bit 0 is clear. RTL.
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

; Sets DMA channels 3 and 2 for the split-screen HDMA (not enabled here): channel 3 indirect, two
; registers WH0 / WH1, table splitWindowHdma (data bank $7E); channel 2 direct to BGMODE, table
; splitBgModeHdma. 16-bit A. RTS.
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

; Swaps the $200 bytes of bgPaletteShadow / spritePaletteShadow (all 256 colours) with tintedPalette while
; paletteAltSource is set (Menu_CallAndApply, before and after the menu). DB = $7E while it runs;
; Y preserved. Leaves 8-bit A, 16-bit X/Y. RTL.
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

; Copies all 256 colours (bgPaletteShadow / spritePaletteShadow, $200 bytes) to tintedPalette for
; Event_OpScreenEffect, then sets bgPaletteShadow colour 16 = colour 0. Needs DB = $7E.
; Leaves 8-bit A/X/Y. RTL.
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

; Runs the iris frames: irisRadius 0 to 255 one IrisEffect_Step each, then irisShrinking = $FF and back
; down to 0; then IrisEffect_HideSparkles, hdmaenShadow = 0, WOBJSEL = 0, TM / CGADSUB from tmShadow /
; cgadsubShadow, CGWSEL = 2, COLDATA = $E0. Leaves 8-bit A. RTS.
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

; Builds one iris frame: row half widths = irisCircleTable scaled by irisRadius (rows stepped by $FF00 /
; radius, odd rows averaged, rows past the edge 0) into irisRowHalfWidths, then the window edges
; (irisCenterX -+ half width, clamped; an empty row gets left > right) for 224 rows mirrored about
; irisCenterY into irisWindowBuffer. hdmaenShadow = 4, waits for the NMI (nmiRequest = $0C), then COLDATA
; = radius / 8 | $E0, WOBJSEL = $30, CGWSEL = $20, TM = $13, CGADSUB = $33 and the buffer is copied to
; irisWindowTable ($1C0 bytes). Leaves 16-bit A/X. RTS.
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
    stz z:irisStepWholeHigh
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

; Sets HDMA channel 2 for the iris (indirect, two registers WH0 / WH1, data bank $7E): irisHdmaTable =
; 127 lines from irisWindowTable, 96 lines from irisWindowTable + $FE, end. Centre: irisCenterX =
; character 0's screenX, irisCenterY = its screenY - height - (typeRecord+4 & $7F). Needs DB = $7E.
; Leaves 8-bit A. RTS.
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

; Builds irisCircleTable, the half width of a radius-255 circle at each height: for 256 angles,
; table[sine * 255 / 256] = cosine * 255 / 256 (SineQuarterTable; 1.0 becomes $FF); then zero entries of the
; first $D0 take the value before them. Needs DB = $7E. Leaves 8-bit A, 16-bit X/Y. RTS.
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

; Draws the 20 sparkles (IrisEffect_DrawSparkle for the 8-byte records 0-$98 of irisSparkles) from
; sprite 64 on (sparkleOamIndex = 0). RTS.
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

; Draws iris sparkle Y: every 4th radius step its tile cycles (animCounter += $55); pulsePhase +=
; pulseSpeed, and each wrap flips angle bit 3 and radius bit 4 (while shrinking below irisRadius $80 it
; stops at radius $FF instead). Position = radius scaled by the pulse (sine of the phase) times the
; cosine / sine of the angle, mirrored into its quadrant, around irisCenterX / Y - 4; on screen it goes
; to oamBuffer + $100 + sparkleOamIndex (then + 4). Leaves 16-bit A. RTS.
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

; Hides sprites 64-83 (the 20 sparkles: y = $E0 in oamBuffer + $100). Leaves 16-bit A/X/Y. RTS.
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

; Loads the sparkle graphics: effectActor = $0200 (character 1's slot) with effectColorSet = $83 for
; Effect_LoadCommonTilesFar; copies sprite colours 70-74 (spritePaletteShadow +$8C..+$95) to the same
; place in tintedPalette; then with DB = $00, after one NMI wait, DMAs to VRAM word $7200 four tiles
; from 7E:39E0 on, each followed by the 32 bytes at 7E:CB00 (channels 7 / 6), and to $7300 eight
; copies of 7E:CB00. In: 16-bit X/Y. DB restored. RTS.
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

; Copies IrisEffect_SparkleRecords ($A0 bytes, 20 records) to irisSparkles. Needs DB = $7E. RTS.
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

; Split-screen set-up (Map_Load, only when lastDoor = 0): bg2ScrollX - 2, bg2ScrollY - 1; DMA of
; SplitScreen_Tiles ($60 bytes) to VRAM word $4100; three tilemap rows at $5800 + 32 * (first byte of
; SplitScreen_Tables): $3020/$3021, $3022/$3023, $3424/$3425 repeated; SplitScreen_Tables ($80 bytes)
; to splitWindowValues (first word then 1); splitWindowHdma (line counts from that first byte * 4,
; then $9F, $40) and splitBgModeHdma (96 lines BGMODE 9, 96 lines BGMODE 1); SplitScreen_SetupDma,
; hdmaenShadow = $0C, W12SEL = $22, W34SEL = $03, TMW = $01 (window masks BG1). Leaves 8-bit A/X. RTL.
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

; Uploads two 16-byte tiles to VRAM words $40B8 and $4140 (channel 7, DB = $00 from the caller) after
; Field_WaitFrame: A = 1: the two of Field_FlashTileGraphics; A = 0: the normal ones, Gfx_Bg3Tiles + $F0
; and + $200. Leaves 16-bit X/Y. RTS.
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
