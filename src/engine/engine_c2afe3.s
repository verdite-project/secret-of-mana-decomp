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

; Ends the Barrel status of an active character: when status + 1 bit 2 (STATUS_BARREL) is set and none
; of $C1, clears it; with effectState = 0 cancels actionKind (unless $20) and animId, sets +$30 = $FF
; and reloads the weapon graphics. In: X = actor.
Actor_ClearBarrelStatus:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @loc_C2AFF3
    bmi @loc_C2AFF3
    lda a:.loword(actors+Actor::status+1),x
    bit #$C1
    beq @loc_C2AFF4
@loc_C2AFF3:
    rts
@loc_C2AFF4:
    bit #$04
    beq @loc_C2AFF3
    eor #$04
    sta a:.loword(actors+Actor::status+1),x
    lda a:.loword(actors+Actor::effectState),x
    bne @loc_C2AFF3
    lda a:.loword(actors+Actor::actionKind),x
    beq @loc_C2B011
    cmp #$20
    beq @loc_C2B011
    stz a:.loword(actors+Actor::actionKind),x
    stz a:.loword(actors+Actor::animId),x
@loc_C2B011:
    lda #$FF
    sta f:actors+Actor::animKey,x
    phx
    jsl Actor_LoadWeaponGraphicsFar
    plx
    rts

; Ends an attack charge (AI action 7): clears attackLevel and the HUD gauge.
Actor_ResetAttackCharge:
    stz a:.loword(actors+133),x
    stz a:.loword(actors+Actor::chargeGauge),x
    stz a:.loword(actors+Actor::chargeGauge+1),x
    stz a:.loword(actors+Actor::attackLevel),x
    .i16
    cpx #$0600
    bcs @loc_C2B052
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    bne @loc_C2B052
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
@loc_C2B052:
    rtl

; Stops the party if all are idle. Out: carry set when any character is busy (effectState
; nonzero); otherwise zeroes their speeds and +$1D. RTL.
Party_StopIfIdle:
    rep #$10
    .i16
    ldx #$0400
@loc_C2B058:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @loc_C2B066
    bmi @loc_C2B066
    lda a:.loword(actors+Actor::effectState),x
    bne @loc_C2B08F
@loc_C2B066:
    rep #$20
    .a16
    txa
    sec
    sbc #$0200
    tax
    bpl @loc_C2B058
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
@loc_C2B08F:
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
    bpl @loc_C2B0BA
    cmp #$F801
    bcc @loc_C2B0AA
    cmp #$FF80
    bcc @loc_C2B0D6
    bra @loc_C2B0B2
@loc_C2B0AA:
    adc #$1000
    cmp #$0080
    bcs @loc_C2B0D6
@loc_C2B0B2:
    lda z:flightX
    clc
    adc #$0080
    bra @loc_C2B0D0
@loc_C2B0BA:
    cmp #$0800
    bcc @loc_C2B0C5
    sbc #$1000
    eor #$FFFF
@loc_C2B0C5:
    cmp #$0080
    bcs @loc_C2B0D6
    lda z:flightX
    sec
    sbc #$0080
@loc_C2B0D0:
    and #$0FFF
    sta a:roamerX
@loc_C2B0D6:
    rtl

; Moves the roaming sprite along its orbit around Flammie (roamerPhase += $37). RTL.
WorldMap_OrbitRoamingSprite:
    rep #$20
    .a16
    lda a:roamerPhase
    adc #$0037
    sta a:roamerPhase
    and #$00FF
    cmp #$0080
    bcc @loc_C2B0ED
    eor #$FF7F
@loc_C2B0ED:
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

; Draws the roaming sprite (World_BuildOam) when flightMode bit 6: random drifts, projection
; (WorldMap_ProjectPoint), OAM pieces by direction. When Flammie stays within $40 of it at
; flightAltitude >= $B8 for $5C frames, resets the stack and jumps to
; WorldMap_EnterFieldAtDestination with destination $0A.
WorldMap_DrawRoamingSprite:
    rep #$10
    .i16
    sep #$20
    .a8
    lda z:autoFlightActive
    bne @loc_C2B118
    lda z:flightMode
    bit #$40
    bne @loc_C2B119
@loc_C2B118:
    rtl
@loc_C2B119:
    lda z:frameCounter
    and #$FF
    bne @loc_C2B133
    lda z:frameCounter+1
    lsr a
    bcs @loc_C2B133
    lda z:roamerContact
    bne @loc_C2B133
    lda z:roamerDriftSeed
    clc
    adc #$4B
    sta z:roamerDriftSeed
    and #$3F
    sta z:roamerDriftTimer
@loc_C2B133:
    lda z:roamerDriftTimer
    beq @loc_C2B16B
    dec z:roamerDriftTimer
    rep #$20
    .a16
    lda a:roamerX
    bit z:roamerDriftTimer
    bvc @loc_C2B148
    clc
    adc #$0006
    bra @loc_C2B14C
@loc_C2B148:
    sec
    sbc #$0006
@loc_C2B14C:
    and #$0FFF
    sta a:roamerX
    lda a:roamerY
    bit z:roamerDriftTimer
    bmi @loc_C2B15F
    clc
    adc #$0006
    bra @loc_C2B163
@loc_C2B15F:
    sec
    sbc #$0006
@loc_C2B163:
    and #$0FFF
    sta a:roamerY
    sep #$20
    .a8
@loc_C2B16B:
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
    bcc @loc_C2B18F
    sep #$20
    .a8
    stz z:flightNoViewSwitch
    stz z:flightFrozen
    lda z:roamerContact
    beq @loc_C2B18E
    dec z:roamerContact
@loc_C2B18E:
    rtl
@loc_C2B18F:
    rep #$20
    .a16
    and #$0007
    asl a
    tax
    lda f:WorldMap_RoamerPieceLists,x
    tax
    lda z:projPointX
    bpl @loc_C2B1A2
    eor #$FFFF
@loc_C2B1A2:
    cmp #$0040
    bcs @loc_C2B1E3
    lda z:projPointY
    bpl @loc_C2B1AE
    eor #$FFFF
@loc_C2B1AE:
    cmp #$0040
    bcs @loc_C2B1E3
    sep #$20
    .a8
    lda z:flightAltitude
    cmp #$B8
    bcc @loc_C2B1E3
    lda z:roamerContact
    inc a
    cmp #$5C
    bcc @loc_C2B1DF
    lda z:flightFrozen
    adc #$00
    sta z:flightFrozen
    bne @loc_C2B1EB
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
@loc_C2B1DF:
    inc z:roamerContact
    bra @loc_C2B1EB
@loc_C2B1E3:
    sep #$20
    .a8
    lda z:roamerContact
    beq @loc_C2B1EB
    dec z:roamerContact
@loc_C2B1EB:
    lda #$80
    tsb z:flightNoViewSwitch
    bit z:flightView
    bpl @loc_C2B1F7
    lda #$10
    tsb z:controllerNewButtons
@loc_C2B1F7:
    sep #$20
    lda f:$C20000,x
    inx
    sta z:pieceListLeft
    sta z:ram_7E0004
    stz z:ram_7E0003
    jsr Oam_AddPieceList
    sep #$20
    lda z:flightFrozen
    beq @loc_C2B246
    bpl @loc_C2B21A
    lsr a
    lsr a
    lsr a
    and #$0F
    eor #$0F
    sta z:brightness
    lda #$7F
@loc_C2B21A:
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
@loc_C2B246:
    rtl

; Adds a piece list to oamBuffer at Y around the screen point ($08, $09); pieces whose
; position overflows are dropped. In: X = list (bank $C2), $02 = count.
Oam_AddPieceList:
    sep #$20
    .a8
    lda f:$C20000,x
    bpl @loc_C2B256
    clc
    adc z:projScreenY
    bcc @loc_C2B27E
    bcs @loc_C2B25B
@loc_C2B256:
    clc
    adc z:projScreenY
    bcs @loc_C2B27E
@loc_C2B25B:
    xba
    lda f:$C20001,x
    bpl @loc_C2B269
    clc
    adc z:projScreenX
    bcc @loc_C2B27E
    bcs @loc_C2B26E
@loc_C2B269:
    clc
    adc z:projScreenX
    bcs @loc_C2B27E
@loc_C2B26E:
    rep #$20
    .a16
    sta a:oamBuffer,y
    lda f:$C20002,x
    sta a:oamBuffer+2,y
    iny
    iny
    iny
    iny
@loc_C2B27E:
    inx
    inx
    inx
    inx
    dec z:pieceListLeft
    bne Oam_AddPieceList
    rts

; Projects the world point ($0C, $0E) to the screen with the current heading.
; Out: carry set = not visible; else A = direction index 0-7, $08/$09 = screen point.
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
    bpl @loc_C2B2A8
    cmp #$F801
    bcs @loc_C2B2B0
    adc #$1000
    bra @loc_C2B2B0
@loc_C2B2A8:
    cmp #$0800
    bcc @loc_C2B2B0
    sbc #$1000
@loc_C2B2B0:
    sta z:projPointX
    lda z:projPointY
    sec
    sbc z:projFlightY
    bpl @loc_C2B2C3
    cmp #$F801
    bcs @loc_C2B2CB
    adc #$1000
    bra @loc_C2B2CB
@loc_C2B2C3:
    cmp #$0800
    bcc @loc_C2B2CB
    sbc #$1000
@loc_C2B2CB:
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
    beq @loc_C2B2E5
    phy
    phx
    ply
    plx
@loc_C2B2E5:
    lda a:.loword(SineQuarterTable),y
    sta z:projSine
    lda a:.loword(SineQuarterTable),x
    sta z:projCosine
    sep #$20
    .a8
    lda z:projSine+1
    beq @loc_C2B307
    lda z:projCosine
    sta a:WRMPYA
    jsr WorldMap_RotateTermsB
    ldx z:projPointX
    stx z:projDxSin
    ldx z:projPointY
    stx z:projDySin
    bra @loc_C2B32E
@loc_C2B307:
    lda z:projCosine+1
    beq @loc_C2B31D
    lda z:projSine
    sta a:WRMPYA
    jsr WorldMap_RotateTermsA
    ldx z:projPointX
    stx z:projDxCos
    ldx z:projPointY
    stx z:projDyCos
    bra @loc_C2B32E
@loc_C2B31D:
    lda z:projCosine
    sta a:WRMPYA
    ldy z:projSine
    jsr WorldMap_RotateTermsB
    tya
    sta a:WRMPYA
    jsr WorldMap_RotateTermsA
@loc_C2B32E:
    rep #$20
    .a16
    lda z:flightHeading+1
    lsr a
    bcc @loc_C2B358
    lsr a
    bcs @loc_C2B34A
    lda z:projDxCos
    clc
    adc z:projDySin
    eor #$FFFF
    inc a
    sta z:projLateral
    lda z:projDxSin
    sec
    sbc z:projDyCos
    bra @loc_C2B379
@loc_C2B34A:
    lda z:projDxCos
    clc
    adc z:projDySin
    sta z:projLateral
    lda z:projDyCos
    sec
    sbc z:projDxSin
    bra @loc_C2B379
@loc_C2B358:
    lsr a
    bcc @loc_C2B36D
    lda z:projDySin
    sec
    sbc z:projDxCos
    sta z:projLateral
    lda z:projDyCos
    clc
    adc z:projDxSin
    eor #$FFFF
    inc a
    bra @loc_C2B379
@loc_C2B36D:
    lda z:projDxCos
    sec
    sbc z:projDySin
    sta z:projLateral
    lda z:projDyCos
    clc
    adc z:projDxSin
@loc_C2B379:
    sta z:projDepth
    bmi @loc_C2B37F
@loc_C2B37D:
    sec
    rts
@loc_C2B37F:
    eor #$FFFF
    inc a
    cmp #$0200
    bcs @loc_C2B37D
    cmp #$0008
    bcc @loc_C2B37D
    lsr a
    sta z:projDistance
    lda z:projLateral
    bpl @loc_C2B398
    eor #$FFFF
    inc a
@loc_C2B398:
    cmp #$0150
    bcs @loc_C2B37D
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
    bcs @loc_C2B37D
    sep #$20
    .a8
    clc
    bit z:projLateral+1
    bpl @loc_C2B3D6
    eor #$FF
@loc_C2B3D6:
    adc #$80
    sta z:projScreenX
    stz z:projAboveFlag
    lda z:flightAltitude
    sec
    sbc z:projPointHeight
    bcs @loc_C2B3E8
    eor #$FF
    inc a
    dec z:projAboveFlag
@loc_C2B3E8:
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
    bcc @loc_C2B40A
@loc_C2B408:
    sec
    rts
@loc_C2B40A:
    sep #$20
    .a8
    bit z:projAboveFlag
    bpl @loc_C2B41A
    eor #$FF
    clc
    adc a:ram_7E0FD8
    bmi @loc_C2B408
    bra @loc_C2B420
@loc_C2B41A:
    clc
    adc a:ram_7E0FD8
    bcs @loc_C2B408
@loc_C2B420:
    sec
    sbc #$20
    bcc @loc_C2B408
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

WorldMap_RotateTermsA:
    ldx z:projPointY
    jsr Math_MultiplySigned
    stx z:projDySin
    ldx z:projPointX
    jsr Math_MultiplySigned
    stx z:projDxSin
    rts

WorldMap_RotateTermsB:
    ldx z:projPointX
    jsr Math_MultiplySigned
    stx z:projDxCos
    ldx z:projPointY
    jsr Math_MultiplySigned
    stx z:projDyCos
    rts

; Signed multiply: X (16-bit, signed) * WRMPYA. Out: X.
Math_MultiplySigned:
    bpl @loc_C2B47F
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
@loc_C2B47F:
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

; Starts the effect of an item used on a character (C1:DC48): effect record D0:4157 + X,
; effectState = $C0, the action state is saved in +$128-$135 and an action started. RTL.
Item_BeginUseEffect:
    sep #$20
    .a8
    lda f:Stats_Items+7,x
    sta a:.loword(actors+Actor::effectColorSet),y
    lda #$C0
    sta a:.loword(actors+Actor::effectState),y
    lda a:.loword(actors+Actor::actionKind),y
    sta a:.loword(actors+296),y
    lda a:.loword(actors+Actor::animCallActive),y
    sta a:.loword(actors+297),y
    lda #$40
    sta a:.loword(actors+Actor::actionKind),y
    lda #$00
    sta a:.loword(actors+276),y
    sta a:.loword(actors+Actor::animCallActive),y
    sta a:.loword(actors+Actor::animDelay),y
    sta a:.loword(actors+Actor::frameChanged),y
    sta a:.loword(actors+Actor::weaponOffset),y
    sta a:.loword(actors+Actor::effectPieceCount),y
    rep #$20
    .a16
    lda a:.loword(actors+Actor::colorCycle2),y
    sta a:.loword(actors+302),y
    lda a:.loword(actors+Actor::colorCycle2+2),y
    sta a:.loword(actors+292),y
    lda a:.loword(actors+Actor::animReturnPos),y
    sta a:.loword(actors+298),y
    lda a:.loword(actors+Actor::xSpeed),y
    sta a:.loword(actors+308),y
    lda a:.loword(actors+Actor::zSpeed),y
    sta a:.loword(actors+290),y
    lda f:Stats_Items+12,x
    sta a:.loword(actors+Actor::effectScriptPtr),y
    lda f:Stats_Items+10,x
    sta a:.loword(actors+Actor::weaponPieceTable),y
    lda #$0000
    sta a:.loword(actors+Actor::colorCycle2),y
    sta a:.loword(actors+Actor::xSpeed),y
    sta a:.loword(actors+Actor::zSpeed),y
    sta a:.loword(actors+282),y
    sta a:.loword(actors+284),y
    sta a:.loword(actors+286),y
    inc a
    sta a:.loword(actors+280),y
    rtl

; Copies a layer 1 trigger tile (properties 7F:B800, metatile 7F:C000) to trigger tile
; number $C0 + n (Map_NumberTriggerTiles). RTL.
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

; Layer 2 version (7F:BC00, 7F:C800).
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

; Tests whether a controller can take character A (actor offset high byte): present,
; not switched off, no blocking status, no controller and no +$8C. Out: carry clear = yes.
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

Controller_RefuseCharacter:
    sec

Controller_ReturnCharacterTest:
    sep #$10
    .i8
    plx
    rtl

; Tests whether a controller may keep character A. Out: carry clear = yes.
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

; Resets the PPU registers (forced blank, BG / window / colour math / mode 7 cleared).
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
@loc_C2B5FD:
    sta a:BGMODE,x
    inx
    cpx #$08
    bne @loc_C2B5FD
    ldx #$00
@loc_C2B607:
    sta a:BG1HOFS,x
    sta a:BG1HOFS,x
    inx
    cpx #$08
    bcc @loc_C2B607
    ldx #$80
    stx a:VMAIN
    stx a:VMADDL
    stx a:VMADDH
    sta a:CGADD
    ldx #$00
@loc_C2B622:
    sta a:W12SEL,x
    sta a:WRMPYA,x
    inx
    cpx #$0C
    bcc @loc_C2B622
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

; Dash button: for each controller driving a character, Party_TryStartDash with that
; controller's new buttons and joypadHeld.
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
    beq @loc_C2B68D
    bmi @loc_C2B68D
    and #$06
    xba
    lda #$00
    tax
    ldy z:joypadHeld
    sty z:ram_7E0001
    lda z:controllerNewButtons
    sta z:ram_7E0000
    jsr Party_TryStartDash
    lda z:ram_7E0000
    sta z:controllerNewButtons
    ldy z:ram_7E0001
    sty z:joypadHeld
@loc_C2B68D:
    lda z:controllerCharMask+1
    beq @loc_C2B6AC
    bmi @loc_C2B6AC
    and #$06
    xba
    lda #$00
    tax
    ldy z:joypadHeld+2
    sty z:ram_7E0001
    lda z:controllerNewButtons+1
    sta z:ram_7E0000
    jsr Party_TryStartDash
    lda z:ram_7E0000
    sta z:controllerNewButtons+1
    ldy z:ram_7E0001
    sty z:joypadHeld+2
@loc_C2B6AC:
    lda z:controllerCharMask+2
    beq @loc_C2B6CB
    bmi @loc_C2B6CB
    and #$06
    xba
    lda #$00
    tax
    ldy z:joypadHeld+4
    sty z:ram_7E0001
    lda z:controllerNewButtons+2
    sta z:ram_7E0000
    jsr Party_TryStartDash
    lda z:ram_7E0000
    sta z:controllerNewButtons+2
    ldy z:ram_7E0001
    sty z:joypadHeld+4
@loc_C2B6CB:
    plb
    rtl

; Starts a dash in the facing direction (speed 3, animId 2) when the character is idle
; and attackRecoveryTimer is 0. In: X = actor, $00 = new buttons, $01-$02 = held.
Party_TryStartDash:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::status),x
    bit #$C160
    sep #$20
    .a8
    bne @loc_C2B753
    lda a:.loword(actors+Actor::effectState),x
    bne @loc_C2B753
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    ora a:.loword(actors+Actor::actionKind),x
    ora a:.loword(actors+Actor::moveTimer),x
    bne @loc_C2B742
    lda #$80
    trb z:ram_7E0000
    beq @loc_C2B741
    lda a:.loword(actors+Actor::chargeGauge),x
    ora a:.loword(actors+Actor::chargeGauge+1),x
    bne @loc_C2B741
    lda a:.loword(actors+99),x
    ora #$01
    sta a:.loword(actors+99),x
    lda #$02
    sta a:.loword(actors+Actor::animId),x
    lda a:.loword(actors+Actor::xSpeed),x
    beq @loc_C2B710
    and #$80
    ora #$03
    sta a:.loword(actors+Actor::xSpeed),x
@loc_C2B710:
    lda a:.loword(actors+Actor::ySpeed),x
    beq @loc_C2B71C
    and #$80
    ora #$03
    sta a:.loword(actors+Actor::ySpeed),x
@loc_C2B71C:
    ora a:.loword(actors+Actor::xSpeed),x
    bne @loc_C2B75D
    .i16
    ldy #$8300
    lda a:.loword(actors+Actor::facing),x
    beq @loc_C2B738
    ldy #$0300
    dec a
    beq @loc_C2B738
    ldy #$0003
    dec a
    beq @loc_C2B738
    ldy #$0083
@loc_C2B738:
    phy
    pla
    sta a:.loword(actors+Actor::xSpeed),x
    pla
    sta a:.loword(actors+Actor::ySpeed),x
@loc_C2B741:
    rts
@loc_C2B742:
    lda a:.loword(actors+99),x
    and #$F0
    sta a:.loword(actors+99),x
    lda #$80
    trb z:ram_7E0000
    lda #$80
    trb z:ram_7E0001
    rts
@loc_C2B753:
    lda #$42
    eor #$FF
    trb z:ram_7E0000
    stz z:ram_7E0001
    stz z:ram_7E0002
@loc_C2B75D:
    rts

; Loads the world-map marker sprite graphics (World_MarkerTiles to VRAM $7800, palette).
World_LoadMarkerGraphics:
    sep #$20
    .a8
    lda z:autoFlightActive
    beq @loc_C2B76A
    lda z:flightMode
    and #$06
    beq @loc_C2B7A3
@loc_C2B76A:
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
@loc_C2B798:
    lda f:World_MarkerPalette,x
    sta a:spritePaletteShadow+226,x
    dex
    dex
    bpl @loc_C2B798
@loc_C2B7A3:
    rtl

WorldMap_RoamerPieceLists:
    .addr .loword(data_C2B7DA)
    .addr .loword(data_C2B7DA+5)
    .addr .loword(data_C2B7DA+22)
    .addr .loword(data_C2B7DA+39)
    .addr .loword(data_C2B7DA+56)
    .addr .loword(data_C2B7DA+97)
    .addr .loword(data_C2B7DA+138)
    .addr .loword(data_C2B7DA+179)

WorldMap_RoamerBlinkLists:
    .addr .loword(data_C2B7DA+220)
    .addr .loword(data_C2B7DA+228)
    .addr .loword(data_C2B7DA+236)
    .addr .loword(data_C2B7DA+244)

World_MarkerPalette:
    .word $001C, $31CA, $2907, $1CC8, $4F5C, $42B6, $3A30, $31AB
    .word $02B7, $5B35, $466F, $2DAC, $18A6, $7761, $267B

data_C2B7DA:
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

; Steps the map palette animations every other frame (paletteAnimCount entries at
; 7E:D200, 16 bytes each). RTL.
PaletteAnim_Update:
    sep #$30
    .a8
    .i8
    lda z:frameCounter
    lsr a
    bcs @loc_C2BAE1
    lda z:paletteAnimCount
    bne @loc_C2BAE2
@loc_C2BAE1:
    rtl
@loc_C2BAE2:
    sta z:paletteAnimLeft
    stz z:paletteAnimOffset
    phb
    lda #$7E
    pha
    plb
@loc_C2BAEB:
    sep #$30
    ldx z:paletteAnimOffset
    dec a:.loword(paletteAnimEntries+2),x
    bpl @loc_C2BB02
    lda a:.loword(paletteAnimEntries+3),x
    sta a:.loword(paletteAnimEntries+2),x
    lda a:.loword(paletteAnimEntries),x
    jsr PaletteAnim_StepEntry
    sep #$30
@loc_C2BB02:
    lda z:paletteAnimOffset
    clc
    adc #$10
    sta z:paletteAnimOffset
    dec z:paletteAnimLeft
    bne @loc_C2BAEB
    plb
    rtl

; Steps one palette animation entry (rotate or blend).
PaletteAnim_StepEntry:
    .a8
    cmp #$04
    bcs @loc_C2BB3D
    cmp #$03
    bne @loc_C2BB1B
    lda #$04
    bra @loc_C2BB3D
@loc_C2BB1B:
    cmp #$02
    bne @loc_C2BB3A
    lda a:.loword(paletteAnimEntries+1),x
    tay
    lda a:.loword(paletteAnimEntries+6),x
    inc a
    cmp a:.loword(paletteAnimEntries+12),x
    bcc @loc_C2BB36
    lda a:.loword(paletteAnimEntries+1),x
    eor #$01
    sta a:.loword(paletteAnimEntries+1),x
    lda #$00
@loc_C2BB36:
    sta a:.loword(paletteAnimEntries+6),x
    tya
@loc_C2BB3A:
    jmp @loc_C2BC30
@loc_C2BB3D:
    cmp #$05
    bne @loc_C2BB6F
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
    bne @loc_C2BB60
    lda a:.loword(bgPaletteCopy),y
    sta a:bgPaletteShadow,y
    rts
@loc_C2BB60:
    clc
    adc a:.loword(paletteAnimEntries+8),x
    phx
    tax
    lda f:$C80000,x
    sta a:bgPaletteShadow,y
    plx
    rts
@loc_C2BB6F:
    .a8
    cmp #$04
    bne @loc_C2BBCB
    lda a:.loword(paletteAnimEntries+1),x
    bne @loc_C2BB8D
    lda a:.loword(paletteAnimEntries+6),x
    tay
    inc a
    cmp #$0F
    bcc @loc_C2BB9E
    lda a:.loword(paletteAnimEntries+1),x
    eor #$01
    sta a:.loword(paletteAnimEntries+1),x
    lda #$0F
    bra @loc_C2BB9E
@loc_C2BB8D:
    lda a:.loword(paletteAnimEntries+6),x
    tay
    dec a
    bpl @loc_C2BB9E
    lda a:.loword(paletteAnimEntries+1),x
    eor #$01
    sta a:.loword(paletteAnimEntries+1),x
    lda #$00
@loc_C2BB9E:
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
@loc_C2BBCB:
    cmp #$07
    bne @loc_C2BC07
    lda a:.loword(paletteAnimEntries+6),x
    inc a
    cmp #$10
    bcc @loc_C2BBD9
    lda #$00
@loc_C2BBD9:
    sta a:.loword(paletteAnimEntries+6),x
    cmp #$0F
    beq @loc_C2BC18
@loc_C2BBE0:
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
@loc_C2BC07:
    lda a:.loword(paletteAnimEntries+6),x
    inc a
    .a8
    cmp #$08
    bcc @loc_C2BC11
    lda #$00
@loc_C2BC11:
    sta a:.loword(paletteAnimEntries+6),x
    cmp #$07
    bne @loc_C2BBE0
@loc_C2BC18:
    lda a:.loword(paletteAnimEntries+4),x
    tay
    phx
    .i8
    ldx #$0F
    rep #$20
    .a16
@loc_C2BC21:
    lda a:.loword(bgPaletteCopy+2),y
    sta a:bgPaletteShadow+2,y
    iny
    iny
    dex
    bne @loc_C2BC21
    sep #$20
    .a8
    plx
    rts
@loc_C2BC30:
    cmp #$01
    lda a:.loword(paletteAnimEntries+12),x
    bne @loc_C2BC38
    rts
@loc_C2BC38:
    pha
    rep #$20
    .a16
    lda a:.loword(paletteAnimEntries+10),x
    sta z:rotateFirstColour
    lda a:.loword(paletteAnimEntries+4),x
    plx
    rep #$10
    .i16
    bcs @loc_C2BC63
    sep #$20
    .a8
    ora z:rotateLastColour
    rep #$20
    .a16
    tay
    lda a:bgPaletteShadow,y
    pha
@loc_C2BC53:
    lda a:bgPaletteShadow-2,y
    sta a:bgPaletteShadow,y
    dey
    dey
    dex
    bne @loc_C2BC53
    pla
    sta a:bgPaletteShadow,y
    rts
@loc_C2BC63:
    sep #$20
    .a8
    ora z:rotateFirstColour
    rep #$20
    .a16
    tay
    lda a:bgPaletteShadow,y
    pha
@loc_C2BC6E:
    lda a:bgPaletteShadow+2,y
    sta a:bgPaletteShadow,y
    iny
    iny
    dex
    bne @loc_C2BC6E
    pla
    sta a:bgPaletteShadow,y
    rts

; Sets up the map's palette animations from the map header.
PaletteAnim_Setup:
    sep #$30
    .a8
    .i8
    stz z:paletteAnimCount
    lda z:mapHeaderArg
    bmi @loc_C2BC87
    rtl
@loc_C2BC87:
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
@loc_C2BC95:
    lda a:bgPaletteShadow,y
    sta a:.loword(bgPaletteCopy),y
    lda a:spritePaletteShadow,y
    sta a:.loword(spritePaletteCopy),y
    iny
    iny
    bne @loc_C2BC95
    sep #$20
    .a8
    lda f:PaletteAnim_Data+3,x
    sta z:paletteAnimEnd
    stz z:paletteAnimEnd+1
    lda f:PaletteAnim_Data+2,x
    tax
    rep #$20
    .a16
    lda #$D300
    sta z:blendBufferNext
    sep #$20
    .a8
    rep #$10
    .i16
@loc_C2BCBF:
    lda f:PaletteAnim_Data+123,x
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
    bcc @loc_C2BCBF
    plb
    rtl

; Sets up one palette animation entry.
PaletteAnim_SetupEntry:
    pha
    bpl @loc_C2BCEB
    inx
    lda f:PaletteAnim_Data+123,x
    sta f:WRMPYA
    .a8
    lda #$1E
    sta f:WRMPYB
@loc_C2BCEB:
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
    beq @loc_C2BD48
    cmp #$03
    beq @loc_C2BD38
    bcs @loc_C2BD37
    jmp PaletteAnim_FindColourRange
@loc_C2BD37:
    rts
@loc_C2BD38:
    phx
    phy
    rep #$20
    .a16
    lda #$BEFD
    sta z:blendTargetPtr
    lda #$0001
    sta z:blendTargetPtr+2
    bra @loc_C2BD56
@loc_C2BD48:
    phx
    phy
    rep #$20
    lda a:.loword(paletteAnimEntries+8),y
    sta z:blendTargetPtr
    lda #$00C8
    sta z:blendTargetPtr+2
@loc_C2BD56:
    ldx a:.loword(paletteAnimEntries+4),y
    inx
    inx
    .i16
    ldy #$0000
@loc_C2BD5E:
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
    bcc @loc_C2BD5E
    ply
    plx
    lda z:blendBufferNext
    sta a:.loword(paletteAnimEntries+8),y
    clc
    adc #$01E0
    sta z:blendBufferNext
    rts

; Builds the colour steps for a blend animation.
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
@loc_C2BDC7:
    lda z:blendColour+1
    bpl @loc_C2BDCE
    jmp @loc_C2BE94
@loc_C2BDCE:
    ldx z:blendTargetRed
    lda z:blendFraction
    bne @loc_C2BDD8
    ldx z:blendStartRed
    bra @loc_C2BE09
@loc_C2BDD8:
    inc a
    beq @loc_C2BE09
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
@loc_C2BE09:
    stx z:blendColour
    ldx z:blendTargetBlue
    lda z:blendFraction
    bne @loc_C2BE15
    ldx z:blendStartBlue
    bra @loc_C2BE47
@loc_C2BE15:
    inc a
    beq @loc_C2BE47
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
@loc_C2BE47:
    stx z:blendColour+1
    ldx z:blendTargetGreen
    lda z:blendFraction
    bne @loc_C2BE53
    ldx z:blendStartGreen
    bra @loc_C2BE84
@loc_C2BE53:
    inc a
    beq @loc_C2BE84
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
@loc_C2BE84:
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
@loc_C2BE94:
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
    bcs @loc_C2BEB0
    jmp @loc_C2BDC7
@loc_C2BEB0:
    rts

; Finds the colour range an animation entry works on.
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
@loc_C2BEBF:
    lda a:bgPaletteShadow+1,x
    bpl @loc_C2BED3
    inx
    inx
    iny
    cpy #$0010
    bcc @loc_C2BEBF
    lda #$01
    xba
    lda #$03
    bra @loc_C2BEE5
@loc_C2BED3:
    tya
    xba
    inx
    inx
    iny
@loc_C2BED8:
    lda a:bgPaletteShadow+1,x
    bmi @loc_C2BEE5
    inx
    inx
    iny
    cpy #$0010
    bcc @loc_C2BED8
@loc_C2BEE5:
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

; Starts the weapon trail of an attack (animation command $FB) when the attack record has
; a trail kind (weaponTrails + $30) and none runs. In: X = actor. RTL.
WeaponTrail_Start:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::weaponTrailActive),x
    beq @loc_C2BF25
@loc_C2BF24:
    rtl
@loc_C2BF25:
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
    beq @loc_C2BF24
    stz a:.loword(actors+46),x
    inc a:.loword(actors+Actor::weaponTrailActive),x
    jsr WeaponTrail_InitRecord
    jsr WeaponTrail_CopyRecord
    sep #$20
    lda a:.loword(actors+Actor::attackLevel),x
    cmp #$06
    bcc @loc_C2BF59
    lda a:.loword(weaponTrails),y
    pha
    ora #$50
    sta a:.loword(weaponTrails+16),y
    pla
    ora #$A0
    sta a:.loword(weaponTrails+32),y
    bra @loc_C2BF65
@loc_C2BF59:
    cmp #$03
    bcc @loc_C2BF7C
    lda a:.loword(weaponTrails),y
    ora #$50
    sta a:.loword(weaponTrails+16),y
@loc_C2BF65:
    lda a:.loword(weaponTrails),y
    and #$07
    cmp #$02
    bne @loc_C2BF7C
    lda a:.loword(weaponTrails+10),y
    clc
    adc #$02
    sta a:.loword(weaponTrails+26),y
    adc #$02
    sta a:.loword(weaponTrails+42),y
@loc_C2BF7C:
    inc a:.loword(actors+141),x
    jsr WeaponTrail_LoadTiles
    rtl

; Loads the trail tiles (Gfx_WeaponTiles).
WeaponTrail_LoadTiles:
    phx
    stx z:ram_7E000A
    lda a:.loword(weaponTrails),y
    phy
    ldy a:.loword(actors+Actor::effectStreamPtr),x
    .a8
    cmp #$01
    bne @loc_C2BFA0
    lda a:.loword(actors+Actor::facing),x
    .i16
    ldx #.loword(WeaponTrail_TileRows)
    cmp #$02
    bcs @loc_C2BFC4
    ldx #.loword(WeaponTrail_TileRows+8)
    bra @loc_C2BFC4
@loc_C2BFA0:
    cmp #$02
    bne @loc_C2BFB3
    lda a:.loword(actors+Actor::facing),x
    ldx #.loword(WeaponTrail_TileRows+16)
    cmp #$02
    bcs @loc_C2BFC4
    ldx #.loword(WeaponTrail_TileRows+24)
    bra @loc_C2BFC4
@loc_C2BFB3:
    ldx #.loword(WeaponTrail_TileRows+32)
    cmp #$03
    beq @loc_C2BFC4
    ldx #.loword(WeaponTrail_TileRows+40)
    cmp #$04
    beq @loc_C2BFC4
    ldx #.loword(WeaponTrail_TileRows+48)
@loc_C2BFC4:
    rep #$20
    .a16
    tya
    clc
    adc #$0040
    tay
    lda z:ram_7E000A
    asl a
    asl a
    asl a
    clc
    adc #$2000
    sta z:ram_7E000A
    lda #$0008
@loc_C2BFDA:
    pha
    lda f:$D40000,x
    and #$00FF
    cmp #$00FF
    bne @loc_C2BFEC
    lda #$CB00
    bra @loc_C2BFF3
@loc_C2BFEC:
    asl a
    asl a
    asl a
    asl a
    asl a
    adc z:ram_7E000A
@loc_C2BFF3:
    sta a:$0000,y
    iny
    iny
    inx
    pla
    dec a
    bne @loc_C2BFDA
    ply
    plx
    rts
