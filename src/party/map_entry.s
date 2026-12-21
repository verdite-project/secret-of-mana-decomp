; party/map_entry.s
; C1:DC8F-C1:E0D7  (runs in bank $01)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_01"

.export Party_InitForMap, Actor_ReadGroundTileFar, Object_LoadTypeRecordFar, Object_LoadTypeRecord
.export Actor_LoadPaletteFar, Actor_LoadPalette

; Sets up the party when a map is entered (Map_Load): loads the speed table, fills tileStreamList with
; $CB00, clears weaponTrails, gives the three characters their stream pointers, frame/effect tile words
; (eor spritePaletteShift) and palette rows, runs Party_InitCharacter on each, sets their controllerMask,
; reads the ground under them, starts the walk-in and the AI of uncontrolled characters; with lastDoor = 0
; all three get displayFlags = $80. DB = $7E inside. RTL.
Party_InitForMap:
    jsl AnimScript_LoadSpeedTable
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    rep #$30
    .a16
    .i16
    lda #$CB00
    ldx #$03FE
@fillStreamList:
    sta a:tileStreamList,x
    dex
    dex
    bpl @fillStreamList
    ldx #$01FE
@clearTrails:
    stz a:.loword(weaponTrails+WeaponTrailSlot::records+WeaponTrail::kindAndDelay),x
    dex
    dex
    bpl @clearTrails
    rep #$20
    lda #$0C00
    sta a:.loword(actors+Actor::frameStreamPtr)
    lda #$0C20
    sta a:.loword(actors+$200+Actor::frameStreamPtr)
    lda #$0C40
    sta a:.loword(actors+$400+Actor::frameStreamPtr)
    lda #$0C60
    sta a:.loword(actors+Actor::effectStreamPtr)
    lda #$0CB0
    sta a:.loword(actors+$200+Actor::effectStreamPtr)
    lda #$0D00
    sta a:.loword(actors+$400+Actor::effectStreamPtr)
    lda #$23C0
    eor z:spritePaletteShift
    sta a:.loword(actors+Actor::frameTile)
    lda #$25C8
    eor z:spritePaletteShift
    sta a:.loword(actors+$200+Actor::frameTile)
    lda #$27E0
    eor z:spritePaletteShift
    sta a:.loword(actors+$400+Actor::frameTile)
    lda #$0144
    eor z:spritePaletteShift
    sta a:.loword(actors+Actor::effectTileWord)
    lda #$0168
    eor z:spritePaletteShift
    sta a:.loword(actors+$200+Actor::effectTileWord)
    lda #$018C
    eor z:spritePaletteShift
    sta a:.loword(actors+$400+Actor::effectTileWord)
    jsr Party_InitPaletteOffsets
    ldx #$0000
    jsr Party_InitCharacter
    ldx #$0200
    jsr Party_InitCharacter
    ldx #$0400
    jsr Party_InitCharacter
    sep #$20
    .a8
    lda #$08
    sta a:.loword(actors+30)
    lda #$04
    sta a:.loword(actors+542)
    lda #$00
    sta a:.loword(actors+1054)
    lda #$01
    jsr Party_FindControllerOfCharacter
    sta a:.loword(actors+Actor::controllerMask)
    lda #$02
    jsr Party_FindControllerOfCharacter
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::controllerMask)
    lda #$04
    jsr Party_FindControllerOfCharacter
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::controllerMask)
    jsr Party_ReadGroundTiles
    jsr Party_StartEntryWalk
    jsr Party_StartAiForUncontrolled
    rep #$20
    .a16
    lda a:lastDoor
    bne @done
    sep #$20
    .a8
    lda #$80
    sta a:.loword(actors+Actor::displayFlags)
    sta a:.loword(actors+$200+Actor::displayFlags)
    sta a:.loword(actors+$400+Actor::displayFlags)
@done:
    plb
    rtl

; Starts the party's entrance movement. With mapChangeFlags bit 0/1: hideTimer = $28 / $A8 for all three and
; the two characters other than eventTriggerActor walk left (xSpeed $82, moveTimer 8 and $12). Otherwise, with
; doorWalkMode set: mapChangeState = $20 and, for doorWalkMode 5+, Party_SetEntryWalkSpeeds; else a walk-in
; from the side given by doorMode bits 5-6 (when doorMode bit 7) or by the leader's facing (tail-jumps to
; Party_EnterFrom*). doorWalkMode 0: nothing. RTS.
Party_StartEntryWalk:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda z:mapChangeFlags
    and #MAP_CHANGE_BG3_SCENE
    bne @flagEntry
    lda z:doorWalkMode
    bne @walkIn
    rts
@walkIn:
    pha
    lda #MAP_STATE_DOOR_WALK
    sta z:mapChangeState
    pla
    cmp #$05
    bcs @entryKind
    lda z:doorMode
    bmi @doorDirection
    lda a:.loword(actors+Actor::facing),x
    bmi @fromRight
    beq @fromBottom
    lsr a
    bcs @fromTop
    bcc @fromLeft
@doorDirection:
    and #$60
    bne @testTop
@fromBottom:
    brl Party_EnterFromBottom
@testTop:
    cmp #$20
    bne @testLeft
@fromTop:
    brl Party_EnterFromTop
@testLeft:
    cmp #$40
    bne @fromRight
@fromLeft:
    brl Party_EnterFromLeft
@fromRight:
    brl Party_EnterFromRight
@entryKind:
    brl Party_SetEntryWalkSpeeds
@flagEntry:
    and #$02
    bne @flag2
    lda #$28
    bra @setHideTimer
@flag2:
    lda #$A8
@setHideTimer:
    sta a:.loword(actors+Actor::hideTimer)
    sta a:.loword(actors+$200+Actor::hideTimer)
    sta a:.loword(actors+$400+Actor::hideTimer)
    lda z:eventTriggerActor+1
    beq @leader0
    cmp #$02
    beq @leader1
    lda #$82
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    sta a:.loword(actors+Actor::xSpeed)
    lda #$08
    sta a:.loword(actors+Actor::moveTimer)
    lda #$12
    sta a:.loword(actors+$200+Actor::moveTimer)
    rts
@leader1:
    lda #$82
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    sta a:.loword(actors+Actor::xSpeed)
    lda #$08
    sta a:.loword(actors+Actor::moveTimer)
    lda #$12
    sta a:.loword(actors+$400+Actor::moveTimer)
    rts
@leader0:
    lda #$82
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    lda #$08
    sta a:.loword(actors+$400+Actor::moveTimer)
    lda #$12
    sta a:.loword(actors+$200+Actor::moveTimer)
    rts

; Starts the AI of every character no controller drives (Actor_StartAiIfUncontrolled on slots 0 and 1, then
; falls through into it with X = slot 2).
Party_StartAiForUncontrolled:
    rep #$10
    .i16
    ldx #$0000
    jsr Actor_StartAiIfUncontrolled
    ldx #$0200
    jsr Actor_StartAiIfUncontrolled
    ldx #$0400

; Starts the actor's AI (Ai_StartFar with A = typeId) if the slot is in use (slotState non-zero and
; positive) and controllerMask is 0. In: X = actor. RTS.
Actor_StartAiIfUncontrolled:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @done
    bmi @done
    lda a:.loword(actors+Actor::controllerMask),x
    bne @done
    lda a:.loword(actors+Actor::typeId),x
    jsl Ai_StartFar
@done:
    rts

; Walk-in modes 5 and up (from Party_StartEntryWalk; A = mode): sets the same xSpeed/ySpeed pair for
; all three characters ($0B up, $0C down, $0D left-down, $0E right-up, $0F right-down, any other
; left-up) and moveTimer = $0C. It does not go through Party_EnterFrom*.
Party_SetEntryWalkSpeeds:
    rep #$10
    .i16
    ldy #$8200
    .a8
    cmp #$0B
    beq @setVelocity
    ldy #$0200
    cmp #$0C
    beq @setVelocity
    ldy #$0282
    cmp #$0D
    beq @setVelocity
    ldy #$8202
    cmp #$0E
    beq @setVelocity
    ldy #$0202
    cmp #$0F
    beq @setVelocity
    ldy #$8282
@setVelocity:
    rep #$20
    .a16
    tya
    sta a:.loword(actors+Actor::xSpeed)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    sep #$20
    .a8
    lda #$0C
    sta a:.loword(actors+Actor::moveTimer)
    sta a:.loword(actors+$200+Actor::moveTimer)
    sta a:.loword(actors+$400+Actor::moveTimer)
    rts

; Entry from the top edge: puts the three characters at the top of the view (cameraY1, or cameraY2 when
; eventTriggerActor's layerFlags bit 7), walking down (speed word $0200); x unchanged. Branches into
; Party_SetEntryVelocity.
Party_EnterFromTop:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraY1
    bcc @storeY
    lda z:cameraY2
@storeY:
    sta a:.loword(actors+Actor::yPos)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::yPos)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::yPos)
    lda #$0200
    bra Party_SetEntryVelocity

; Entry from the bottom edge: puts the three characters at the view top + $E0 (wrapped at
; layer1PixelHeight), walking up (speed word $8200). Branches into Party_SetEntryVelocity.
Party_EnterFromBottom:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraY1
    bcc @addHeight
    lda z:cameraY2
@addHeight:
    clc
    adc #$00E0
    cmp z:layer1PixelHeight
    bcc @storeY
    sbc z:layer1PixelHeight
@storeY:
    sta a:.loword(actors+Actor::yPos)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::yPos)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::yPos)
    lda #$8200
    bra Party_SetEntryVelocity

; Entry from the left edge: puts the three characters at the left of the view (cameraX1 / cameraX2 by
; eventTriggerActor's layer), walking right (speed word $0002). Branches into Party_SetEntryVelocity.
Party_EnterFromLeft:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraX1
    bcc @storeX
    lda z:cameraX2
@storeX:
    sta a:.loword(actors+Actor::xPos)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xPos)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xPos)
    lda #$0002
    bra Party_SetEntryVelocity

; Entry from the right edge: puts the three characters at the view left + $100 (wrapped at
; layer1PixelWidth), walking left (speed word $0082); falls through into Party_SetEntryVelocity.
Party_EnterFromRight:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraX1
    bcc @addWidth
    lda z:cameraX2
@addWidth:
    clc
    adc #$0100
    cmp z:layer1PixelWidth
    bcc @storeX
    sbc z:layer1PixelWidth
@storeX:
    sta a:.loword(actors+Actor::xPos)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xPos)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xPos)
    lda #$0082

; Common tail of Party_EnterFrom*: In: A (16-bit) = speed word (low = xSpeed, high = ySpeed). Stores it
; for all three characters and sets their moveTimer = $24. RTS.
Party_SetEntryVelocity:
    sta a:.loword(actors+Actor::xSpeed)
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::xSpeed)
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::xSpeed)
    sep #$20
    .a8
    lda #$24
    sta a:.loword(actors+Actor::moveTimer)
    sta a:.loword(actors+$200+Actor::moveTimer)
    sta a:.loword(actors+$400+Actor::moveTimer)
    rts

; Finds the controller that drives character A.
; In: A (8-bit) = character bit. Out: A = bit of the controller whose controllerCharMask byte has
; it (1 / 2 / 4), 0 if none.
Party_FindControllerOfCharacter:
    bit z:controllerCharMask
    bne @controller0
    bit z:controllerCharMask+1
    bne @controller1
    bit z:controllerCharMask+2
    bne @controller2
    .a8
    lda #$00
    rts
@controller0:
    lda #$01
    rts
@controller1:
    lda #$02
    rts
@controller2:
    lda #$04
    rts

; Far entry of Actor_ReadGroundTile.
Actor_ReadGroundTileFar:
    jsr Actor_ReadGroundTile
    rtl

; Reads the ground tile under each of the three characters (Actor_ReadGroundTile on slots 0 and 1, then
; falls through into it with X = slot 2).
Party_ReadGroundTiles:
    rep #$10
    .i16
    ldx #$0000
    jsr Actor_ReadGroundTile
    ldx #$0200
    jsr Actor_ReadGroundTile
    ldx #$0400

; Reads the map tile under the actor: tile number from the layer tilemap at 7F:0000 (7F:4000 when
; layerFlags bit 7) at (xPos / 16, yPos / 16) in a 128-tile-wide map, then its 4-byte attribute entry
; in layer1TileProps (layer2TileProps): ORs attribute bits 0-1 into layerFlags, stores attribute byte 1 & 7 in
; groundAttr and the tile number in groundTile. In: X = actor. Y clobbered. RTS.
Actor_ReadGroundTile:
    rep #$30
    .a16
    .i16
    lda a:.loword(actors+Actor::xPos),x
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:groundColumn
    lda a:.loword(actors+Actor::yPos),x
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:groundColumn
    tay
    sep #$20
    .a8
    lda #$7F
    sta z:groundMapPtr+2
    sta z:groundPropsPtr+2
    lda a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    bcc @layer1
    lda #$4000
    sta z:groundMapPtr
    lda #$BC00
    sta z:groundPropsPtr
    bra @readTile
@layer1:
    lda #$0000
    sta z:groundMapPtr
    lda #$B800
    sta z:groundPropsPtr
@readTile:
    lda [groundMapPtr],y
    sta z:groundTileNumber
    and #$00FF
    asl a
    asl a
    tay
    lda [groundPropsPtr],y
    sep #$20
    .a8
    and #$03
    ora a:.loword(actors+Actor::layerFlags),x
    sta a:.loword(actors+Actor::layerFlags),x
    xba
    and #$07
    sta a:.loword(actors+Actor::groundAttr),x
    lda z:groundTileNumber
    sta a:.loword(actors+Actor::groundTile),x
    rts

; Gives the three characters their palette rows (paletteOffset $22 / $42 / $62) and colour set offsets
; (colorSetOffset 2 / $0C / $16), each with bit 7 flipped when spritePaletteShift is non-zero. RTS.
Party_InitPaletteOffsets:
    rep #$30
    .a16
    .i16
    lda #$0022
    ldy z:spritePaletteShift
    beq @storePaletteRows
    eor #$0080
@storePaletteRows:
    sta a:.loword(actors+Actor::paletteOffset)
    clc
    adc #$0020
    sta a:.loword(actors+1*.sizeof(Actor)+Actor::paletteOffset)
    clc
    adc #$0020
    sta a:.loword(actors+2*.sizeof(Actor)+Actor::paletteOffset)
    lda #$0002
    ldy z:spritePaletteShift
    beq @storeColorSets
    eor #$0080
@storeColorSets:
    sta a:.loword(actors+Actor::colorSetOffset)
    clc
    adc #$000A
    sta a:.loword(actors+$200+Actor::colorSetOffset)
    clc
    adc #$000A
    sta a:.loword(actors+$400+Actor::colorSetOffset)
    rts

; Far entry of Object_LoadTypeRecord.
Object_LoadTypeRecordFar:
    jsr Object_LoadTypeRecord
    rtl

; Copies the 16-byte type record of typeId from Ai_TypeTable into typeRecord and derives
; attackAnimTable (record word at +7), tileBase (record word 0 & $3FF, * $40) and tileBank ($D5 +
; bits 2-4 of record byte 1). In: X = actor. Y preserved; returns with 8-bit A. RTS.
Object_LoadTypeRecord:
    rep #$20
    .a16
    phy
    lda #$0008
    sta z:typeRecordWordsLeft
    lda a:.loword(actors+Actor::typeId),x
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    phx
    txy
    tax
@copyLoop:
    lda f:Ai_TypeTable,x
    sta a:.loword(actors+Actor::typeRecord),y
    inx
    inx
    iny
    iny
    dec z:typeRecordWordsLeft
    bne @copyLoop
    plx
    lda a:.loword(actors+Actor::typeRecord+7),x
    sta a:.loword(actors+Actor::attackAnimTable),x
    lda a:.loword(actors+Actor::typeRecord),x
    and #$03FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta a:.loword(actors+Actor::tileBase),x
    sep #$20
    .a8
    lda a:.loword(actors+Actor::typeRecord+1),x
    lsr a
    lsr a
    and #$07
    clc
    adc #$D5
    sta a:.loword(actors+Actor::tileBank),x
    ply
    rts

; Far entry of Actor_LoadPalette.
Actor_LoadPaletteFar:
    jsr Actor_LoadPalette
    rtl

; Loads the actor's sprite palette (15 colours of Pal_Sprites + id * 30) into its palette row of both
; spritePaletteShadow and spritePaletteCopy. The id is typeId (and colorCycle is cleared); for a
; character (slots 0-2) with status+1 bit 5 set it is $E7 + slot instead. In: X = actor.
; X and Y preserved; returns with 16-bit A. RTS.
Actor_LoadPalette:
    sep #$20
    .a8
    phy
    .i16
    cpx #3*.sizeof(Actor)
    bcs @typePalette
    lda a:.loword(actors+Actor::status+1),x
    bit #.hibyte(STATUS_POISONED)
    beq @typePalette
    phx
    pla
    pla
    lsr a
    clc
    adc #$E7
    bra @havePalette
@typePalette:
    lda a:.loword(actors+Actor::typeId),x
    stz a:.loword(actors+Actor::colorCycle),x
@havePalette:
    sta f:WRMPYA
    lda #$1E
    sta f:WRMPYB
    ldy a:.loword(actors+Actor::paletteOffset),x
    rep #$20
    .a16
    lda #$000F
    sta z:rowColoursLeft
    phx
    lda f:RDMPYL
    tax
@copyLoop:
    lda f:Pal_Sprites,x
    sta a:spritePaletteShadow,y
    sta a:.loword(spritePaletteCopy),y
    iny
    iny
    inx
    inx
    dec z:rowColoursLeft
    bne @copyLoop
    plx
    ply
    rts

; Sets up one character for the new map: palette (Actor_LoadPalette), type record, Actor_ClearMotionState,
; clears forcedAnimId and attackLevel, facing from doorMode bits 5-6 (when doorMode bit 7; 3 = $82),
; framePieceCount = 1, frameBank = $D2, layerFlags bit 7 from doorOnLayer2 (cameraSaveState layerFlags when
; mapChangeFlags bit 7), and places it at the view's left + $80, top + $72 (wrapped). In: X = actor. RTS.
Party_InitCharacter:
    jsr Actor_LoadPalette
    jsr Object_LoadTypeRecord
    jsl Actor_ClearMotionState
    sep #$20
    .a8
    stz a:.loword(actors+Actor::forcedAnimId),x
    stz a:.loword(actors+Actor::attackLevel),x
    lda z:doorMode
    bpl @setFrameBank
    asl a
    asl a
    rol a
    rol a
    and #$03
    cmp #$03
    bne @storeFacing
    lda #FACING_LEFT
@storeFacing:
    sta a:.loword(actors+Actor::facing),x
@setFrameBank:
    sep #$20
    lda #$01
    sta a:.loword(actors+Actor::framePieceCount),x
    lda #$D2
    sta a:.loword(actors+Actor::frameBank),x
    lda z:doorOnLayer2
    bit z:mapChangeFlags
    bpl @storeLayer
    lda a:.loword(cameraSaveState+CameraSaveState::layerFlags)
@storeLayer:
    and #$80
    sta a:.loword(actors+Actor::layerFlags),x
    asl a
    rep #$20
    .a16
    lda z:cameraX1
    ldy z:cameraY1
    bcc @addCentreX
    lda z:cameraX2
    ldy z:cameraY2
@addCentreX:
    clc
    adc #$0080
    cmp z:layer1PixelWidth
    bcc @storeX
    sbc z:layer1PixelWidth
@storeX:
    sta a:.loword(actors+Actor::xPos),x
    tya
    clc
    adc #$0072
    cmp z:layer1PixelHeight
    bcc @storeY
    sbc z:layer1PixelHeight
@storeY:
    sta a:.loword(actors+Actor::yPos),x
    rts
