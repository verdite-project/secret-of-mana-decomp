; actor/draw.s
; C0:E1A2-C0:EB06  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Object_SetPaletteOffsets3To5Far, Object_ClearAll, Entity_SavePosition, Oam_AddPiecesFar
.export Oam_RedrawObjectsForMenuFar, Oam_RedrawObjectsForMenu, Oam_ClearFar, Oam_Clear
.export Object_DrawAll, Oam_AddPieces, Object_SortDrawLists, Actor_LoadWeaponGraphicsFar
.export Party_LoadWeaponGraphics, Actor_LoadWeaponGraphics, Actor_LoadAttackRecordFar
.export Sprite_ParseFrameFar

; Far entry of Object_SetPaletteOffsets3To5 (sets A 16-bit). RTL.
Object_SetPaletteOffsets3To5Far:
    rep #$20
    .a16
    jsr Object_SetPaletteOffsets3To5
    rtl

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
    sta a:.loword(entityTable+EntityRecord::state),x
    sta a:.loword(entityTable+$100+EntityRecord::state),x
    sta a:.loword(entityTable+$200+EntityRecord::state),x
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
    sta a:.loword(actors+$600+Actor::frameStreamPtr)
    lda #$0EC0
    sta a:.loword(actors+$800+Actor::frameStreamPtr)
    lda #$0F20
    sta a:.loword(actors+$A00+Actor::frameStreamPtr)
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
    sta a:.loword(actors+$600+Actor::frameStreamPtr)
    lda #$0E80
    sta a:.loword(actors+$800+Actor::frameStreamPtr)
    lda #$0EA0
    sta a:.loword(actors+$A00+Actor::frameStreamPtr)
    lda #$0EC0
    sta a:.loword(actors+$C00+Actor::frameStreamPtr)
    lda #$0EE0
    sta a:.loword(actors+$E00+Actor::frameStreamPtr)
    lda #$0F00
    sta a:.loword(actors+$1000+Actor::frameStreamPtr)
    lda #$0F20
    sta a:.loword(actors+$1200+Actor::frameStreamPtr)
    lda #$0F40
    sta a:.loword(actors+$1400+Actor::frameStreamPtr)
    lda #$0F60
    sta a:.loword(actors+$1600+Actor::frameStreamPtr)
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
; eor $80 when spritePaletteShift is nonzero. A/X/Y 16-bit inside; Y returns spritePaletteShift (through the far entry too).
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
    sta a:.loword(entityTable+EntityRecord::tileX),y
    sep #$20
    .a8
    lda a:.loword(actors+Actor::layerFlags),x
    and #$80
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:entityLayerBit
    lda a:.loword(entityTable+EntityRecord::placement),y
    and #$F7
    ora z:entityLayerBit
    sta a:.loword(entityTable+EntityRecord::placement),y
    lda a:.loword(entityTable+EntityRecord::state),y
    and #$7F
    sta a:.loword(entityTable+EntityRecord::state),y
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

; Hides all 128 OAM entries (x $FF, y $E0), clears $40 bytes from oamHighBuffer (the 32-byte high
; table and the 32 bytes after it, 7E:0A20-0A3F, which no code addresses directly), resets oamIndex,
; oamHighIndex and oamHighBit (to 0, see the inline note) and tail-jumps to Object_SortDrawLists.
Oam_Clear:
    rep #$30
    .a16
    .i16
    ldx #$0000
    lda #$E0FF
@hideLoop:
    sta a:oamBuffer+OamEntry::posX,x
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
; (new value $01-$7F), clear = drawn: 0, where the count stops, or $80-$FF, which is stored and keeps counting down into the hidden range (the $A8 of Party_StartEntryWalk shows the sprite for 20 frames, then hides it).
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
    cpx #3*.sizeof(Actor)
    bcc @normal
    bit z:objectSetupMode
    bpl @normal
    lda a:.loword(actors+Actor::slotState),x
    beq @return
    cpx #6*.sizeof(Actor)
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
; $180/$140). Returns without drawing while Object_TickHideTimer returns carry set (hideTimer $01-$7F) or displayFlags
; bit 7. displayFlags bits 0-1 (bit 0 x, bit 1 y) shake the sprite by 1 pixel on even frames until shakeTimer runs out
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
    cpx #3*.sizeof(Actor)
    bcs @done
    lda a:.loword(actors+Actor::forcedAnimId),x
    bne @drawBoth
    lda a:.loword(actors+Actor::effectState),x
    bne @byEffectState
    lda a:.loword(actors+Actor::status+1),x
    bit #.hibyte(STATUS_SPACED_OUT|STATUS_BARREL|STATUS_ENGULFED|STATUS_DEAD)
    bne @drawBoth
@done:
    brl Object_DrawSpriteDone
@entityMode:
    lda a:.loword(actors+Actor::effectState),x
    beq @drawBoth
@byEffectState:
    cmp #EFFECT_MISSILES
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
; typeRecord+4 & $7F + height. drawJitter jitters the origin by 2 pixels on odd frames (bit 0 x,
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
    lda a:.loword(actors+Actor::drawJitter),x
    beq @noFlash
    sec
    sbc #$10
    sta a:.loword(actors+Actor::drawJitter),x
    bcs @flashX
    lda #$00
    sta a:.loword(actors+Actor::drawJitter),x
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
    lda a:SpritePiece::offsetY,x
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
    sta a:oamBuffer+OamEntry::posY,y
    lda #$00
    xba
    lda a:SpritePiece::offsetX,x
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
    sta a:oamBuffer+OamEntry::posX,y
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
    lda a:SpritePiece::tile,x
    sta a:oamBuffer+OamEntry::tile,y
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
; or oamAttr. None while hideTimer is non-zero (also in its $80-$FF range, where the sprite is drawn), with displayFlags bit 7 or typeRecord+4 bit 7 clear, for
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
    cpx #3*.sizeof(Actor)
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
    sta a:oamBuffer+OamEntry::posX,y
    lda z:shadowPieceY
    sta a:oamBuffer+OamEntry::posY,y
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
    sta a:oamBuffer+OamEntry::tile,y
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
    cpx #3*.sizeof(Actor)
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
; M/X: @active (C0:E903) runs with 8-bit A (only reached from the bne at C0:E8FD; runtime agrees): the beq at C0:E901 never falls through, so its 16-bit state is not propagated (`setmx` in actor/trace.txt).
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
    sbc #.sizeof(Actor)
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

; Loads actor X's attack record (Stats_Weapons, 12 bytes, index attackRecord & $FF): baseColorSet from
; +4 when it is 0, attackWeaponKind from +0, the trail kind +3 into the WeaponTrailSlot::kind of
; weaponTrails + actor / 8, the Pieces_Weapons entry (+0, or trail kind + $12 when the kind is 4 or
; more): weaponTileSource = word 0 * 24 and weaponPieceTable = word 2. Characters also get
; attackAnimTable = typeRecord+7 + attackWeaponKind * 240, typeRecord+14 = the address of their weapon offset table (Anim_WeaponOffsets + entry * $100, entry 8+ counted as 0, + $800 for character 2) and animListPtr
; from Anim_FrameListPointers; objects take animListPtr from typeRecord+11 (or +13 when attackRecord
; bit 15, which is weaponType bit 7). Y preserved; returns X = actor, A 16-bit.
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
    sta a:.loword(actors+Actor::attackWeaponKind),y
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
    sta a:.loword(weaponTrails+WeaponTrailSlot::kind),x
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
    cpy #3*.sizeof(Actor)
    bcs @loadPieces
    pha
    lda a:.loword(actors+Actor::attackWeaponKind),y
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
    cpy #3*.sizeof(Actor)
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
    adc #.loword(Anim_WeaponOffsets)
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
