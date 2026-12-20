; engine/engine_c1c8a9.s
; C1:C8A9-C1:D42A  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Gfx_ExpandTilesColorSet2, Character_LoadPalette8DIfCycling, Character_SetPaletteCycle
.export Actor_RestorePalettesOfY, Actor_ResetAttackIfActive, Actor_StopMotion, AnimScript_ExecCmdFar
.export Menu_CallAndApply, Oam_RemapSpritePalettes, Camera_SaveState, Camera_SaveStateAndBackup
.export Camera_RestoreBackup, Camera_RestoreSaved, Party_UpdateObjectContacts
.export Field_QueueActorSoundIfIdleFar

; Tile expander for colour set 2.
Gfx_ExpandTilesColorSet2:
    lda a:Tile3bpp::row0+1,y
    and a:Tile3bpp::row0+2,y
    .a8
    eor #$FF
    sta f:effectTileBuffer+17,x
    and a:Tile3bpp::row0,y
    sta f:effectTileBuffer,x
    lda a:Tile3bpp::row0+1,y
    eor #$FF
    sta f:effectTileBuffer+1,x
    lda a:Tile3bpp::row0+1,y
    eor a:Tile3bpp::row0+2,y
    sta f:effectTileBuffer+16,x
    lda a:Tile3bpp::row1+1,y
    and a:Tile3bpp::row1+2,y
    eor #$FF
    sta f:effectTileBuffer+19,x
    and a:Tile3bpp::row1,y
    sta f:effectTileBuffer+2,x
    lda a:Tile3bpp::row1+1,y
    eor #$FF
    sta f:effectTileBuffer+3,x
    lda a:Tile3bpp::row1+1,y
    eor a:Tile3bpp::row1+2,y
    sta f:effectTileBuffer+18,x
    lda a:Tile3bpp::row2+1,y
    and a:Tile3bpp::row2+2,y
    eor #$FF
    sta f:effectTileBuffer+21,x
    and a:Tile3bpp::row2,y
    sta f:effectTileBuffer+4,x
    lda a:Tile3bpp::row2+1,y
    eor #$FF
    sta f:effectTileBuffer+5,x
    lda a:Tile3bpp::row2+1,y
    eor a:Tile3bpp::row2+2,y
    sta f:effectTileBuffer+20,x
    lda a:Tile3bpp::row3+1,y
    and a:Tile3bpp::row3+2,y
    eor #$FF
    sta f:effectTileBuffer+23,x
    and a:Tile3bpp::row3,y
    sta f:effectTileBuffer+6,x
    lda a:Tile3bpp::row3+1,y
    eor #$FF
    sta f:effectTileBuffer+7,x
    lda a:Tile3bpp::row3+1,y
    eor a:Tile3bpp::row3+2,y
    sta f:effectTileBuffer+22,x
    lda a:Tile3bpp::row4+1,y
    and a:Tile3bpp::row4+2,y
    eor #$FF
    sta f:effectTileBuffer+25,x
    and a:Tile3bpp::row4,y
    sta f:effectTileBuffer+8,x
    lda a:Tile3bpp::row4+1,y
    eor #$FF
    sta f:effectTileBuffer+9,x
    lda a:Tile3bpp::row4+1,y
    eor a:Tile3bpp::row4+2,y
    sta f:effectTileBuffer+24,x
    lda a:Tile3bpp::row5+1,y
    and a:Tile3bpp::row5+2,y
    eor #$FF
    sta f:effectTileBuffer+27,x
    and a:Tile3bpp::row5,y
    sta f:effectTileBuffer+10,x
    lda a:Tile3bpp::row5+1,y
    eor #$FF
    sta f:effectTileBuffer+11,x
    lda a:Tile3bpp::row5+1,y
    eor a:Tile3bpp::row5+2,y
    sta f:effectTileBuffer+26,x
    lda a:Tile3bpp::row6+1,y
    and a:Tile3bpp::row6+2,y
    eor #$FF
    sta f:effectTileBuffer+29,x
    and a:Tile3bpp::row6,y
    sta f:effectTileBuffer+12,x
    lda a:Tile3bpp::row6+1,y
    eor #$FF
    sta f:effectTileBuffer+13,x
    lda a:Tile3bpp::row6+1,y
    eor a:Tile3bpp::row6+2,y
    sta f:effectTileBuffer+28,x
    lda a:Tile3bpp::row7+1,y
    and a:Tile3bpp::row7+2,y
    eor #$FF
    sta f:effectTileBuffer+31,x
    and a:Tile3bpp::row7,y
    sta f:effectTileBuffer+14,x
    lda a:Tile3bpp::row7+1,y
    eor #$FF
    sta f:effectTileBuffer+15,x
    lda a:Tile3bpp::row7+1,y
    eor a:Tile3bpp::row7+2,y
    sta f:effectTileBuffer+30,x
    rep #$20
    .a16
    txa
    clc
    adc #$0020
    tax
    tya
    clc
    adc #$0018
    tay
    sep #$20
    .a8
    dec z:expandTileCount
    beq @done
    brl Gfx_ExpandTilesColorSet2
@done:
    rts

; Called from Party_UpdateAttackGauge when the gauge step reaches $40: if the characters
; palette cycle is running ($100 bit 3), loads palette $8D instead and sets $100 = 8 (through
; Character_LoadCyclePalette). What palette $8D looks like on screen is not checked.
Character_LoadPalette8DIfCycling:
    lda a:.loword(actors+Actor::colorCycle),x
    .a8
    bit #$08
    bne @cycling
    rtl
@cycling:
    lda #$8D
    sta z:paletteLoadId
    lda #$08
    sta a:.loword(actors+Actor::colorCycle),x
    bra Character_LoadCyclePalette

; Starts or stops a character's palette cycle. In: carry clear = start (palette
; $57/$5A/$5D for characters 0/1/2 via z:$0C); carry set = stop and restore the
; palette if $100 bit 3 is set. Objects ($0600+) are ignored. Entered with jsl.
Character_SetPaletteCycle:
    bcc @start
    .i16
    cpx #$0600
    bcs @return
    lda a:.loword(actors+Actor::colorCycle),x
    .a8
    bit #$08
    beq @stopDone
    jsr Actor_RestorePalette
@stopDone:
    sep #$20
@return:
    rtl
@start:
    lda #$57
    cpx #$0000
    beq @havePalette
    lda #$5A
    cpx #$0200
    beq @havePalette
    lda #$5D
@havePalette:
    sta z:paletteLoadId
    lda #$CD
    pha
    and #$03
    inc a
    clc
    adc z:paletteLoadId
    sta a:.loword(actors+Actor::colorCycle+2),x
    lda z:paletteLoadId
    sta a:.loword(actors+Actor::colorCycle+1),x
    inc a
    sta a:.loword(actors+Actor::colorCycle+3),x
    pla
    and #$04
    lsr a
    lsr a
    ora #$88
    sta a:.loword(actors+Actor::colorCycle),x

; Shared tail: Actor_LoadPaletteById with palette id z:$0C, rtl.
Character_LoadCyclePalette:
    jsr Actor_LoadPaletteById
    sep #$20
    .a8
    rtl

; Actor_RestorePalettes for actor Y (keeps X and Y).
Actor_RestorePalettesOfY:
    phy
    phx
    tyx
    jsr Actor_RestorePalettes
    plx
    ply
    rts

; Resets the attack state when the action mode ($1C) bit 7 is set; skipped for
; objects in the $5C bit 7 mode.
Actor_ResetAttackIfActive:
    sep #$20
    .a8
    bit z:objectSetupMode
    bpl @testAttack
    .i16
    cpx #$0600
    bcs @done
@testAttack:
    lda a:.loword(actors+Actor::actionKind),x
    bpl @done
    jsr Actor_ResetAttackState
@done:
    rts

; Stops actor X: resets an active attack, restores palettes, clears zSpeed,
; $41, xSpeed, ySpeed, $13, $67 and sets $30 = $FF. Objects in the $5C bit 7
; mode only clear $100/$104. (Name proposed by name-a.)
Actor_StopMotion:
    sep #$20
    .a8
    bit z:objectSetupMode
    bpl @stopActor
    .i16
    cpx #$0600
    bcc @stopActor
    stz a:.loword(actors+Actor::colorCycle2),x
    stz a:.loword(actors+Actor::colorCycle),x
    rts
@stopActor:
    lda a:.loword(actors+Actor::actionKind),x
    bpl @testCharge
    jsr Actor_ResetAttackState
@testCharge:
    lda a:.loword(actors+Actor::chargeGauge),x
    ora a:.loword(actors+Actor::chargeGauge+1),x
    beq @restorePalettes
    jsr Actor_ResetAttackState
@restorePalettes:
    jsr Actor_RestorePalettes
    stz a:.loword(actors+Actor::zSpeed),x
    stz a:.loword(actors+Actor::animStepActive),x
    stz a:.loword(actors+Actor::xSpeed),x
    stz a:.loword(actors+Actor::ySpeed),x
    stz a:.loword(actors+19),x
    stz a:.loword(actors+103),x
    lda #$FF
    sta a:.loword(actors+Actor::animKey),x
    rts

; Restores the actor's palette when $100 bit 7 is set and reloads its base colour
; set when $104 bit 7 is set (objects in the $5C bit 7 mode skipped).
Actor_RestorePalettes:
    bit z:objectSetupMode
    bpl @testCycle
    .i16
    cpx #$0600
    bcs @testColorSet
@testCycle:
    lda a:.loword(actors+Actor::colorCycle),x
    bpl @testColorSet
    jsr Actor_RestorePalette
    sep #$20
    .a8
@testColorSet:
    lda a:.loword(actors+Actor::colorCycle2),x
    bpl @done
    lda a:.loword(actors+Actor::baseColorSet),x
    jsr Actor_LoadColorSet
    sep #$20
@done:
    rts

; Clears $1A/$1B and attackLevel, sets $1ED = (100 - agility) / 2 + 50, clears $63.
Actor_ResetAttackState:
    stz a:.loword(actors+Actor::chargeGauge),x
    stz a:.loword(actors+Actor::chargeGauge+1),x
    stz a:.loword(actors+Actor::attackLevel),x
    .a8
    lda #$64
    sec
    sbc a:.loword(actors+Actor::agility),x
    lsr a
    clc
    adc #$32
    sta a:.loword(actors+Actor::attackRecoveryTimer),x
    stz a:.loword(actors+99),x
    rts

; Not referenced: redraws the objects for the menu (Oam_RedrawObjectsForMenuFar), waits for NMI, runs
; a spell effect (Fx_RunSpellEffectFar with the caller's X and Y), clears OAM and waits for NMI again.
Unused_Spell_RunEffectOverMenu:
    phb
    phy
    phx
    jsl Oam_RedrawObjectsForMenuFar
    sep #$20
    .a8
    lda #$01
    sta z:nmiRequest
@waitRedrawNmi:
    bit z:nmiRequest
    bne @waitRedrawNmi
    rep #$20
    .a16
    plx
    ply
    phx
    jsl Fx_RunSpellEffectFar
    plx
    jsl Oam_ClearFar
    plb
    sep #$20
    .a8
    lda #$02
    sta z:nmiRequest
@waitClearNmi:
    bit z:nmiRequest
    bne @waitClearNmi
    rts

; Far (stub C1:8003): runs one animation-script command. In: A = command,
; stacked byte = operand, put in animCmdOperands. Sets D = $0000, DB = $7E; commands < $B0 go to
; AnimScript_ExecCmd1Byte, the rest to AnimScript_ExecCmd2Byte.
AnimScript_ExecCmdFar:
    php
    phd
    phb
    rep #$20
    .a16
    pha
    lda #$0000
    tcd
    sep #$20
    .a8
    lda #$7E
    pha
    plb
    pla
    sta z:animCmdOperands
    pla
    cmp #$B0
    bcs @twoByte
    jsl AnimScript_ExecCmd1Byte
    bra @done
@twoByte:
    jsl AnimScript_ExecCmd2Byte
@done:
    plb
    pld
    plp
    rtl

; Opens a menu from the field: remaps sprite palettes, waits for NMI, calls the
; menu (C2:C7DD) with paletteAltSource cleared and applies the result.
; In: X, Y = menu arguments (kept in menuArgX / menuArgY). Entered with jsl.
Menu_CallAndApply:
    rep #$20
    .a16
    stx z:menuArgX
    sty z:menuArgY
    phb
    jsr Menu_RemapSpritePalettes
    sep #$20
    .a8
    lda #$01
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
    jsr Menu_ApplyResult
    plb
    sep #$20
    lda #$06
    sta z:nmiRequest
@waitResultNmi:
    bit z:nmiRequest
    bne @waitResultNmi
    rtl

; Sets DB = $7E and falls into Oam_RemapSpritePalettes (restores DB on return).
Menu_RemapSpritePalettes:
    sep #$20
    .a8
    lda #$7E
    pha
    plb

; Remaps the palette bits of the sprites in the OAM buffer for the menu.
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
    lda a:oamBuffer+2,y
    and #$0E00
    bit z:paletteShiftMask
    bpl @clearHighPalette
    cmp #$0800
    bcs @skipSprite
    lda a:oamBuffer+2,y
    and #$F1FF
    ora #$0800
    bra @storeAttr
@clearHighPalette:
    cmp #$0800
    bcc @skipSprite
    lda a:oamBuffer+2,y
    and #$F1FF
@storeAttr:
    sta a:oamBuffer+2,y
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

; Far: saves the camera state and copies it to cameraSaveBackup.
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

; Builds cameraSaveState from the event actor's screen position (centred:
; -$80, -$70), aligned by $0A80/$0A90, plus the map id.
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
    sta a:.loword(cameraSaveState)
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
    sta a:.loword(cameraSaveState+2)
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
    sta a:.loword(cameraSaveState+4)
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
    sta a:.loword(cameraSaveState+6)
    lda z:mapId
    sta a:.loword(cameraSaveState+8)
    sep #$20
    .a8
    lda a:.loword(actors+Actor::layerFlags),x
    sta a:.loword(cameraSaveState+10)
    ldx #$0000
    txy
@nextEntity:
    sep #$20
    lda a:.loword(entityTable),x
    bpl @copyEntityState
    jsr Entity_StorePosition
@copyEntityState:
    lda a:.loword(entityTable+12),x
    sta a:.loword(cameraSaveState+114),y
    rep #$20
    .a16
    lda a:.loword(entityTable+10),x
    sta a:.loword(cameraSaveState+112),y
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

; Stores an entity's tile position ($C80A,x) and facing from its actor ($C802,x).
Entity_StorePosition:
    phy
    ldy a:.loword(entityTable+2),x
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
    sta a:.loword(entityTable+10),x
    sep #$20
    .a8
    lda a:.loword(actors+Actor::layerFlags),y
    and #$80
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:entityLayerBit
    lda a:.loword(entityTable+12),x
    and #$F7
    ora z:entityLayerBit
    sta a:.loword(entityTable+12),x
    ply
    rts

; Far: copies cameraSaveBackup back to cameraSaveState, sets mapId from it and
; clears doorTargetY.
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
    lda a:.loword(cameraSaveState+8)
    sta z:mapId
    lda #$0000
    sta z:doorTargetY
    plb
    rtl

; Far: restores cameraX1/Y1/X2/Y2 and drawnX1/Y1/X2/Y2 from cameraSaveState.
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
    lda a:.loword(cameraSaveState)
    sta z:cameraX1
    and #$FFF0
    sta z:drawnX1
    lda a:.loword(cameraSaveState+2)
    sta z:cameraY1
    and #$FFF0
    sta z:drawnY1
    lda a:.loword(cameraSaveState+4)
    sta z:cameraX2
    and #$FFF0
    sta z:drawnX2
    lda a:.loword(cameraSaveState+6)
    sta z:cameraY2
    and #$FFF0
    sta z:drawnY2
    sep #$20
    .a8
    plb
    rtl

; Per-frame contact tests between the characters and the objects. Skipped
; during map changes and party scripts; the $5C bit 7 mode uses C2:0015.
; Entered with jsl (Field_MoveActors).
Party_UpdateObjectContacts:
    rep #$20
    .a16
    lda z:layer1PixelWidth
    lsr a
    sta z:contactHalfWidth
    lda z:layer1PixelHeight
    lsr a
    sta z:contactHalfHeight
    stz z:contactEvent
    rep #$10
    .i16
    sep #$20
    .a8
    bit z:mapChangeState
    bmi @return
    bvs @return
    bit z:partyScriptControl
    bmi @return
    bit z:objectSetupMode
    bpl @normalMode
    jsl Setup_UpdateContactsFar
@return:
    rtl
@normalMode:
    lda a:.loword(eventFlags+1)
    lsr a
    bcs @return
    lda #$11
    sta z:contactCharacterBit
    ldx #$0000
    jsr Party_CheckCharacterContacts
    ldx #$0200
    jsr Party_CheckCharacterContacts
    ldx #$0400
    jsr Party_CheckCharacterContacts
    sep #$20
    lda z:eventState
    bne @done
    ldy z:contactEvent
    beq @done
    cpy #$8000
    ldx z:contactActor
    ldy z:contactObject
    stx z:eventTriggerActor
    sty z:eventOtherActor
    bcs @triggerEvent
    lda a:.loword(actors+Actor::facing),x
    cmp #$02
    bcc @oppositeVertical
    eor #$80
    bra @faceCharacter
@oppositeVertical:
    eor #$01
@faceCharacter:
    sta a:.loword(actors+Actor::facing),y
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(actors+Actor::xSpeed),y
    sta a:.loword(actors+Actor::zSpeed),y
@triggerEvent:
    rep #$20
    lda z:contactEvent
    and #$0FFF
    jsl Event_TriggerFar
@done:
    rtl

; Tests one character against the objects and the map (Party_StrikeMapTile).
Party_CheckCharacterContacts:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    bne @active
@return:
    rts
@active:
    bmi @return
    lda a:.loword(actors+Actor::displayFlags),x
    ora a:.loword(actors+Actor::status+1),x
    bmi @return
    bit z:mapEntityMode
    bmi @battleMap
    lda a:.loword(actors+Actor::controllerMask),x
    bne @controlled
    rts
@controlled:
    .i16
    ldy #$0600
@nextObjectNear:
    sep #$20
    lda a:.loword(actors+Actor::slotState),y
    beq @skipObjectNear
    bmi @skipObjectNear
    lda a:.loword(actors+Actor::layerFlags),x
    eor a:.loword(actors+Actor::layerFlags),y
    bmi @skipObjectNear
    and #$03
    cmp #$03
    beq @skipObjectNear
    jsr Party_TestObjectContactNear
@skipObjectNear:
    rep #$20
    .a16
    tya
    clc
    adc #$0200
    tay
    cmp #$1800
    bcc @nextObjectNear
    rts
@battleMap:
    lda z:pendingRowFlags
    bne @testObjects
    lda a:.loword(actors+Actor::weaponBoxSize),x
    beq @testObjects
    jsr Party_StrikeMapTile
@testObjects:
    sep #$20
    .a8
    lda #$11
    sta z:contactObjectBit
    ldy #$0600
@nextObject:
    sep #$20
    lda a:.loword(actors+Actor::slotState),y
    beq @skipObject
    bmi @skipObject
    lda a:.loword(actors+Actor::layerFlags),x
    eor a:.loword(actors+Actor::layerFlags),y
    bmi @skipObject
    and #$03
    cmp #$03
    beq @skipObject
    jsr Party_TestObjectContact
@skipObject:
    sep #$20
    asl z:contactObjectBit
    rep #$20
    .a16
    tya
    clc
    adc #$0200
    tay
    cmp #$0C00
    bcc @nextObject
    sep #$20
    .a8
    asl z:contactCharacterBit
    rts

; Tests a contact only when the actors are near each other. Falls into
; Party_TestObjectContact.
Party_TestObjectContactNear:
    rep #$20
    .a16
    lda #$000A
    sta z:contactRange
    bra Party_TestObjectContactInRange

; Tests the contact between a character and an object: distance, facing,
; weapon boxes; latches the contact bits.
Party_TestObjectContact:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::shadowSize),y
    and #$03
    asl a
    asl a
    clc
    adc #$0A
    sta z:contactRange
    stz z:contactRange+1

; Entry with the range already checked.
Party_TestObjectContactInRange:
    rep #$20
    .a16
    stz z:contactObjectSideX
    lda a:.loword(actors+Actor::xPos),x
    sec
    sbc a:.loword(actors+Actor::xPos),y
    bpl @testWrapX
    eor #$FFFF
    inc a
    inc z:contactObjectSideX
@testWrapX:
    cmp z:contactHalfWidth
    bcc @storeDistX
    eor #$FFFF
    sec
    adc z:layer1PixelWidth
    inc z:contactObjectSideX
@storeDistX:
    sta z:contactDistX
    cmp z:contactRange
    bcs @beyondRangeX
    lda #$0000
    bra @storeGapX
@beyondRangeX:
    sbc z:contactRange
    cmp #$0080
    bcc @storeGapX
    lda #$0080
@storeGapX:
    sta z:contactGapX
    lda a:.loword(actors+Actor::yPos),x
    sec
    sbc a:.loword(actors+Actor::yPos),y
    bpl @testWrapY
    eor #$FFFF
    inc a
    inc z:contactObjectSideY
@testWrapY:
    cmp z:contactHalfHeight
    bcc @storeDistY
    eor #$FFFF
    sec
    adc z:layer1PixelHeight
    inc z:contactObjectSideY
@storeDistY:
    sta z:contactDistY
    cmp #$0008
    bcs @beyondRangeY
    lda #$0000
    bra @storeGapY
@beyondRangeY:
    sbc #$0008
    cmp #$0080
    bcc @storeGapY
    lda #$0080
@storeGapY:
    sep #$20
    .a8
    sta z:contactGapY
    lsr z:contactObjectSideY
    ror z:contactObjectSideY
    lda z:contactObjectSideX
    lsr a
    ror a
    sta z:contactObjectSideX
    lsr a
    ora z:contactObjectSideY
    and #$C0
    .i16
    cpx #$0000
    bne @notCharacter0
    sta a:.loword(actors+82),y
    rep #$20
    .a16
    lda z:contactGapX
    sta a:.loword(actors+80),y
    bra @testGap
@notCharacter0:
    cpx #$0200
    bne @character2
    sta a:.loword(actors+85),y
    rep #$20
    lda z:contactGapX
    sta a:.loword(actors+83),y
    bra @testGap
@character2:
    sta a:.loword(actors+88),y
    rep #$20
    lda z:contactGapX
    sta a:.loword(actors+86),y
@testGap:
    sep #$20
    .a8
    lda z:contactGapX
    ora z:contactGapY
    bpl @inRange
@clearContactBits:
    phx
    pla
    pla
    bne @haveCharacterBit
    lda #$01
@haveCharacterBit:
    sta z:contactBitMask
    asl a
    asl a
    asl a
    ora z:contactBitMask
    eor #$FF
    and a:.loword(actors+78),y
    sta a:.loword(actors+78),y
    rts
@inRange:
    bit z:mapEntityMode
    bpl @testNear
    jsr Combat_TestWeaponBoxes
@testNear:
    sep #$20
    lda z:contactGapX
    cmp #$18
    bcs @clearContactBits
    lda z:contactGapY
    cmp #$18
    bcs @clearContactBits
    lda a:.loword(actors+63),y
    sta z:contactObjectFlags
    and #$70
    cmp #$10
    bne @testTouching
    lda a:.loword(actors+Actor::controllerMask),x
    beq @testTouching
    clc
    jsr Party_LatchContactBit
    bne @testTouching
    bra @recordEvent
@testTouching:
    lda z:contactGapX
    cmp #$08
    bcs @clearUpperBit
    lda z:contactGapY
    cmp #$08
    bcc @touching
@clearUpperBit:
    phx
    pla
    pla
    bne @haveUpperBit
    lda #$01
@haveUpperBit:
    asl a
    asl a
    asl a
    eor #$FF
    and a:.loword(actors+78),y
    sta a:.loword(actors+78),y
    rts
@touching:
    lda a:.loword(actors+Actor::facing),x
    cmp #$02
    bcs @facingSideways
    lda z:contactGapX
    bne @return
    lda z:contactGapY
    bra @testAlignment
@facingSideways:
    lda z:contactGapY
    bne @return
    lda z:contactGapX
@testAlignment:
    cmp #$03
    bcs @return
    lda z:contactObjectFlags
    and #$70
    cmp #$20
    beq @contactKind2
    cmp #$30
    bne @testSolid
    lda a:.loword(actors+Actor::facing),x
    cmp #$02
    bcc @oppositeVertical
    eor #$80
    bra @testFacingEachOther
@oppositeVertical:
    eor #$01
@testFacingEachOther:
    cmp a:.loword(actors+Actor::facing),y
    bne @blockMovement
    lda a:.loword(actors+Actor::controllerMask),x
    beq @testSolid
    jsr Party_TestFacingContact
    bne @testSolid
    beq @recordEvent
@contactKind2:
    lda a:.loword(actors+Actor::controllerMask),x
    beq @testSolid
    sec
    jsr Party_LatchContactBit
    bne @testSolid
@recordEvent:
    rep #$20
    .a16
    lda z:contactEvent
    bne @blockMovement
    lda a:.loword(actors+62),y
    and #$0FFF
    sta z:contactEvent
    sty z:contactObject
    stx z:contactActor
@return:
    rts
@testSolid:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::typeRecord+4),y
    bpl @return
    lda a:.loword(actors+Actor::height),x
    cmp #$18
    bcs @return
    lda a:.loword(actors+Actor::height),y
    cmp #$18
    bcs @return
    bit z:contactObjectFlags
    bpl @testOverlap
    cpy z:eventOtherActor
    beq @cannotPush
    lda a:.loword(actors+Actor::effectState),y
    bpl @testOverlap
@cannotPush:
    lda #$80
    trb z:contactObjectFlags
@testOverlap:
    lda z:contactGapX
    ora z:contactGapY
    beq @blockMovement
    lda z:contactObjectFlags
    bpl @return
    bmi @pushObject
@blockMovement:
    lda a:.loword(actors+Actor::xSpeed),x
    beq @blockY
    eor z:contactObjectSideX
    bpl @blockY
    lda z:contactObjectFlags
    and #$80
    ora #$01
    ora a:.loword(actors+Actor::moveOverride),x
    sta a:.loword(actors+Actor::moveOverride),x
    bit z:contactObjectFlags
    bpl @blockY
    lda a:.loword(actors+Actor::xSpeed),x
    and #$80
    ora #$01
    sta a:.loword(actors+58),y
    lda #$04
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@blockY:
    lda a:.loword(actors+Actor::ySpeed),x
    beq @objectBlockX
    eor z:contactObjectSideY
    bpl @objectBlockX
    lda z:contactObjectFlags
    and #$80
    ora #$02
    ora a:.loword(actors+Actor::moveOverride),x
    sta a:.loword(actors+Actor::moveOverride),x
    bit z:contactObjectFlags
    bpl @objectBlockX
    lda a:.loword(actors+Actor::ySpeed),x
    and #$80
    ora #$01
    sta a:.loword(actors+59),y
    lda #$08
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@objectBlockX:
    lda a:.loword(actors+Actor::xSpeed),y
    beq @objectBlockY
    eor z:contactObjectSideX
    bmi @objectBlockY
    lda #$01
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@objectBlockY:
    lda a:.loword(actors+Actor::ySpeed),y
    beq @done
    eor z:contactObjectSideY
    bmi @done
    lda #$02
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@done:
    rts
@pushObject:
    lda a:.loword(actors+Actor::xSpeed),x
    beq @pushObjectBlockX
    eor z:contactObjectSideX
    bpl @pushObjectBlockX
    eor z:contactObjectSideX
    and #$80
    ora #$01
    sta a:.loword(actors+58),y
    sta a:.loword(actors+58),x
    lda #$84
    ora a:.loword(actors+Actor::moveOverride),x
    sta a:.loword(actors+Actor::moveOverride),x
    lda #$04
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
    bra @pushY
@pushObjectBlockX:
    lda a:.loword(actors+Actor::xSpeed),y
    beq @pushY
    eor z:contactObjectSideX
    bmi @pushY
    lda #$01
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@pushY:
    lda a:.loword(actors+Actor::ySpeed),x
    beq @pushObjectBlockY
    eor z:contactObjectSideY
    bpl @pushObjectBlockY
    eor z:contactObjectSideY
    and #$80
    ora #$01
    sta a:.loword(actors+59),y
    sta a:.loword(actors+59),x
    lda #$88
    ora a:.loword(actors+Actor::moveOverride),x
    sta a:.loword(actors+Actor::moveOverride),x
    lda #$08
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
    bra @recordPusher
@pushObjectBlockY:
    lda a:.loword(actors+Actor::ySpeed),y
    beq @recordPusher
    eor z:contactObjectSideY
    bmi @recordPusher
    lda #$02
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@recordPusher:
    rep #$20
    .a16
    txa
    sta a:.loword(actors+91),y
    rts

; Tests whether character X faces object Y (facing +$10 against the signs of the
; distances in $06/$07). Not facing: returns A = 1 (Z clear). Facing: sets carry and
; falls into Party_LatchContactBit (latches the bit in the upper group, bits 3-5).
; Returns normally on every path.
Party_TestFacingContact:
    lda a:.loword(actors+Actor::facing),x
    bne @notFacing0
    bit z:contactObjectSideY
    bmi @notFacing
    bpl @facing
@notFacing0:
    .a8
    cmp #$02
    bcs @facingSideways
    bit z:contactObjectSideY
    bpl @notFacing
    bmi @facing
@facingSideways:
    bne @facing3
    bit z:contactObjectSideX
    bpl @notFacing
    bmi @facing
@facing3:
    bit z:contactObjectSideX
    bpl @facing
@notFacing:
    lda #$01
    rts
@facing:
    sec

; Latches character X's contact bit in object Y's +$4E. The character bit comes from
; X's high byte (phx / pla / pla with 8-bit A leaves A = X >> 8 = 0, 2, 4; 0 -> 1),
; shifted left 3 when carry is set. Out: A = 0 (Z set) when the bit was newly set,
; nonzero (Z clear) when it was already set. Returns normally: the phx / pla / pla
; pair only reads X, it does not drop the return address (an earlier comment said
; it did; corrected by review-a from the code and the relocation agent's runtime check).
Party_LatchContactBit:
    phx
    pla
    pla
    bne @haveCharacterBit
    .a8
    lda #$01
@haveCharacterBit:
    bcc @storeMask
    asl a
    asl a
    asl a
@storeMask:
    sta z:contactBitMask
    and a:.loword(actors+78),y
    bne @done
    lda z:contactBitMask
    ora a:.loword(actors+78),y
    sta a:.loword(actors+78),y
    lda #$00
@done:
    rts

; Tests actor X's weapon box ($C0/$C2) against actor Y's hurt box; on overlap
; queues sound $80 and records the hit (pendingHits).
Combat_TestWeaponBoxes:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::weaponBoxSize),x
    bne @hasWeaponBox
    brl @objectWeapon
@hasWeaponBox:
    sta z:boxBSize
    lda a:.loword(actors+Actor::weaponBoxOffset),x
    sta z:boxBOffset
    sep #$20
    .a8
    lda z:contactObjectBit
    and #$F0
    and a:.loword(actors+Actor::struckMask),x
    bne @testHurtBox
    rep #$20
    .a16
    lda a:.loword(actors+Actor::weaponBoxSize),y
    beq @testHurtBox
    sta z:boxASize
    lda a:.loword(actors+Actor::weaponBoxOffset),y
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @testHurtBox
    sep #$20
    .a8
    lda #$80
    jsr Field_QueueActorSoundIfIdle
    lda z:contactObjectBit
    and #$F0
    ora a:.loword(actors+Actor::struckMask),x
    sta a:.loword(actors+Actor::struckMask),x
@testHurtBox:
    sep #$20
    lda z:contactObjectBit
    and #$0F
    and a:.loword(actors+Actor::struckMask),x
    bne @testGuardBox
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hurtBoxSize),y
    beq @testGuardBox
    sta z:boxASize
    lda a:.loword(actors+Actor::hurtBoxOffset),y
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @testGuardBox
    sep #$20
    .a8
    lda #$01
    .i16
    cpx #$0000
    beq @recordHit
    inc a
    cpx #$0200
    beq @recordHit
    lda #$04
@recordHit:
    ora a:.loword(actors+Actor::pendingHits),y
    sta a:.loword(actors+Actor::pendingHits),y
    lda z:contactObjectBit
    and #$0F
    ora a:.loword(actors+Actor::struckMask),x
    sta a:.loword(actors+Actor::struckMask),x
@testGuardBox:
    sep #$20
    lda z:contactObjectBit
    and #$F0
    and a:.loword(actors+Actor::struckMask),x
    bne @objectWeapon
    rep #$20
    .a16
    lda a:.loword(actors+Actor::guardBoxSize),y
    beq @objectWeapon
    sta z:boxASize
    lda a:.loword(actors+Actor::guardBoxOffset),y
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @objectWeapon
    sep #$20
    .a8
    lda #$81
    jsr Field_QueueActorSoundIfIdle
    lda z:contactObjectBit
    and #$F0
    ora a:.loword(actors+Actor::struckMask),x
    sta a:.loword(actors+Actor::struckMask),x
@objectWeapon:
    rep #$20
    .a16
    lda z:contactObjectSideX
    eor #$8080
    sta z:contactObjectSideX
    lda a:.loword(actors+Actor::weaponBoxSize),y
    beq @done
    sta z:boxBSize
    lda a:.loword(actors+Actor::weaponBoxOffset),y
    sta z:boxBOffset
    sep #$20
    .a8
    lda z:contactCharacterBit
    and #$0F
    and a:.loword(actors+Actor::struckMask),y
    bne @testCharacterGuard
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hurtBoxSize),x
    beq @testCharacterGuard
    sta z:boxASize
    lda a:.loword(actors+Actor::hurtBoxOffset),x
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @testCharacterGuard
    sep #$20
    .a8
    lda #$01
    cpy #$0600
    beq @recordObjectHit
    inc a
    cpy #$0800
    beq @recordObjectHit
    lda #$04
@recordObjectHit:
    ora a:.loword(actors+Actor::pendingHits),x
    sta a:.loword(actors+Actor::pendingHits),x
    lda z:contactCharacterBit
    and #$0F
    ora a:.loword(actors+Actor::struckMask),y
    sta a:.loword(actors+Actor::struckMask),y
@testCharacterGuard:
    sep #$20
    lda z:contactCharacterBit
    and #$F0
    and a:.loword(actors+Actor::struckMask),y
    bne @done
    rep #$20
    .a16
    lda a:.loword(actors+Actor::guardBoxSize),x
    beq @done
    sta z:boxASize
    lda a:.loword(actors+Actor::guardBoxOffset),x
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @done
    sep #$20
    .a8
    lda #$81
    jsr Field_QueueActorSoundIfIdle
    lda z:contactCharacterBit
    and #$F0
    ora a:.loword(actors+Actor::struckMask),y
    sta a:.loword(actors+Actor::struckMask),y
@done:
    rep #$20
    .a16
    lda z:contactObjectSideX
    eor #$8080
    sta z:contactObjectSideX
    rts

; Queues sound A for the actor's screen position unless a sound is queued
; (queuedSound bit 7). Continues in Actor_ScreenXToPan.
Field_QueueActorSoundIfIdle:
    bit z:queuedSound
    bmi @busy
    sta z:queuedSound
    brl Actor_ScreenXToPan
@busy:
    rts

; Far: Field_QueueActorSoundIfIdle.
Field_QueueActorSoundIfIdleFar:
    jsr Field_QueueActorSoundIfIdle
    rtl

; Strikes the map tile under the character's weapon box: picks the test offset
; by fieldFramePhase and marks the row for redraw (pendingRowFlags/Offset).
Party_StrikeMapTile:
    rep #$30
    .a16
    .i16
    lda a:.loword(actors+Actor::weaponBoxOffset),x
    sta z:strikeOffsetX
    lda #$1010
    sta z:strikeBoxSize
    lda z:fieldFramePhase
    and #$000F
    beq @phase0
    dec a
    beq @phase1
    dec a
    beq @phase2
    dec a
    beq @phase3
    lda z:strikeBoxSize
    sep #$20
    .a8
    lsr a
    xba
    lsr a
    bra @addOffset
@phase3:
    rts
@phase0:
    lda z:strikeBoxSize
    sep #$20
    lsr a
    eor #$FF
    inc a
    xba
    lsr a
    eor #$FF
    inc a
    bra @addOffset
@phase1:
    lda z:strikeBoxSize
    sep #$20
    lsr a
    xba
    lsr a
    eor #$FF
    inc a
    bra @addOffset
@phase2:
    lda z:strikeBoxSize
    sep #$20
    lsr a
    eor #$FF
    inc a
    xba
    lsr a
@addOffset:
    clc
    adc z:strikeOffsetY
    sta z:strikeOffsetY
    xba
    clc
    adc z:strikeOffsetX
    sta z:strikeOffsetX
    lda #$7F
    sta z:strikeCellPtr+2
    sta z:strikeTileProps+2
    lda #$01
    sta z:pendingRowFlags
    lda a:.loword(actors+Actor::layerFlags),x
    ldy #$B800
    sty z:strikeTileProps
    ldy #$0000
    asl a
    bcc @storeCellPtr
    lda #$80
    sta z:pendingRowFlags
    ldy #$BC00
    sty z:strikeTileProps
    ldy #$4000
@storeCellPtr:
    sty z:strikeCellPtr
    lda z:strikeOffsetX
    bmi @negativeX
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(actors+Actor::xPos),x
    cmp z:layer1PixelWidth
    bcc @haveColumn
    sbc z:layer1PixelWidth
    bra @haveColumn
@negativeX:
    rep #$20
    ora #$FF00
    clc
    adc a:.loword(actors+Actor::xPos),x
    bpl @haveColumn
    clc
    adc z:layer1PixelWidth
@haveColumn:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:strikeColumn
    sep #$20
    .a8
    lda z:strikeOffsetY
    bmi @negativeY
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(actors+Actor::yPos),x
    cmp z:layer1PixelHeight
    bcc @haveRow
    sbc z:layer1PixelHeight
    bra @haveRow
@negativeY:
    rep #$20
    ora #$FF00
    clc
    adc a:.loword(actors+Actor::yPos),x
    bpl @haveRow
    clc
    adc z:layer1PixelHeight
@haveRow:
    sta z:strikeY
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:strikeColumn
    clc
    adc z:strikeCellPtr
    sta z:strikeCellPtr
    lda [strikeCellPtr]
    and #$00FF
    asl a
    asl a
    tay
    iny
    iny
    lda [strikeTileProps],y
    sep #$20
    .a8
    sta z:strikeTileAction
    and #$F0
    cmp #$C0
    beq @breakableTile
    cmp #$F0
    beq @eventTile
@jumpNoStrike:
    brl @noStrike
@eventTile:
    lda a:.loword(actors+Actor::controllerMask),x
    beq @jumpNoStrike
    lda z:contactEvent
    ora z:contactEvent+1
    bne @jumpNoStrike
    lda z:strikeTileAction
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
    ora #$8000
    sta z:contactEvent
    stx z:contactActor
    stz z:contactObject
    bra @noStrike
@breakableTile:
    lda z:strikeTileAction
    .a8
    and #$0F
    cmp #$08
    bcc @matchExact
    beq @action8
    cmp #$09
    beq @action9
    cmp #$0A
    beq @action10
    cmp #$0B
    beq @action11
    bra @noStrike
@action8:
    lda a:.loword(actors+104),x
    cmp #$01
    beq @breakTile
    cmp #$02
    beq @breakTile
    bne @noStrike
@action9:
    lda a:.loword(actors+104),x
    cmp #$03
    beq @breakTile
    cmp #$04
    beq @breakTile
    bne @noStrike
@action10:
    lda a:.loword(actors+104),x
    cmp #$05
    bcs @breakTile
    bcc @noStrike
@action11:
    lda a:.loword(actors+104),x
    cmp #$03
    bcc @breakTile
    bcs @noStrike
@matchExact:
    cmp a:.loword(actors+104),x
    bne @noStrike
@breakTile:
    xba
    sta [strikeCellPtr]
    pha
    lda z:pendingRowFlags
    asl a
    rep #$20
    .a16
    lda z:strikeY
    bcc @layer1Row
    sec
    sbc z:cameraY2
    bcs @storeRowOffset
    adc z:layer2PixelHeight
    bra @storeRowOffset
@layer1Row:
    sec
    sbc z:cameraY1
    bcs @storeRowOffset
    adc z:layer2PixelHeight
@storeRowOffset:
    sep #$20
    .a8
    sta z:pendingRowOffset
    pla
    cmp #$C1
    beq @done
    lda z:strikeTileAction
    and #$0F
    clc
    adc #$D8
    jsr Field_QueueActorSoundIfIdle
@done:
    rts
@noStrike:
    sep #$20
    stz z:pendingRowFlags
    rts
