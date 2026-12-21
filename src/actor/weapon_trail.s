; actor/weapon_trail.s
; C2:BF1D-C2:C757  (runs in bank $02)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_02"

.export WeaponTrail_Start, WeaponTrail_UpdateAll, WeaponTrail_DrawAll

; Starts the weapon trail of an attack (AnimScript_Run) unless weaponTrailActive, when the actor's
; trail kind (WeaponTrailSlot::kind of weaponTrails + X/8) is non-zero: trailHitMask = 0,
; weaponTrailActive + 1, record 0 from WeaponTrail_InitRecord, copied to records 1-2; attackLevel 3-5
; starts record 1 (kind | $50, 10 frames later), 6+ also record 2 (kind | $A0); trail kind 2 gives
; records 1 / 2 speed +2 / +4. Then trailRestream + 1 and WeaponTrail_LoadTiles. In: X = actor
; (16-bit). RTL.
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
    lda a:.loword(weaponTrails+WeaponTrailSlot::kind),y
    beq @return
    stz a:.loword(actors+Actor::trailHitMask),x
    inc a:.loword(actors+Actor::weaponTrailActive),x
    jsr WeaponTrail_InitRecord
    jsr WeaponTrail_CopyRecord
    sep #$20
    lda a:.loword(actors+Actor::attackLevel),x
    cmp #$06
    bcc @testLevel3
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    pha
    ora #$50
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+$10+WeaponTrail::kindAndDelay),y
    pla
    ora #$A0
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+$20+WeaponTrail::kindAndDelay),y
    bra @testKind2
@testLevel3:
    cmp #$03
    bcc @loadTiles
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    ora #$50
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+$10+WeaponTrail::kindAndDelay),y
@testKind2:
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    and #$07
    cmp #$02
    bne @loadTiles
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::phaseStep),y
    clc
    adc #$02
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+$10+WeaponTrail::phaseStep),y
    adc #$02
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+$20+WeaponTrail::phaseStep),y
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
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    phy
    ldy a:.loword(actors+Actor::effectStreamPtr),x
    .a8
    cmp #$01
    bne @notKind1
    lda a:.loword(actors+Actor::facing),x
    .i16
    ldx #.loword(WeaponTrail_TileRows)
    cmp #FACING_RIGHT
    bcs @haveRows
    ldx #.loword(WeaponTrail_TileRows+8)
    bra @haveRows
@notKind1:
    cmp #$02
    bne @kind3Up
    lda a:.loword(actors+Actor::facing),x
    ldx #.loword(WeaponTrail_TileRows+16)
    cmp #FACING_RIGHT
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
    lda f:^WeaponTrail_TileRows << 16,x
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

; Copies bytes 1-15 of trail record 0 to records 1 and 2 (kindAndDelay stays). In: Y = record
; offset. Leaves 16-bit A. RTS.
WeaponTrail_CopyRecord:
    rep #$20
    .a16
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::direction),y
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+$10+WeaponTrail::direction),y
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+$20+WeaponTrail::direction),y
    phy
    phx
    .i16
    ldx #$0007
@copyLoop:
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posX),y
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+$10+WeaponTrail::posX),y
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+$20+WeaponTrail::posX),y
    iny
    iny
    dex
    bne @copyLoop
    plx
    ply
    rts

; Initialises trail record Y from actor X: kindAndDelay = A (kind), direction = facing (negative = 3)
; | layerFlags bit 7, advancePhase / risePhase = 0; then WeaponTrail_SetPosition,
; WeaponTrail_AddTileHeight, WeaponTrail_SetSpeed. Leaves 8-bit A. RTS.
WeaponTrail_InitRecord:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    lda a:.loword(actors+Actor::facing),x
    bpl @storeFacing
    .a8
    lda #$03
@storeFacing:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::direction),y
    lda a:.loword(actors+Actor::layerFlags),x
    and #$80
    ora a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::direction),y
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::direction),y
    lda #$00
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::advancePhase),y
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::risePhase),y
    jsr WeaponTrail_SetPosition
    jsr WeaponTrail_AddTileHeight
    jsr WeaponTrail_SetSpeed
    sep #$20
    rts

; Places trail record Y at actor X: the piece's tile = effectTileWord | priority bits of the first
; frame piece, + $20; posX = xPos; height = typeRecord+4 & $7F + the actor's height, startHeightUnread
; = its low byte; posY = yPos - height. Facing left / right: height raised by 0 / 8 / 16 (kind 1 /
; other / 2), y moved by the same, x by +-10 (left also flips the tile), piece offsetX = $F8, offsetY
; by kind. Facing up / down: y by -+10 (down flips v+h), kind 1 flips h, piece offsetX = offsetY =
; $F8. Positions wrap at layer1PixelWidth / Height. Leaves 8-bit A. RTS.
WeaponTrail_SetPosition:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::framePieces+2),x
    and #$3000
    ora a:.loword(actors+Actor::effectTileWord),x
    clc
    adc #$0020
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::tile),y
    lda a:.loword(actors+Actor::xPos),x
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posX),y
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::height),y
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::yPos),x
    bpl @storeBaseY
    clc
    adc z:layer1PixelHeight
@storeBaseY:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
    sep #$20
    .a8
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::height),y
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::startHeightUnread),y
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    xba
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::direction),y
    and #$03
    cmp #$02
    bcc @vertical
    xba
    cmp #$01
    beq @kind1
    cmp #$02
    beq @kind2
    lda #$FC
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::offsetY),y
    lda #$F8
    bra @storeOffsets
@kind2:
    lda #$F4
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::offsetY),y
    lda #$F0
    bra @storeOffsets
@kind1:
    lda #$F8
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::offsetY),y
    lda #$00
@storeOffsets:
    pha
    eor #$FF
    sec
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::height),y
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::height),y
    lda #$F8
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::offsetX),y
    pla
    xba
    lsr a
    lda #$0A
    bcc @applyOffsets
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::tile+1),y
    eor #$40
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::tile+1),y
    lda #$F6
    bra @applyOffsets
@vertical:
    lsr a
    lda #$F8
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::offsetX),y
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::offsetY),y
    lda #$F6
    bcc @haveOffset
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::tile+1),y
    eor #$C0
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::tile+1),y
    lda #$0A
@haveOffset:
    xba
    cmp #$01
    bne @noXOffset
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::tile+1),y
    eor #$40
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::tile+1),y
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
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
    bpl @testWrapY
    adc z:layer1PixelHeight
    bra @storeTrailY
@testWrapY:
    cmp z:layer1PixelHeight
    bcc @storeTrailY
    sbc z:layer1PixelHeight
@storeTrailY:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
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
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posX),y
    bpl @testWrapX
    adc z:layer1PixelWidth
    bra @storeTrailX
@testWrapX:
    cmp z:layer1PixelWidth
    bcc @storeTrailX
    sbc z:layer1PixelWidth
@storeTrailX:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posX),y
    sep #$20
    .a8
    rts

; Sets trail record Y's motion: phaseStep = 14 - attackLevel, advancePhase = 0, risePhase = $50
; (kind 1), $30 (kind 2) or 0.
; In: X = actor. 8-bit A. RTS.
WeaponTrail_SetSpeed:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::attackLevel),x
    eor #$FF
    sec
    adc #$0E
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::phaseStep),y
    lda #$00
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::advancePhase),y
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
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
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::risePhase),y
    rts

; Adds the tile height under the trail (WeaponTrail_ReadTilePropertyKeepX, property bits 4-5) to
; height and clears lingerTimer. In: Y = record offset. 8-bit A. RTS.
WeaponTrail_AddTileHeight:
    jsr WeaponTrail_ReadTilePropertyKeepX
    sep #$20
    .a8
    clc
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::height),y
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::height),y
    lda #$00
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::lingerTimer),y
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
    lda f:2 + (^layer1TileProps << 16),x ; tile property byte 2 (layer1TileProps / layer2TileProps record): high nibble $F = trigger
    and #$F0
    cmp #$F0
    beq @trigger
@noTrigger:
    plx
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    cmp #$03
    xba
    bcc @return
    lda #$00
@return:
    rts
@trigger:
    lda f:3 + (^layer1TileProps << 16),x ; property bytes 3 / 2 = the trigger tile's word
    xba
    lda f:2 + (^layer1TileProps << 16),x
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
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    lda #$FF
    rts

; WeaponTrail_ReadTileProperty with X preserved. RTS.
WeaponTrail_ReadTilePropertyKeepX:
    phx
    jsr WeaponTrail_ReadTileProperty
    plx
    rts

; Reads the property of the map cell under trail record Y (layer 2 when direction bit 7: cells 7F:4000,
; properties layer2TileProps; else 7F:0000 and layer1TileProps; 128 cells a row, 16 pixels a cell).
; Out: A = property byte 0 & $30, X = address of the 4-byte property entry (bank $7F). RTS.
WeaponTrail_ReadTileProperty:
    sep #$20
    .a8
    .i16
    ldx #$B800
    stx z:trailPropTable
    ldx #$0000
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::direction),y
    asl a
    bcc @storeCellPtr
    ldx #$BC00
    stx z:trailPropTable
    ldx #$4000
@storeCellPtr:
    stx z:trailLayerCells
    rep #$20
    .a16
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posX),y
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:trailCellColumn
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:trailCellColumn
    clc
    adc z:trailLayerCells
    tax
    lda f:^layer1TileProps << 16,x      ; cell of the layer's cell map in bank $7F = metatile number
    and #$00FF
    asl a
    asl a
    clc
    adc z:trailPropTable
    tax
    sep #$20
    .a8
    lda f:^layer1TileProps << 16,x      ; property byte 0 of that metatile (bits 4-5 tested)
    and #$30
    rts

; Updates an actor's three trail records (WeaponTrail_Update with Y = X/8, + $10, + $20); when all three
; have ended or effectState bit 7 is set, clears weaponTrailActive and attackLevel and sets
; attackRecoveryTimer = 50 + (100 - agility) / 2 instead. In: X = actor (16-bit), preserved. RTL.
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
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    ora a:.loword(weaponTrails+WeaponTrailSlot::records+$10+WeaponTrail::kindAndDelay),y
    ora a:.loword(weaponTrails+WeaponTrailSlot::records+$20+WeaponTrail::kindAndDelay),y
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

; Moves one trail record. kindAndDelay = 0: nothing; bits 3-7 set: count them down by 8 (start delay);
; lingerTimer non-zero: count it down, at 0 the record ends. Else WeaponTrail_CheckHits (carry =
; blocked) and WeaponTrail_CheckTileTrigger (a tile at or above height = blocked); blocked starts
; lingering (lingerTimer = 8, tile + 2). Moving: advancePhase / risePhase grow by phaseStep (capped);
; the advance (8 - sine of advancePhase / 32) moves it along its facing; for kinds 1-2 a rise from the
; sine of risePhase lifts / lowers height (ground hit lingers) and wobbles y when moving sideways. Moving up it goes one pixel more a frame than the advance (C2:C3A5 adds the complement with carry clear).
; Positions wrap at layer1PixelWidth / Height. In: X = actor, Y = record. RTS.
WeaponTrail_Update:
    sep #$20
    .a8
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    bne @active
    rts
@active:
    bit #$F8
    beq @delayOver
    sec
    sbc #$08
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    rts
@delayOver:
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::lingerTimer),y
    beq @move
    dec a
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::lingerTimer),y
    bne @return
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
@return:
    rts
@move:
    jsr WeaponTrail_CheckHits
    bcs @blocked
    jsr WeaponTrail_CheckTileTrigger
    cmp a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::height),y
    bcc @advance
@blocked:
    brl @startLinger
@advance:
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::advancePhase),y
    clc
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::phaseStep),y
    bcc @storeStep
    lda #$00
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::phaseStep),y
    lda #$FF
@storeStep:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::advancePhase),y
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::risePhase),y
    clc
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::phaseStep),y
    bcc @storePhase
    lda #$FF
@storePhase:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::risePhase),y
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
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::advancePhase),y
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
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    cmp #$03
    bcs @moveOnLayer
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::risePhase),y
    bpl @phasePositive
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::height),y
    sec
    sbc z:trailRise
    bcs @storeHeight
@startLinger:
    lda #$08
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::lingerTimer),y
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::tile),y
    clc
    adc #$02
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::tile),y
    rts
@phasePositive:
    lda z:trailRise
    lsr a
    clc
    adc z:trailRise
    sta z:trailRise
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::height),y
@storeHeight:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::height),y
    bcs @moveOnLayer
    lda z:trailRise
    eor #$FF
    inc a
    sta z:trailRise
@moveOnLayer:
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::direction),y
    and #$03
    cmp #$02
    bcc @vertical
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    cmp #$03
    lda z:trailRise
    rep #$20
    .a16
    bcs @stepX
    bpl @wobbleDown
    ora #$FF00
    clc
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
    bpl @storeWobbleY
    adc z:layer1PixelHeight
    bra @storeWobbleY
@wobbleDown:
    and #$00FF
    clc
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
    cmp z:layer1PixelHeight
    bcc @storeWobbleY
    sbc z:layer1PixelHeight
@storeWobbleY:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
@stepX:
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::direction),y
    lsr a
    bcc @stepRight
    lda z:trailAdvance
    and #$00FF
    eor #$FFFF
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posX),y
    bpl @storeX
    adc z:layer1PixelWidth
    bra @storeX
@stepRight:
    lda z:trailAdvance
    and #$00FF
    clc
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posX),y
    cmp z:layer1PixelWidth
    bcc @storeX
    sbc z:layer1PixelWidth
@storeX:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posX),y
    rts
@vertical:
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::direction),y
    lsr a
    rep #$20
    bcs @stepDown
    lda z:trailAdvance
    and #$00FF
    eor #$FFFF
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
    bpl @storeY
    adc z:layer1PixelHeight
    bra @storeY
@stepDown:
    lda z:trailAdvance
    and #$00FF
    clc
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
    cmp z:layer1PixelHeight
    bcc @storeY
    sbc z:layer1PixelHeight
@storeY:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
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

; Draws one trail record (nothing while kindAndDelay = 0 or a start delay runs). Trail kind 2: two
; pieces built at WeaponTrailSlot::doublePieces of weaponTrails + (Y & $3C0) from the record's piece,
; the second 16 pixels away (y +16 / -16 for direction 0 / 1, x +16 / -16 for 2 / 3: behind when
; vertical, ahead when horizontal) and flipped (v / h). Other kinds: the record's piece itself; kinds
; 3+ that are not lingering first get WeaponTrail_AnimateTile every 4 frames. WeaponTrail_ToScreen,
; then Oam_AddPiecesFar with drawPieceCount = 1 / 2. In: Y = record offset. RTS.
WeaponTrail_Draw:
    sep #$20
    .a8
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    bne @active
@return:
    rts
@active:
    bit #$F8
    bne @return
    cmp #$02
    beq @drawDouble
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::lingerTimer),y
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
    adc #WeaponTrail::piece
    ora #.loword(weaponTrails)
    tax
    jsl Oam_AddPiecesFar
    rts
@drawDouble:
    jsr WeaponTrail_ToScreen
    lda #$0002
    sta z:drawPieceCount
    tya
    and #$03C0
    ora #.loword(weaponTrails+WeaponTrailSlot::doublePieces)
    tax
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::offsetX),y
    sta a:SpritePiece::offsetX,x
    sta a:.sizeof(SpritePiece)+SpritePiece::offsetX,x
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::tile),y
    sta a:SpritePiece::tile,x
    sta a:.sizeof(SpritePiece)+SpritePiece::tile,x
    sep #$20
    .a8
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::direction),y
    and #$03
    beq @secondBelow
    dec a
    beq @secondAbove
    dec a
    beq @secondRight
    lda a:.sizeof(SpritePiece)+SpritePiece::offsetX,x
    sec
    sbc #$10
    bra @storeSecondX
@secondRight:
    lda a:.sizeof(SpritePiece)+SpritePiece::offsetX,x
    clc
    adc #$10
@storeSecondX:
    sta a:.sizeof(SpritePiece)+SpritePiece::offsetX,x
    lda a:.sizeof(SpritePiece)+SpritePiece::tile+1,x
    eor #$40
    sta a:.sizeof(SpritePiece)+SpritePiece::tile+1,x
    bra @addPieces
@secondBelow:
    lda a:.sizeof(SpritePiece)+SpritePiece::offsetY,x
    clc
    adc #$10
    bra @storeSecondY
@secondAbove:
    lda a:.sizeof(SpritePiece)+SpritePiece::offsetY,x
    sec
    sbc #$10
@storeSecondY:
    sta a:.sizeof(SpritePiece)+SpritePiece::offsetY,x
    lda a:.sizeof(SpritePiece)+SpritePiece::tile+1,x
    eor #$80
    sta a:.sizeof(SpritePiece)+SpritePiece::tile+1,x
@addPieces:
    jsl Oam_AddPiecesFar
    rts

; Animates the trail tile (the piece's tile word): flips cleared and tile bits 0-1 dropped, then by
; frameCounter bits 2-3: 0 plain, 1 v flip and tile + 2, 2 h flip, 3 tile + 2. In: Y = record offset.
; Leaves 16-bit A. RTS.
WeaponTrail_AnimateTile:
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::tile+1),y
    xba
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::tile),y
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
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::piece+SpritePiece::tile),y
    rts
@plain:
    pla
    rep #$20
    and #$3FFC
    bra @store

; Screen position of trail record Y: trailScreenX / trailScreenY = x / y minus the camera of its layer
; (direction bit 7: cameraX2 / cameraY2, else cameraX1 / cameraY1); a negative result gets layer1PixelWidth /
; Height added when that lands below $180 / $140. Leaves 16-bit A. RTS.
WeaponTrail_ToScreen:
    rep #$20
    .a16
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::direction),y
    bit #$0080
    beq @layer1
    rep #$20
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posX),y
    sec
    sbc z:cameraX2
    sta z:trailScreenX
    bcs @layer2Y
    adc z:layer1PixelWidth
    cmp #$0180
    bcs @layer2Y
    sta z:trailScreenX
@layer2Y:
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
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
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posX),y
    sec
    sbc z:cameraX1
    sta z:trailScreenX
    bcs @layer1Y
    adc z:layer1PixelWidth
    cmp #$0180
    bcs @layer1Y
    sta z:trailScreenX
@layer1Y:
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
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
; carry = hit. Kinds 3+: while advancePhase < $FF hits are recorded (WeaponTrail_HitTargets) but carry
; is clear; at advancePhase = $FF the trail returns to its owner: pla pla drops WeaponTrail_Update's
; return (control goes back to WeaponTrail_UpdateAll), the record ends within 8 pixels of actor X
; (WeaponTrail_IsNearTarget), else WeaponTrail_SteerToTarget. In: X = owner, Y = record. RTS.
WeaponTrail_CheckHits:
    jsr WeaponTrail_ToScreen
    sep #$20
    .a8
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    cmp #$03
    bcc WeaponTrail_HitTargets
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::advancePhase),y
    cmp #$FF
    bne @testHits
    pla
    pla
    jsr WeaponTrail_IsNearTarget
    bcs @steer
    lda #$00
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
    rts
@steer:
    brl WeaponTrail_SteerToTarget
@testHits:
    jsr WeaponTrail_HitTargets
    clc
    rts

; Tests the trail against the other side, first hit only: an object's trail tests characters 0-2, a
; character's slots 3-5, skipping those whose bit (0-2) is set in the owner's trailHitMask (targets already
; hit). A hit sets the target's bit in owner trailHitMask and the owner's bit in the target's pendingHits
; (WeaponTrail_TestHit). In: X = owner (kept in trailOwner, restored), Y = record. Out: carry set = hit. RTS.
WeaponTrail_HitTargets:
    stx z:trailOwner
    lda a:.loword(actors+Actor::trailHitMask),x
    .i16
    cpx #3*.sizeof(Actor)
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
; bit 7 against direction bit 7) or hurtBoxSize (word) 0; hit when twice |screenX - trailScreenX| is below
; hurtBoxSize low byte + 16 (32 for kind 2) and twice |screenY - (typeRecord+4 & $7F) - height - 1 - trailScreenY| below the high
; byte + 16 / 32 (+ carry; one 16-bit add into trailHitWidth / Height); each under $60. On a hit:
; target pendingHits |= owner bit (1 / 2 / 4 by slot mod 3; trailOwner). Out: carry set = hit,
; A = the target's pendingHits after the OR, B = target bit. 8-bit A. RTS.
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
    eor a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::direction),y
    bmi @miss
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),y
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

; Tests whether the trail (trailScreenX / Y) is within 8 pixels of actor X (screenX, screenY - height
; - (typeRecord+4 & $7F) - 1; the trail's owner when called from WeaponTrail_CheckHits). Out: carry clear = near. 8-bit A. RTS.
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

; Steers a returning trail toward actor X (its owner): phaseStep += 8 (unless it would wrap), step = sine of phaseStep
; / 32; x / y each move by the step toward screenX / screenY - height - (typeRecord+4 & $7F)
; (by the distance itself when it is -8..7), the axis of the
; facing forced to point back (facing 0: down, 1: up, 2: left, 3: right). Positions wrap at
; layer1PixelWidth / Height. In: Y = record. Leaves 16-bit A. RTS.
WeaponTrail_SteerToTarget:
    sep #$20
    .a8
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::phaseStep),y
    clc
    adc #$08
    bcc @storeTurn
    sbc #$08
@storeTurn:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::phaseStep),y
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
    lda a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::direction),y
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
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
    bpl @wrapHeight
    clc
    adc z:layer1PixelHeight
    bra @storeY
@wrapHeight:
    cmp z:layer1PixelHeight
    bcc @storeY
    sbc z:layer1PixelHeight
@storeY:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posY),y
    lda z:trailStepX
    clc
    adc a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posX),y
    bpl @wrapWidth
    clc
    adc z:layer1PixelWidth
    bra @storeX
@wrapWidth:
    cmp z:layer1PixelWidth
    bcc @storeX
    sbc z:layer1PixelWidth
@storeX:
    sta a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::posX),y
    rts
