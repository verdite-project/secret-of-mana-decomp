; engine/engine_c2c000.s
; C2:C000-C2:D3F9  (runs in bank $02)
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
@loc_C2C010:
    lda a:.loword(weaponTrails+2),y
    sta a:.loword(weaponTrails+18),y
    sta a:.loword(weaponTrails+34),y
    iny
    iny
    dex
    bne @loc_C2C010
    plx
    ply
    rts

; Initialises a trail record from the actor.
WeaponTrail_InitRecord:
    sta a:.loword(weaponTrails),y
    lda a:.loword(actors+Actor::facing),x
    bpl @loc_C2C02B
    .a8
    lda #$03
@loc_C2C02B:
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
    lda a:.loword(actors+146),x
    and #$3000
    ora a:.loword(actors+134),x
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
    bpl @loc_C2C07E
    clc
    adc z:layer1PixelHeight
@loc_C2C07E:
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
    bcc @loc_C2C0DA
    xba
    cmp #$01
    beq @loc_C2C0B1
    cmp #$02
    beq @loc_C2C0A8
    lda #$FC
    sta a:.loword(weaponTrails+13),y
    lda #$F8
    bra @loc_C2C0B8
@loc_C2C0A8:
    lda #$F4
    sta a:.loword(weaponTrails+13),y
    lda #$F0
    bra @loc_C2C0B8
@loc_C2C0B1:
    lda #$F8
    sta a:.loword(weaponTrails+13),y
    lda #$00
@loc_C2C0B8:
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
    bcc @loc_C2C100
    lda a:.loword(weaponTrails+15),y
    eor #$40
    sta a:.loword(weaponTrails+15),y
    lda #$F6
    bra @loc_C2C100
@loc_C2C0DA:
    lsr a
    lda #$F8
    sta a:.loword(weaponTrails+12),y
    sta a:.loword(weaponTrails+13),y
    lda #$F6
    bcc @loc_C2C0F1
    lda a:.loword(weaponTrails+15),y
    eor #$C0
    sta a:.loword(weaponTrails+15),y
    lda #$0A
@loc_C2C0F1:
    xba
    cmp #$01
    bne @loc_C2C0FE
    lda a:.loword(weaponTrails+15),y
    eor #$40
    sta a:.loword(weaponTrails+15),y
@loc_C2C0FE:
    lda #$00
@loc_C2C100:
    sep #$20
    pha
    xba
    cmp #$80
    rep #$20
    .a16
    and #$00FF
    bcc @loc_C2C110
    ora #$FF00
@loc_C2C110:
    clc
    adc a:.loword(weaponTrails+4),y
    bpl @loc_C2C11A
    adc z:layer1PixelHeight
    bra @loc_C2C120
@loc_C2C11A:
    cmp z:layer1PixelHeight
    bcc @loc_C2C120
    sbc z:layer1PixelHeight
@loc_C2C120:
    sta a:.loword(weaponTrails+4),y
    sep #$20
    .a8
    pla
    cmp #$80
    rep #$20
    .a16
    and #$00FF
    bcc @loc_C2C132
    ora #$FF00
@loc_C2C132:
    clc
    adc a:.loword(weaponTrails+2),y
    bpl @loc_C2C13C
    adc z:layer1PixelWidth
    bra @loc_C2C142
@loc_C2C13C:
    cmp z:layer1PixelWidth
    bcc @loc_C2C142
    sbc z:layer1PixelWidth
@loc_C2C142:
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
    beq @loc_C2C167
    dec a
    beq @loc_C2C16B
    lda #$00
    bra @loc_C2C16D
@loc_C2C167:
    lda #$50
    bra @loc_C2C16D
@loc_C2C16B:
    lda #$30
@loc_C2C16D:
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
    beq @loc_C2C19F
    lda z:eventState
    bne @loc_C2C19F
    lda f:ram_7F0002,x
    and #$F0
    cmp #$F0
    beq @loc_C2C1AB
@loc_C2C19F:
    plx
    lda a:.loword(weaponTrails),y
    cmp #$03
    xba
    bcc @loc_C2C1AA
    lda #$00
@loc_C2C1AA:
    rts
@loc_C2C1AB:
    lda f:ram_7F0003,x
    xba
    lda f:ram_7F0002,x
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
    stx z:ram_7E000A
    ldx #$0000
    lda a:.loword(weaponTrails+1),y
    asl a
    bcc @loc_C2C1EF
    ldx #$BC00
    stx z:ram_7E000A
    ldx #$4000
@loc_C2C1EF:
    stx z:ram_7E000C
    rep #$20
    .a16
    lda a:.loword(weaponTrails+2),y
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:ram_7E000E
    lda a:.loword(weaponTrails+4),y
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:ram_7E000E
    clc
    adc z:ram_7E000C
    tax
    lda f:ram_7F0000,x
    and #$00FF
    asl a
    asl a
    clc
    adc z:ram_7E000A
    tax
    sep #$20
    .a8
    lda f:ram_7F0000,x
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
    beq @loc_C2C23A
    lda a:.loword(actors+Actor::effectState),x
    bpl @loc_C2C24E
@loc_C2C23A:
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
@loc_C2C24E:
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
    bne @loc_C2C274
    rts
@loc_C2C274:
    bit #$F8
    beq @loc_C2C27F
    sec
    sbc #$08
    sta a:.loword(weaponTrails),y
    rts
@loc_C2C27F:
    lda a:.loword(weaponTrails+7),y
    beq @loc_C2C28E
    dec a
    sta a:.loword(weaponTrails+7),y
    bne @loc_C2C28D
    sta a:.loword(weaponTrails),y
@loc_C2C28D:
    rts
@loc_C2C28E:
    jsr WeaponTrail_CheckHits
    bcs @loc_C2C29B
    jsr WeaponTrail_CheckTileTrigger
    cmp a:.loword(weaponTrails+6),y
    bcc @loc_C2C29E
@loc_C2C29B:
    brl @loc_C2C312
@loc_C2C29E:
    lda a:.loword(weaponTrails+8),y
    clc
    adc a:.loword(weaponTrails+10),y
    bcc @loc_C2C2AE
    lda #$00
    sta a:.loword(weaponTrails+10),y
    lda #$FF
@loc_C2C2AE:
    sta a:.loword(weaponTrails+8),y
    lda a:.loword(weaponTrails+9),y
    clc
    adc a:.loword(weaponTrails+10),y
    bcc @loc_C2C2BC
    lda #$FF
@loc_C2C2BC:
    sta a:.loword(weaponTrails+9),y
    phx
    rep #$20
    .a16
    and #$00FF
    cmp #$0080
    bcc @loc_C2C2CD
    eor #$00FF
@loc_C2C2CD:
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
    sta z:ram_7E0000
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
    sta z:ram_7E0001
    lda #$04
    sec
    sbc z:ram_7E0000
    sta z:ram_7E0000
    lda a:.loword(weaponTrails),y
    cmp #$03
    bcs @loc_C2C338
    lda a:.loword(weaponTrails+9),y
    bpl @loc_C2C321
    lda a:.loword(weaponTrails+6),y
    sec
    sbc z:ram_7E0000
    bcs @loc_C2C32C
@loc_C2C312:
    lda #$08
    sta a:.loword(weaponTrails+7),y
    lda a:.loword(weaponTrails+14),y
    clc
    adc #$02
    sta a:.loword(weaponTrails+14),y
    rts
@loc_C2C321:
    lda z:ram_7E0000
    lsr a
    clc
    adc z:ram_7E0000
    sta z:ram_7E0000
    adc a:.loword(weaponTrails+6),y
@loc_C2C32C:
    sta a:.loword(weaponTrails+6),y
    bcs @loc_C2C338
    lda z:ram_7E0000
    eor #$FF
    inc a
    sta z:ram_7E0000
@loc_C2C338:
    lda a:.loword(weaponTrails+1),y
    and #$03
    cmp #$02
    bcc @loc_C2C395
    lda a:.loword(weaponTrails),y
    cmp #$03
    lda z:ram_7E0000
    rep #$20
    .a16
    bcs @loc_C2C36B
    bpl @loc_C2C35B
    ora #$FF00
    clc
    adc a:.loword(weaponTrails+4),y
    bpl @loc_C2C368
    adc z:layer1PixelHeight
    bra @loc_C2C368
@loc_C2C35B:
    and #$00FF
    clc
    adc a:.loword(weaponTrails+4),y
    cmp z:layer1PixelHeight
    bcc @loc_C2C368
    sbc z:layer1PixelHeight
@loc_C2C368:
    sta a:.loword(weaponTrails+4),y
@loc_C2C36B:
    lda a:.loword(weaponTrails+1),y
    lsr a
    bcc @loc_C2C382
    lda z:ram_7E0001
    and #$00FF
    eor #$FFFF
    adc a:.loword(weaponTrails+2),y
    bpl @loc_C2C391
    adc z:layer1PixelWidth
    bra @loc_C2C391
@loc_C2C382:
    lda z:ram_7E0001
    and #$00FF
    clc
    adc a:.loword(weaponTrails+2),y
    cmp z:layer1PixelWidth
    bcc @loc_C2C391
    sbc z:layer1PixelWidth
@loc_C2C391:
    sta a:.loword(weaponTrails+2),y
    rts
@loc_C2C395:
    lda a:.loword(weaponTrails+1),y
    lsr a
    rep #$20
    bcs @loc_C2C3AE
    lda z:ram_7E0001
    and #$00FF
    eor #$FFFF
    adc a:.loword(weaponTrails+4),y
    bpl @loc_C2C3BD
    adc z:layer1PixelHeight
    bra @loc_C2C3BD
@loc_C2C3AE:
    lda z:ram_7E0001
    and #$00FF
    clc
    adc a:.loword(weaponTrails+4),y
    cmp z:layer1PixelHeight
    bcc @loc_C2C3BD
    sbc z:layer1PixelHeight
@loc_C2C3BD:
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
    bne @loc_C2C3ED
@loc_C2C3EC:
    rts
@loc_C2C3ED:
    bit #$F8
    bne @loc_C2C3EC
    cmp #$02
    beq @loc_C2C41B
    lda a:.loword(weaponTrails+7),y
    bne @loc_C2C405
    bcc @loc_C2C405
    lda z:frameCounter
    bit #$03
    bne @loc_C2C405
    jsr WeaponTrail_AnimateTile
@loc_C2C405:
    jsr WeaponTrail_ToScreen
    .a16
    lda #$0001
    sta z:ram_7E0002
    tya
    clc
    adc #$000C
    ora #$D000
    tax
    jsl Oam_AddPiecesFar
    rts
@loc_C2C41B:
    jsr WeaponTrail_ToScreen
    lda #$0002
    sta z:ram_7E0002
    tya
    and #$03C0
    ora #$D038
    tax
    lda a:.loword(weaponTrails+12),y
    sta a:ram_7E0000,x
    sta a:ram_7E0004,x
    lda a:.loword(weaponTrails+14),y
    sta a:ram_7E0002,x
    sta a:ram_7E0006,x
    sep #$20
    .a8
    lda a:.loword(weaponTrails+1),y
    and #$03
    beq @loc_C2C467
    dec a
    beq @loc_C2C46F
    dec a
    beq @loc_C2C454
    lda a:ram_7E0004,x
    sec
    sbc #$10
    bra @loc_C2C45A
@loc_C2C454:
    lda a:ram_7E0004,x
    clc
    adc #$10
@loc_C2C45A:
    sta a:ram_7E0004,x
    lda a:ram_7E0007,x
    eor #$40
    sta a:ram_7E0007,x
    bra @loc_C2C480
@loc_C2C467:
    lda a:ram_7E0005,x
    clc
    adc #$10
    bra @loc_C2C475
@loc_C2C46F:
    lda a:ram_7E0005,x
    sec
    sbc #$10
@loc_C2C475:
    sta a:ram_7E0005,x
    lda a:ram_7E0007,x
    eor #$80
    sta a:ram_7E0007,x
@loc_C2C480:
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
    beq @loc_C2C4C1
    dec a
    beq @loc_C2C4B0
    dec a
    beq @loc_C2C4A5
    pla
    rep #$20
    .a16
    and #$3FFC
    bra @loc_C2C4B9
@loc_C2C4A5:
    pla
    rep #$20
    and #$3FFC
    ora #$4000
    bra @loc_C2C4BD
@loc_C2C4B0:
    pla
    rep #$20
    and #$3FFC
    ora #$8000
@loc_C2C4B9:
    clc
    adc #$0002
@loc_C2C4BD:
    sta a:.loword(weaponTrails+14),y
    rts
@loc_C2C4C1:
    pla
    rep #$20
    and #$3FFC
    bra @loc_C2C4BD

; Screen position of a trail record ($04 / $06) from the camera of its layer.
WeaponTrail_ToScreen:
    rep #$20
    .a16
    lda a:.loword(weaponTrails+1),y
    bit #$0080
    beq @loc_C2C4FD
    rep #$20
    lda a:.loword(weaponTrails+2),y
    sec
    sbc z:cameraX2
    sta z:ram_7E0004
    bcs @loc_C2C4E8
    adc z:layer1PixelWidth
    cmp #$0180
    bcs @loc_C2C4E8
    sta z:ram_7E0004
@loc_C2C4E8:
    lda a:.loword(weaponTrails+4),y
    sec
    sbc z:cameraY2
    sta z:ram_7E0006
    bcs @loc_C2C525
    adc z:layer1PixelHeight
    cmp #$0140
    bcs @loc_C2C525
    sta z:ram_7E0006
    bra @loc_C2C525
@loc_C2C4FD:
    rep #$20
    lda a:.loword(weaponTrails+2),y
    sec
    sbc z:cameraX1
    sta z:ram_7E0004
    bcs @loc_C2C512
    adc z:layer1PixelWidth
    cmp #$0180
    bcs @loc_C2C512
    sta z:ram_7E0004
@loc_C2C512:
    lda a:.loword(weaponTrails+4),y
    sec
    sbc z:cameraY1
    sta z:ram_7E0006
    bcs @loc_C2C525
    adc z:layer1PixelHeight
    cmp #$0140
    bcs @loc_C2C525
    sta z:ram_7E0006
@loc_C2C525:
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
    bne @loc_C2C549
    pla
    pla
    jsr WeaponTrail_IsNearTarget
    bcs @loc_C2C546
    lda #$00
    sta a:.loword(weaponTrails),y
    rts
@loc_C2C546:
    brl WeaponTrail_SteerToTarget
@loc_C2C549:
    jsr WeaponTrail_HitTargets
    clc
    rts

; Tests the trail against the other side: objects test characters 0-2, characters test
; slots 3-5; hits are ORed into the target's pendingHits.
WeaponTrail_HitTargets:
    stx z:ram_7E0000
    lda a:.loword(actors+46),x
    .i16
    cpx #$0600
    bcc @loc_C2C58B
    lsr a
    bcs @loc_C2C565
    ldx #$0000
    pha
    jsr WeaponTrail_TestHit
    pla
    bcs @loc_C2C581
@loc_C2C565:
    lsr a
    bcs @loc_C2C572
    ldx #$0200
    pha
    jsr WeaponTrail_TestHit
    pla
    bcs @loc_C2C581
@loc_C2C572:
    lsr a
    bcs @loc_C2C57D
    ldx #$0400
    jsr WeaponTrail_TestHit
    bcs @loc_C2C581
@loc_C2C57D:
    ldx z:ram_7E0000
    clc
    rts
@loc_C2C581:
    ldx z:ram_7E0000
    xba
    ora a:.loword(actors+46),x
    sta a:.loword(actors+46),x
    rts
@loc_C2C58B:
    lsr a
    bcs @loc_C2C598
    ldx #$0600
    pha
    jsr WeaponTrail_TestHit
    pla
    bcs @loc_C2C581
@loc_C2C598:
    lsr a
    bcs @loc_C2C5A5
    ldx #$0800
    pha
    jsr WeaponTrail_TestHit
    pla
    bcs @loc_C2C581
@loc_C2C5A5:
    lsr a
    bcs @loc_C2C5B0
    ldx #$0A00
    jsr WeaponTrail_TestHit
    bcs @loc_C2C581
@loc_C2C5B0:
    ldx z:ram_7E0000
    clc
    rts

; Box test of a trail against one actor (screen position, height). Out: carry set = hit.
WeaponTrail_TestHit:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @loc_C2C5BD
    bpl @loc_C2C5C1
@loc_C2C5BD:
    sep #$20
    clc
    rts
@loc_C2C5C1:
    lda a:.loword(actors+Actor::layerFlags),x
    eor a:.loword(weaponTrails+1),y
    bmi @loc_C2C5BD
    lda a:.loword(weaponTrails),y
    cmp #$02
    bne @loc_C2C5D4
    lda #$20
    bra @loc_C2C5D6
@loc_C2C5D4:
    lda #$10
@loc_C2C5D6:
    sta z:ram_7E0002
    sta z:ram_7E0003
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hurtBoxSize),x
    beq @loc_C2C5BD
    clc
    adc z:ram_7E0002
    sta z:ram_7E0002
    lda a:.loword(actors+Actor::screenX),x
    sec
    sbc z:ram_7E0004
    bpl @loc_C2C5F2
    eor #$FFFF
    inc a
@loc_C2C5F2:
    cmp #$0060
    bcs @loc_C2C5BD
    sep #$20
    .a8
    asl a
    cmp z:ram_7E0002
    bcs @loc_C2C5BD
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
    sbc z:ram_7E0006
    bpl @loc_C2C61A
    eor #$FFFF
    inc a
@loc_C2C61A:
    cmp #$0060
    bcs @loc_C2C5BD
    sep #$20
    .a8
    asl a
    cmp z:ram_7E0003
    bcs @loc_C2C5BD
    sep #$20
    phx
    pla
    pla
    cmp #$06
    bcc @loc_C2C631
    sbc #$06
@loc_C2C631:
    and #$0F
    bne @loc_C2C637
    lda #$01
@loc_C2C637:
    xba
    lda z:ram_7E0001
    cmp #$06
    bcc @loc_C2C640
    sbc #$06
@loc_C2C640:
    and #$0F
    bne @loc_C2C646
    lda #$01
@loc_C2C646:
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
    sbc z:ram_7E0004
    bpl @loc_C2C65C
    eor #$FFFF
    inc a
@loc_C2C65C:
    cmp #$0008
    bcs @loc_C2C67E
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    clc
    adc a:.loword(actors+Actor::screenY),x
    sec
    sbc z:ram_7E0006
    bpl @loc_C2C67B
    eor #$FFFF
    inc a
@loc_C2C67B:
    cmp #$0008
@loc_C2C67E:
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
    bcc @loc_C2C68D
    sbc #$08
@loc_C2C68D:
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
    sta z:ram_7E0002
    plx
    lda a:.loword(actors+Actor::screenX),x
    sec
    sbc z:ram_7E0004
    bpl @loc_C2C6B9
    cmp #$FFF8
    bcs @loc_C2C6C0
    lda z:ram_7E0002
    eor #$FFFF
    inc a
    bra @loc_C2C6C0
@loc_C2C6B9:
    cmp #$0008
    bcc @loc_C2C6C0
    lda z:ram_7E0002
@loc_C2C6C0:
    sta z:ram_7E0000
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY),x
    sec
    sbc z:ram_7E0006
    bpl @loc_C2C6E5
    cmp #$FFF8
    bcs @loc_C2C6EC
    lda z:ram_7E0002
    eor #$FFFF
    inc a
    bra @loc_C2C6EC
@loc_C2C6E5:
    cmp #$0008
    bcc @loc_C2C6EC
    lda z:ram_7E0002
@loc_C2C6EC:
    sta z:ram_7E0002
    lda a:.loword(weaponTrails+1),y
    and #$0003
    beq @loc_C2C714
    dec a
    beq @loc_C2C720
    dec a
    beq @loc_C2C708
    lda z:ram_7E0000
    bpl @loc_C2C72A
    eor #$FFFF
    inc a
    sta z:ram_7E0000
    bra @loc_C2C72A
@loc_C2C708:
    lda z:ram_7E0000
    bmi @loc_C2C72A
    eor #$FFFF
    inc a
    sta z:ram_7E0000
    bra @loc_C2C72A
@loc_C2C714:
    lda z:ram_7E0002
    bpl @loc_C2C72A
    eor #$FFFF
    inc a
    sta z:ram_7E0002
    bra @loc_C2C72A
@loc_C2C720:
    lda z:ram_7E0002
    bmi @loc_C2C72A
    eor #$FFFF
    inc a
    sta z:ram_7E0002
@loc_C2C72A:
    lda z:ram_7E0002
    clc
    adc a:.loword(weaponTrails+4),y
    bpl @loc_C2C737
    clc
    adc z:layer1PixelHeight
    bra @loc_C2C73D
@loc_C2C737:
    cmp z:layer1PixelHeight
    bcc @loc_C2C73D
    sbc z:layer1PixelHeight
@loc_C2C73D:
    sta a:.loword(weaponTrails+4),y
    lda z:ram_7E0000
    clc
    adc a:.loword(weaponTrails+2),y
    bpl @loc_C2C74D
    clc
    adc z:layer1PixelWidth
    bra @loc_C2C753
@loc_C2C74D:
    cmp z:layer1PixelWidth
    bcc @loc_C2C753
    sbc z:layer1PixelWidth
@loc_C2C753:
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
    sta z:ram_7E0000
    lda a:.loword(entityTable+9),y
    pha
    and #$0F
    sta z:ram_7E0001
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:ram_7E0002
    lda z:ram_7E0000
    cmp z:ram_7E0002
    bcc @loc_C2C784
    cmp z:ram_7E0001
    beq @loc_C2C782
    bcs @loc_C2C784
@loc_C2C782:
    sec
    rtl
@loc_C2C784:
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
    bne @loc_C2C797
    lda z:eventState
    bne @loc_C2C796
    jsl Stub_BattleMsg_Update
@loc_C2C796:
    rtl
@loc_C2C797:
    ldx z:eventTriggerActor
    phb
    jsl Stub_Dialogue_Update
    plb
    rep #$20
    .a16
    lda a:lastDoor
    bne @loc_C2C7A6                     ; original: branch to the next instruction
@loc_C2C7A6:
    sep #$20
    .a8
    lda a:dialogueRequests
    lsr a
    bcc @loc_C2C7AF
    rtl
@loc_C2C7AF:
    stz z:textBusy
    rtl

; DMA channels 2 / 3 for the split-screen HDMA (window from 7E:EF00, BG mode from 7E:EF20).
SplitScreen_SetupDma:
    rep #$20
    .a16
    lda #$2641
    sta a:DMAP3
    lda #$EF00
    sta a:A1TL3
    lda #$007E
    sta a:A1B3
    xba
    sta a:DASH3
    lda #$0500
    sta a:DMAP2
    lda #$EF20
    sta a:A1TL2
    lda #$007E
    sta a:A1B2
    rts

; Swaps bgPaletteShadow with tintedPalette while paletteAltSource is set (Menu_CallAndApply).
Palette_SwapFadeCopy:
    sep #$20
    .a8
    lda z:paletteAltSource
    bne @loc_C2C7E4
    rtl
@loc_C2C7E4:
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    phy
    ldy #$01FE
@loc_C2C7EF:
    lda a:.loword(tintedPalette),y
    pha
    lda a:bgPaletteShadow,y
    sta a:.loword(tintedPalette),y
    pla
    sta a:bgPaletteShadow,y
    dey
    dey
    bpl @loc_C2C7EF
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
@loc_C2C80D:
    lda a:bgPaletteShadow,x
    sta a:.loword(tintedPalette),x
    dex
    dex
    bpl @loc_C2C80D
    lda a:bgPaletteShadow
    sta a:bgPaletteShadow+32
    sep #$30
    .a8
    .i8
    rtl

; Field phase task: builds tintedPalette = bgPaletteShadow + tintColour (or minus, when
; fadeTargetColour bit 15), colours 16-255 (all 256 when paletteAltSource bit 6), and steps
; tintColour toward fadeTargetColour; with paletteAltSource bit 7 it steps back to 0 and
; clears paletteAltSource there. RTL.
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
    bvs @loc_C2C833
    ldx #$00FE
@loc_C2C833:
    rep #$20
    .a16
    lda a:tintColour
    and #$001F
    sta z:ram_7E0000
    lda a:tintColour
    and #$03E0
    sta z:ram_7E0002
    lda a:tintColour
    and #$7C00
    sta z:ram_7E0004
    lda a:fadeTargetColour
    bpl @loc_C2C855
    brl @loc_C2C892
@loc_C2C855:
    lda a:bgPaletteShadow,x
    pha
    sep #$20
    .a8
    and #$1F
    clc
    adc z:ram_7E0000
    cmp #$20
    bcc @loc_C2C866
    lda #$1F
@loc_C2C866:
    xba
    and #$7C
    clc
    adc z:ram_7E0005
    bpl @loc_C2C870
    lda #$7C
@loc_C2C870:
    xba
    rep #$20
    .a16
    sta z:ram_7E0006
    pla
    and #$03E0
    clc
    adc z:ram_7E0002
    cmp #$0400
    bcc @loc_C2C884
    lda #$03E0
@loc_C2C884:
    ora z:ram_7E0006
    sta a:.loword(tintedPalette),x
    dex
    dex
    cpx #$0020
    bcs @loc_C2C855
    bra @loc_C2C8C8
@loc_C2C892:
    lda a:bgPaletteShadow,x
    pha
    sep #$20
    .a8
    and #$1F
    sec
    sbc z:ram_7E0000
    bpl @loc_C2C8A1
    lda #$00
@loc_C2C8A1:
    xba
    and #$7C
    sec
    sbc z:ram_7E0005
    bpl @loc_C2C8AB
    lda #$00
@loc_C2C8AB:
    xba
    rep #$20
    .a16
    sta z:ram_7E0006
    pla
    and #$03E0
    sec
    sbc z:ram_7E0002
    bpl @loc_C2C8BC
    lda #$0000
@loc_C2C8BC:
    ora z:ram_7E0006
    sta a:.loword(tintedPalette),x
    dex
    dex
    cpx #$0020
    bcs @loc_C2C892
@loc_C2C8C8:
    lda a:bgPaletteShadow,x
    sta a:.loword(tintedPalette),x
    dex
    dex
    bne @loc_C2C8C8
    lda a:.loword(tintedPalette+32)
    sta a:.loword(tintedPalette)
    sep #$20
    .a8
    bit z:paletteAltSource
    bmi @loc_C2C936
    rep #$20
    .a16
    lda a:fadeTargetColour
    and #$03E0
    beq @loc_C2C8FE
    sta z:ram_7E0000
    lda a:tintColour
    and #$03E0
    cmp z:ram_7E0000
    beq @loc_C2C8FE
    lda a:tintColour
    clc
    adc #$0020
    sta a:tintColour
@loc_C2C8FE:
    sep #$20
    .a8
    lda a:fadeTargetColour
    and #$1F
    beq @loc_C2C919
    sta z:ram_7E0000
    lda a:tintColour
    and #$1F
    cmp z:ram_7E0000
    beq @loc_C2C919
    lda a:tintColour
    inc a
    sta a:tintColour
@loc_C2C919:
    lda a:fadeTargetColour+1
    and #$7C
    beq @loc_C2C934
    sta z:ram_7E0000
    lda a:tintColour+1
    and #$7C
    cmp z:ram_7E0000
    beq @loc_C2C934
    lda a:tintColour+1
    clc
    adc #$04
    sta a:tintColour+1
@loc_C2C934:
    plb
    rtl
@loc_C2C936:
    sep #$20
    lda a:tintColour
    ora a:tintColour+1
    bne @loc_C2C942
    stz z:paletteAltSource
@loc_C2C942:
    lda a:tintColour
    and #$1F
    beq @loc_C2C950
    lda a:tintColour
    dec a
    sta a:tintColour
@loc_C2C950:
    lda a:tintColour+1
    and #$7C
    beq @loc_C2C960
    lda a:tintColour+1
    sec
    sbc #$04
    sta a:tintColour+1
@loc_C2C960:
    rep #$20
    .a16
    lda a:tintColour
    and #$03E0
    beq @loc_C2C974
    lda a:tintColour
    sec
    sbc #$0020
    sta a:tintColour
@loc_C2C974:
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
    stz z:ram_7E0018
@loc_C2C98F:
    jsr IrisEffect_Step
    sep #$20
    .a8
    lda z:ram_7E0018
    clc
    adc #$01
    bcs @loc_C2C99F
    sta z:ram_7E0018
    bra @loc_C2C98F
@loc_C2C99F:
    dec z:ram_7E0019
@loc_C2C9A1:
    jsr IrisEffect_Step
    sep #$20
    lda z:ram_7E0018
    sec
    sbc #$01
    bcc @loc_C2C9B1
    sta z:ram_7E0018
    bra @loc_C2C9A1
@loc_C2C9B1:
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
    lda z:ram_7E0018
    bne @loc_C2C9F4
    lda #$01
@loc_C2C9F4:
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
    sta z:ram_7E0006
    sta z:ram_7E0007
    lda f:RDDIVH
    sta z:ram_7E0008
    stz z:ram_7E0009
    lda z:ram_7E0018
    sta f:WRMPYA
    ldx #$00
    txy
    lda a:.loword(actors+$1600+Actor::colorCycle),y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta a:.loword(actors+$1400+Actor::colorCycle),x
    inx
    inx
    ldy z:ram_7E0008
    rep #$10
    .i16
    lda #$00
    xba
@loc_C2CA34:
    lda a:.loword(actors+$1600+Actor::colorCycle),y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta a:.loword(actors+$1400+Actor::colorCycle),x
    clc
    adc a:.loword(actors+$1400+Actor::effectScriptStart),x
    ror a
    sta a:.loword(actors+$1400+Actor::effectScriptStart+1),x
    inx
    inx
    cpx #$00E0
    bcs @loc_C2CA6E
    lda z:ram_7E0006
    clc
    adc z:ram_7E0007
    sta z:ram_7E0006
    tya
    adc z:ram_7E0008
    bcs @loc_C2CA64
    tay
    bra @loc_C2CA34
@loc_C2CA64:
    dex
@loc_C2CA65:
    stz a:.loword(actors+$1400+Actor::colorCycle),x
    inx
    cpx #$00E0
    bcc @loc_C2CA65
@loc_C2CA6E:
    rep #$30
    .a16
    lda z:ram_7E001F
    and #$00FF
    asl a
    tay
    ldx #$0000
    phy
    sep #$20
    .a8
@loc_C2CA7D:
    lda z:ram_7E001E
    sec
    sbc a:.loword(actors+$1400+Actor::colorCycle),x
    bcs @loc_C2CA87
    lda #$00
@loc_C2CA87:
    sta a:.loword(actors+$1200+Actor::screenX),y
    cmp z:ram_7E001E
    bne @loc_C2CA91
    dec a
    bra @loc_C2CA9B
@loc_C2CA91:
    lda z:ram_7E001E
    clc
    adc a:.loword(actors+$1400+Actor::colorCycle),x
    bcc @loc_C2CA9B
    lda #$FF
@loc_C2CA9B:
    sta a:.loword(actors+$1200+Actor::screenX+1),y
    inx
    dey
    dey
    bpl @loc_C2CA7D
    ply
    lda #$E0
    sec
    sbc z:ram_7E001F
    sta z:ram_7E0008
    ldx #$0000
@loc_C2CAAE:
    lda z:ram_7E001E
    sec
    sbc a:.loword(actors+$1400+Actor::colorCycle),x
    bcs @loc_C2CAB8
    lda #$00
@loc_C2CAB8:
    sta a:.loword(actors+$1200+Actor::screenX),y
    cmp z:ram_7E001E
    bne @loc_C2CAC2
    dec a
    bra @loc_C2CACC
@loc_C2CAC2:
    lda z:ram_7E001E
    clc
    adc a:.loword(actors+$1400+Actor::colorCycle),x
    bcc @loc_C2CACC
    lda #$FF
@loc_C2CACC:
    sta a:.loword(actors+$1200+Actor::screenX+1),y
    iny
    iny
    inx
    dec z:ram_7E0008
    bne @loc_C2CAAE
    lda #$04
    sta z:hdmaenShadow
    lda z:ram_7E0018
    lsr a
    lsr a
    lsr a
    ora #$E0
    pha
    lda #$0C
    sta z:nmiRequest
@loc_C2CAE6:
    bit z:nmiRequest
    bne @loc_C2CAE6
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
@loc_C2CB0C:
    lda a:.loword(actors+$1200+Actor::screenX),x
    sta a:.loword(actors+$1000+Actor::screenX),x
    inx
    inx
    cpx #$01C0
    bcc @loc_C2CB0C
    rts

; HDMA channel 2 (indirect, WH0 / WH1) and the centre (character 0's screen position).
IrisEffect_InitHdma:
    rep #$20
    .a16
    lda #$2641
    sta f:DMAP2
    lda #$F018
    sta f:A1TL2
    lda #$007E
    sta f:A1B2
    lda #$7E00
    sta f:DASH2
    lda #$F020
    sta a:.loword(actors+$1000+Actor::animScriptStart+1)
    lda #$F11E
    sta a:.loword(actors+$1000+Actor::actionKind)
    lda #$0000
    sta a:.loword(actors+4126)
    lda a:.loword(actors+Actor::screenX)
    sta z:ram_7E001E
    lda a:.loword(actors+Actor::typeRecord+4)
    and #$007F
    clc
    adc a:.loword(actors+Actor::height)
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY)
    sep #$20
    .a8
    sta z:ram_7E001F
    lda #$FF
    sta a:.loword(actors+$1000+Actor::animScriptStart)
    lda #$E0
    sta a:.loword(actors+$1000+Actor::chargeGauge+1)
    rts

; Builds the half-width table of the unit circle (7E:F700) from SineQuarterTable.
IrisEffect_BuildCircleTable:
    rep #$30
    .a16
    .i16
    ldy #$0000
@loc_C2CB74:
    rep #$20
    tyx
    lda f:SineQuarterTable,x
    sta z:ram_7E0008
    tya
    eor #$01FE
    inc a
    inc a
    tax
    lda f:SineQuarterTable,x
    sta z:ram_7E000A
    sep #$20
    .a8
    lda #$FF
    sta f:WRMPYA
    lda z:ram_7E0009
    beq @loc_C2CB9A
    lda #$FF
    bra @loc_C2CBA8
@loc_C2CB9A:
    lda z:ram_7E0008
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
@loc_C2CBA8:
    sta z:ram_7E0008
    lda z:ram_7E000B
    beq @loc_C2CBB2
    lda #$FF
    bra @loc_C2CBC0
@loc_C2CBB2:
    lda z:ram_7E000A
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
@loc_C2CBC0:
    sta z:ram_7E000A
    lda #$00
    xba
    lda z:ram_7E0008
    tax
    lda z:ram_7E000A
    sta a:.loword(actors+$1600+Actor::colorCycle),x
    iny
    iny
    cpy #$0200
    bcc @loc_C2CB74
    ldx #$0000
    ldy #$00D0
    lda #$FF
    sta z:ram_7E0008
@loc_C2CBDE:
    lda a:.loword(actors+$1600+Actor::colorCycle),x
    bne @loc_C2CBE8
    lda z:ram_7E0008
    sta a:.loword(actors+$1600+Actor::colorCycle),x
@loc_C2CBE8:
    sta z:ram_7E0008
    inx
    dey
    bne @loc_C2CBDE
    rts

; Draws the 20 sparkles.
IrisEffect_DrawSparkles:
    rep #$10
    .i16
    ldy #$0000
    sty z:ram_7E0008
@loc_C2CBF6:
    jsr IrisEffect_DrawSparkle
    rep #$20
    .a16
    tya
    clc
    adc #$0008
    tay
    cpy #$00A0
    bcc @loc_C2CBF6
    rts

; Moves one sparkle around the circle and adds it to OAM (sprites 64 on).
IrisEffect_DrawSparkle:
    sep #$20
    .a8
    lda z:ram_7E0018
    bit #$03
    bne @loc_C2CC21
    tya
    lda a:.loword(actors+$1600+Actor::height),y
    clc
    adc #$55
    sta a:.loword(actors+$1600+Actor::height),y
    and #$03
    asl a
    ora #$20
    sta a:.loword(actors+5702),y
@loc_C2CC21:
    lda a:.loword(actors+$1600+Actor::animStepActive),y
    clc
    adc a:.loword(actors+$1600+Actor::scriptedActionPending),y
    bcc @loc_C2CC4C
    lda a:.loword(actors+5699),y
    eor #$08
    sta a:.loword(actors+5699),y
    lda a:.loword(actors+$1600+Actor::animStep),y
    eor #$10
    sta a:.loword(actors+$1600+Actor::animStep),y
    lda #$00
    bit z:ram_7E0019
    bpl @loc_C2CC4C
    bit z:ram_7E0018
    bmi @loc_C2CC4C
    sta a:.loword(actors+$1600+Actor::scriptedActionPending),y
    lda #$FF
    sta a:.loword(actors+$1600+Actor::animStep),y
@loc_C2CC4C:
    sta a:.loword(actors+$1600+Actor::animStepActive),y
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
    bcc @loc_C2CC6D
    lda a:.loword(actors+$1600+Actor::animStep),y
    bra @loc_C2CC80
@loc_C2CC6D:
    sta f:WRMPYA
    lda a:.loword(actors+$1600+Actor::animStep),y
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
@loc_C2CC80:
    sta z:ram_7E0000
    lda a:.loword(actors+5699),y
    and #$40
    cmp #$40
    rep #$20
    .a16
    lda a:.loword(actors+5699),y
    and #$003F
    bcc @loc_C2CC96
    eor #$003F
@loc_C2CC96:
    asl a
    asl a
    asl a
    tax
    lda f:SineQuarterTable,x
    cmp #$0100
    bcc @loc_C2CCA6
    lda #$00FF
@loc_C2CCA6:
    sta z:ram_7E0002
    txa
    eor #$01FE
    inc a
    inc a
    tax
    lda f:SineQuarterTable,x
    cmp #$0100
    bcc @loc_C2CCBB
    lda #$00FF
@loc_C2CCBB:
    sta z:ram_7E0004
    sep #$20
    .a8
    lda z:ram_7E0000
    sta f:WRMPYA
    lda z:ram_7E0002
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta z:ram_7E0002
    lda z:ram_7E0004
    sta f:WRMPYB
    nop
    nop
    nop
    nop
    lda f:RDMPYH
    sta z:ram_7E0004
    lda a:.loword(actors+5699),y
    bmi @loc_C2CCFC
    cmp #$40
    bcc @loc_C2CD18
    lda z:ram_7E0004
    eor #$FF
    sta z:ram_7E0004
    lda z:ram_7E0005
    eor #$FF
    sta z:ram_7E0005
    bra @loc_C2CD18
@loc_C2CCFC:
    cmp #$C0
    bcs @loc_C2CD0C
    lda z:ram_7E0004
    eor #$FF
    sta z:ram_7E0004
    lda z:ram_7E0005
    eor #$FF
    sta z:ram_7E0005
@loc_C2CD0C:
    lda z:ram_7E0002
    eor #$FF
    sta z:ram_7E0002
    lda z:ram_7E0003
    eor #$FF
    sta z:ram_7E0003
@loc_C2CD18:
    rep #$20
    .a16
    lda z:ram_7E001E
    and #$00FF
    sec
    sbc #$0004
    clc
    adc z:ram_7E0002
    cmp #$0100
    bcs @loc_C2CD3E
    sta z:ram_7E0002
    lda z:ram_7E001F
    sec
    sbc #$0004
    and #$00FF
    clc
    adc z:ram_7E0004
    cmp #$0100
    bcc @loc_C2CD3F
@loc_C2CD3E:
    rts
@loc_C2CD3F:
    sta z:ram_7E0003
    ldx z:ram_7E0008
    lda z:ram_7E0002
    sta a:oamBuffer+256,x
    lda a:.loword(actors+5702),y
    sta a:oamBuffer+258,x
    inx
    inx
    inx
    inx
    stx z:ram_7E0008
    rts

; Hides OAM sprites 64-83.
IrisEffect_HideSparkles:
    rep #$30
    .a16
    .i16
    ldx #$004C
    lda #$E0FF
@loc_C2CD5D:
    sta a:oamBuffer+256,x
    dex
    dex
    dex
    dex
    bpl @loc_C2CD5D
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
    sty z:ram_7E0014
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
@loc_C2CDBC:
    bit z:nmiRequest
    bne @loc_C2CDBC
    ldy #$39E0
    sty a:A1TL7
    lda #$80
    sta a:VMAIN
    ldy #$7200
    sty a:VMADDL
    lda #$04
@loc_C2CDD3:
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
    bne @loc_C2CDD3
    ldy #$7300
    sty a:VMADDL
    lda #$08
@loc_C2CDF9:
    pha
    ldy #$CB00
    sty a:A1TL6
    ldy #$0020
    sty a:DASL6
    lda #$40
    sta a:MDMAEN
    pla
    dec a
    bne @loc_C2CDF9
    plb
    rts

; Copies IrisEffect_SparkleRecords to 7E:F640.
IrisEffect_InitSparkles:
    rep #$20
    .a16
    .i16
    ldx #$009E
@loc_C2CE16:
    lda f:IrisEffect_SparkleRecords,x
    sta a:.loword(actors+$1600+Actor::animStep),x
    dex
    bpl @loc_C2CE16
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
    lda #.loword(SplitScreen_Tables+64)
    sta a:A1TL7
    ldx #^(SplitScreen_Tables+64)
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
@loc_C2CF0B:
    lda #$3020
    sta a:VMDATAL
    lda #$3021
    sta a:VMDATAL
    dex
    bne @loc_C2CF0B
    ldx #$10
@loc_C2CF1C:
    lda #$3022
    sta a:VMDATAL
    lda #$3023
    sta a:VMDATAL
    dex
    bne @loc_C2CF1C
    ldx #$10
@loc_C2CF2D:
    lda #$3424
    sta a:VMDATAL
    lda #$3425
    sta a:VMDATAL
    dex
    bne @loc_C2CF2D
    ldx #$00
@loc_C2CF3E:
    lda f:SplitScreen_Tables,x
    sta f:actors+$E00+Actor::typeId,x
    inx
    inx
    cpx #$80
    bcc @loc_C2CF3E
    lda #$0001
    sta f:actors+$E00+Actor::typeId
    lda #$EF80
    sta f:actors+$E00+Actor::colorCycle+1
    sta f:actors+$E00+Actor::colorCycle2
    sta f:actors+$E00+Actor::pendingSpellId
    lda #$EF82
    sta f:actors+$E00+Actor::colorCycle2+3
    lda #$0960
    sta f:actors+3872
    lda #$0160
    sta f:actors+3874
    lda #$0000
    sta f:actors+3876
    jsr SplitScreen_SetupDma
    sep #$20
    .a8
    lda #$00
    sta f:actors+$E00+Actor::pendingSpellCaster
    lda f:SplitScreen_Tables
    asl a
    asl a
    sta f:actors+$E00+Actor::colorCycle
    dec a
    sta f:actors+$E00+Actor::colorCycle+3
    lda #$9F
    sta f:actors+$E00+Actor::colorCycle2+2
    lda #$40
    sta f:actors+$E00+Actor::pendingSpellKind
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
@loc_C2CFC6:
    xba
    jsr Field_WaitFrame
    xba
    dec a
    bne @loc_C2CFC6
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
@loc_C2CFDB:
    bit z:nmiRequest
    bne @loc_C2CFDB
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
    bcs @loc_C2D029
    ldy #$40B8
    sty a:VMADDL
    ldy #.loword(data_D27FF0)
    sty a:A1TL7
    lda #^data_D27FF0
    sta a:A1B7
    ldy #$0010
    sty a:DASL7
    lda #$80
    sta a:MDMAEN
    ldy #$4140
    sty a:VMADDL
    ldy #.loword(data_D28100)
    sty a:A1TL7
    ldy #$0010
    sty a:DASL7
    lda #$80
    sta a:MDMAEN
    rts
@loc_C2D029:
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

Field_FlashTileGraphics:
    .incbin "rom/C2D057.bin"

ScriptedObj_Data:
    .incbin "assets/setup/actions_a.bin"
