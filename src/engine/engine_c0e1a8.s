; engine/engine_c0e1a8.s
; C0:E1A8-C0:F1AE  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Object_ClearAll, Party_SetPaletteOffsets, Entity_SavePosition, Oam_AddPiecesFar
.export Oam_RedrawObjectsForMenuFar, Oam_RedrawObjectsForMenu, Oam_ClearFar, Oam_Clear
.export Object_DrawAll, Oam_AddPieces, Object_SortDrawLists, Actor_LoadWeaponGraphicsFar
.export Party_LoadWeaponGraphics, Actor_LoadWeaponGraphics, Actor_LoadAttackRecordFar
.export Sprite_ParseFrameFar, Party_UpdateFrame, Actor_StepPaletteCycle, Actor_StepPaletteCycle2

; Clears object slots 3-11 (7E:E600-F7FF) and entityTable, then gives each slot its VRAM
; and tile-stream values (+$6E, +$8A). Reads entityListPointer first: the map header keeps
; it in slot 4's space until here. Jumps to Party_SetPaletteOffsets.
Object_ClearAll:
    rep #$30
    .a16
    .i16
    lda a:.loword(entityListPointer)
    sta z:ram_7E000D
    lda #$0000
    ldx #$11FE
@loc_C0E1B5:
    sta a:.loword(actors+$600+Actor::slotState),x
    sta a:.loword(actors+$600+Actor::slotState),x ; original: the same store twice
    dex
    dex
    bpl @loc_C0E1B5
    ldx #$00FE
@loc_C0E1C2:
    sta a:.loword(entityTable),x
    sta a:.loword(entityTable+256),x
    sta a:.loword(entityTable+512),x
    dex
    dex
    bpl @loc_C0E1C2
    ldx #$003E
@loc_C0E1D2:
    sta a:.loword(ram_7ECB00),x
    dex
    dex
    bpl @loc_C0E1D2
    sep #$20
    .a8
    bit z:mapEntityMode
    rep #$20
    .a16
    bpl @loc_C0E238
    lda #$0E60
    sta a:.loword(actors+1646)
    lda #$0EC0
    sta a:.loword(actors+2158)
    lda #$0F20
    sta a:.loword(actors+2670)
    lda #$0D60
    sta a:.loword(actors+$600+Actor::effectStreamPtr)
    lda #$0DB0
    sta a:.loword(actors+$800+Actor::effectStreamPtr)
    lda #$0E00
    sta a:.loword(actors+$A00+Actor::effectStreamPtr)
    lda #$0A40
    eor z:spritePaletteShift
    sta a:.loword(actors+1674)
    lda #$08C8
    eor z:spritePaletteShift
    sta a:.loword(actors+1670)
    lda #$0C68
    eor z:spritePaletteShift
    sta a:.loword(actors+2186)
    lda #$08EC
    eor z:spritePaletteShift
    sta a:.loword(actors+2182)
    lda #$0EA0
    eor z:spritePaletteShift
    sta a:.loword(actors+2698)
    lda #$0920
    eor z:spritePaletteShift
    sta a:.loword(actors+2694)
    jmp Party_SetPaletteOffsets
@loc_C0E238:
    lda #$0E60
    sta a:.loword(actors+1646)
    lda #$0E80
    sta a:.loword(actors+2158)
    lda #$0EA0
    sta a:.loword(actors+2670)
    lda #$0EC0
    sta a:.loword(actors+3182)
    lda #$0EE0
    sta a:.loword(actors+3694)
    lda #$0F00
    sta a:.loword(actors+4206)
    lda #$0F20
    sta a:.loword(actors+4718)
    lda #$0F40
    sta a:.loword(actors+5230)
    lda #$0F60
    sta a:.loword(actors+5742)
    lda #$0840
    eor z:spritePaletteShift
    sta a:.loword(actors+1674)
    clc
    adc #$0008
    sta a:.loword(actors+2186)
    adc #$0018
    sta a:.loword(actors+2698)
    adc #$0008
    sta a:.loword(actors+3210)
    adc #$0018
    sta a:.loword(actors+3722)
    adc #$0008
    sta a:.loword(actors+4234)
    adc #$0018
    sta a:.loword(actors+4746)
    adc #$0008
    sta a:.loword(actors+5258)
    adc #$0018
    sta a:.loword(actors+5770)
    rts

; Sets paletteOffset / colorSetOffset of the three characters.
Party_SetPaletteOffsets:
    rep #$30
    .a16
    .i16
    lda #$00A2
    ldy z:spritePaletteShift
    beq @loc_C0E2B4
    eor #$0080
@loc_C0E2B4:
    sta a:.loword(actors+$600+Actor::paletteOffset)
    clc
    adc #$0020
    sta a:.loword(actors+$800+Actor::paletteOffset)
    clc
    adc #$0020
    sta a:.loword(actors+$A00+Actor::paletteOffset)
    lda #$0082
    ldy z:spritePaletteShift
    beq @loc_C0E2CF
    eor #$0080
@loc_C0E2CF:
    sta a:.loword(actors+$600+Actor::colorSetOffset)
    clc
    adc #$000A
    sta a:.loword(actors+$800+Actor::colorSetOffset)
    clc
    adc #$000A
    sta a:.loword(actors+$A00+Actor::colorSetOffset)
    rts

; Saves an object's tile position (x / 16, y / 16 and the layer bit) back into its
; entityTable record (+$0A) so it reappears there. In: X = actor.
Entity_SavePosition:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$007F
    sta z:ram_7E0000
    lda a:.loword(actors+Actor::yPos),x
    lsr a
    lsr a
    lsr a
    lsr a
    xba
    and #$7F00
    ora z:ram_7E0000
    phy
    ldy a:.loword(actors+Actor::entityOffset),x
    sta a:.loword(entityTable+10),y
    sep #$20
    .a8
    lda a:.loword(actors+Actor::layerFlags),x
    and #$80
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:ram_7E0000
    lda a:.loword(entityTable+12),y
    and #$F7
    ora z:ram_7E0000
    sta a:.loword(entityTable+12),y
    lda a:.loword(entityTable),y
    and #$7F
    sta a:.loword(entityTable),y
    ply
    rts

; Far entry of Oam_AddPieces (used by WeaponTrail_Draw and bank $C1 effects).
Oam_AddPiecesFar:
    jsr Oam_AddPieces
    rtl

Oam_RedrawObjectsForMenuFar:
    jsr Oam_RedrawObjectsForMenu
    rtl

; Draws all objects into OAM from sprite 64 on (oamIndex = $100), for the ring menu.
Oam_RedrawObjectsForMenu:
    sep #$20
    .a8
    lda z:mapEntityMode
    pha
    lda #$40
    sta z:mapEntityMode
    jsr Oam_Clear
    sep #$20
    lda #$01
    sta z:oamIndex+1
    stz z:oamIndex
    lda #$10
    sta z:oamHighIndex
    lda #$01
    sta z:oamHighBit
    jsr Object_DrawAll
    sep #$20
    pla
    sta z:mapEntityMode
    rts

Oam_ClearFar:
    jsr Oam_Clear
    rtl

; Hides every OAM entry and clears the high table, then sorts the draw lists.
Oam_Clear:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$E0FF
@loc_C0E35D:
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    cpx #$0200
    bcc @loc_C0E35D
    sep #$30
    .a8
    .i8
    ldx #$3F
    lda #$00
@loc_C0E36F:
    sta a:oamHighBuffer,x
    dex
    bpl @loc_C0E36F
    stz z:oamIndex
    stz z:oamIndex+1
    stz z:oamHighIndex
    lda #$01                            ; original: lda #$01 is unused; stz clears oamHighBit (an sta was probably meant)
    stz z:oamHighBit
    jmp Object_SortDrawLists

; Counts hideTimer down by 2. In: X = actor.
Object_TickHideTimer:
    dec a
    dec a
    sta a:.loword(actors+Actor::hideTimer),x
    bmi @loc_C0E38C
    .a8
    cmp #$01
    rts
@loc_C0E38C:
    clc
    rts

; Draws all actors: HUD icons, drawListUpper then drawList (Object_Draw), and the set-up
; interpreter's draw hook (C2:000C) while objectSetupMode bit 7.
Object_DrawAll:
    jsl Hud_DrawIconSpritesFar
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$10
    .i16
    ldy a:drawListUpper+DrawList::entryBytes
    beq @loc_C0E3AE
    dey
    dey
@loc_C0E3A2:
    ldx a:drawListUpper+DrawList::actors,y
    phy
    jsr Object_Draw
    ply
    dey
    dey
    bpl @loc_C0E3A2
@loc_C0E3AE:
    ldy a:drawList+DrawList::entryBytes
    beq @loc_C0E3C1
    dey
    dey
@loc_C0E3B5:
    ldx a:drawList+DrawList::actors,y
    phy
    jsr Object_Draw
    ply
    dey
    dey
    bpl @loc_C0E3B5
@loc_C0E3C1:
    sep #$20
    bit z:objectSetupMode
    bpl @loc_C0E3CD
    rep #$20
    .a16
    jsl Setup_DrawAllFar
@loc_C0E3CD:
    plb
    rts

; Draws one actor (set-up objects through C2:0006). In: X = actor.
Object_Draw:
    sep #$20
    .a8
    stx z:ram_7E0014
    .i16
    cpx #$0600
    bcc @loc_C0E3FE
    bit z:objectSetupMode
    bpl @loc_C0E3FE
    lda a:.loword(actors+Actor::slotState),x
    beq @loc_C0E403
    cpx #$0C00
    bcs @loc_C0E3F0
    lda a:.loword(actors+Actor::effectState),x
    beq @loc_C0E3F0
    phx
    jsr Object_DrawSprite
    plx
@loc_C0E3F0:
    rep #$20
    .a16
    txa
    sec
    sbc #$0600
    lsr a
    xba
    jsl Setup_DrawObjectFar
    rts
@loc_C0E3FE:
    lda a:.loword(actors+Actor::slotState),x
    bne @loc_C0E404
@loc_C0E403:
    rts
@loc_C0E404:
    bmi @loc_C0E403
    phx
    jsr Object_UpdateScreenPos
    plx
    brl Object_DrawShadow

; Screen position from the camera of the actor's layer, hide timer, shake (displayFlags,
; shakeTimer) and the weapon trail (WeaponTrail_DrawAll while weaponTrailActive).
Object_UpdateScreenPos:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::layerFlags),x
    bpl @loc_C0E443
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),x
    sec
    sbc z:cameraX2
    sta a:.loword(actors+Actor::screenX),x
    bcs @loc_C0E42C
    adc z:layer1PixelWidth
    cmp #$0180
    bcs @loc_C0E42C
    sta a:.loword(actors+Actor::screenX),x
@loc_C0E42C:
    lda a:.loword(actors+Actor::yPos),x
    sec
    sbc z:cameraY2
    sta a:.loword(actors+Actor::screenY),x
    bcs @loc_C0E46F
    adc z:layer1PixelHeight
    cmp #$0140
    bcs @loc_C0E46F
    sta a:.loword(actors+Actor::screenY),x
    bra @loc_C0E46F
@loc_C0E443:
    rep #$20
    lda a:.loword(actors+Actor::xPos),x
    sec
    sbc z:cameraX1
    sta a:.loword(actors+Actor::screenX),x
    bcs @loc_C0E45A
    adc z:layer1PixelWidth
    cmp #$0180
    bcs @loc_C0E45A
    sta a:.loword(actors+Actor::screenX),x
@loc_C0E45A:
    lda a:.loword(actors+Actor::yPos),x
    sec
    sbc z:cameraY1
    sta a:.loword(actors+Actor::screenY),x
    bcs @loc_C0E46F
    adc z:layer1PixelHeight
    cmp #$0140
    bcs @loc_C0E46F
    sta a:.loword(actors+Actor::screenY),x
@loc_C0E46F:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::hideTimer),x
    beq @loc_C0E47C
    jsr Object_TickHideTimer
    bcc @loc_C0E47C
@loc_C0E47B:
    rts
@loc_C0E47C:
    lda a:.loword(actors+Actor::displayFlags),x
    beq @loc_C0E4B2
    asl a
    bcs @loc_C0E47B
    and #$06
    beq @loc_C0E4B2
    dec a:.loword(actors+Actor::shakeTimer),x
    bne @loc_C0E497
    lda a:.loword(actors+Actor::displayFlags),x
    and #$F0
    sta a:.loword(actors+Actor::displayFlags),x
    bra @loc_C0E4B2
@loc_C0E497:
    lda z:frameCounter
    lsr a
    bcs @loc_C0E4B2
    lda a:.loword(actors+Actor::displayFlags),x
    pha
    and #$01
    eor a:.loword(actors+Actor::screenX),x
    sta a:.loword(actors+Actor::screenX),x
    pla
    and #$02
    lsr a
    eor a:.loword(actors+Actor::screenY),x
    sta a:.loword(actors+Actor::screenY),x
@loc_C0E4B2:
    sep #$20
    lda a:.loword(actors+Actor::weaponTrailActive),x
    beq Object_DrawSprite
    bit z:mapEntityMode
    bvs Object_DrawSprite
    jsl WeaponTrail_DrawAll

; Draws the actor's frame: placement mode from frameFlags, flip, shadow, pieces.
Object_DrawSprite:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$0F
    sta z:ram_7E0002
    beq @loc_C0E4E8
    bit z:mapEntityMode
    bmi @loc_C0E4EB
    bvs @loc_C0E4E8
    .i16
    cpx #$0600
    bcs @loc_C0E4E8
    lda a:.loword(actors+47),x
    bne @loc_C0E553
    lda a:.loword(actors+Actor::effectState),x
    bne @loc_C0E4F0
    lda a:.loword(actors+Actor::status+1),x
    bit #$C5
    bne @loc_C0E553
@loc_C0E4E8:
    brl Object_DrawSpriteDone
@loc_C0E4EB:
    lda a:.loword(actors+Actor::effectState),x
    beq @loc_C0E553
@loc_C0E4F0:
    cmp #$E0
    bne @loc_C0E4F7
    jmp Spell_DrawMissileSprites
@loc_C0E4F7:
    cmp #$20
    beq @loc_C0E553
    cmp #$40
    beq @loc_C0E527
    cmp #$80
    beq @loc_C0E527
    lda a:.loword(actors+Actor::displayFlags),x
    bit #$20
    beq @loc_C0E511
    lda z:frameCounter
    lsr a
    bcc @loc_C0E511
    bcs @loc_C0E4E8
@loc_C0E511:
    lda a:.loword(actors+272),x
    cmp #$05
    bcc @loc_C0E520
    bit a:.loword(actors+276),x
    bvc @loc_C0E520
    brl Object_DrawMorphPieces
@loc_C0E520:
    lda a:.loword(actors+Actor::frameFlags),x
    bit #$20
    bne @loc_C0E57C
@loc_C0E527:
    rep #$20
    .a16
    lda a:.loword(actors+280),x
    clc
    adc a:.loword(actors+Actor::screenX),x
    sta z:ram_7E0004
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc a:.loword(actors+282),x
    adc a:.loword(actors+Actor::screenY),x
    sta z:ram_7E0006
    txa
    ora #$E0D0
    tax
    jsr Oam_AddPieces
    brl Object_DrawSpriteDone
@loc_C0E553:
    lda a:.loword(actors+Actor::weaponPieceHeader),x
    bpl @loc_C0E565
    rep #$20
    txa
    ora #$E0D0
    tay
    jsr Object_DrawPiecesAt
    brl Object_DrawFramePieces
@loc_C0E565:
    jsr Object_DrawFramePieces
    rep #$20
    ldx z:ram_7E0014
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$000F
    sta z:ram_7E0002
    txa
    ora #$E0D0
    tay
    brl Object_DrawPiecesAt
@loc_C0E57C:
    .a8
    bit #$10
    beq @loc_C0E5AF
    rep #$20
    .a16
    ldy a:.loword(actors+Actor::pendingSpellCaster),x
    lda a:.loword(actors+280),x
    clc
    adc a:.loword(actors+Actor::screenX),y
    sta z:ram_7E0004
    lda a:.loword(actors+Actor::typeRecord+4),y
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),y
    eor #$FFFF
    sec
    adc a:.loword(actors+282),x
    adc a:.loword(actors+Actor::screenY),y
    sta z:ram_7E0006
    txa
    ora #$E0D0
    tax
    jsr Oam_AddPieces
    brl Object_DrawSpriteDone
@loc_C0E5AF:
    rep #$20
    lda a:.loword(actors+280),x
    clc
    adc #$0080
    sta z:ram_7E0004
    lda a:.loword(actors+282),x
    clc
    adc #$0070
    sta z:ram_7E0006
    txa
    ora #$E0D0
    tax
    jsr Oam_AddPieces
    brl Object_DrawSpriteDone

; Draws the pieces of the current frame.
Object_DrawFramePieces:
    sep #$20
    .a8
    ldx z:ram_7E0014
    lda a:.loword(actors+Actor::displayFlags),x
    beq @loc_C0E5E0
    asl a
    bpl @loc_C0E5E0
    lda z:frameCounter
    lsr a
    bcc @loc_C0E5E0
@loc_C0E5DF:
    rts
@loc_C0E5E0:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::framePieceCount),x
    and #$000F
    sta z:ram_7E0002
    beq @loc_C0E5DF
    lda z:ram_7E0014
    ora #$0090
    ora #$E000
    tay

; Draws pieces at a screen position; flashes when +$0D is set.
Object_DrawPiecesAt:
    ldx z:ram_7E0014
    lda a:.loword(actors+Actor::screenX),x
    sta z:ram_7E0004
    lda a:.loword(actors+Actor::typeRecord+4),x
    .a16
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY),x
    sta z:ram_7E0006
    sep #$20
    .a8
    lda a:.loword(actors+13),x
    beq @loc_C0E63F
    sec
    sbc #$10
    sta a:.loword(actors+13),x
    bcs @loc_C0E625
    lda #$00
    sta a:.loword(actors+13),x
    bra @loc_C0E63F
@loc_C0E625:
    lsr a
    bcc @loc_C0E633
    pha
    lda z:frameCounter
    and #$01
    asl a
    eor z:ram_7E0004
    sta z:ram_7E0004
    pla
@loc_C0E633:
    lsr a
    bcc @loc_C0E63F
    lda z:frameCounter
    and #$01
    asl a
    eor z:ram_7E0006
    sta z:ram_7E0006
@loc_C0E63F:
    tyx

; Adds sprite pieces to OAM. In: X = pieces (4 bytes: y, x, tile, attributes), $02 =
; count, $04/$06 = screen origin. Pieces off screen are skipped.
Oam_AddPieces:
    sep #$20
    .a8
    ldy z:oamIndex
    .i16
    cpy #$0200
    bcs @loc_C0E662
    lda #$00
    xba
    lda a:$0001,x
    rep #$20
    .a16
    bpl @loc_C0E656
    ora #$FF00
@loc_C0E656:
    clc
    adc z:ram_7E0006
    bmi @loc_C0E663
    cmp #$00E0
    bcc @loc_C0E668
    bcs @loc_C0E6C1
@loc_C0E662:
    rts
@loc_C0E663:
    cmp #$FFF0
    bcc @loc_C0E6C1
@loc_C0E668:
    sep #$20
    .a8
    sta a:oamBuffer+1,y
    lda #$00
    xba
    lda a:$0000,x
    rep #$20
    .a16
    bpl @loc_C0E67A
    ora #$FF00
@loc_C0E67A:
    clc
    adc z:ram_7E0004
    bmi @loc_C0E686
    cmp #$0100
    bcc @loc_C0E68B
    bcs @loc_C0E6C1
@loc_C0E686:
    cmp #$FFF0
    bcc @loc_C0E6C1
@loc_C0E68B:
    sep #$20
    .a8
    sta a:oamBuffer,y
    xba
    beq @loc_C0E6A3
    lda #$00
    xba
    lda z:oamHighIndex
    tay
    lda a:oamHighBuffer,y
    eor z:oamHighBit
    sta a:oamHighBuffer,y
    ldy z:oamIndex
@loc_C0E6A3:
    rep #$20
    .a16
    lda a:$0002,x
    sta a:oamBuffer+2,y
    tya
    clc
    adc #$0004
    tay
    sty z:oamIndex
    sep #$20
    .a8
    lda z:oamHighBit
    asl a
    asl a
    bcc @loc_C0E6BF
    inc z:oamHighIndex
    lda #$01
@loc_C0E6BF:
    sta z:oamHighBit
@loc_C0E6C1:
    sep #$20
    dec z:ram_7E0002
    beq @loc_C0E6CE
    inx
    inx
    inx
    inx
    brl Oam_AddPieces
@loc_C0E6CE:
    rts

; Draws the pieces of a piece morph (Sprite_StepPieceMorph), mirrored copy included.
Object_DrawMorphPieces:
    .a8
    cmp #$05
    bne @loc_C0E704
    ldx z:ram_7E0014
    lda a:.loword(actors+278),x
    and #$0F
    sta z:ram_7E0002
    rep #$20
    .a16
    lda a:.loword(actors+Actor::screenX),x
    sta z:ram_7E0004
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc #$0060
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    adc a:.loword(actors+Actor::screenY),x
    sta z:ram_7E0006
    lda z:ram_7E0014
    ora #$E0D0
    tax
    jsr Oam_AddPieces
    brl Object_DrawSpriteDone
@loc_C0E704:
    lda a:.loword(actors+278),x
    pha
    .a8
    and #$0F
    cmp #$06
    bcc @loc_C0E710
    lda #$05
@loc_C0E710:
    sta z:ram_7E0002
    pla
    rep #$20
    .a16
    bcc @loc_C0E724
    and #$000F
    sbc #$0005
    asl a
    asl a
    adc #$00D0
    bra @loc_C0E727
@loc_C0E724:
    lda #$00D0
@loc_C0E727:
    ora z:ram_7E0014
    ora #$E000
    tay
    lda a:.loword(actors+Actor::frameFlags),x
    and #$0030
    cmp #$0030
    bne @loc_C0E73E
    rep #$20
    lda a:.loword(actors+Actor::pendingSpellCaster),x
    tax
@loc_C0E73E:
    lda a:.loword(actors+Actor::screenX),x
    sta z:ram_7E0004
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    adc a:.loword(actors+Actor::screenY),x
    sta z:ram_7E0006
    ldx z:ram_7E0014
    jsl Sprite_AddMirroredPieces
    jsr Oam_AddPieces
    brl Object_DrawSpriteDone

; Draws the shadow sprite (size from shadowSize).
Object_DrawShadow:
    sep #$20
    .a8
    .i16
    ldy #$FFF8
    sty z:ram_7E0004
    lda a:.loword(actors+Actor::hideTimer),x
    beq @loc_C0E76D
@loc_C0E76C:
    rts
@loc_C0E76D:
    sep #$20
    lda a:.loword(eventFlags+1)
    bit #$06
    beq @loc_C0E785
    bit #$04
    beq @loc_C0E780
    cpx z:eventTriggerActor
    beq @loc_C0E76C
    bne @loc_C0E785
@loc_C0E780:
    cpx #$0600
    bcc @loc_C0E76C
@loc_C0E785:
    lda a:.loword(actors+Actor::displayFlags),x
    bmi @loc_C0E76C
    lda a:.loword(actors+Actor::typeRecord+4),x
    bpl @loc_C0E76C
    stz z:ram_7E000E
    lda a:.loword(actors+142),x
    beq @loc_C0E79C
    asl a
    asl a
    asl a
    asl a
    bra @loc_C0E79F
@loc_C0E79C:
    lda a:.loword(actors+Actor::oamAttr),x
@loc_C0E79F:
    and #$30
    sta z:ram_7E000F
    lda a:.loword(actors+Actor::shadowSize),x
    and #$03
    beq @loc_C0E7B2
    dec a
    beq @loc_C0E7BD
    dec a
    beq @loc_C0E7D3
    bra @loc_C0E7E9
@loc_C0E7B2:
    rep #$20
    .a16
    lda #$0200
    ldy #$FFF8
    brl Oam_AddShadowPiece
@loc_C0E7BD:
    rep #$20
    lda #$0202
    ldy #$FFF0
    jsr Oam_AddShadowPiece
    rep #$20
    lda #$4202
    ldy #$0000
    brl Oam_AddShadowPiece
@loc_C0E7D3:
    rep #$20
    lda #$0204
    ldy #$FFF0
    jsr Oam_AddShadowPiece
    rep #$20
    lda #$4204
    ldy #$0000
    brl Oam_AddShadowPiece
@loc_C0E7E9:
    rep #$20
    lda #$0206
    ldy #$FFE8
    jsr Oam_AddShadowPiece
    rep #$20
    lda #$0208
    ldy #$FFF8
    jsr Oam_AddShadowPiece
    rep #$20
    lda #$4206
    ldy #$0008

; Adds one shadow piece to OAM.
Oam_AddShadowPiece:
    ora z:spritePaletteShift
    sty z:ram_7E0002
    ora z:ram_7E000E
    sta z:ram_7E0000
    lda z:ram_7E0004
    clc
    adc a:.loword(actors+Actor::screenY),x
    bmi @loc_C0E81D
    .a16
    cmp #$00E0
    bcc @loc_C0E829
@loc_C0E81C:
    rts
@loc_C0E81D:
    cmp #$FFF0
    bcs @loc_C0E829
    adc z:layer1PixelHeight
    cmp #$00E0
    bcs @loc_C0E81C
@loc_C0E829:
    sep #$20
    .a8
    sta z:ram_7E0008
    rep #$20
    .a16
    lda z:ram_7E0002
    clc
    adc a:.loword(actors+Actor::screenX),x
    bmi @loc_C0E83D
    cmp #$0100
    bcc @loc_C0E849
@loc_C0E83C:
    rts
@loc_C0E83D:
    cmp #$FFE0
    bcs @loc_C0E849
    adc z:layer1PixelWidth
    cmp #$0100
    bcs @loc_C0E83C
@loc_C0E849:
    sep #$20
    .a8
    ldy z:oamIndex
    .i16
    cpy #$0200
    bcs @loc_C0E83C
    sta a:oamBuffer,y
    lda z:ram_7E0008
    sta a:oamBuffer+1,y
    xba
    beq @loc_C0E86D
    lda #$00
    xba
    lda z:oamHighIndex
    tay
    lda a:oamHighBuffer,y
    eor z:oamHighBit
    sta a:oamHighBuffer,y
    ldy z:oamIndex
@loc_C0E86D:
    rep #$20
    .a16
    lda z:ram_7E0000
    sta a:oamBuffer+2,y
    tya
    clc
    adc #$0004
    sta z:oamIndex
    sep #$20
    .a8
    lda z:oamHighBit
    asl a
    asl a
    bcc @loc_C0E887
    inc z:oamHighIndex
    lda #$01
@loc_C0E887:
    sta z:oamHighBit
    rts

; Taken from Object_DrawSprite only when effectState = EFFECT_MISSILES: draws the three missile
; records (actor +$110/+$120/+$130, Spell_GetMissileSprite) and the three-part sprite
; (Spell_GetTripleSprite) through Oam_AddPieces. Not the weapon trail (that is WeaponTrail_Draw).
Spell_DrawMissileSprites:
    rep #$20
    .a16
    lda #$0000
    ora z:ram_7E0014
    tay
    jsl Spell_GetMissileSprite
    bcc @loc_C0E89B
    jsr Oam_AddPieces
@loc_C0E89B:
    rep #$20
    lda #$0010
    ora z:ram_7E0014
    tay
    jsl Spell_GetMissileSprite
    bcc @loc_C0E8AC
    jsr Oam_AddPieces
@loc_C0E8AC:
    rep #$20
    lda #$0020
    ora z:ram_7E0014
    tay
    jsl Spell_GetMissileSprite
    bcc @loc_C0E8BD
    jsr Oam_AddPieces
@loc_C0E8BD:
    jsl Spell_GetTripleSprite
    bcc Object_DrawSpriteDone
    jsr Oam_AddPieces

; Common exit of the drawing routines.
Object_DrawSpriteDone:
    sep #$20
    .a8
    ldx z:ram_7E0014
    .i16
    cpx #$0600
    bcc @loc_C0E8D3
    bit z:objectSetupMode
    bmi @loc_C0E8D6
@loc_C0E8D3:
    brl Object_DrawFramePieces
@loc_C0E8D6:
    rts

; Sorts the active actors by screenY into drawList / drawListUpper (layerFlags bit 0).
; D points at the list while inserting.
Object_SortDrawLists:
    rep #$10
    .i16
    sep #$20
    .a8
    phb
    phd
    lda #$7E
    pha
    plb
    ldy #$0000
    sty a:drawList+DrawList::entryBytes
    sty a:drawListUpper+DrawList::entryBytes
    ldy #$1600
    bit z:mapEntityMode
    bpl @loc_C0E8F8
    bit z:objectSetupMode
    bmi @loc_C0E8F8
    ldy #$0A00
@loc_C0E8F8:
    sep #$20
    lda a:.loword(actors+Actor::slotState),y
    bne @loc_C0E903
    rep #$20
    .a16
    beq @loc_C0E92B
@loc_C0E903:
    lda a:.loword(actors+Actor::layerFlags),y
    lsr a
    rep #$20
    lda #.loword(drawList)
    bcc @loc_C0E911
    lda #.loword(drawListUpper)
@loc_C0E911:
    tcd
    lda a:.loword(actors+Actor::screenY),y
    ldx z:DrawList::entryBytes
    beq @loc_C0E923
@loc_C0E919:
    cmp z:DrawList::actors+30,x
    bcs @loc_C0E936
    dex
    dex
    bne @loc_C0E919
    beq @loc_C0E936
@loc_C0E923:
    sta z:DrawList::sortKeys,x
    sty z:DrawList::actors,x
@loc_C0E927:
    inc z:DrawList::entryBytes
    inc z:DrawList::entryBytes
@loc_C0E92B:
    tya
    sec
    sbc #$0200
    tay
    bpl @loc_C0E8F8
    pld
    plb
    rts
@loc_C0E936:
    cpx z:DrawList::entryBytes
    beq @loc_C0E923
    stx z:DrawList::actors+30
    pha
    lda z:DrawList::entryBytes
    sec
    sbc z:DrawList::actors+30
    lsr a
    dec a
    beq @loc_C0E958
    cmp #$0008
    bcs @loc_C0E96A
    cmp #$0004
    bcs @loc_C0E95F
    cmp #$0002
    bcs @loc_C0E95B
    brl @loc_C0E9DC
@loc_C0E958:
    brl @loc_C0E9E4
@loc_C0E95B:
    beq @loc_C0E9D4
    bra @loc_C0E9CC
@loc_C0E95F:
    beq @loc_C0E9C4
    cmp #$0006
    bcc @loc_C0E9BC
    beq @loc_C0E9B4
    bra @loc_C0E9AC
@loc_C0E96A:
    beq @loc_C0E9A4
    cmp #$000C
    bcs @loc_C0E97A
    cmp #$000A
    bcc @loc_C0E99C
    beq @loc_C0E994
    bra @loc_C0E98C
@loc_C0E97A:
    beq @loc_C0E984
    lda z:DrawList::actors+26,x
    sta z:DrawList::actors+28,x
    lda z:DrawList::sortKeys+26,x
    sta z:DrawList::sortKeys+28,x
@loc_C0E984:
    lda z:DrawList::actors+24,x
    sta z:DrawList::actors+26,x
    lda z:DrawList::sortKeys+24,x
    sta z:DrawList::sortKeys+26,x
@loc_C0E98C:
    lda z:DrawList::actors+22,x
    sta z:DrawList::actors+24,x
    lda z:DrawList::sortKeys+22,x
    sta z:DrawList::sortKeys+24,x
@loc_C0E994:
    lda z:DrawList::actors+20,x
    sta z:DrawList::actors+22,x
    lda z:DrawList::sortKeys+20,x
    sta z:DrawList::sortKeys+22,x
@loc_C0E99C:
    lda z:DrawList::actors+18,x
    sta z:DrawList::actors+20,x
    lda z:DrawList::sortKeys+18,x
    sta z:DrawList::sortKeys+20,x
@loc_C0E9A4:
    lda z:DrawList::actors+16,x
    sta z:DrawList::actors+18,x
    lda z:DrawList::sortKeys+16,x
    sta z:DrawList::sortKeys+18,x
@loc_C0E9AC:
    lda z:DrawList::actors+14,x
    sta z:DrawList::actors+16,x
    lda z:DrawList::sortKeys+14,x
    sta z:DrawList::sortKeys+16,x
@loc_C0E9B4:
    lda z:DrawList::actors+12,x
    sta z:DrawList::actors+14,x
    lda z:DrawList::sortKeys+12,x
    sta z:DrawList::sortKeys+14,x
@loc_C0E9BC:
    lda z:DrawList::actors+10,x
    sta z:DrawList::actors+12,x
    lda z:DrawList::sortKeys+10,x
    sta z:DrawList::sortKeys+12,x
@loc_C0E9C4:
    lda z:DrawList::actors+8,x
    sta z:DrawList::actors+10,x
    lda z:DrawList::sortKeys+8,x
    sta z:DrawList::sortKeys+10,x
@loc_C0E9CC:
    lda z:DrawList::actors+6,x
    sta z:DrawList::actors+8,x
    lda z:DrawList::sortKeys+6,x
    sta z:DrawList::sortKeys+8,x
@loc_C0E9D4:
    lda z:DrawList::actors+4,x
    sta z:DrawList::actors+6,x
    lda z:DrawList::sortKeys+4,x
    sta z:DrawList::sortKeys+6,x
@loc_C0E9DC:
    lda z:DrawList::actors+2,x
    sta z:DrawList::actors+4,x
    lda z:DrawList::sortKeys+2,x
    sta z:DrawList::sortKeys+4,x
@loc_C0E9E4:
    lda z:DrawList::actors,x
    sta z:DrawList::actors+2,x
    lda z:DrawList::sortKeys,x
    sta z:DrawList::sortKeys+2,x
    pla
    sta z:DrawList::sortKeys,x
    sty z:DrawList::actors,x
    brl @loc_C0E927

Actor_LoadWeaponGraphicsFar:
    jsr Actor_LoadWeaponGraphics
    rtl

; Loads the weapon graphics of the three characters.
Party_LoadWeaponGraphics:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$10
    .i16
    ldx #$0000
    jsr Actor_LoadWeaponGraphics
    rep #$10
    ldx #$0200
    jsr Actor_LoadWeaponGraphics
    rep #$10
    ldx #$0400
    jsr Actor_LoadWeaponGraphics
    plb
    rts

; Loads an actor's weapon graphics (C1:C599, C1:85E4). In: X = actor.
Actor_LoadWeaponGraphics:
    stx z:ram_7E0014
    sep #$20
    .a8
    stz a:.loword(actors+Actor::effectPieceCount),x
    stz a:.loword(actors+Actor::frameChanged),x
    jsr Actor_LoadAttackRecord
    rep #$20
    .a16
    lda #$0040
    sta z:ram_7E0008
    ldy z:ram_7E0000
    stz z:ram_7E0000
    lda #$00D4
    jsl Gfx_ExpandTilesForActor
    jsl Actor_LoadBaseColorSetFar
    rts

Actor_LoadAttackRecordFar:
    jsr Actor_LoadAttackRecord
    rtl

; Loads the attack record of the actor's weapon / attack (D0:1000, 12 bytes): colour set,
; trail kind (weaponTrails +$30), attackAnimTable, weaponPieceTable (D4:C002) and the frame
; list. In: X = actor.
Actor_LoadAttackRecord:
    phy
    txy
    rep #$20
    .a16
    lda a:.loword(actors+Actor::attackRecord),x
    and #$00FF
    asl a
    asl a
    sta z:ram_7E0000
    asl a
    asl a
    sec
    sbc z:ram_7E0000
    tax
    sep #$20
    .a8
    lda a:.loword(actors+Actor::baseColorSet),y
    bne @loc_C0EA63
    lda f:Stats_Weapons+4,x
    sta a:.loword(actors+Actor::baseColorSet),y
@loc_C0EA63:
    lda f:Stats_Weapons,x
    sta a:.loword(actors+104),y
    xba
    lda f:Stats_Weapons+3,x
    rep #$20
    .a16
    pha
    tya
    lsr a
    lsr a
    lsr a
    tax
    pla
    sep #$20
    .a8
    sta a:.loword(weaponTrails+48),x
    cmp #$04
    bcc @loc_C0EA85
    clc
    adc #$12
    xba
@loc_C0EA85:
    xba
    rep #$20
    .a16
    and #$00FF
    .i16
    cpy #$0600
    bcs @loc_C0EAAE
    pha
    lda a:.loword(actors+104),y
    xba
    and #$FF00
    sta z:ram_7E0000
    xba
    asl a
    asl a
    asl a
    asl a
    eor #$FFFF
    inc a
    clc
    adc z:ram_7E0000
    clc
    adc a:.loword(actors+Actor::typeRecord+7),y
    sta a:.loword(actors+Actor::attackAnimTable),y
    pla
@loc_C0EAAE:
    pha
    asl a
    asl a
    tax
    lda f:Pieces_Weapons,x
    asl a
    asl a
    asl a
    sta z:ram_7E0000
    asl a
    clc
    adc z:ram_7E0000
    sta z:ram_7E0000
    lda f:Pieces_Weapons+2,x
    sta a:.loword(actors+Actor::weaponPieceTable),y
    pla
    cpy #$0600
    bcc @loc_C0EADC
    lda a:.loword(actors+Actor::attackRecord),y
    asl a
    lda a:.loword(actors+Actor::typeRecord+11),y
    bcc @loc_C0EAFC
    lda a:.loword(actors+Actor::typeRecord+13),y
    bra @loc_C0EAFC
@loc_C0EADC:
    pha
    cmp #$0008
    bcc @loc_C0EAE5
    lda #$0000
@loc_C0EAE5:
    xba
    cpy #$0400
    bcc @loc_C0EAEF
    clc
    adc #$0800
@loc_C0EAEF:
    adc #$1040
    sta a:.loword(actors+Actor::typeRecord+14),y
    pla
    asl a
    tax
    lda f:Anim_FrameListPointers,x
@loc_C0EAFC:
    tyx
    sta a:.loword(actors+Actor::animListPtr),x
    ply
    rts

; Far entry of Sprite_ParseFrame.
Sprite_ParseFrameFar:
    jsr Sprite_ParseFrame
    rtl

; Party part of the field frame: Party_UpdateCharacters, Party_FollowLeader, Object_UpdateAll.
Party_UpdateFrame:
    sep #$30
    .a8
    .i8
    phb
    lda #$7E
    pha
    plb
    jsr Party_UpdateCharacters
    jsr Party_FollowLeader
    jsr Object_UpdateAll
    plb
    rts

; Gathers the party first when eventGatherPending, then updates the three characters.
Party_UpdateCharacters:
    rep #$10
    .i16
    sep #$20
    .a8
    lda z:eventGatherPending
    beq @loc_C0EB23
    jsr Party_GatherToTrigger
@loc_C0EB23:
    ldx #$0000
    jsr Party_UpdateCharacter
    ldx #$0200
    jsr Party_UpdateCharacter
    ldx #$0400
    jsr Party_UpdateCharacter

Party_UpdateCharactersDone:
    rts

; Updates one character: weapon trails, attack gauge, palette cycles, Effect_UpdateMotion.
; In: X = actor.
Party_UpdateCharacter:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::hideTimer),x
    bne Party_UpdateCharactersDone
    lda a:.loword(actors+Actor::slotState),x
    beq Party_UpdateCharactersDone
    bmi Party_UpdateCharactersDone
    lda a:.loword(actors+Actor::weaponTrailActive),x
    beq @loc_C0EB4D
    jsl WeaponTrail_UpdateAll
@loc_C0EB4D:
    sep #$20
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    beq @loc_C0EB68
    sta z:ram_7E0000
    lda a:.loword(actors+Actor::actionKind),x
    bit #$A0
    bne @loc_C0EB68
    lda z:ram_7E0000
    dec a
    sta a:.loword(actors+Actor::attackRecoveryTimer),x
    jsr Party_UpdateAttackGauge
    sep #$20
@loc_C0EB68:
    lda a:.loword(actors+Actor::colorCycle),x
    bpl @loc_C0EB70
    jsr Actor_StepPaletteCycle
@loc_C0EB70:
    lda a:.loword(actors+Actor::colorCycle2),x
    bpl @loc_C0EB78
    jsr Actor_StepPaletteCycle2
@loc_C0EB78:
    lda a:.loword(actors+Actor::effectState),x
    beq @loc_C0EB82
    jsl Effect_UpdateMotion
    rts
@loc_C0EB82:
    bit z:partyScriptControl
    bvs @loc_C0EBA6
    lda a:.loword(actors+Actor::moveTimer),x
    beq @loc_C0EBA7
    dec a
    sta a:.loword(actors+Actor::moveTimer),x
    bne @loc_C0EBA6
    sta a:.loword(actors+Actor::animId),x
    sta a:.loword(actors+Actor::scriptedActionPending),x
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::ySpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
    sta a:.loword(actors+100),x
    sta a:.loword(actors+98),x
@loc_C0EBA6:
    rts
@loc_C0EBA7:
    lda a:.loword(actors+100),x
    bmi @loc_C0EBB5
    lda a:.loword(actors+98),x
    beq @loc_C0EBB5
    dec a
    sta a:.loword(actors+98),x
@loc_C0EBB5:
    rts

; Updates the attack power gauge and its HUD percentage (colours from D2:7E00).
Party_UpdateAttackGauge:
    pha
    rep #$20
    .a16
    txa
    xba
    asl a
    asl a
    asl a
    tay
    lda #$2817
    sta a:hudCharacters+6,y
    sep #$20
    .a8
    pla
    bne @loc_C0EC07
    lda a:.loword(actors+99),x
    clc
    adc #$10
    sta a:.loword(actors+99),x
    and #$F0
    beq @loc_C0EBE8
    inc a:.loword(actors+Actor::attackRecoveryTimer),x
    cmp #$40
    bne @loc_C0EBE4
    phy
    jsl Character_LoadPalette8DIfCycling
    ply
@loc_C0EBE4:
    lda #$00
    bra @loc_C0EC07
@loc_C0EBE8:
    sta a:hudCharacters,y
    sta a:hudCharacters+1,y
    sta a:hudCharacters+2,y
    sta a:hudCharacters+3,y
    sta a:hudCharacters+4,y
    sec
    jsl Character_SetPaletteCycle
    lda a:.loword(actors+Actor::controllerMask),x
    bne @loc_C0EC02
    rts
@loc_C0EC02:
    lda #$A6
    jmp Field_QueueActorSound
@loc_C0EC07:
    sta f:WRMPYA
    lda #$64
    sta f:WRMPYB
    rep #$20
    .a16
    txa
    sep #$20
    .a8
    xba
    lsr a
    sta z:ram_7E0000
    lda z:frameCounter
    and #$03
    cmp z:ram_7E0000
    beq @loc_C0EC23
    rts
@loc_C0EC23:
    lda #$64
    sec
    sbc a:.loword(actors+Actor::agility),x
    lsr a
    clc
    adc #$32
    sta z:ram_7E0000
    rep #$20
    .a16
    lda f:RDMPYL
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:ram_7E0000
    sta f:WRDIVB
    lda #$14
    sta a:hudCharacters,y
    inc a
    sta a:hudCharacters+4,y
    jsr Hud_ConvertPercentDigits
    sep #$20
    lda z:ram_7E0002
    clc
    adc #$08
    sta a:hudCharacters+1,y
    lda z:ram_7E0001
    clc
    adc #$08
    sta a:hudCharacters+2,y
    lda z:ram_7E0000
    clc
    adc #$08
    sta a:hudCharacters+3,y
    rep #$20
    .a16
    tya
    lsr a
    tay
    lda f:dialogueRequests
    bit #$0020
    bne @loc_C0EC85
    lda f:data_D27E00
    sta a:bgPaletteShadow+12,y
    lda f:data_D27E00+2
    sta a:bgPaletteShadow+14,y
    bra @loc_C0EC93
@loc_C0EC85:
    lda f:data_D27E00
    sta a:.loword(bgPaletteCopy+12),y
    lda f:data_D27E00+2
    sta a:.loword(bgPaletteCopy+14),y
@loc_C0EC93:
    sep #$20
    .a8
    .i16
    cpx #$0600
    bcs @loc_C0ECB0
    lda a:.loword(actors+Actor::controllerMask),x
    beq @loc_C0ECB0
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    cmp #$02
    bcc @loc_C0ECB0
    lda a:.loword(actors+Actor::colorCycle),x
    bmi @loc_C0ECB0
    clc
    jsl Character_SetPaletteCycle
@loc_C0ECB0:
    rts

; Converts the gauge value to two HUD digit tiles.
Hud_ConvertPercentDigits:
    .a8
    lda #$0B
    sta z:ram_7E0000
    sta z:ram_7E0001
    sta z:ram_7E0002
    lda #$65
    sec
    sbc f:RDDIVL
    cmp #$65
    bcc @loc_C0ECC6
    lda #$64
@loc_C0ECC6:
    cmp #$0A
    bcs @loc_C0ECCD
    sta z:ram_7E0000
    rts
@loc_C0ECCD:
    jsr Hud_DivideBy10
    lda f:RDMPYL
    sta z:ram_7E0000
    lda f:RDDIVL
    cmp #$0A
    bcs @loc_C0ECE1
    sta z:ram_7E0001
    rts
@loc_C0ECE1:
    jsr Hud_DivideBy10
    lda f:RDMPYL
    sta z:ram_7E0001
    lda f:RDDIVL
    sta z:ram_7E0002
    rts

; Divides A by 10. Out: quotient and remainder.
Hud_DivideBy10:
    sta f:WRDIVL
    .a8
    lda #$00
    sta f:WRDIVH
    lda #$0A
    sta f:WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    rts

; Steps the first palette cycle (colorCycle; colours from C8:1000 + 30 * n, 15 colours).
Actor_StepPaletteCycle:
    sep #$20
    .a8
    sta z:ram_7E0000
    lda z:frameCounter
    and #$03
    beq @loc_C0ED13
    rts
@loc_C0ED13:
    lda z:ram_7E0000
    bit #$20
    beq @loc_C0ED28
    lda a:.loword(actors+Actor::colorCycle+3),x
    xba
    lda a:.loword(actors+Actor::colorCycle+1),x
    ldy a:.loword(actors+Actor::paletteOffset),x
    dey
    dey
    brl Palette_RotateColours
@loc_C0ED28:
    bit #$40
    bne @loc_C0ED56
    lda a:.loword(actors+Actor::colorCycle+3),x
    cmp a:.loword(actors+Actor::colorCycle+2),x
    bcc @loc_C0ED50
    lsr z:ram_7E0000
    bcs @loc_C0ED40
    lda a:.loword(actors+Actor::colorCycle+1),x
    sta a:.loword(actors+Actor::colorCycle+3),x
    bra @loc_C0ED74
@loc_C0ED40:
    dec a
    sta a:.loword(actors+Actor::colorCycle+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle),x
    pla
    bra @loc_C0ED74
@loc_C0ED50:
    inc a
    sta a:.loword(actors+Actor::colorCycle+3),x
    bra @loc_C0ED74
@loc_C0ED56:
    lda a:.loword(actors+Actor::colorCycle+3),x
    cmp a:.loword(actors+Actor::colorCycle+1),x
    beq @loc_C0ED60
    bcs @loc_C0ED70
@loc_C0ED60:
    inc a
    sta a:.loword(actors+Actor::colorCycle+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle),x
    pla
    bra @loc_C0ED74
@loc_C0ED70:
    dec a
    sta a:.loword(actors+Actor::colorCycle+3),x
@loc_C0ED74:
    ldy a:.loword(actors+Actor::paletteOffset),x
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    lda #^Pal_Sprites
    sta z:ram_7E000F
    rep #$20
    .a16
    lda #.loword(Pal_Sprites)
    clc
    adc f:RDMPYL
    sta z:ram_7E000D
    lda #$000F
    sta z:ram_7E000A
@loc_C0ED96:
    lda [ram_7E000D]
    sta a:spritePaletteShadow,y
    inc z:ram_7E000D
    inc z:ram_7E000D
    iny
    iny
    dec z:ram_7E000A
    bne @loc_C0ED96
    sep #$20
    .a8
    rts

; Rotates a range of colours in spritePaletteShadow by one.
Palette_RotateColours:
    sty z:ram_7E000E
    rep #$20
    .a16
    pha
    and #$000F
    asl a
    clc
    adc z:ram_7E000E
    tay
    pla
    xba
    and #$000F
    asl a
    clc
    adc z:ram_7E000E
    sta z:ram_7E000E
    lda a:spritePaletteShadow,y
    pha
@loc_C0EDC4:
    lda a:spritePaletteShadow+2,y
    sta a:spritePaletteShadow,y
    iny
    iny
    cpy z:ram_7E000E
    bcc @loc_C0EDC4
    pla
    sta a:spritePaletteShadow,y
    sep #$20
    .a8
    rts

; Steps the second palette cycle (colorCycle2; 5-colour set from D1:F600 + 10 * n, delay
; from AnimScript $B9).
Actor_StepPaletteCycle2:
    sep #$20
    .a8
    sta z:ram_7E0000
    lda a:.loword(actors+71),x
    bit #$F0
    beq @loc_C0EDF9
    pha
    and #$0F
    dec a
    bmi @loc_C0EDEE
    pla
    dec a
    sta a:.loword(actors+71),x
    rts
@loc_C0EDEE:
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:.loword(actors+71),x
    sta a:.loword(actors+71),x
@loc_C0EDF9:
    lda z:ram_7E0000
    bit #$20
    beq @loc_C0EE0C
    lda a:.loword(actors+Actor::colorCycle2+3),x
    xba
    lda a:.loword(actors+Actor::colorCycle2+1),x
    ldy a:.loword(actors+Actor::colorSetOffset),x
    brl Palette_RotateColours
@loc_C0EE0C:
    bit #$40
    bne @loc_C0EE3A
    lda a:.loword(actors+Actor::colorCycle2+3),x
    cmp a:.loword(actors+Actor::colorCycle2+2),x
    bcc @loc_C0EE34
    lsr z:ram_7E0000
    bcs @loc_C0EE24
    lda a:.loword(actors+Actor::colorCycle2+1),x
    sta a:.loword(actors+Actor::colorCycle2+3),x
    bra @loc_C0EE58
@loc_C0EE24:
    dec a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle2),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle2),x
    pla
    bra @loc_C0EE58
@loc_C0EE34:
    inc a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    bra @loc_C0EE58
@loc_C0EE3A:
    lda a:.loword(actors+Actor::colorCycle2+3),x
    cmp a:.loword(actors+Actor::colorCycle2+1),x
    beq @loc_C0EE44
    bcs @loc_C0EE54
@loc_C0EE44:
    inc a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle2),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle2),x
    pla
    bra @loc_C0EE58
@loc_C0EE54:
    dec a
    sta a:.loword(actors+Actor::colorCycle2+3),x
@loc_C0EE58:
    ldy a:.loword(actors+Actor::colorSetOffset),x
    sta f:WRMPYA
    lda #$0A
    sta f:WRMPYB
    lda #^Anim_ColorSets
    sta z:ram_7E000F
    rep #$20
    .a16
    lda #.loword(Anim_ColorSets)
    clc
    adc f:RDMPYL
    sta z:ram_7E000D
    lda #$0005
    sta z:ram_7E000A
@loc_C0EE7A:
    lda [ram_7E000D]
    sta a:spritePaletteShadow,y
    inc z:ram_7E000D
    inc z:ram_7E000D
    iny
    iny
    dec z:ram_7E000A
    bne @loc_C0EE7A
    sep #$20
    .a8
    rts

; Makes the characters not driven by a controller follow the leader: picks leaderActor
; from the controller masks, then Party_ComputeFollowSpeed for each follower.
Party_FollowLeader:
    sep #$20
    .a8
    lda z:eventGatherPending
    beq @loc_C0EE9E
    lda z:eventTriggerActor+1
    and #$07
    beq @loc_C0EECE
    cmp #$02
    beq @loc_C0EEE0
    bra @loc_C0EEF2
@loc_C0EE9E:
    lda z:partyScriptControl
    beq @loc_C0EEA3
    rts
@loc_C0EEA3:
    lda z:controllerCharMask
    and #$0F
    beq @loc_C0EEB1
    lsr a
    bcs @loc_C0EECE
    lsr a
    bcs @loc_C0EEE0
    bra @loc_C0EEF2
@loc_C0EEB1:
    lda z:controllerCharMask+1
    and #$0F
    beq @loc_C0EEBF
    lsr a
    bcs @loc_C0EECE
    lsr a
    bcs @loc_C0EEE0
    bra @loc_C0EEF2
@loc_C0EEBF:
    lda z:controllerCharMask+2
    and #$0F
    beq @loc_C0EECD
    lsr a
    bcs @loc_C0EECE
    lsr a
    bcs @loc_C0EEE0
    bra @loc_C0EEF2
@loc_C0EECD:
    rts
@loc_C0EECE:
    rep #$30
    .a16
    .i16
    ldx #$0000
    ldy #$0200
    sty z:followSecondActor
    ldy #$0400
    lda #$0000
    bra @loc_C0EF02
@loc_C0EEE0:
    rep #$30
    ldx #$0200
    ldy #$0400
    sty z:followSecondActor
    ldy #$0000
    lda #$0200
    bra @loc_C0EF02
@loc_C0EEF2:
    rep #$30
    ldx #$0400
    ldy #$0200
    sty z:followSecondActor
    ldy #$0000
    lda #$0400
@loc_C0EF02:
    sta z:leaderActor
    stx z:ram_7E0012
    lda a:.loword(actors+Actor::xPos),x
    sta z:followLeaderX
    lda a:.loword(actors+Actor::yPos),x
    sta z:followLeaderY
    lda a:.loword(actors+Actor::xSpeed),x
    and #$7F7F
    sta z:followLeaderSpeed
    lda z:eventGatherPending
    bne @loc_C0EF24
    lda a:.loword(actors+Actor::layerFlags),x
    and #$0008
    beq @loc_C0EF2A
@loc_C0EF24:
    stz z:followGapX
    stz z:followGapY
    bra @loc_C0EF51
@loc_C0EF2A:
    lda #$0040
    sta z:followGapX
    lda #$0040
    sta z:followGapY
    lda z:followLeaderSpeed
    beq @loc_C0EF51
    and #$007F
    beq @loc_C0EF48
    lda z:followLeaderSpeed
    and #$7F00
    bne @loc_C0EF51
    stz z:followGapY
    bra @loc_C0EF51
@loc_C0EF48:
    lda z:followLeaderSpeed
    and #$7F00
    beq @loc_C0EF51
    stz z:followGapX
@loc_C0EF51:
    sep #$20
    .a8
    lda z:partyScriptControl
    and z:eventGatherPending
    bmi @loc_C0EF67
    lda a:.loword(actors+Actor::controllerMask),y
    ora a:.loword(actors+Actor::actionKind),y
    ora a:.loword(actors+Actor::effectState),y
    ora a:.loword(actors+103),y
    bne @loc_C0EFC3
@loc_C0EF67:
    lda a:.loword(actors+Actor::slotState),y
    beq @loc_C0EFC3
    bmi @loc_C0EFC3
    lda a:.loword(actors+Actor::moveTimer),y
    bne @loc_C0EFC3
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),y
    sta z:followerX
    lda a:.loword(actors+Actor::yPos),y
    sta z:followerY
    phy
    jsr Party_ComputeFollowSpeed
    rep #$30
    ply
    lda z:followSpeed
    bne @loc_C0EF94
    sta a:.loword(actors+Actor::xSpeed),y
    sep #$20
    .a8
    sta a:.loword(actors+Actor::controllerMask+1),y
    bra @loc_C0EFAF
@loc_C0EF94:
    sep #$20
    lda a:.loword(actors+Actor::controllerMask+1),y
    cmp #$06
    bcc @loc_C0EFA8
    lda #$00
    sta a:.loword(actors+Actor::controllerMask+1),y
    jsl Actor_SteerAroundObstacle
    bra @loc_C0EFAF
@loc_C0EFA8:
    rep #$20
    .a16
    lda z:followSpeed
    sta a:.loword(actors+Actor::xSpeed),y
@loc_C0EFAF:
    rep #$20
    lda z:followGapX
    beq @loc_C0EFBA
    lda #$0080
    sta z:followGapX
@loc_C0EFBA:
    lda z:followGapY
    beq @loc_C0EFC3
    lda #$0080
    sta z:followGapY
@loc_C0EFC3:
    rep #$30
    ldy z:followSecondActor
    sep #$20
    .a8
    lda z:partyScriptControl
    and z:eventGatherPending
    bmi @loc_C0EFDD
    lda a:.loword(actors+Actor::controllerMask),y
    ora a:.loword(actors+Actor::actionKind),y
    ora a:.loword(actors+Actor::effectState),y
    ora a:.loword(actors+103),y
    bne @loc_C0F024
@loc_C0EFDD:
    lda a:.loword(actors+Actor::slotState),y
    beq @loc_C0F024
    bmi @loc_C0F024
    lda a:.loword(actors+Actor::moveTimer),y
    bne @loc_C0F024
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),y
    sta z:followerX
    lda a:.loword(actors+Actor::yPos),y
    sta z:followerY
    phy
    jsr Party_ComputeFollowSpeed
    rep #$30
    ply
    lda z:followSpeed
    bne @loc_C0F00A
    sta a:.loword(actors+Actor::xSpeed),y
    sep #$20
    .a8
    sta a:.loword(actors+Actor::controllerMask+1),y
    bra @loc_C0F024
@loc_C0F00A:
    sep #$20
    lda a:.loword(actors+Actor::controllerMask+1),y
    cmp #$06
    bcc @loc_C0F01D
    lda #$00
    sta a:.loword(actors+Actor::controllerMask+1),y
    jsl Actor_SteerAroundObstacle
    rts
@loc_C0F01D:
    rep #$20
    .a16
    lda z:followSpeed
    sta a:.loword(actors+Actor::xSpeed),y
@loc_C0F024:
    rts

; Walks the characters to the leader's spot before an event runs (eventGatherPending).
; Returns early from its caller through the Gather_Require* checks until all stand there.
Party_GatherToTrigger:
    stz a:.loword(actors+103)
    stz a:.loword(actors+615)
    stz a:.loword(actors+1127)
    lda z:eventTriggerActor+1
    bne @loc_C0F04E
    bit z:partyScriptControl
    bmi @loc_C0F03B
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::controllerMask)
    bne @loc_C0F03E
@loc_C0F03B:
    jsr Gather_RequireSlot1WithSlot0
@loc_C0F03E:
    bit z:partyScriptControl
    bmi @loc_C0F047
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::controllerMask)
    bne @loc_C0F04A
@loc_C0F047:
    jsr Gather_RequireSlot2WithSlot0
@loc_C0F04A:
    stz z:eventGatherPending
    bra @loc_C0F088
@loc_C0F04E:
    .a8
    cmp #$02
    bne @loc_C0F06E
    bit z:partyScriptControl
    bmi @loc_C0F05B
    lda a:.loword(actors+Actor::controllerMask)
    bne @loc_C0F05E
@loc_C0F05B:
    jsr Gather_RequireSlot0WithSlot1
@loc_C0F05E:
    bit z:partyScriptControl
    bmi @loc_C0F067
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::controllerMask)
    bne @loc_C0F06A
@loc_C0F067:
    jsr Gather_RequireSlot2WithSlot1
@loc_C0F06A:
    stz z:eventGatherPending
    bra @loc_C0F088
@loc_C0F06E:
    bit z:partyScriptControl
    bmi @loc_C0F077
    lda a:.loword(actors+Actor::controllerMask)
    bne @loc_C0F07A
@loc_C0F077:
    jsr Gather_RequireSlot0WithSlot2
@loc_C0F07A:
    bit z:partyScriptControl
    bmi @loc_C0F083
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::controllerMask)
    bne @loc_C0F086
@loc_C0F083:
    jsr Gather_RequireSlot1WithSlot2
@loc_C0F086:
    stz z:eventGatherPending
@loc_C0F088:
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::facing),x
    sta a:.loword(actors+Actor::facing)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::facing)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::facing)
    lda a:.loword(actors+Actor::layerFlags),x
    sta a:.loword(actors+Actor::layerFlags)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::layerFlags)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::layerFlags)
    lda a:.loword(actors+142),x
    sta a:.loword(actors+142)
    sta a:.loword(actors+654)
    sta a:.loword(actors+1166)
    lda z:mapChangeState
    bne @loc_C0F0BD
    rep #$20
    .a16
    stz a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+Actor::xSpeed)
@loc_C0F0BD:
    rts

; If character 0 is present and not on character 1's spot, drops the caller's return
; (pla / pla) so the gather goes on. The five routines after it pair the other slots.
Gather_RequireSlot0WithSlot1:
    lda a:.loword(actors+Actor::slotState)
    beq @loc_C0F0C5
    bpl Gather_ComparePosSlots0And1
@loc_C0F0C5:
    rts

Gather_RequireSlot1WithSlot0:
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::slotState)
    beq Gather_Slots0And1Done
    bmi Gather_Slots0And1Done

Gather_ComparePosSlots0And1:
    lda a:.loword(actors+Actor::xPos)
    cmp a:.loword(actors+1*.sizeof(Actor)+Actor::xPos)
    bne @loc_C0F0DD
    lda a:.loword(actors+Actor::yPos)
    cmp a:.loword(actors+1*.sizeof(Actor)+Actor::yPos)
    beq Gather_Slots0And1Done
@loc_C0F0DD:
    pla
    pla

Gather_Slots0And1Done:
    rts

Gather_RequireSlot0WithSlot2:
    lda a:.loword(actors+Actor::slotState)
    beq @loc_C0F0E7
    bpl Gather_ComparePosSlots0And2
@loc_C0F0E7:
    rts

Gather_RequireSlot2WithSlot0:
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::slotState)
    beq Gather_Slots0And2Done
    bmi Gather_Slots0And2Done

Gather_ComparePosSlots0And2:
    lda a:.loword(actors+Actor::xPos)
    cmp a:.loword(actors+2*.sizeof(Actor)+Actor::xPos)
    bne @loc_C0F0FF
    lda a:.loword(actors+Actor::yPos)
    cmp a:.loword(actors+2*.sizeof(Actor)+Actor::yPos)
    beq Gather_Slots0And2Done
@loc_C0F0FF:
    pla
    pla

Gather_Slots0And2Done:
    rts

Gather_RequireSlot1WithSlot2:
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::slotState)
    beq @loc_C0F109
    bpl Gather_ComparePosSlots1And2
@loc_C0F109:
    rts

Gather_RequireSlot2WithSlot1:
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::slotState)
    beq Gather_Slots1And2Done
    bmi Gather_Slots1And2Done

Gather_ComparePosSlots1And2:
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::xPos)
    cmp a:.loword(actors+2*.sizeof(Actor)+Actor::xPos)
    bne @loc_C0F121
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::yPos)
    cmp a:.loword(actors+2*.sizeof(Actor)+Actor::yPos)
    beq Gather_Slots1And2Done
@loc_C0F121:
    pla
    pla

Gather_Slots1And2Done:
    rts

; Speed for a follower: steps toward the position the leader had a few frames ago.
Party_ComputeFollowSpeed:
    sep #$10
    .i8
    rep #$20
    .a16
    stz z:followSpeed
    ldx #$00
    lda z:followLeaderX
    sec
    sbc z:followerX
    bpl @loc_C0F139
    ldx #$80
    eor #$FFFF
    inc a
@loc_C0F139:
    asl a
    cmp z:layer1PixelWidth
    bcc @loc_C0F14B
    sta z:ram_7E0000
    txa
    eor #$0080
    tax
    lda z:layer1PixelWidth
    asl a
    sec
    sbc z:ram_7E0000
@loc_C0F14B:
    sec
    sbc z:followGapX
    bmi @loc_C0F16A
    beq @loc_C0F16A
    lsr a
    cmp #$0004
    sep #$20
    .a8
    bcc @loc_C0F162
    lda z:followLeaderSpeed
    cmp #$03
    bcs @loc_C0F162
    lda #$03
@loc_C0F162:
    cpx #$80
    bcc @loc_C0F168
    ora #$80
@loc_C0F168:
    sta z:followSpeed
@loc_C0F16A:
    rep #$20
    .a16
    ldx #$00
    lda z:followLeaderY
    sec
    sbc z:followerY
    bpl @loc_C0F17B
    ldx #$80
    eor #$FFFF
    inc a
@loc_C0F17B:
    asl a
    cmp z:layer1PixelHeight
    bcc @loc_C0F18D
    sta z:ram_7E0000
    txa
    eor #$0080
    tax
    lda z:layer1PixelHeight
    asl a
    sec
    sbc z:ram_7E0000
@loc_C0F18D:
    sec
    sbc z:followGapY
    bmi @loc_C0F1AC
    beq @loc_C0F1AC
    lsr a
    cmp #$0004
    sep #$20
    .a8
    bcc @loc_C0F1A4
    lda z:followLeaderSpeed+1
    cmp #$03
    bcs @loc_C0F1A4
    lda #$03
@loc_C0F1A4:
    cpx #$80
    bcc @loc_C0F1AA
    ora #$80
@loc_C0F1AA:
    sta z:followSpeed+1
@loc_C0F1AC:
    sec
    rts
