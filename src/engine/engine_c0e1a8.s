; engine/engine_c0e1a8.s
; C0:E1A8-C0:F1AE  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Object_ClearAll, Object_SetPaletteOffsets3To5, Entity_SavePosition, Oam_AddPiecesFar
.export Oam_RedrawObjectsForMenuFar, Oam_RedrawObjectsForMenu, Oam_ClearFar, Oam_Clear
.export Object_DrawAll, Oam_AddPieces, Object_SortDrawLists, Actor_LoadWeaponGraphicsFar
.export Party_LoadWeaponGraphics, Actor_LoadWeaponGraphics, Actor_LoadAttackRecordFar
.export Sprite_ParseFrameFar, Party_UpdateFrame, Actor_StepPaletteCycle, Actor_StepPaletteCycle2

; Clears object slots 3-11 (7E:E600-F7FF), entityTable (48 entries) and blankTileBlock, then
; gives each slot its +$6E word and frameTile. entityListPointer is read first into
; entityRecordPtr because it lies in slot 4's space. In mapEntityMode bit 7 only slots 3-5 are set
; (also effectStreamPtr and effectTileWord) and it jumps to Object_SetPaletteOffsets3To5; the
; normal path returns without it.
Object_ClearAll:
    rep #$30
    .a16
    .i16
    lda a:.loword(entityListPointer)
    sta z:entityRecordPtr
    lda #$0000
    ldx #$11FE
@clearSlots:
    sta a:.loword(actors+$600+Actor::slotState),x
    sta a:.loword(actors+$600+Actor::slotState),x ; original: the same store twice
    dex
    dex
    bpl @clearSlots
    ldx #$00FE
@clearEntities:
    sta a:.loword(entityTable),x
    sta a:.loword(entityTable+256),x
    sta a:.loword(entityTable+512),x
    dex
    dex
    bpl @clearEntities
    ldx #$003E
@clearWords:
    sta a:.loword(blankTileBlock),x
    dex
    dex
    bpl @clearWords
    sep #$20
    .a8
    bit z:mapEntityMode
    rep #$20
    .a16
    bpl @normalSlots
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
    sta a:.loword(actors+$600+Actor::frameTile)
    lda #$08C8
    eor z:spritePaletteShift
    sta a:.loword(actors+$600+Actor::effectTileWord)
    lda #$0C68
    eor z:spritePaletteShift
    sta a:.loword(actors+$800+Actor::frameTile)
    lda #$08EC
    eor z:spritePaletteShift
    sta a:.loword(actors+$800+Actor::effectTileWord)
    lda #$0EA0
    eor z:spritePaletteShift
    sta a:.loword(actors+$A00+Actor::frameTile)
    lda #$0920
    eor z:spritePaletteShift
    sta a:.loword(actors+$A00+Actor::effectTileWord)
    jmp Object_SetPaletteOffsets3To5
@normalSlots:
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
    sta a:.loword(actors+$600+Actor::frameTile)
    clc
    adc #$0008
    sta a:.loword(actors+$800+Actor::frameTile)
    adc #$0018
    sta a:.loword(actors+$A00+Actor::frameTile)
    adc #$0008
    sta a:.loword(actors+$C00+Actor::frameTile)
    adc #$0018
    sta a:.loword(actors+$E00+Actor::frameTile)
    adc #$0008
    sta a:.loword(actors+$1000+Actor::frameTile)
    adc #$0018
    sta a:.loword(actors+$1200+Actor::frameTile)
    adc #$0008
    sta a:.loword(actors+$1400+Actor::frameTile)
    adc #$0018
    sta a:.loword(actors+$1600+Actor::frameTile)
    rts

; Sets paletteOffset ($A2, $C2, $E2) and colorSetOffset ($82, $8C, $96) of object slots 3-5, each
; eor $80 when spritePaletteShift is nonzero. A/X/Y 16-bit inside.
Object_SetPaletteOffsets3To5:
    rep #$30
    .a16
    .i16
    lda #$00A2
    ldy z:spritePaletteShift
    beq @storePalettes
    eor #$0080
@storePalettes:
    sta a:.loword(actors+$600+Actor::paletteOffset)
    clc
    adc #$0020
    sta a:.loword(actors+$800+Actor::paletteOffset)
    clc
    adc #$0020
    sta a:.loword(actors+$A00+Actor::paletteOffset)
    lda #$0082
    ldy z:spritePaletteShift
    beq @storeColorSets
    eor #$0080
@storeColorSets:
    sta a:.loword(actors+$600+Actor::colorSetOffset)
    clc
    adc #$000A
    sta a:.loword(actors+$800+Actor::colorSetOffset)
    clc
    adc #$000A
    sta a:.loword(actors+$A00+Actor::colorSetOffset)
    rts

; Saves object X's tile position (x / 16, y / 16) and layer (layerFlags bit 7 -> +12 bit 3) into
; its entityTable entry (entityOffset) and clears the entry's spawned bit (+0 bit 7) so it can
; spawn again. Y preserved.
Entity_SavePosition:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),x
    lsr a
    lsr a
    lsr a
    lsr a
    and #$007F
    sta z:entityCellX
    lda a:.loword(actors+Actor::yPos),x
    lsr a
    lsr a
    lsr a
    lsr a
    xba
    and #$7F00
    ora z:entityCellX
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
    sta z:entityLayerBit
    lda a:.loword(entityTable+12),y
    and #$F7
    ora z:entityLayerBit
    sta a:.loword(entityTable+12),y
    lda a:.loword(entityTable),y
    and #$7F
    sta a:.loword(entityTable),y
    ply
    rts

; Far entry of Oam_AddPieces (WeaponTrail_Draw). RTL.
Oam_AddPiecesFar:
    jsr Oam_AddPieces
    rtl

; Far entry of Oam_RedrawObjectsForMenu. RTL.
Oam_RedrawObjectsForMenuFar:
    jsr Oam_RedrawObjectsForMenu
    rtl

; Redraws all objects into OAM from sprite 64 on, for the ring menu: Oam_Clear, then oamIndex = $100,
; oamHighIndex = $10, oamHighBit = 1 and Object_DrawAll, with mapEntityMode = $40 for the
; duration (restored after).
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

; Far entry of Oam_Clear. RTL.
Oam_ClearFar:
    jsr Oam_Clear
    rtl

; Hides all 128 OAM entries (x $FF, y $E0), clears $40 bytes of oamHighBuffer, resets oamIndex,
; oamHighIndex and oamHighBit (to 0, see the inline note) and tail-jumps to Object_SortDrawLists.
Oam_Clear:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$E0FF
@hideLoop:
    sta a:oamBuffer,x
    inx
    inx
    inx
    inx
    cpx #$0200
    bcc @hideLoop
    sep #$30
    .a8
    .i8
    ldx #$3F
    lda #$00
@clearHighLoop:
    sta a:oamHighBuffer,x
    dex
    bpl @clearHighLoop
    stz z:oamIndex
    stz z:oamIndex+1
    stz z:oamHighIndex
    lda #$01                            ; original: lda #$01 is unused; stz clears oamHighBit (an sta was probably meant)
    stz z:oamHighBit
    jmp Object_SortDrawLists

; Counts actor X's hideTimer down by 2. In: A (8-bit) = hideTimer. Out: carry set = still hidden
; (new value 1 or more), clear = expired (0 or below).
Object_TickHideTimer:
    dec a
    dec a
    sta a:.loword(actors+Actor::hideTimer),x
    bmi @expired
    .a8
    cmp #$01
    rts
@expired:
    clc
    rts

; Draws all actors into OAM: Hud_DrawIconSpritesFar, then Object_Draw for each actor of drawListUpper
; and then drawList (each list from its last entry to its first), then Setup_DrawAllFar while
; objectSetupMode bit 7. DB = $7E for the duration.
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
    beq @lowerList
    dey
    dey
@upperLoop:
    ldx a:drawListUpper+DrawList::actors,y
    phy
    jsr Object_Draw
    ply
    dey
    dey
    bpl @upperLoop
@lowerList:
    ldy a:drawList+DrawList::entryBytes
    beq @setupHook
    dey
    dey
@lowerLoop:
    ldx a:drawList+DrawList::actors,y
    phy
    jsr Object_Draw
    ply
    dey
    dey
    bpl @lowerLoop
@setupHook:
    sep #$20
    bit z:objectSetupMode
    bpl @done
    rep #$20
    .a16
    jsl Setup_DrawAllFar
@done:
    plb
    rts

; Draws actor X (stored in drawActor). While objectSetupMode bit 7, an active object slot is drawn
; by Setup_DrawObjectFar with A = slot - 3 (slots 3-5 with an effectState also get
; Object_DrawSprite first). Otherwise an active actor (slotState positive) gets
; Object_UpdateScreenPos and then Object_DrawShadow (brl).
Object_Draw:
    sep #$20
    .a8
    stx z:drawActor
    .i16
    cpx #$0600
    bcc @normal
    bit z:objectSetupMode
    bpl @normal
    lda a:.loword(actors+Actor::slotState),x
    beq @return
    cpx #$0C00
    bcs @setupDraw
    lda a:.loword(actors+Actor::effectState),x
    beq @setupDraw
    phx
    jsr Object_DrawSprite
    plx
@setupDraw:
    rep #$20
    .a16
    txa
    sec
    sbc #$0600
    lsr a
    xba
    jsl Setup_DrawObjectFar
    rts
@normal:
    lda a:.loword(actors+Actor::slotState),x
    bne @active
@return:
    rts
@active:
    bmi @return
    phx
    jsr Object_UpdateScreenPos
    plx
    brl Object_DrawShadow

; Sets actor X's screenX/screenY from its position and the camera of its layer (cameraX2/Y2 when
; layerFlags bit 7; a negative result is wrapped by layer1PixelWidth/Height when that stays below
; $180/$140). Returns without drawing while hideTimer runs (Object_TickHideTimer) or displayFlags
; bit 7. displayFlags bits 1-2 shake the sprite by 1 pixel on even frames until shakeTimer runs out
; (then the low nibble is cleared). Draws the weapon trail (WeaponTrail_DrawAll) while
; weaponTrailActive, except in mapEntityMode bit 6, and falls through into Object_DrawSprite.
Object_UpdateScreenPos:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::layerFlags),x
    bpl @layer1
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),x
    sec
    sbc z:cameraX2
    sta a:.loword(actors+Actor::screenX),x
    bcs @layer2Y
    adc z:layer1PixelWidth
    cmp #$0180
    bcs @layer2Y
    sta a:.loword(actors+Actor::screenX),x
@layer2Y:
    lda a:.loword(actors+Actor::yPos),x
    sec
    sbc z:cameraY2
    sta a:.loword(actors+Actor::screenY),x
    bcs @hideAndShake
    adc z:layer1PixelHeight
    cmp #$0140
    bcs @hideAndShake
    sta a:.loword(actors+Actor::screenY),x
    bra @hideAndShake
@layer1:
    rep #$20
    lda a:.loword(actors+Actor::xPos),x
    sec
    sbc z:cameraX1
    sta a:.loword(actors+Actor::screenX),x
    bcs @layer1Y
    adc z:layer1PixelWidth
    cmp #$0180
    bcs @layer1Y
    sta a:.loword(actors+Actor::screenX),x
@layer1Y:
    lda a:.loword(actors+Actor::yPos),x
    sec
    sbc z:cameraY1
    sta a:.loword(actors+Actor::screenY),x
    bcs @hideAndShake
    adc z:layer1PixelHeight
    cmp #$0140
    bcs @hideAndShake
    sta a:.loword(actors+Actor::screenY),x
@hideAndShake:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::hideTimer),x
    beq @shake
    jsr Object_TickHideTimer
    bcc @shake
@return:
    rts
@shake:
    lda a:.loword(actors+Actor::displayFlags),x
    beq @weaponTrail
    asl a
    bcs @return
    and #$06
    beq @weaponTrail
    dec a:.loword(actors+Actor::shakeTimer),x
    bne @shakeFrame
    lda a:.loword(actors+Actor::displayFlags),x
    and #$F0
    sta a:.loword(actors+Actor::displayFlags),x
    bra @weaponTrail
@shakeFrame:
    lda z:frameCounter
    lsr a
    bcs @weaponTrail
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
@weaponTrail:
    sep #$20
    lda a:.loword(actors+Actor::weaponTrailActive),x
    beq Object_DrawSprite
    bit z:mapEntityMode
    bvs Object_DrawSprite
    jsl WeaponTrail_DrawAll

; Draws actor drawActor's sprite: the effect pieces (effectPieceCount, at +$D0) where they apply,
; and the frame pieces. Without effect pieces to draw it only draws the frame pieces
; (Object_DrawSpriteDone). Effect pieces apply in normal mode to characters with +$2F, status+1
; & $C5 (both lists) or an effectState; in mapEntityMode bit 7 to any actor (effectState 0 = both
; lists); in bit 6 alone to none. effectState $E0: Spell_DrawMissileSprites; $20: both lists
; (frame pieces first unless weaponPieceHeader bit 7); $40/$80: effect pieces at the actor +
; effectX/Y; others blink with displayFlags bit 5, use Object_DrawMorphPieces for effectKind 5+
; with pieceAnimFlags bit 6, and place the effect pieces by frameFlags: bits 5+4 at the
; pendingSpellCaster actor, bit 5 alone at screen ($80,$70), else at the actor (all + effectX/Y).
; In: X = drawActor.
Object_DrawSprite:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$0F
    sta z:drawPieceCount
    beq @done
    bit z:mapEntityMode
    bmi @entityMode
    bvs @done
    .i16
    cpx #$0600
    bcs @done
    lda a:.loword(actors+47),x
    bne @drawBoth
    lda a:.loword(actors+Actor::effectState),x
    bne @byEffectState
    lda a:.loword(actors+Actor::status+1),x
    bit #$C5
    bne @drawBoth
@done:
    brl Object_DrawSpriteDone
@entityMode:
    lda a:.loword(actors+Actor::effectState),x
    beq @drawBoth
@byEffectState:
    cmp #$E0
    bne @notMissile
    jmp Spell_DrawMissileSprites
@notMissile:
    cmp #$20
    beq @drawBoth
    cmp #$40
    beq @placeAtActor
    cmp #$80
    beq @placeAtActor
    lda a:.loword(actors+Actor::displayFlags),x
    bit #$20
    beq @checkMorph
    lda z:frameCounter
    lsr a
    bcc @checkMorph
    bcs @done
@checkMorph:
    lda a:.loword(actors+Actor::effectKind),x
    cmp #$05
    bcc @checkPlacement
    bit a:.loword(actors+Actor::pieceAnimFlags),x
    bvc @checkPlacement
    brl Object_DrawMorphPieces
@checkPlacement:
    lda a:.loword(actors+Actor::frameFlags),x
    bit #$20
    bne @altPlacement
@placeAtActor:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::effectX),x
    clc
    adc a:.loword(actors+Actor::screenX),x
    sta z:drawOriginX
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::effectY),x
    adc a:.loword(actors+Actor::screenY),x
    sta z:drawOriginY
    txa
    ora #$E0D0
    tax
    jsr Oam_AddPieces
    brl Object_DrawSpriteDone
@drawBoth:
    lda a:.loword(actors+Actor::weaponPieceHeader),x
    bpl @framesFirst
    rep #$20
    txa
    ora #$E0D0
    tay
    jsr Object_DrawPiecesAt
    brl Object_DrawFramePieces
@framesFirst:
    jsr Object_DrawFramePieces
    rep #$20
    ldx z:drawActor
    lda a:.loword(actors+Actor::effectPieceCount),x
    and #$000F
    sta z:drawPieceCount
    txa
    ora #$E0D0
    tay
    brl Object_DrawPiecesAt
@altPlacement:
    .a8
    bit #$10
    beq @placeAtScreenCentre
    rep #$20
    .a16
    ldy a:.loword(actors+Actor::pendingSpellCaster),x
    lda a:.loword(actors+Actor::effectX),x
    clc
    adc a:.loword(actors+Actor::screenX),y
    sta z:drawOriginX
    lda a:.loword(actors+Actor::typeRecord+4),y
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),y
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::effectY),x
    adc a:.loword(actors+Actor::screenY),y
    sta z:drawOriginY
    txa
    ora #$E0D0
    tax
    jsr Oam_AddPieces
    brl Object_DrawSpriteDone
@placeAtScreenCentre:
    rep #$20
    lda a:.loword(actors+Actor::effectX),x
    clc
    adc #$0080
    sta z:drawOriginX
    lda a:.loword(actors+Actor::effectY),x
    clc
    adc #$0070
    sta z:drawOriginY
    txa
    ora #$E0D0
    tax
    jsr Oam_AddPieces
    brl Object_DrawSpriteDone

; Draws actor drawActor's frame pieces (framePieceCount, at +$90): skipped on odd frames while
; displayFlags bit 6 (blink) and when there are none. Falls through into Object_DrawPiecesAt with
; Y = the piece list.
Object_DrawFramePieces:
    sep #$20
    .a8
    ldx z:drawActor
    lda a:.loword(actors+Actor::displayFlags),x
    beq @draw
    asl a
    bpl @draw
    lda z:frameCounter
    lsr a
    bcc @draw
@return:
    rts
@draw:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::framePieceCount),x
    and #$000F
    sta z:drawPieceCount
    beq @return
    lda z:drawActor
    ora #$0090
    ora #$E000
    tay

; Draws drawPieceCount pieces from Y at actor drawActor's screen position, raised by
; typeRecord+4 & $7F + height. Actor +$0D jitters the origin by 2 pixels on odd frames (bit 0 x,
; bit 1 y) while its high nibble counts down by one per draw. Falls through into Oam_AddPieces
; (X = Y). In: A 16-bit.
Object_DrawPiecesAt:
    ldx z:drawActor
    lda a:.loword(actors+Actor::screenX),x
    sta z:drawOriginX
    lda a:.loword(actors+Actor::typeRecord+4),x
    .a16
    and #$007F
    clc
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    sec
    adc a:.loword(actors+Actor::screenY),x
    sta z:drawOriginY
    sep #$20
    .a8
    lda a:.loword(actors+13),x
    beq @noFlash
    sec
    sbc #$10
    sta a:.loword(actors+13),x
    bcs @flashX
    lda #$00
    sta a:.loword(actors+13),x
    bra @noFlash
@flashX:
    lsr a
    bcc @flashY
    pha
    lda z:frameCounter
    and #$01
    asl a
    eor z:drawOriginX
    sta z:drawOriginX
    pla
@flashY:
    lsr a
    bcc @noFlash
    lda z:frameCounter
    and #$01
    asl a
    eor z:drawOriginY
    sta z:drawOriginY
@noFlash:
    tyx

; Adds drawPieceCount sprite pieces to OAM at oamIndex. In: X = piece list in the current data
; bank (4 bytes each: signed x, signed y, tile, attributes), drawOriginX/drawOriginY = screen
; origin, drawPieceCount 1 or more. Pieces outside x -16..255 or y -16..$DF are skipped; a
; negative x sets the sprite's high-table x bit (oamHighBuffer / oamHighIndex / oamHighBit).
; Stops when OAM is full (oamIndex $200). Out: oamIndex and the high-table position advanced.
Oam_AddPieces:
    sep #$20
    .a8
    ldy z:oamIndex
    .i16
    cpy #$0200
    bcs @oamFull
    lda #$00
    xba
    lda a:$0001,x
    rep #$20
    .a16
    bpl @addOriginY
    ora #$FF00
@addOriginY:
    clc
    adc z:drawOriginY
    bmi @aboveScreen
    cmp #$00E0
    bcc @storeY
    bcs @nextPiece
@oamFull:
    rts
@aboveScreen:
    cmp #$FFF0
    bcc @nextPiece
@storeY:
    sep #$20
    .a8
    sta a:oamBuffer+1,y
    lda #$00
    xba
    lda a:$0000,x
    rep #$20
    .a16
    bpl @addOriginX
    ora #$FF00
@addOriginX:
    clc
    adc z:drawOriginX
    bmi @leftOfScreen
    cmp #$0100
    bcc @storeX
    bcs @nextPiece
@leftOfScreen:
    cmp #$FFF0
    bcc @nextPiece
@storeX:
    sep #$20
    .a8
    sta a:oamBuffer,y
    xba
    beq @storeTileAttr
    lda #$00
    xba
    lda z:oamHighIndex
    tay
    lda a:oamHighBuffer,y
    eor z:oamHighBit
    sta a:oamHighBuffer,y
    ldy z:oamIndex
@storeTileAttr:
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
    bcc @storeHighBit
    inc z:oamHighIndex
    lda #$01
@storeHighBit:
    sta z:oamHighBit
@nextPiece:
    sep #$20
    dec z:drawPieceCount
    beq @done
    inx
    inx
    inx
    inx
    brl Oam_AddPieces
@done:
    rts

; Draws actor drawActor's piece-animation pieces (from +$D0, count pieceAnimCount & $0F) for
; Object_DrawSprite. effectKind 5: drawn as they are, origin raised by $60 more. Other kinds: at
; most 5 pieces, the last five when there are 6 or more, at the pendingSpellCaster actor when
; frameFlags bits 4-5 are both set, with a mirrored copy (Sprite_AddMirroredPieces). Ends in
; Object_DrawSpriteDone (brl). In: A (8-bit) = effectKind.
Object_DrawMorphPieces:
    .a8
    cmp #$05
    bne @otherMode
    ldx z:drawActor
    lda a:.loword(actors+Actor::pieceAnimCount),x
    and #$0F
    sta z:drawPieceCount
    rep #$20
    .a16
    lda a:.loword(actors+Actor::screenX),x
    sta z:drawOriginX
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    clc
    adc #$0060
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    adc a:.loword(actors+Actor::screenY),x
    sta z:drawOriginY
    lda z:drawActor
    ora #$E0D0
    tax
    jsr Oam_AddPieces
    brl Object_DrawSpriteDone
@otherMode:
    lda a:.loword(actors+Actor::pieceAnimCount),x
    pha
    .a8
    and #$0F
    cmp #$06
    bcc @storeCount
    lda #$05
@storeCount:
    sta z:drawPieceCount
    pla
    rep #$20
    .a16
    bcc @firstPieces
    and #$000F
    sbc #$0005
    asl a
    asl a
    adc #$00D0
    bra @pieceAddress
@firstPieces:
    lda #$00D0
@pieceAddress:
    ora z:drawActor
    ora #$E000
    tay
    lda a:.loword(actors+Actor::frameFlags),x
    and #$0030
    cmp #$0030
    bne @placeAtActor
    rep #$20
    lda a:.loword(actors+Actor::pendingSpellCaster),x
    tax
@placeAtActor:
    lda a:.loword(actors+Actor::screenX),x
    sta z:drawOriginX
    lda a:.loword(actors+Actor::typeRecord+4),x
    and #$007F
    adc a:.loword(actors+Actor::height),x
    eor #$FFFF
    adc a:.loword(actors+Actor::screenY),x
    sta z:drawOriginY
    ldx z:drawActor
    jsl Sprite_AddMirroredPieces
    jsr Oam_AddPieces
    brl Object_DrawSpriteDone

; Draws actor X's ground shadow (shadowSize & 3: 1, 2, 2 or 3 pieces of shadow tiles, the right
; half mirrored), 8 pixels above its screen position, with the priority from +$8E (when nonzero)
; or oamAttr. None while hideTimer runs, with displayFlags bit 7 or typeRecord+4 bit 7 clear, for
; the eventTriggerActor when eventFlags+1 bit 2, or for characters when only bit 1. The last case
; falls through into Oam_AddShadowPiece.
Object_DrawShadow:
    sep #$20
    .a8
    .i16
    ldy #$FFF8
    sty z:shadowOffsetY
    lda a:.loword(actors+Actor::hideTimer),x
    beq @visible
@return:
    rts
@visible:
    sep #$20
    lda a:.loword(eventFlags+1)
    bit #$06
    beq @checkFlags
    bit #$04
    beq @partyHidden
    cpx z:eventTriggerActor
    beq @return
    bne @checkFlags
@partyHidden:
    cpx #$0600
    bcc @return
@checkFlags:
    lda a:.loword(actors+Actor::displayFlags),x
    bmi @return
    lda a:.loword(actors+Actor::typeRecord+4),x
    bpl @return
    stz z:shadowPriority
    lda a:.loword(actors+Actor::groundAttr),x
    beq @useOamPriority
    asl a
    asl a
    asl a
    asl a
    bra @storePriority
@useOamPriority:
    lda a:.loword(actors+Actor::oamAttr),x
@storePriority:
    and #$30
    sta z:shadowPriority+1
    lda a:.loword(actors+Actor::shadowSize),x
    and #$03
    beq @sizeSmall
    dec a
    beq @sizeMedium
    dec a
    beq @sizeLarge
    bra @sizeHuge
@sizeSmall:
    rep #$20
    .a16
    lda #$0200
    ldy #$FFF8
    brl Oam_AddShadowPiece
@sizeMedium:
    rep #$20
    lda #$0202
    ldy #$FFF0
    jsr Oam_AddShadowPiece
    rep #$20
    lda #$4202
    ldy #$0000
    brl Oam_AddShadowPiece
@sizeLarge:
    rep #$20
    lda #$0204
    ldy #$FFF0
    jsr Oam_AddShadowPiece
    rep #$20
    lda #$4204
    ldy #$0000
    brl Oam_AddShadowPiece
@sizeHuge:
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

; Adds one shadow piece to OAM for actor X. In: A (16-bit) = tile | attributes << 8 (ORed with
; spritePaletteShift and shadowPriority), Y = x offset, shadowOffsetY. Off-screen pieces are
; skipped (after one wrap by the layer size); a negative x sets the high-table bit. Nothing when
; OAM is full.
Oam_AddShadowPiece:
    ora z:spritePaletteShift
    sty z:shadowPieceX
    ora z:shadowPriority
    sta z:shadowPieceTile
    lda z:shadowOffsetY
    clc
    adc a:.loword(actors+Actor::screenY),x
    bmi @aboveScreen
    .a16
    cmp #$00E0
    bcc @storeY
@offScreen:
    rts
@aboveScreen:
    cmp #$FFF0
    bcs @storeY
    adc z:layer1PixelHeight
    cmp #$00E0
    bcs @offScreen
@storeY:
    sep #$20
    .a8
    sta z:shadowPieceY
    rep #$20
    .a16
    lda z:shadowPieceX
    clc
    adc a:.loword(actors+Actor::screenX),x
    bmi @leftOfScreen
    cmp #$0100
    bcc @storeX
@offScreenX:
    rts
@leftOfScreen:
    cmp #$FFE0
    bcs @storeX
    adc z:layer1PixelWidth
    cmp #$0100
    bcs @offScreenX
@storeX:
    sep #$20
    .a8
    ldy z:oamIndex
    .i16
    cpy #$0200
    bcs @offScreenX
    sta a:oamBuffer,y
    lda z:shadowPieceY
    sta a:oamBuffer+1,y
    xba
    beq @storeTileAttr
    lda #$00
    xba
    lda z:oamHighIndex
    tay
    lda a:oamHighBuffer,y
    eor z:oamHighBit
    sta a:oamHighBuffer,y
    ldy z:oamIndex
@storeTileAttr:
    rep #$20
    .a16
    lda z:shadowPieceTile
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
    bcc @storeHighBit
    inc z:oamHighIndex
    lda #$01
@storeHighBit:
    sta z:oamHighBit
    rts

; Taken from Object_DrawSprite when effectState = EFFECT_MISSILES: for the three missile records
; (Y = drawActor + 0, $10, $20) Spell_GetMissileSprite and, on carry set, Oam_AddPieces; then the
; three-part sprite (Spell_GetTripleSprite). Falls into Object_DrawSpriteDone, so the frame
; pieces follow. Not the weapon trail (that is WeaponTrail_Draw).
Spell_DrawMissileSprites:
    rep #$20
    .a16
    lda #$0000
    ora z:drawActor
    tay
    jsl Spell_GetMissileSprite
    bcc @missile2
    jsr Oam_AddPieces
@missile2:
    rep #$20
    lda #$0010
    ora z:drawActor
    tay
    jsl Spell_GetMissileSprite
    bcc @missile3
    jsr Oam_AddPieces
@missile3:
    rep #$20
    lda #$0020
    ora z:drawActor
    tay
    jsl Spell_GetMissileSprite
    bcc @tripleSprite
    jsr Oam_AddPieces
@tripleSprite:
    jsl Spell_GetTripleSprite
    bcc Object_DrawSpriteDone
    jsr Oam_AddPieces

; Common exit of the sprite drawing: draws actor drawActor's frame pieces (Object_DrawFramePieces,
; brl), except for objects while objectSetupMode bit 7.
Object_DrawSpriteDone:
    sep #$20
    .a8
    ldx z:drawActor
    .i16
    cpx #$0600
    bcc @framePieces
    bit z:objectSetupMode
    bmi @return
@framePieces:
    brl Object_DrawFramePieces
@return:
    rts

; Rebuilds the draw lists: every actor with a nonzero slotState, from slot 11 down (slot 5 in
; mapEntityMode bit 7 without objectSetupMode bit 7), is insertion-sorted by screenY into drawList,
; or drawListUpper when layerFlags bit 0. DB = $7E and D = the list while inserting; both are
; restored on exit.
; M/X: @active (C0:E903) runs with 8-bit A (only reached from the bne at C0:E8FD; runtime agrees): the beq at C0:E901 never falls through, so its 16-bit state is not propagated (`setmx` in engine_3/trace.txt).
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
    bpl @actorLoop
    bit z:objectSetupMode
    bmi @actorLoop
    ldy #$0A00
@actorLoop:
    sep #$20
    lda a:.loword(actors+Actor::slotState),y
    bne @active
    rep #$20
    .a16
    beq @nextActor
@active:
    lda a:.loword(actors+Actor::layerFlags),y
    lsr a
    rep #$20
    lda #.loword(drawList)
    bcc @setList
    lda #.loword(drawListUpper)
@setList:
    tcd
    lda a:.loword(actors+Actor::screenY),y
    ldx z:DrawList::entryBytes
    beq @insertAt
@findPlace:
    cmp z:DrawList::actors+30,x
    bcs @shiftUp
    dex
    dex
    bne @findPlace
    beq @shiftUp
@insertAt:
    sta z:DrawList::sortKeys,x
    sty z:DrawList::actors,x
@countEntry:
    inc z:DrawList::entryBytes
    inc z:DrawList::entryBytes
@nextActor:
    tya
    sec
    sbc #$0200
    tay
    bpl @actorLoop
    pld
    plb
    rts
@shiftUp:
    cpx z:DrawList::entryBytes
    beq @insertAt
    stx z:DrawList::actors+30
    pha
    lda z:DrawList::entryBytes
    sec
    sbc z:DrawList::actors+30
    lsr a
    dec a
    beq @farMove1
    cmp #$0008
    bcs @dispatch8to13
    cmp #$0004
    bcs @dispatch4to7
    cmp #$0002
    bcs @dispatch2to3
    brl @move2
@farMove1:
    brl @move1
@dispatch2to3:
    beq @move3
    bra @move4
@dispatch4to7:
    beq @move5
    cmp #$0006
    bcc @move6
    beq @move7
    bra @move8
@dispatch8to13:
    beq @move9
    cmp #$000C
    bcs @move13or14
    cmp #$000A
    bcc @move10
    beq @move11
    bra @move12
@move13or14:
    beq @move13
    lda z:DrawList::actors+26,x
    sta z:DrawList::actors+28,x
    lda z:DrawList::sortKeys+26,x
    sta z:DrawList::sortKeys+28,x
@move13:
    lda z:DrawList::actors+24,x
    sta z:DrawList::actors+26,x
    lda z:DrawList::sortKeys+24,x
    sta z:DrawList::sortKeys+26,x
@move12:
    lda z:DrawList::actors+22,x
    sta z:DrawList::actors+24,x
    lda z:DrawList::sortKeys+22,x
    sta z:DrawList::sortKeys+24,x
@move11:
    lda z:DrawList::actors+20,x
    sta z:DrawList::actors+22,x
    lda z:DrawList::sortKeys+20,x
    sta z:DrawList::sortKeys+22,x
@move10:
    lda z:DrawList::actors+18,x
    sta z:DrawList::actors+20,x
    lda z:DrawList::sortKeys+18,x
    sta z:DrawList::sortKeys+20,x
@move9:
    lda z:DrawList::actors+16,x
    sta z:DrawList::actors+18,x
    lda z:DrawList::sortKeys+16,x
    sta z:DrawList::sortKeys+18,x
@move8:
    lda z:DrawList::actors+14,x
    sta z:DrawList::actors+16,x
    lda z:DrawList::sortKeys+14,x
    sta z:DrawList::sortKeys+16,x
@move7:
    lda z:DrawList::actors+12,x
    sta z:DrawList::actors+14,x
    lda z:DrawList::sortKeys+12,x
    sta z:DrawList::sortKeys+14,x
@move6:
    lda z:DrawList::actors+10,x
    sta z:DrawList::actors+12,x
    lda z:DrawList::sortKeys+10,x
    sta z:DrawList::sortKeys+12,x
@move5:
    lda z:DrawList::actors+8,x
    sta z:DrawList::actors+10,x
    lda z:DrawList::sortKeys+8,x
    sta z:DrawList::sortKeys+10,x
@move4:
    lda z:DrawList::actors+6,x
    sta z:DrawList::actors+8,x
    lda z:DrawList::sortKeys+6,x
    sta z:DrawList::sortKeys+8,x
@move3:
    lda z:DrawList::actors+4,x
    sta z:DrawList::actors+6,x
    lda z:DrawList::sortKeys+4,x
    sta z:DrawList::sortKeys+6,x
@move2:
    lda z:DrawList::actors+2,x
    sta z:DrawList::actors+4,x
    lda z:DrawList::sortKeys+2,x
    sta z:DrawList::sortKeys+4,x
@move1:
    lda z:DrawList::actors,x
    sta z:DrawList::actors+2,x
    lda z:DrawList::sortKeys,x
    sta z:DrawList::sortKeys+2,x
    pla
    sta z:DrawList::sortKeys,x
    sty z:DrawList::actors,x
    brl @countEntry

; Far entry of Actor_LoadWeaponGraphics. RTL.
Actor_LoadWeaponGraphicsFar:
    jsr Actor_LoadWeaponGraphics
    rtl

; Loads the weapon graphics of the three characters (Actor_LoadWeaponGraphics), DB = $7E.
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

; Loads actor X's weapon/attack graphics: clears effectPieceCount and frameChanged, loads the attack
; record (Actor_LoadAttackRecord), expands $40 tiles from weaponTileSource
; (Gfx_ExpandTilesForActor, A = $D4, destination offset 0) and loads the base colour set
; (Actor_LoadBaseColorSetFar). In: X = actor. Out: effectActor = the actor (X is not kept).
Actor_LoadWeaponGraphics:
    stx z:effectActor
    sep #$20
    .a8
    stz a:.loword(actors+Actor::effectPieceCount),x
    stz a:.loword(actors+Actor::frameChanged),x
    jsr Actor_LoadAttackRecord
    rep #$20
    .a16
    lda #$0040
    sta z:expandTileCount
    ldy z:weaponTileSource
    stz z:expandDestOffset
    lda #$00D4
    jsl Gfx_ExpandTilesForActor
    jsl Actor_LoadBaseColorSetFar
    rts

; Far entry of Actor_LoadAttackRecord. RTL.
Actor_LoadAttackRecordFar:
    jsr Actor_LoadAttackRecord
    rtl

; Loads actor X's attack record (Stats_Weapons, 12 bytes, index attackRecord & $FF): baseColorSet
; from +4 when it is 0, +$68 from +0, the trail kind +3 into weaponTrails+$30 (indexed by actor / 8),
; the Pieces_Weapons entry (+0, or trail kind + $12 when the kind is 4 or more): weaponTileSource
; = word 0 * 24 and weaponPieceTable = word 2. Characters also get attackAnimTable = typeRecord+7
; + (+$68) * 240, typeRecord+14 = tile base and animListPtr from Anim_FrameListPointers; objects
; take animListPtr from typeRecord+11 (or +13 when attackRecord bit 15). Y preserved; returns
; X = actor, A 16-bit.
Actor_LoadAttackRecord:
    phy
    txy
    rep #$20
    .a16
    lda a:.loword(actors+Actor::attackRecord),x
    and #$00FF
    asl a
    asl a
    sta z:attackRecordTimes4
    asl a
    asl a
    sec
    sbc z:attackRecordTimes4
    tax
    sep #$20
    .a8
    lda a:.loword(actors+Actor::baseColorSet),y
    bne @haveColorSet
    lda f:Stats_Weapons+4,x
    sta a:.loword(actors+Actor::baseColorSet),y
@haveColorSet:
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
    bcc @pickPieceIndex
    clc
    adc #$12
    xba
@pickPieceIndex:
    xba
    rep #$20
    .a16
    and #$00FF
    .i16
    cpy #$0600
    bcs @loadPieces
    pha
    lda a:.loword(actors+104),y
    xba
    and #$FF00
    sta z:attackAnimRowBase
    xba
    asl a
    asl a
    asl a
    asl a
    eor #$FFFF
    inc a
    clc
    adc z:attackAnimRowBase
    clc
    adc a:.loword(actors+Actor::typeRecord+7),y
    sta a:.loword(actors+Actor::attackAnimTable),y
    pla
@loadPieces:
    pha
    asl a
    asl a
    tax
    lda f:Pieces_Weapons,x
    asl a
    asl a
    asl a
    sta z:weaponTileSource
    asl a
    clc
    adc z:weaponTileSource
    sta z:weaponTileSource
    lda f:Pieces_Weapons+2,x
    sta a:.loword(actors+Actor::weaponPieceTable),y
    pla
    cpy #$0600
    bcc @characterFrames
    lda a:.loword(actors+Actor::attackRecord),y
    asl a
    lda a:.loword(actors+Actor::typeRecord+11),y
    bcc @storeFrameList
    lda a:.loword(actors+Actor::typeRecord+13),y
    bra @storeFrameList
@characterFrames:
    pha
    cmp #$0008
    bcc @setTileBase
    lda #$0000
@setTileBase:
    xba
    cpy #$0400
    bcc @addTileBase
    clc
    adc #$0800
@addTileBase:
    adc #$1040
    sta a:.loword(actors+Actor::typeRecord+14),y
    pla
    asl a
    tax
    lda f:Anim_FrameListPointers,x
@storeFrameList:
    tyx
    sta a:.loword(actors+Actor::animListPtr),x
    ply
    rts

; Far entry of Sprite_ParseFrame.
Sprite_ParseFrameFar:
    jsr Sprite_ParseFrame
    rtl

; Actor part of the field frame (Field_RunFrame), DB = $7E: Party_UpdateCharacters,
; Party_FollowLeader, Object_UpdateAll.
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

; Runs Party_GatherToTrigger when eventGatherPending, then Party_UpdateCharacter for the three
; characters.
Party_UpdateCharacters:
    rep #$10
    .i16
    sep #$20
    .a8
    lda z:eventGatherPending
    beq @updateAll
    jsr Party_GatherToTrigger
@updateAll:
    ldx #$0000
    jsr Party_UpdateCharacter
    ldx #$0200
    jsr Party_UpdateCharacter
    ldx #$0400
    jsr Party_UpdateCharacter

; Shared rts (Party_UpdateCharacter's early exits).
Party_UpdateCharactersDone:
    rts

; Per-frame update of character X (skipped while hidden or inactive): weapon trails
; (WeaponTrail_UpdateAll), attackRecoveryTimer count-down with Party_UpdateAttackGauge (not while
; actionKind & $A0), palette cycles (colorCycle / colorCycle2 bit 7), then Effect_UpdateMotion
; when effectState. Otherwise, unless partyScriptControl bit 6: moveTimer counts down and at 0
; clears animId, scriptedActionPending, the speeds, +$62 and +$64; with moveTimer 0, +$62 counts
; down while +$64 bit 7 is clear.
Party_UpdateCharacter:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::hideTimer),x
    bne Party_UpdateCharactersDone
    lda a:.loword(actors+Actor::slotState),x
    beq Party_UpdateCharactersDone
    bmi Party_UpdateCharactersDone
    lda a:.loword(actors+Actor::weaponTrailActive),x
    beq @attackGauge
    jsl WeaponTrail_UpdateAll
@attackGauge:
    sep #$20
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    beq @paletteCycle
    sta z:recoveryTimerCopy
    lda a:.loword(actors+Actor::actionKind),x
    bit #$A0
    bne @paletteCycle
    lda z:recoveryTimerCopy
    dec a
    sta a:.loword(actors+Actor::attackRecoveryTimer),x
    jsr Party_UpdateAttackGauge
    sep #$20
@paletteCycle:
    lda a:.loword(actors+Actor::colorCycle),x
    bpl @paletteCycle2
    jsr Actor_StepPaletteCycle
@paletteCycle2:
    lda a:.loword(actors+Actor::colorCycle2),x
    bpl @motion
    jsr Actor_StepPaletteCycle2
@motion:
    lda a:.loword(actors+Actor::effectState),x
    beq @moveTimer
    jsl Effect_UpdateMotion
    rts
@moveTimer:
    bit z:partyScriptControl
    bvs @return
    lda a:.loword(actors+Actor::moveTimer),x
    beq @noMoveTimer
    dec a
    sta a:.loword(actors+Actor::moveTimer),x
    bne @return
    sta a:.loword(actors+Actor::animId),x
    sta a:.loword(actors+Actor::scriptedActionPending),x
    sta a:.loword(actors+Actor::xSpeed),x
    sta a:.loword(actors+Actor::ySpeed),x
    sta a:.loword(actors+Actor::zSpeed),x
    sta a:.loword(actors+100),x
    sta a:.loword(actors+98),x
@return:
    rts
@noMoveTimer:
    lda a:.loword(actors+100),x
    bmi @done
    lda a:.loword(actors+98),x
    beq @done
    dec a
    sta a:.loword(actors+98),x
@done:
    rts

; Attack gauge of character X and its HUD percentage (hudCharacters entry slot * 16, whose +6 is
; set to $2817). In: A (8-bit) = the new attackRecoveryTimer. A = 0 (charged): +$63 counts up by
; $10 per frame while the timer is held at 1 and 100% shows (at $40 Character_LoadPalette8DIfCycling);
; when it wraps the digits are blanked, Character_SetPaletteCycle runs with carry set and a
; controlled character queues sound $A6 (jmp Field_QueueActorSound). Otherwise, on the frame
; where frameCounter & 3 = the slot: percent = 101 - A * 100 / (50 + (100 - agility) / 2), at most
; 100 (Hud_ConvertPercentDigits), the two Pal_HudColours colours into the slot's background
; palette row (bgPaletteCopy instead when dialogueRequests bit 5), and for a controlled character
; with a timer of 2 or more and no colour cycle, Character_SetPaletteCycle with carry clear.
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
    bne @showPercent
    lda a:.loword(actors+99),x
    clc
    adc #$10
    sta a:.loword(actors+99),x
    and #$F0
    beq @clearDigits
    inc a:.loword(actors+Actor::attackRecoveryTimer),x
    cmp #$40
    bne @showFull
    phy
    jsl Character_LoadPalette8DIfCycling
    ply
@showFull:
    lda #$00
    bra @showPercent
@clearDigits:
    sta a:hudCharacters,y
    sta a:hudCharacters+1,y
    sta a:hudCharacters+2,y
    sta a:hudCharacters+3,y
    sta a:hudCharacters+4,y
    sec
    jsl Character_SetPaletteCycle
    lda a:.loword(actors+Actor::controllerMask),x
    bne @playSound
    rts
@playSound:
    lda #$A6
    jmp Field_QueueActorSound
@showPercent:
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
    sta z:gaugeSlotNumber
    lda z:frameCounter
    and #$03
    cmp z:gaugeSlotNumber
    beq @slotFrame
    rts
@slotFrame:
    lda #$64
    sec
    sbc a:.loword(actors+Actor::agility),x
    lsr a
    clc
    adc #$32
    sta z:gaugeDivisor
    rep #$20
    .a16
    lda f:RDMPYL
    sta f:WRDIVL
    sep #$20
    .a8
    lda z:gaugeDivisor
    sta f:WRDIVB
    lda #$14
    sta a:hudCharacters,y
    inc a
    sta a:hudCharacters+4,y
    jsr Hud_ConvertPercentDigits
    sep #$20
    lda z:percentHundreds
    clc
    adc #$08
    sta a:hudCharacters+1,y
    lda z:percentTens
    clc
    adc #$08
    sta a:hudCharacters+2,y
    lda z:percentOnes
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
    bne @paletteCopy
    lda f:Pal_HudColours
    sta a:bgPaletteShadow+12,y
    lda f:Pal_HudColours+2
    sta a:bgPaletteShadow+14,y
    bra @checkCycle
@paletteCopy:
    lda f:Pal_HudColours
    sta a:.loword(bgPaletteCopy+12),y
    lda f:Pal_HudColours+2
    sta a:.loword(bgPaletteCopy+14),y
@checkCycle:
    sep #$20
    .a8
    .i16
    cpx #$0600
    bcs @done
    lda a:.loword(actors+Actor::controllerMask),x
    beq @done
    lda a:.loword(actors+Actor::attackRecoveryTimer),x
    cmp #$02
    bcc @done
    lda a:.loword(actors+Actor::colorCycle),x
    bmi @done
    clc
    jsl Character_SetPaletteCycle
@done:
    rts

; Converts the gauge quotient into the HUD percentage digits: percent = 101 - RDDIVL (the divider
; result left by the caller), values over 100 (also from underflow) shown as 100. Out: percentOnes,
; percentTens, percentHundreds = digits, unused leading places $0B (blank). Uses Hud_DivideBy10.
Hud_ConvertPercentDigits:
    .a8
    lda #$0B
    sta z:percentOnes
    sta z:percentTens
    sta z:percentHundreds
    lda #$65
    sec
    sbc f:RDDIVL
    cmp #$65
    bcc @clamped
    lda #$64
@clamped:
    cmp #$0A
    bcs @twoDigits
    sta z:percentOnes
    rts
@twoDigits:
    jsr Hud_DivideBy10
    lda f:RDMPYL
    sta z:percentOnes
    lda f:RDDIVL
    cmp #$0A
    bcs @threeDigits
    sta z:percentTens
    rts
@threeDigits:
    jsr Hud_DivideBy10
    lda f:RDMPYL
    sta z:percentTens
    lda f:RDDIVL
    sta z:percentHundreds
    rts

; Starts the hardware division A / 10 and waits for it. In: A (8-bit) = dividend.
; Out: RDDIVL = quotient, RDMPYL = remainder.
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

; Steps actor X's first palette cycle every 4th frame. In: A (8-bit) = colorCycle (bit 7 set).
; Bit 5: rotates colours +1..+3 of the actor's palette row (Palette_RotateColours, brl). Otherwise
; the index +3 moves between +1 and +2, bit 6 = counting down; at the top, control bit 0 turns it
; round, else it restarts at +1. Then copies 15 colours from Pal_Sprites + 30 * index to
; spritePaletteShadow at paletteOffset.
Actor_StepPaletteCycle:
    sep #$20
    .a8
    sta z:cycleControl
    lda z:frameCounter
    and #$03
    beq @step
    rts
@step:
    lda z:cycleControl
    bit #$20
    beq @notRotate
    lda a:.loword(actors+Actor::colorCycle+3),x
    xba
    lda a:.loword(actors+Actor::colorCycle+1),x
    ldy a:.loword(actors+Actor::paletteOffset),x
    dey
    dey
    brl Palette_RotateColours
@notRotate:
    bit #$40
    bne @countingDown
    lda a:.loword(actors+Actor::colorCycle+3),x
    cmp a:.loword(actors+Actor::colorCycle+2),x
    bcc @stepUp
    lsr z:cycleControl
    bcs @turnDown
    lda a:.loword(actors+Actor::colorCycle+1),x
    sta a:.loword(actors+Actor::colorCycle+3),x
    bra @loadColours
@turnDown:
    dec a
    sta a:.loword(actors+Actor::colorCycle+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle),x
    pla
    bra @loadColours
@stepUp:
    inc a
    sta a:.loword(actors+Actor::colorCycle+3),x
    bra @loadColours
@countingDown:
    lda a:.loword(actors+Actor::colorCycle+3),x
    cmp a:.loword(actors+Actor::colorCycle+1),x
    beq @turnUp
    bcs @stepDown
@turnUp:
    inc a
    sta a:.loword(actors+Actor::colorCycle+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle),x
    pla
    bra @loadColours
@stepDown:
    dec a
    sta a:.loword(actors+Actor::colorCycle+3),x
@loadColours:
    ldy a:.loword(actors+Actor::paletteOffset),x
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    lda #^Pal_Sprites
    sta z:cycleColourSource+2
    rep #$20
    .a16
    lda #.loword(Pal_Sprites)
    clc
    adc f:RDMPYL
    sta z:cycleColourSource
    lda #$000F
    sta z:cycleColoursLeft
@copyLoop:
    lda [cycleColourSource]
    sta a:spritePaletteShadow,y
    inc z:cycleColourSource
    inc z:cycleColourSource
    iny
    iny
    dec z:cycleColoursLeft
    bne @copyLoop
    sep #$20
    .a8
    rts

; Rotates a range of colours in spritePaletteShadow left by one (the first colour moves to the
; end). In: A low nibble = first colour, B low nibble = last colour, Y = row offset. Returns A 8-bit.
Palette_RotateColours:
    sty z:rotateRowBase
    rep #$20
    .a16
    pha
    and #$000F
    asl a
    clc
    adc z:rotateRowBase
    tay
    pla
    xba
    and #$000F
    asl a
    clc
    adc z:rotateRowBase
    sta z:rotateRangeEnd
    lda a:spritePaletteShadow,y
    pha
@shiftLoop:
    lda a:spritePaletteShadow+2,y
    sta a:spritePaletteShadow,y
    iny
    iny
    cpy z:rotateRangeEnd
    bcc @shiftLoop
    pla
    sta a:spritePaletteShadow,y
    sep #$20
    .a8
    rts

; Steps actor X's second palette cycle. In: A (8-bit) = colorCycle2 (bit 7 set). colorCycle2Delay:
; high nibble = reload (set by AnimScript command $B9), low nibble = count; no delay when the
; high nibble is 0. Bit 5: rotates colours +1..+3 at colorSetOffset (Palette_RotateColours, brl).
; Otherwise the same up/down stepping as Actor_StepPaletteCycle, copying 5 colours from
; Anim_ColorSets + 10 * index to spritePaletteShadow at colorSetOffset.
Actor_StepPaletteCycle2:
    sep #$20
    .a8
    sta z:cycleControl
    lda a:.loword(actors+Actor::colorCycle2Delay),x
    bit #$F0
    beq @step
    pha
    and #$0F
    dec a
    bmi @reloadDelay
    pla
    dec a
    sta a:.loword(actors+Actor::colorCycle2Delay),x
    rts
@reloadDelay:
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:.loword(actors+Actor::colorCycle2Delay),x
    sta a:.loword(actors+Actor::colorCycle2Delay),x
@step:
    lda z:cycleControl
    bit #$20
    beq @notRotate
    lda a:.loword(actors+Actor::colorCycle2+3),x
    xba
    lda a:.loword(actors+Actor::colorCycle2+1),x
    ldy a:.loword(actors+Actor::colorSetOffset),x
    brl Palette_RotateColours
@notRotate:
    bit #$40
    bne @countingDown
    lda a:.loword(actors+Actor::colorCycle2+3),x
    cmp a:.loword(actors+Actor::colorCycle2+2),x
    bcc @stepUp
    lsr z:cycleControl
    bcs @turnDown
    lda a:.loword(actors+Actor::colorCycle2+1),x
    sta a:.loword(actors+Actor::colorCycle2+3),x
    bra @loadColours
@turnDown:
    dec a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle2),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle2),x
    pla
    bra @loadColours
@stepUp:
    inc a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    bra @loadColours
@countingDown:
    lda a:.loword(actors+Actor::colorCycle2+3),x
    cmp a:.loword(actors+Actor::colorCycle2+1),x
    beq @turnUp
    bcs @stepDown
@turnUp:
    inc a
    sta a:.loword(actors+Actor::colorCycle2+3),x
    pha
    lda a:.loword(actors+Actor::colorCycle2),x
    eor #$40
    sta a:.loword(actors+Actor::colorCycle2),x
    pla
    bra @loadColours
@stepDown:
    dec a
    sta a:.loword(actors+Actor::colorCycle2+3),x
@loadColours:
    ldy a:.loword(actors+Actor::colorSetOffset),x
    sta f:WRMPYA
    lda #$0A
    sta f:WRMPYB
    lda #^Anim_ColorSets
    sta z:cycleColourSource+2
    rep #$20
    .a16
    lda #.loword(Anim_ColorSets)
    clc
    adc f:RDMPYL
    sta z:cycleColourSource
    lda #$0005
    sta z:cycleColoursLeft
@copyLoop:
    lda [cycleColourSource]
    sta a:spritePaletteShadow,y
    inc z:cycleColourSource
    inc z:cycleColourSource
    iny
    iny
    dec z:cycleColoursLeft
    bne @copyLoop
    sep #$20
    .a8
    rts

; Makes the two followers walk after the leader. The leader is the trigger character while
; eventGatherPending, else (only when partyScriptControl is 0) the first character in the masks of
; controllerCharMask bytes 0-2; none: no-op. Sets leaderActor, followLeaderX/Y/Speed and the
; follow gap ($40 on each axis, 0 on the axis the leader is not moving along, none while gathering
; or with the leader's layerFlags bit 3). Each follower that is free (no controller, actionKind,
; effectState or +$67, unless partyScriptControl and eventGatherPending both have bit 7), active and
; with moveTimer 0 gets Party_ComputeFollowSpeed's speed; after 6 blocked frames (controllerMask+1)
; it steers instead (Actor_SteerAroundObstacle). The gap doubles for the second follower.
Party_FollowLeader:
    sep #$20
    .a8
    lda z:eventGatherPending
    beq @notGathering
    lda z:eventTriggerActor+1
    and #$07
    beq @leader0
    cmp #$02
    beq @leader1
    bra @leader2
@notGathering:
    lda z:partyScriptControl
    beq @controller1
    rts
@controller1:
    lda z:controllerCharMask
    and #$0F
    beq @controller2
    lsr a
    bcs @leader0
    lsr a
    bcs @leader1
    bra @leader2
@controller2:
    lda z:controllerCharMask+1
    and #$0F
    beq @controller3
    lsr a
    bcs @leader0
    lsr a
    bcs @leader1
    bra @leader2
@controller3:
    lda z:controllerCharMask+2
    and #$0F
    beq @noController
    lsr a
    bcs @leader0
    lsr a
    bcs @leader1
    bra @leader2
@noController:
    rts
@leader0:
    rep #$30
    .a16
    .i16
    ldx #$0000
    ldy #$0200
    sty z:followSecondActor
    ldy #$0400
    lda #$0000
    bra @setLeader
@leader1:
    rep #$30
    ldx #$0200
    ldy #$0400
    sty z:followSecondActor
    ldy #$0000
    lda #$0200
    bra @setLeader
@leader2:
    rep #$30
    ldx #$0400
    ldy #$0200
    sty z:followSecondActor
    ldy #$0000
    lda #$0400
@setLeader:
    sta z:leaderActor
    stx z:followLeaderUnread
    lda a:.loword(actors+Actor::xPos),x
    sta z:followLeaderX
    lda a:.loword(actors+Actor::yPos),x
    sta z:followLeaderY
    lda a:.loword(actors+Actor::xSpeed),x
    and #$7F7F
    sta z:followLeaderSpeed
    lda z:eventGatherPending
    bne @noGap
    lda a:.loword(actors+Actor::layerFlags),x
    and #$0008
    beq @setGap
@noGap:
    stz z:followGapX
    stz z:followGapY
    bra @firstFollower
@setGap:
    lda #$0040
    sta z:followGapX
    lda #$0040
    sta z:followGapY
    lda z:followLeaderSpeed
    beq @firstFollower
    and #$007F
    beq @leaderNotMovingX
    lda z:followLeaderSpeed
    and #$7F00
    bne @firstFollower
    stz z:followGapY
    bra @firstFollower
@leaderNotMovingX:
    lda z:followLeaderSpeed
    and #$7F00
    beq @firstFollower
    stz z:followGapX
@firstFollower:
    sep #$20
    .a8
    lda z:partyScriptControl
    and z:eventGatherPending
    bmi @firstSlotCheck
    lda a:.loword(actors+Actor::controllerMask),y
    ora a:.loword(actors+Actor::actionKind),y
    ora a:.loword(actors+Actor::effectState),y
    ora a:.loword(actors+103),y
    bne @secondFollower
@firstSlotCheck:
    lda a:.loword(actors+Actor::slotState),y
    beq @secondFollower
    bmi @secondFollower
    lda a:.loword(actors+Actor::moveTimer),y
    bne @secondFollower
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
    bne @firstMoving
    sta a:.loword(actors+Actor::xSpeed),y
    sep #$20
    .a8
    sta a:.loword(actors+Actor::controllerMask+1),y
    bra @widenGap
@firstMoving:
    sep #$20
    lda a:.loword(actors+Actor::controllerMask+1),y
    cmp #$06
    bcc @firstSetSpeed
    lda #$00
    sta a:.loword(actors+Actor::controllerMask+1),y
    jsl Actor_SteerAroundObstacle
    bra @widenGap
@firstSetSpeed:
    rep #$20
    .a16
    lda z:followSpeed
    sta a:.loword(actors+Actor::xSpeed),y
@widenGap:
    rep #$20
    lda z:followGapX
    beq @widenGapY
    lda #$0080
    sta z:followGapX
@widenGapY:
    lda z:followGapY
    beq @secondFollower
    lda #$0080
    sta z:followGapY
@secondFollower:
    rep #$30
    ldy z:followSecondActor
    sep #$20
    .a8
    lda z:partyScriptControl
    and z:eventGatherPending
    bmi @secondSlotCheck
    lda a:.loword(actors+Actor::controllerMask),y
    ora a:.loword(actors+Actor::actionKind),y
    ora a:.loword(actors+Actor::effectState),y
    ora a:.loword(actors+103),y
    bne @done
@secondSlotCheck:
    lda a:.loword(actors+Actor::slotState),y
    beq @done
    bmi @done
    lda a:.loword(actors+Actor::moveTimer),y
    bne @done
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
    bne @secondMoving
    sta a:.loword(actors+Actor::xSpeed),y
    sep #$20
    .a8
    sta a:.loword(actors+Actor::controllerMask+1),y
    bra @done
@secondMoving:
    sep #$20
    lda a:.loword(actors+Actor::controllerMask+1),y
    cmp #$06
    bcc @secondSetSpeed
    lda #$00
    sta a:.loword(actors+Actor::controllerMask+1),y
    jsl Actor_SteerAroundObstacle
    rts
@secondSetSpeed:
    rep #$20
    .a16
    lda z:followSpeed
    sta a:.loword(actors+Actor::xSpeed),y
@done:
    rts

; Gathers the party on the trigger character (eventTriggerActor) before an event runs: clears
; +$67 of the three characters, and for each other character that is uncontrolled (or always when
; partyScriptControl bit 7) calls a Gather_Require* check, which returns straight to
; Party_UpdateCharacters (pops this routine's return) while that character is not yet on the
; trigger character's spot. Once all are there: clears eventGatherPending, copies the trigger
; character's facing, layerFlags and +$8E to all three and, outside a map change, zeroes their
; speeds. A 8-bit.
Party_GatherToTrigger:
    stz a:.loword(actors+103)
    stz a:.loword(actors+615)
    stz a:.loword(actors+1127)
    lda z:eventTriggerActor+1
    bne @triggerNotSlot0
    bit z:partyScriptControl
    bmi @gather1To0
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::controllerMask)
    bne @check2To0
@gather1To0:
    jsr Gather_RequireSlot1WithSlot0
@check2To0:
    bit z:partyScriptControl
    bmi @gather2To0
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::controllerMask)
    bne @gatheredTo0
@gather2To0:
    jsr Gather_RequireSlot2WithSlot0
@gatheredTo0:
    stz z:eventGatherPending
    bra @copyTriggerState
@triggerNotSlot0:
    .a8
    cmp #$02
    bne @trigger2
    bit z:partyScriptControl
    bmi @gather0To1
    lda a:.loword(actors+Actor::controllerMask)
    bne @check2To1
@gather0To1:
    jsr Gather_RequireSlot0WithSlot1
@check2To1:
    bit z:partyScriptControl
    bmi @gather2To1
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::controllerMask)
    bne @gatheredTo1
@gather2To1:
    jsr Gather_RequireSlot2WithSlot1
@gatheredTo1:
    stz z:eventGatherPending
    bra @copyTriggerState
@trigger2:
    bit z:partyScriptControl
    bmi @gather0To2
    lda a:.loword(actors+Actor::controllerMask)
    bne @check1To2
@gather0To2:
    jsr Gather_RequireSlot0WithSlot2
@check1To2:
    bit z:partyScriptControl
    bmi @gather1To2
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::controllerMask)
    bne @gatheredTo2
@gather1To2:
    jsr Gather_RequireSlot1WithSlot2
@gatheredTo2:
    stz z:eventGatherPending
@copyTriggerState:
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::facing),x
    sta a:.loword(actors+Actor::facing)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::facing)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::facing)
    lda a:.loword(actors+Actor::layerFlags),x
    sta a:.loword(actors+Actor::layerFlags)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::layerFlags)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::layerFlags)
    lda a:.loword(actors+Actor::groundAttr),x
    sta a:.loword(actors+Actor::groundAttr)
    sta a:.loword(actors+$200+Actor::groundAttr)
    sta a:.loword(actors+$400+Actor::groundAttr)
    lda z:mapChangeState
    bne @return
    rep #$20
    .a16
    stz a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    stz a:.loword(actors+Actor::xSpeed)
@return:
    rts

; Gather check: if character 0 is active, tests it against character 1's spot
; (Gather_ComparePosSlots0And1, bpl into the next routine); absent: plain rts.
Gather_RequireSlot0WithSlot1:
    lda a:.loword(actors+Actor::slotState)
    beq @absent
    bpl Gather_ComparePosSlots0And1
@absent:
    rts

; Gather check: if character 1 is active, tests whether characters 0 and 1 stand on the same spot.
Gather_RequireSlot1WithSlot0:
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::slotState)
    beq Gather_Slots0And1Done
    bmi Gather_Slots0And1Done

; Compares characters 0 and 1: when xPos or yPos differ (low bytes only, A is 8-bit) it pulls two
; bytes (the return into Party_GatherToTrigger), so the rts goes to that routine's caller.
Gather_ComparePosSlots0And1:
    lda a:.loword(actors+Actor::xPos)
    cmp a:.loword(actors+1*.sizeof(Actor)+Actor::xPos)
    bne @notThere
    lda a:.loword(actors+Actor::yPos)
    cmp a:.loword(actors+1*.sizeof(Actor)+Actor::yPos)
    beq Gather_Slots0And1Done
@notThere:
    pla
    pla

; Shared rts of the slot 0/1 gather checks.
Gather_Slots0And1Done:
    rts

; Gather check: if character 0 is active, tests it against character 2's spot
; (Gather_ComparePosSlots0And2, bpl into the next routine).
Gather_RequireSlot0WithSlot2:
    lda a:.loword(actors+Actor::slotState)
    beq @absent
    bpl Gather_ComparePosSlots0And2
@absent:
    rts

; Gather check: if character 2 is active, tests whether characters 0 and 2 stand on the same spot.
Gather_RequireSlot2WithSlot0:
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::slotState)
    beq Gather_Slots0And2Done
    bmi Gather_Slots0And2Done

; Compares characters 0 and 2 (low bytes of xPos, yPos): when they differ, pops the return into
; Party_GatherToTrigger, as Gather_ComparePosSlots0And1.
Gather_ComparePosSlots0And2:
    lda a:.loword(actors+Actor::xPos)
    cmp a:.loword(actors+2*.sizeof(Actor)+Actor::xPos)
    bne @notThere
    lda a:.loword(actors+Actor::yPos)
    cmp a:.loword(actors+2*.sizeof(Actor)+Actor::yPos)
    beq Gather_Slots0And2Done
@notThere:
    pla
    pla

; Shared rts of the slot 0/2 gather checks.
Gather_Slots0And2Done:
    rts

; Gather check: if character 1 is active, tests it against character 2's spot
; (Gather_ComparePosSlots1And2, bpl into the next routine).
Gather_RequireSlot1WithSlot2:
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::slotState)
    beq @absent
    bpl Gather_ComparePosSlots1And2
@absent:
    rts

; Gather check: if character 2 is active, tests whether characters 1 and 2 stand on the same spot.
Gather_RequireSlot2WithSlot1:
    lda a:.loword(actors+2*.sizeof(Actor)+Actor::slotState)
    beq Gather_Slots1And2Done
    bmi Gather_Slots1And2Done

; Compares characters 1 and 2 (low bytes of xPos, yPos): when they differ, pops the return into
; Party_GatherToTrigger, as Gather_ComparePosSlots0And1.
Gather_ComparePosSlots1And2:
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::xPos)
    cmp a:.loword(actors+2*.sizeof(Actor)+Actor::xPos)
    bne @notThere
    lda a:.loword(actors+1*.sizeof(Actor)+Actor::yPos)
    cmp a:.loword(actors+2*.sizeof(Actor)+Actor::yPos)
    beq Gather_Slots1And2Done
@notThere:
    pla
    pla

; Shared rts of the slot 1/2 gather checks.
Gather_Slots1And2Done:
    rts

; Follow speed of one follower toward the leader's current position (followLeaderX/Y), per axis:
; d = leader - follower, taken the short way round the layer; no step while 2|d| <= the follow gap;
; else speed = |d| - gap / 2 when that is 1-3, otherwise the leader's speed on that axis (at least
; 3), with the sign toward the leader. In: followerX/Y, followLeaderX/Y/Speed, followGapX/Y.
; Out: followSpeed (x byte, y byte, sign-magnitude), carry set. Returns A/X 8-bit.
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
    bpl @checkWrapX
    ldx #$80
    eor #$FFFF
    inc a
@checkWrapX:
    asl a
    cmp z:layer1PixelWidth
    bcc @subtractGapX
    sta z:followDistDoubled
    txa
    eor #$0080
    tax
    lda z:layer1PixelWidth
    asl a
    sec
    sbc z:followDistDoubled
@subtractGapX:
    sec
    sbc z:followGapX
    bmi @yAxis
    beq @yAxis
    lsr a
    cmp #$0004
    sep #$20
    .a8
    bcc @setSignX
    lda z:followLeaderSpeed
    cmp #$03
    bcs @setSignX
    lda #$03
@setSignX:
    cpx #$80
    bcc @storeX
    ora #$80
@storeX:
    sta z:followSpeed
@yAxis:
    rep #$20
    .a16
    ldx #$00
    lda z:followLeaderY
    sec
    sbc z:followerY
    bpl @checkWrapY
    ldx #$80
    eor #$FFFF
    inc a
@checkWrapY:
    asl a
    cmp z:layer1PixelHeight
    bcc @subtractGapY
    sta z:followDistDoubled
    txa
    eor #$0080
    tax
    lda z:layer1PixelHeight
    asl a
    sec
    sbc z:followDistDoubled
@subtractGapY:
    sec
    sbc z:followGapY
    bmi @done
    beq @done
    lsr a
    cmp #$0004
    sep #$20
    .a8
    bcc @setSignY
    lda z:followLeaderSpeed+1
    cmp #$03
    bcs @setSignY
    lda #$03
@setSignY:
    cpx #$80
    bcc @storeY
    ora #$80
@storeY:
    sta z:followSpeed+1
@done:
    sec
    rts
