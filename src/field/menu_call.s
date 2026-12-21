; field/menu_call.s
; C1:CB38-C1:CD4E  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Field_RunRingMenu, Oam_RemapSpritePalettes, Camera_SaveState, Camera_SaveStateAndBackup
.export Camera_RestoreBackup, Camera_RestoreSaved

; Opens the ring menu from the field: menuArgX/menuArgY = X/Y, Field_RemapSpritePalettes, waits for
; NMI, swaps the palette fade copy with paletteAltSource cleared, runs Stub_RingMenu_Run (X, Y, A =
; mapHeaderBit8), then restores paletteAltSource, the fade copy and the sprite palettes,
; Field_ApplyMenuResult and waits for NMI request 6. Restores DB. Entered with jsl (Field_OpenRingMenu).
Field_RunRingMenu:
    rep #$20
    .a16
    stx z:menuArgX
    sty z:menuArgY
    phb
    jsr Field_RemapSpritePalettes
    sep #$20
    .a8
    lda #NMI_REQUEST_FRAME
    sta z:nmiRequest
@waitNmi:
    bit z:nmiRequest
    bne @waitNmi
    lda z:paletteAltSource
    pha
    jsl Palette_SwapFadeCopy
    stz z:paletteAltSource
    rep #$10
    .i16
    ldx z:menuArgX
    ldy z:menuArgY
    lda #$00
    xba
    lda z:mapHeaderBit8
    jsl Stub_RingMenu_Run
    sep #$20
    stz z:nmiRequest
    pla
    sta z:paletteAltSource
    jsl Palette_SwapFadeCopy
    jsl Palette_RestoreSprites
    jsr Field_ApplyMenuResult
    plb
    sep #$20
    lda #NMI_REQUEST_WAIT|NMI_REQUEST_PALETTE
    sta z:nmiRequest
@waitResultNmi:
    bit z:nmiRequest
    bne @waitResultNmi
    rtl

; Sets DB = $7E (not restored here; Field_RunRingMenu saved it) and falls into
; Oam_RemapSpritePalettes.
Field_RemapSpritePalettes:
    sep #$20
    .a8
    lda #$7E
    pha
    plb

; Palette_SaveSprites, then moves the sprites of OAM entries 64-127 (oamBuffer+$100-$1FF) to the
; menu's palettes: bit 15 of spritePaletteShift * 16 set -> palettes 0-3 become 4; clear -> palettes
; 4-7 become 0. Expects DB = $7E. A/X/Y 16-bit on exit.
Oam_RemapSpritePalettes:
    jsl Palette_SaveSprites
    rep #$30
    .a16
    .i16
    ldy #$0100
    lda z:spritePaletteShift
    asl a
    asl a
    asl a
    asl a
    sta z:paletteShiftMask
@nextSprite:
    lda a:oamBuffer+OamEntry::tile,y
    and #$0E00
    bit z:paletteShiftMask
    bpl @clearHighPalette
    cmp #$0800
    bcs @skipSprite
    lda a:oamBuffer+OamEntry::tile,y
    and #$F1FF
    ora #$0800
    bra @storeAttr
@clearHighPalette:
    cmp #$0800
    bcc @skipSprite
    lda a:oamBuffer+OamEntry::tile,y
    and #$F1FF
@storeAttr:
    sta a:oamBuffer+OamEntry::tile,y
@skipSprite:
    iny
    iny
    iny
    iny
    cpy #$0200
    bcc @nextSprite
    rts

; Far: saves the camera state to cameraSaveState. Entered with jsl.
Camera_SaveState:
    jsr Camera_BuildSavedState
    rtl

; Far: Camera_BuildSavedState, then copies its $100 bytes to cameraSaveBackup. RTL.
Camera_SaveStateAndBackup:
    jsr Camera_BuildSavedState
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    ldx #$00FE
@copyLoop:
    lda a:.loword(cameraSaveState),x
    sta a:.loword(cameraSaveBackup),x
    dex
    dex
    bpl @copyLoop
    plb
    rtl

; Builds cameraSaveState: cameraX1/Y1/X2/Y2 moved to centre eventTriggerActor (screen position
; - $80/$70; an axis whose layerScrollState low nibble is 0 is not moved), wrapped at the layer
; sizes; mapId, layerFlags = the actor's layerFlags; then for each of the 48 entityTable entries
; (Entity_StorePosition for those with state bit 7) its tileX / tileY / placement into
; entityPositions + 3n. Restores DB.
Camera_BuildSavedState:
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    ldx z:eventTriggerActor
    rep #$20
    .a16
    lda a:.loword(actors+Actor::screenX),x
    sec
    sbc #$0080
    sta z:centreShiftX1
    sta z:centreShiftX2
    lda a:.loword(actors+Actor::screenY),x
    sec
    sbc #$0070
    sta z:centreShiftY1
    sta z:centreShiftY2
    lda a:layerScrollState
    and #$000F
    bne @testY1Align
    stz z:centreShiftX1
@testY1Align:
    lda a:layerScrollState+16
    and #$000F
    bne @testX2Align
    stz z:centreShiftY1
@testX2Align:
    lda a:layerScrollState+32
    and #$000F
    bne @testY2Align
    stz z:centreShiftX2
@testY2Align:
    lda a:layerScrollState+48
    and #$000F
    bne @addX1
    stz z:centreShiftY2
@addX1:
    lda z:cameraX1
    clc
    adc z:centreShiftX1
    bpl @wrapX1High
    clc
    adc z:layer1PixelWidth
@wrapX1High:
    cmp z:layer1PixelWidth
    bcc @storeX1
    sbc z:layer1PixelWidth
@storeX1:
    sta a:.loword(cameraSaveState+CameraSaveState::cameraX1)
    lda z:cameraY1
    clc
    adc z:centreShiftY1
    bpl @wrapY1High
    clc
    adc z:layer1PixelHeight
@wrapY1High:
    cmp z:layer1PixelHeight
    bcc @storeY1
    sbc z:layer1PixelHeight
@storeY1:
    sta a:.loword(cameraSaveState+CameraSaveState::cameraY1)
    lda z:cameraX2
    clc
    adc z:centreShiftX2
    bpl @wrapX2High
    clc
    adc z:layer2PixelWidth
@wrapX2High:
    cmp z:layer2PixelWidth
    bcc @storeX2
    sbc z:layer2PixelWidth
@storeX2:
    sta a:.loword(cameraSaveState+CameraSaveState::cameraX2)
    lda z:cameraY2
    clc
    adc z:centreShiftY2
    bpl @wrapY2High
    clc
    adc z:layer2PixelHeight
@wrapY2High:
    cmp z:layer2PixelHeight
    bcc @storeY2
    sbc z:layer2PixelHeight
@storeY2:
    sta a:.loword(cameraSaveState+CameraSaveState::cameraY2)
    lda z:mapId
    sta a:.loword(cameraSaveState+CameraSaveState::mapId)
    sep #$20
    .a8
    lda a:.loword(actors+Actor::layerFlags),x
    sta a:.loword(cameraSaveState+CameraSaveState::layerFlags)
    ldx #$0000
    txy
@nextEntity:
    sep #$20
    lda a:.loword(entityTable+EntityRecord::state),x
    bpl @copyEntityState
    jsr Entity_StorePosition
@copyEntityState:
    lda a:.loword(entityTable+EntityRecord::placement),x
    sta a:.loword(cameraSaveState+CameraSaveState::entityPositions+SavedEntityPos::placement),y
    rep #$20
    .a16
    lda a:.loword(entityTable+EntityRecord::tileX),x
    sta a:.loword(cameraSaveState+CameraSaveState::entityPositions+SavedEntityPos::tileX),y
    txa
    clc
    adc #$0010
    tax
    iny
    iny
    iny
    cpy #$0090
    bcc @nextEntity
    plb
    rts

; Stores entity X's position from its actor (actorOffset): tileX / tileY (one word) = cell x
; (xPos / 16 & $7F) | cell y << 8, and placement bit 3 = the actor's layerFlags bit 7. Y preserved.
Entity_StorePosition:
    phy
    ldy a:.loword(entityTable+EntityRecord::actorOffset),x
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),y
    lsr a
    lsr a
    lsr a
    lsr a
    and #$007F
    sta z:entityCellX
    lda a:.loword(actors+Actor::yPos),y
    lsr a
    lsr a
    lsr a
    lsr a
    xba
    and #$7F00
    ora z:entityCellX
    sta a:.loword(entityTable+EntityRecord::tileX),x
    sep #$20
    .a8
    lda a:.loword(actors+Actor::layerFlags),y
    and #$80
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:entityLayerBit
    lda a:.loword(entityTable+EntityRecord::placement),x
    and #$F7
    ora z:entityLayerBit
    sta a:.loword(entityTable+EntityRecord::placement),x
    ply
    rts

; Far: copies the $100 bytes of cameraSaveBackup back to cameraSaveState, sets mapId from it and
; clears doorTargetY (word). RTL.
Camera_RestoreBackup:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    ldx #$00FE
@copyLoop:
    lda a:.loword(cameraSaveBackup),x
    sta a:.loword(cameraSaveState),x
    dex
    dex
    bpl @copyLoop
    lda a:.loword(cameraSaveState+CameraSaveState::mapId)
    sta z:mapId
    lda #$0000
    sta z:doorTargetY
    plb
    rtl

; Far: restores cameraX1/Y1/X2/Y2 from cameraSaveState and sets drawnX1/Y1/X2/Y2 to them rounded
; down to 16. RTL.
Camera_RestoreSaved:
    sep #$20
    .a8
    rep #$10
    .i16
    phb
    lda #$7E
    pha
    plb
    rep #$20
    .a16
    lda a:.loword(cameraSaveState+CameraSaveState::cameraX1)
    sta z:cameraX1
    and #$FFF0
    sta z:drawnX1
    lda a:.loword(cameraSaveState+CameraSaveState::cameraY1)
    sta z:cameraY1
    and #$FFF0
    sta z:drawnY1
    lda a:.loword(cameraSaveState+CameraSaveState::cameraX2)
    sta z:cameraX2
    and #$FFF0
    sta z:drawnX2
    lda a:.loword(cameraSaveState+CameraSaveState::cameraY2)
    sta z:cameraY2
    and #$FFF0
    sta z:drawnY2
    sep #$20
    .a8
    plb
    rtl
