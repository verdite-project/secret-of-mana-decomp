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
    beq @loc_C1C9F0
    brl Gfx_ExpandTilesColorSet2
@loc_C1C9F0:
    rts

; Called from Party_UpdateAttackGauge when the gauge step reaches $40: if the characters
; palette cycle is running ($100 bit 3), loads palette $8D instead and sets $100 = 8 (through
; Character_LoadCyclePalette). What palette $8D looks like on screen is not checked.
Character_LoadPalette8DIfCycling:
    lda a:.loword(actors+Actor::colorCycle),x
    .a8
    bit #$08
    bne @loc_C1C9F9
    rtl
@loc_C1C9F9:
    lda #$8D
    sta z:ram_7E000C
    lda #$08
    sta a:.loword(actors+Actor::colorCycle),x
    bra Character_LoadCyclePalette

; Starts or stops a character's palette cycle. In: carry clear = start (palette
; $57/$5A/$5D for characters 0/1/2 via z:$0C); carry set = stop and restore the
; palette if $100 bit 3 is set. Objects ($0600+) are ignored. Entered with jsl.
Character_SetPaletteCycle:
    bcc @loc_C1CA18
    .i16
    cpx #$0600
    bcs @loc_C1CA17
    lda a:.loword(actors+Actor::colorCycle),x
    .a8
    bit #$08
    beq @loc_C1CA15
    jsr Actor_RestorePalette
@loc_C1CA15:
    sep #$20
@loc_C1CA17:
    rtl
@loc_C1CA18:
    lda #$57
    cpx #$0000
    beq @loc_C1CA28
    lda #$5A
    cpx #$0200
    beq @loc_C1CA28
    lda #$5D
@loc_C1CA28:
    sta z:ram_7E000C
    lda #$CD
    pha
    and #$03
    inc a
    clc
    adc z:ram_7E000C
    sta a:.loword(actors+Actor::colorCycle+2),x
    lda z:ram_7E000C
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
    bpl @loc_C1CA63
    .i16
    cpx #$0600
    bcs @loc_C1CA6B
@loc_C1CA63:
    lda a:.loword(actors+Actor::actionKind),x
    bpl @loc_C1CA6B
    jsr Actor_ResetAttackState
@loc_C1CA6B:
    rts

; Stops actor X: resets an active attack, restores palettes, clears zSpeed,
; $41, xSpeed, ySpeed, $13, $67 and sets $30 = $FF. Objects in the $5C bit 7
; mode only clear $100/$104. (Name proposed by name-a.)
Actor_StopMotion:
    sep #$20
    .a8
    bit z:objectSetupMode
    bpl @loc_C1CA7E
    .i16
    cpx #$0600
    bcc @loc_C1CA7E
    stz a:.loword(actors+Actor::colorCycle2),x
    stz a:.loword(actors+Actor::colorCycle),x
    rts
@loc_C1CA7E:
    lda a:.loword(actors+Actor::actionKind),x
    bpl @loc_C1CA86
    jsr Actor_ResetAttackState
@loc_C1CA86:
    lda a:.loword(actors+Actor::chargeGauge),x
    ora a:.loword(actors+Actor::chargeGauge+1),x
    beq @loc_C1CA91
    jsr Actor_ResetAttackState
@loc_C1CA91:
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
    bpl @loc_C1CAB5
    .i16
    cpx #$0600
    bcs @loc_C1CABF
@loc_C1CAB5:
    lda a:.loword(actors+Actor::colorCycle),x
    bpl @loc_C1CABF
    jsr Actor_RestorePalette
    sep #$20
    .a8
@loc_C1CABF:
    lda a:.loword(actors+Actor::colorCycle2),x
    bpl @loc_C1CACC
    lda a:.loword(actors+Actor::baseColorSet),x
    jsr Actor_LoadColorSet
    sep #$20
@loc_C1CACC:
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

; Not referenced: redraws objects for the menu, waits for NMI, runs a spell
; effect (Fx_RunSpellEffectFar) and clears OAM. No name until a caller is found.
sub_C1CAE7:
    phb
    phy
    phx
    jsl Oam_RedrawObjectsForMenuFar
    sep #$20
    .a8
    lda #$01
    sta z:nmiRequest
@loc_C1CAF4:
    bit z:nmiRequest
    bne @loc_C1CAF4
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
@loc_C1CB0D:
    bit z:nmiRequest
    bne @loc_C1CB0D
    rts

; Far (stub C1:8003): runs one animation-script command. In: A = command,
; stacked byte = z:$0C operand. Sets D = $0000, DB = $7E; commands < $B0 go to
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
    sta z:ram_7E000C
    pla
    cmp #$B0
    bcs @loc_C1CB30
    jsl AnimScript_ExecCmd1Byte
    bra @loc_C1CB34
@loc_C1CB30:
    jsl AnimScript_ExecCmd2Byte
@loc_C1CB34:
    plb
    pld
    plp
    rtl

; Opens a menu from the field: remaps sprite palettes, waits for NMI, calls the
; menu (C2:C7DD) with paletteAltSource cleared and applies the result.
; In: X, Y = menu arguments (kept in z:$10/$12). Entered with jsl.
Menu_CallAndApply:
    rep #$20
    .a16
    stx z:ram_7E0010
    sty z:ram_7E0012
    phb
    jsr Menu_RemapSpritePalettes
    sep #$20
    .a8
    lda #$01
    sta z:nmiRequest
@loc_C1CB48:
    bit z:nmiRequest
    bne @loc_C1CB48
    lda z:paletteAltSource
    pha
    jsl Palette_SwapFadeCopy
    stz z:paletteAltSource
    rep #$10
    .i16
    ldx z:ram_7E0010
    ldy z:ram_7E0012
    lda #$00
    xba
    lda z:ram_7E0099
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
@loc_C1CB7D:
    bit z:nmiRequest
    bne @loc_C1CB7D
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
    sta z:ram_7E0000
@loc_C1CB99:
    lda a:oamBuffer+2,y
    and #$0E00
    bit z:ram_7E0000
    bpl @loc_C1CBB3
    cmp #$0800
    bcs @loc_C1CBC1
    lda a:oamBuffer+2,y
    and #$F1FF
    ora #$0800
    bra @loc_C1CBBE
@loc_C1CBB3:
    cmp #$0800
    bcc @loc_C1CBC1
    lda a:oamBuffer+2,y
    and #$F1FF
@loc_C1CBBE:
    sta a:oamBuffer+2,y
@loc_C1CBC1:
    iny
    iny
    iny
    iny
    cpy #$0200
    bcc @loc_C1CB99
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
@loc_C1CBDE:
    lda a:.loword(cameraSaveState),x
    sta a:.loword(cameraSaveBackup),x
    dex
    dex
    bpl @loc_C1CBDE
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
    sta z:ram_7E0000
    sta z:ram_7E0004
    lda a:.loword(actors+Actor::screenY),x
    sec
    sbc #$0070
    sta z:ram_7E0002
    sta z:ram_7E0006
    lda a:layerScrollState
    and #$000F
    bne @loc_C1CC17
    stz z:ram_7E0000
@loc_C1CC17:
    lda a:layerScrollState+16
    and #$000F
    bne @loc_C1CC21
    stz z:ram_7E0002
@loc_C1CC21:
    lda a:layerScrollState+32
    and #$000F
    bne @loc_C1CC2B
    stz z:ram_7E0004
@loc_C1CC2B:
    lda a:layerScrollState+48
    and #$000F
    bne @loc_C1CC35
    stz z:ram_7E0006
@loc_C1CC35:
    lda z:cameraX1
    clc
    adc z:ram_7E0000
    bpl @loc_C1CC3F
    clc
    adc z:layer1PixelWidth
@loc_C1CC3F:
    cmp z:layer1PixelWidth
    bcc @loc_C1CC45
    sbc z:layer1PixelWidth
@loc_C1CC45:
    sta a:.loword(cameraSaveState)
    lda z:cameraY1
    clc
    adc z:ram_7E0002
    bpl @loc_C1CC52
    clc
    adc z:layer1PixelHeight
@loc_C1CC52:
    cmp z:layer1PixelHeight
    bcc @loc_C1CC58
    sbc z:layer1PixelHeight
@loc_C1CC58:
    sta a:.loword(cameraSaveState+2)
    lda z:cameraX2
    clc
    adc z:ram_7E0004
    bpl @loc_C1CC65
    clc
    adc z:layer2PixelWidth
@loc_C1CC65:
    cmp z:layer2PixelWidth
    bcc @loc_C1CC6B
    sbc z:layer2PixelWidth
@loc_C1CC6B:
    sta a:.loword(cameraSaveState+4)
    lda z:cameraY2
    clc
    adc z:ram_7E0006
    bpl @loc_C1CC78
    clc
    adc z:layer2PixelHeight
@loc_C1CC78:
    cmp z:layer2PixelHeight
    bcc @loc_C1CC7E
    sbc z:layer2PixelHeight
@loc_C1CC7E:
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
    bpl @loc_C1CC9C
    jsr Entity_StorePosition
@loc_C1CC9C:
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
    sta z:ram_7E0000
    lda a:.loword(actors+Actor::yPos),y
    lsr a
    lsr a
    lsr a
    lsr a
    xba
    and #$7F00
    ora z:ram_7E0000
    sta a:.loword(entityTable+10),x
    sep #$20
    .a8
    lda a:.loword(actors+Actor::layerFlags),y
    and #$80
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:ram_7E0000
    lda a:.loword(entityTable+12),x
    and #$F7
    ora z:ram_7E0000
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
@loc_C1CD01:
    lda a:.loword(cameraSaveBackup),x
    sta a:.loword(cameraSaveState),x
    dex
    dex
    bpl @loc_C1CD01
    lda a:.loword(cameraSaveState+8)
    sta z:mapId
    lda #$0000
    sta z:doorTargetY
    plb
    rtl

; Far: restores cameraX/Y and drawnX/Y from cameraSaveState.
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
    bmi @loc_C1CD72
    bvs @loc_C1CD72
    bit z:partyScriptControl
    bmi @loc_C1CD72
    bit z:objectSetupMode
    bpl @loc_C1CD73
    jsl Setup_UpdateContactsFar
@loc_C1CD72:
    rtl
@loc_C1CD73:
    lda a:.loword(eventFlags+1)
    lsr a
    bcs @loc_C1CD72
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
    bne @loc_C1CDCC
    ldy z:contactEvent
    beq @loc_C1CDCC
    cpy #$8000
    ldx z:contactActor
    ldy z:contactObject
    stx z:eventTriggerActor
    sty z:eventOtherActor
    bcs @loc_C1CDC1
    lda a:.loword(actors+Actor::facing),x
    cmp #$02
    bcc @loc_C1CDB1
    eor #$80
    bra @loc_C1CDB3
@loc_C1CDB1:
    eor #$01
@loc_C1CDB3:
    sta a:.loword(actors+Actor::facing),y
    rep #$20
    .a16
    lda #$0000
    sta a:.loword(actors+Actor::xSpeed),y
    sta a:.loword(actors+Actor::zSpeed),y
@loc_C1CDC1:
    rep #$20
    lda z:contactEvent
    and #$0FFF
    jsl Event_TriggerFar
@loc_C1CDCC:
    rtl

; Tests one character against the objects and the map (Party_StrikeMapTile).
Party_CheckCharacterContacts:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    bne @loc_C1CDD5
@loc_C1CDD4:
    rts
@loc_C1CDD5:
    bmi @loc_C1CDD4
    lda a:.loword(actors+Actor::displayFlags),x
    ora a:.loword(actors+Actor::status+1),x
    bmi @loc_C1CDD4
    bit z:mapEntityMode
    bmi @battleMap
    lda a:.loword(actors+Actor::controllerMask),x
    bne @loc_C1CDE9
    rts
@loc_C1CDE9:
    .i16
    ldy #$0600
@loc_C1CDEC:
    sep #$20
    lda a:.loword(actors+Actor::slotState),y
    beq @loc_C1CE06
    bmi @loc_C1CE06
    lda a:.loword(actors+Actor::layerFlags),x
    eor a:.loword(actors+Actor::layerFlags),y
    bmi @loc_C1CE06
    and #$03
    cmp #$03
    beq @loc_C1CE06
    jsr Party_TestObjectContactNear
@loc_C1CE06:
    rep #$20
    .a16
    tya
    clc
    adc #$0200
    tay
    cmp #$1800
    bcc @loc_C1CDEC
    rts
@battleMap:
    lda z:pendingRowFlags
    bne @loc_C1CE20
    lda a:.loword(actors+Actor::weaponBoxSize),x
    beq @loc_C1CE20
    jsr Party_StrikeMapTile
@loc_C1CE20:
    sep #$20
    .a8
    lda #$11
    sta z:contactObjectBit
    ldy #$0600
@loc_C1CE29:
    sep #$20
    lda a:.loword(actors+Actor::slotState),y
    beq @loc_C1CE43
    bmi @loc_C1CE43
    lda a:.loword(actors+Actor::layerFlags),x
    eor a:.loword(actors+Actor::layerFlags),y
    bmi @loc_C1CE43
    and #$03
    cmp #$03
    beq @loc_C1CE43
    jsr Party_TestObjectContact
@loc_C1CE43:
    sep #$20
    asl z:contactObjectBit
    rep #$20
    .a16
    tya
    clc
    adc #$0200
    tay
    cmp #$0C00
    bcc @loc_C1CE29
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
    bpl @loc_C1CE85
    eor #$FFFF
    inc a
    inc z:contactObjectSideX
@loc_C1CE85:
    cmp z:contactHalfWidth
    bcc @loc_C1CE91
    eor #$FFFF
    sec
    adc z:layer1PixelWidth
    inc z:contactObjectSideX
@loc_C1CE91:
    sta z:contactDistX
    cmp z:contactRange
    bcs @loc_C1CE9C
    lda #$0000
    bra @loc_C1CEA6
@loc_C1CE9C:
    sbc z:contactRange
    cmp #$0080
    bcc @loc_C1CEA6
    lda #$0080
@loc_C1CEA6:
    sta z:contactGapX
    lda a:.loword(actors+Actor::yPos),x
    sec
    sbc a:.loword(actors+Actor::yPos),y
    bpl @loc_C1CEB7
    eor #$FFFF
    inc a
    inc z:contactObjectSideY
@loc_C1CEB7:
    cmp z:contactHalfHeight
    bcc @loc_C1CEC3
    eor #$FFFF
    sec
    adc z:layer1PixelHeight
    inc z:contactObjectSideY
@loc_C1CEC3:
    sta z:contactDistY
    cmp #$0008
    bcs @loc_C1CECF
    lda #$0000
    bra @loc_C1CEDA
@loc_C1CECF:
    sbc #$0008
    cmp #$0080
    bcc @loc_C1CEDA
    lda #$0080
@loc_C1CEDA:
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
    bne @loc_C1CEFE
    sta a:.loword(actors+82),y
    rep #$20
    .a16
    lda z:contactGapX
    sta a:.loword(actors+80),y
    bra @loc_C1CF19
@loc_C1CEFE:
    cpx #$0200
    bne @loc_C1CF0F
    sta a:.loword(actors+85),y
    rep #$20
    lda z:contactGapX
    sta a:.loword(actors+83),y
    bra @loc_C1CF19
@loc_C1CF0F:
    sta a:.loword(actors+88),y
    rep #$20
    lda z:contactGapX
    sta a:.loword(actors+86),y
@loc_C1CF19:
    sep #$20
    .a8
    lda z:contactGapX
    ora z:contactGapY
    bpl @loc_C1CF38
@loc_C1CF21:
    phx
    pla
    pla
    bne @loc_C1CF28
    lda #$01
@loc_C1CF28:
    sta z:contactBitMask
    asl a
    asl a
    asl a
    ora z:contactBitMask
    eor #$FF
    and a:.loword(actors+78),y
    sta a:.loword(actors+78),y
    rts
@loc_C1CF38:
    bit z:mapEntityMode
    bpl @loc_C1CF3F
    jsr Combat_TestWeaponBoxes
@loc_C1CF3F:
    sep #$20
    lda z:contactGapX
    cmp #$18
    bcs @loc_C1CF21
    lda z:contactGapY
    cmp #$18
    bcs @loc_C1CF21
    lda a:.loword(actors+63),y
    sta z:contactObjectFlags
    and #$70
    cmp #$10
    bne @loc_C1CF65
    lda a:.loword(actors+Actor::controllerMask),x
    beq @loc_C1CF65
    clc
    jsr Party_LatchContactBit
    bne @loc_C1CF65
    bra @loc_C1CFD2
@loc_C1CF65:
    lda z:contactGapX
    cmp #$08
    bcs @loc_C1CF71
    lda z:contactGapY
    cmp #$08
    bcc @loc_C1CF84
@loc_C1CF71:
    phx
    pla
    pla
    bne @loc_C1CF78
    lda #$01
@loc_C1CF78:
    asl a
    asl a
    asl a
    eor #$FF
    and a:.loword(actors+78),y
    sta a:.loword(actors+78),y
    rts
@loc_C1CF84:
    lda a:.loword(actors+Actor::facing),x
    cmp #$02
    bcs @loc_C1CF93
    lda z:contactGapX
    bne @loc_C1CFE4
    lda z:contactGapY
    bra @loc_C1CF99
@loc_C1CF93:
    lda z:contactGapY
    bne @loc_C1CFE4
    lda z:contactGapX
@loc_C1CF99:
    cmp #$03
    bcs @loc_C1CFE4
    lda z:contactObjectFlags
    and #$70
    cmp #$20
    beq @loc_C1CFC7
    cmp #$30
    bne @loc_C1CFE5
    lda a:.loword(actors+Actor::facing),x
    cmp #$02
    bcc @loc_C1CFB4
    eor #$80
    bra @loc_C1CFB6
@loc_C1CFB4:
    eor #$01
@loc_C1CFB6:
    cmp a:.loword(actors+Actor::facing),y
    bne @loc_C1D017
    lda a:.loword(actors+Actor::controllerMask),x
    beq @loc_C1CFE5
    jsr Party_TestFacingContact
    bne @loc_C1CFE5
    beq @loc_C1CFD2
@loc_C1CFC7:
    lda a:.loword(actors+Actor::controllerMask),x
    beq @loc_C1CFE5
    sec
    jsr Party_LatchContactBit
    bne @loc_C1CFE5
@loc_C1CFD2:
    rep #$20
    .a16
    lda z:contactEvent
    bne @loc_C1D017
    lda a:.loword(actors+62),y
    and #$0FFF
    sta z:contactEvent
    sty z:contactObject
    stx z:contactActor
@loc_C1CFE4:
    rts
@loc_C1CFE5:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::typeRecord+4),y
    bpl @loc_C1CFE4
    lda a:.loword(actors+Actor::height),x
    cmp #$18
    bcs @loc_C1CFE4
    lda a:.loword(actors+Actor::height),y
    cmp #$18
    bcs @loc_C1CFE4
    bit z:contactObjectFlags
    bpl @loc_C1D00B
    cpy z:eventOtherActor
    beq @loc_C1D007
    lda a:.loword(actors+Actor::effectState),y
    bpl @loc_C1D00B
@loc_C1D007:
    lda #$80
    trb z:contactObjectFlags
@loc_C1D00B:
    lda z:contactGapX
    ora z:contactGapY
    beq @loc_C1D017
    lda z:contactObjectFlags
    bpl @loc_C1CFE4
    bmi @loc_C1D090
@loc_C1D017:
    lda a:.loword(actors+Actor::xSpeed),x
    beq @loc_C1D042
    eor z:contactObjectSideX
    bpl @loc_C1D042
    lda z:contactObjectFlags
    and #$80
    ora #$01
    ora a:.loword(actors+Actor::moveOverride),x
    sta a:.loword(actors+Actor::moveOverride),x
    bit z:contactObjectFlags
    bpl @loc_C1D042
    lda a:.loword(actors+Actor::xSpeed),x
    and #$80
    ora #$01
    sta a:.loword(actors+58),y
    lda #$04
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@loc_C1D042:
    lda a:.loword(actors+Actor::ySpeed),x
    beq @loc_C1D06D
    eor z:contactObjectSideY
    bpl @loc_C1D06D
    lda z:contactObjectFlags
    and #$80
    ora #$02
    ora a:.loword(actors+Actor::moveOverride),x
    sta a:.loword(actors+Actor::moveOverride),x
    bit z:contactObjectFlags
    bpl @loc_C1D06D
    lda a:.loword(actors+Actor::ySpeed),x
    and #$80
    ora #$01
    sta a:.loword(actors+59),y
    lda #$08
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@loc_C1D06D:
    lda a:.loword(actors+Actor::xSpeed),y
    beq @loc_C1D07E
    eor z:contactObjectSideX
    bmi @loc_C1D07E
    lda #$01
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@loc_C1D07E:
    lda a:.loword(actors+Actor::ySpeed),y
    beq @loc_C1D08F
    eor z:contactObjectSideY
    bmi @loc_C1D08F
    lda #$02
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@loc_C1D08F:
    rts
@loc_C1D090:
    lda a:.loword(actors+Actor::xSpeed),x
    beq @loc_C1D0B7
    eor z:contactObjectSideX
    bpl @loc_C1D0B7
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
    bra @loc_C1D0C8
@loc_C1D0B7:
    lda a:.loword(actors+Actor::xSpeed),y
    beq @loc_C1D0C8
    eor z:contactObjectSideX
    bmi @loc_C1D0C8
    lda #$01
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@loc_C1D0C8:
    lda a:.loword(actors+Actor::ySpeed),x
    beq @loc_C1D0EF
    eor z:contactObjectSideY
    bpl @loc_C1D0EF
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
    bra @loc_C1D100
@loc_C1D0EF:
    lda a:.loword(actors+Actor::ySpeed),y
    beq @loc_C1D100
    eor z:contactObjectSideY
    bmi @loc_C1D100
    lda #$02
    ora a:.loword(actors+Actor::moveOverride),y
    sta a:.loword(actors+Actor::moveOverride),y
@loc_C1D100:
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
    bne @loc_C1D112
    bit z:contactObjectSideY
    bmi @loc_C1D128
    bpl @loc_C1D12B
@loc_C1D112:
    .a8
    cmp #$02
    bcs @loc_C1D11C
    bit z:contactObjectSideY
    bpl @loc_C1D128
    bmi @loc_C1D12B
@loc_C1D11C:
    bne @loc_C1D124
    bit z:contactObjectSideX
    bpl @loc_C1D128
    bmi @loc_C1D12B
@loc_C1D124:
    bit z:contactObjectSideX
    bpl @loc_C1D12B
@loc_C1D128:
    lda #$01
    rts
@loc_C1D12B:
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
    bne @loc_C1D133
    .a8
    lda #$01
@loc_C1D133:
    bcc @loc_C1D138
    asl a
    asl a
    asl a
@loc_C1D138:
    sta z:contactBitMask
    and a:.loword(actors+78),y
    bne @loc_C1D149
    lda z:contactBitMask
    ora a:.loword(actors+78),y
    sta a:.loword(actors+78),y
    lda #$00
@loc_C1D149:
    rts

; Tests actor X's weapon box ($C0/$C2) against actor Y's hurt box; on overlap
; queues sound $80 and records the hit (pendingHits).
Combat_TestWeaponBoxes:
    rep #$20
    .a16
    lda a:.loword(actors+Actor::weaponBoxSize),x
    bne @loc_C1D154
    brl @loc_C1D1F8
@loc_C1D154:
    sta z:boxBSize
    lda a:.loword(actors+Actor::weaponBoxOffset),x
    sta z:boxBOffset
    sep #$20
    .a8
    lda z:contactObjectBit
    and #$F0
    and a:.loword(actors+Actor::struckMask),x
    bne @loc_C1D18A
    rep #$20
    .a16
    lda a:.loword(actors+Actor::weaponBoxSize),y
    beq @loc_C1D18A
    sta z:boxASize
    lda a:.loword(actors+Actor::weaponBoxOffset),y
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @loc_C1D18A
    sep #$20
    .a8
    lda #$80
    jsr Field_QueueActorSoundIfIdle
    lda z:contactObjectBit
    and #$F0
    ora a:.loword(actors+Actor::struckMask),x
    sta a:.loword(actors+Actor::struckMask),x
@loc_C1D18A:
    sep #$20
    lda z:contactObjectBit
    and #$0F
    and a:.loword(actors+Actor::struckMask),x
    bne @loc_C1D1C9
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hurtBoxSize),y
    beq @loc_C1D1C9
    sta z:boxASize
    lda a:.loword(actors+Actor::hurtBoxOffset),y
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @loc_C1D1C9
    sep #$20
    .a8
    lda #$01
    .i16
    cpx #$0000
    beq @loc_C1D1B9
    inc a
    cpx #$0200
    beq @loc_C1D1B9
    lda #$04
@loc_C1D1B9:
    ora a:.loword(actors+Actor::pendingHits),y
    sta a:.loword(actors+Actor::pendingHits),y
    lda z:contactObjectBit
    and #$0F
    ora a:.loword(actors+Actor::struckMask),x
    sta a:.loword(actors+Actor::struckMask),x
@loc_C1D1C9:
    sep #$20
    lda z:contactObjectBit
    and #$F0
    and a:.loword(actors+Actor::struckMask),x
    bne @loc_C1D1F8
    rep #$20
    .a16
    lda a:.loword(actors+Actor::guardBoxSize),y
    beq @loc_C1D1F8
    sta z:boxASize
    lda a:.loword(actors+Actor::guardBoxOffset),y
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @loc_C1D1F8
    sep #$20
    .a8
    lda #$81
    jsr Field_QueueActorSoundIfIdle
    lda z:contactObjectBit
    and #$F0
    ora a:.loword(actors+Actor::struckMask),x
    sta a:.loword(actors+Actor::struckMask),x
@loc_C1D1F8:
    rep #$20
    .a16
    lda z:contactObjectSideX
    eor #$8080
    sta z:contactObjectSideX
    lda a:.loword(actors+Actor::weaponBoxSize),y
    beq @loc_C1D27B
    sta z:boxBSize
    lda a:.loword(actors+Actor::weaponBoxOffset),y
    sta z:boxBOffset
    sep #$20
    .a8
    lda z:contactCharacterBit
    and #$0F
    and a:.loword(actors+Actor::struckMask),y
    bne @loc_C1D24C
    rep #$20
    .a16
    lda a:.loword(actors+Actor::hurtBoxSize),x
    beq @loc_C1D24C
    sta z:boxASize
    lda a:.loword(actors+Actor::hurtBoxOffset),x
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @loc_C1D24C
    sep #$20
    .a8
    lda #$01
    cpy #$0600
    beq @loc_C1D23C
    inc a
    cpy #$0800
    beq @loc_C1D23C
    lda #$04
@loc_C1D23C:
    ora a:.loword(actors+Actor::pendingHits),x
    sta a:.loword(actors+Actor::pendingHits),x
    lda z:contactCharacterBit
    and #$0F
    ora a:.loword(actors+Actor::struckMask),y
    sta a:.loword(actors+Actor::struckMask),y
@loc_C1D24C:
    sep #$20
    lda z:contactCharacterBit
    and #$F0
    and a:.loword(actors+Actor::struckMask),y
    bne @loc_C1D27B
    rep #$20
    .a16
    lda a:.loword(actors+Actor::guardBoxSize),x
    beq @loc_C1D27B
    sta z:boxASize
    lda a:.loword(actors+Actor::guardBoxOffset),x
    sta z:boxAOffset
    jsr Collision_TestBoxOverlap
    bcs @loc_C1D27B
    sep #$20
    .a8
    lda #$81
    jsr Field_QueueActorSoundIfIdle
    lda z:contactCharacterBit
    and #$F0
    ora a:.loword(actors+Actor::struckMask),y
    sta a:.loword(actors+Actor::struckMask),y
@loc_C1D27B:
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
    bmi @loc_C1D28E
    sta z:queuedSound
    brl Actor_ScreenXToPan
@loc_C1D28E:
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
    beq @loc_C1D2B9
    dec a
    beq @loc_C1D2C8
    dec a
    beq @loc_C1D2D4
    dec a
    beq @loc_C1D2B8
    lda z:strikeBoxSize
    sep #$20
    .a8
    lsr a
    xba
    lsr a
    bra @loc_C1D2DE
@loc_C1D2B8:
    rts
@loc_C1D2B9:
    lda z:strikeBoxSize
    sep #$20
    lsr a
    eor #$FF
    inc a
    xba
    lsr a
    eor #$FF
    inc a
    bra @loc_C1D2DE
@loc_C1D2C8:
    lda z:strikeBoxSize
    sep #$20
    lsr a
    xba
    lsr a
    eor #$FF
    inc a
    bra @loc_C1D2DE
@loc_C1D2D4:
    lda z:strikeBoxSize
    sep #$20
    lsr a
    eor #$FF
    inc a
    xba
    lsr a
@loc_C1D2DE:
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
    bcc @loc_C1D30D
    lda #$80
    sta z:pendingRowFlags
    ldy #$BC00
    sty z:strikeTileProps
    ldy #$4000
@loc_C1D30D:
    sty z:strikeCellPtr
    lda z:strikeOffsetX
    bmi @loc_C1D324
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(actors+Actor::xPos),x
    cmp z:layer1PixelWidth
    bcc @loc_C1D332
    sbc z:layer1PixelWidth
    bra @loc_C1D332
@loc_C1D324:
    rep #$20
    ora #$FF00
    clc
    adc a:.loword(actors+Actor::xPos),x
    bpl @loc_C1D332
    clc
    adc z:layer1PixelWidth
@loc_C1D332:
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:strikeColumn
    sep #$20
    .a8
    lda z:strikeOffsetY
    bmi @loc_C1D34F
    rep #$20
    .a16
    and #$00FF
    clc
    adc a:.loword(actors+Actor::yPos),x
    cmp z:layer1PixelHeight
    bcc @loc_C1D35D
    sbc z:layer1PixelHeight
    bra @loc_C1D35D
@loc_C1D34F:
    rep #$20
    ora #$FF00
    clc
    adc a:.loword(actors+Actor::yPos),x
    bpl @loc_C1D35D
    clc
    adc z:layer1PixelHeight
@loc_C1D35D:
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
    beq @loc_C1D3AB
    cmp #$F0
    beq @loc_C1D389
@loc_C1D386:
    brl @loc_C1D425
@loc_C1D389:
    lda a:.loword(actors+Actor::controllerMask),x
    beq @loc_C1D386
    lda z:contactEvent
    ora z:contactEvent+1
    bne @loc_C1D386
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
    bra @loc_C1D425
@loc_C1D3AB:
    lda z:strikeTileAction
    .a8
    and #$0F
    cmp #$08
    bcc @loc_C1D3EF
    beq @loc_C1D3C3
    cmp #$09
    beq @loc_C1D3D0
    cmp #$0A
    beq @loc_C1D3DD
    cmp #$0B
    beq @loc_C1D3E6
    bra @loc_C1D425
@loc_C1D3C3:
    lda a:.loword(actors+104),x
    cmp #$01
    beq @loc_C1D3F4
    cmp #$02
    beq @loc_C1D3F4
    bne @loc_C1D425
@loc_C1D3D0:
    lda a:.loword(actors+104),x
    cmp #$03
    beq @loc_C1D3F4
    cmp #$04
    beq @loc_C1D3F4
    bne @loc_C1D425
@loc_C1D3DD:
    lda a:.loword(actors+104),x
    cmp #$05
    bcs @loc_C1D3F4
    bcc @loc_C1D425
@loc_C1D3E6:
    lda a:.loword(actors+104),x
    cmp #$03
    bcc @loc_C1D3F4
    bcs @loc_C1D425
@loc_C1D3EF:
    cmp a:.loword(actors+104),x
    bne @loc_C1D425
@loc_C1D3F4:
    xba
    sta [strikeCellPtr]
    pha
    lda z:pendingRowFlags
    asl a
    rep #$20
    .a16
    lda z:strikeY
    bcc @loc_C1D40A
    sec
    sbc z:cameraY2
    bcs @loc_C1D411
    adc z:layer2PixelHeight
    bra @loc_C1D411
@loc_C1D40A:
    sec
    sbc z:cameraY1
    bcs @loc_C1D411
    adc z:layer2PixelHeight
@loc_C1D411:
    sep #$20
    .a8
    sta z:pendingRowOffset
    pla
    cmp #$C1
    beq @loc_C1D424
    lda z:strikeTileAction
    and #$0F
    clc
    adc #$D8
    jsr Field_QueueActorSoundIfIdle
@loc_C1D424:
    rts
@loc_C1D425:
    sep #$20
    stz z:pendingRowFlags
    rts
