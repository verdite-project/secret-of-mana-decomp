; field/doors.s
; C0:B9B6-C0:BCF3  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Door_FinishWalk, Door_StartTransition, Field_QueueActorSound
.export Field_QueueControlledActorSound, Field_ReturnToSavedMap, Field_RequestWorldMapLanding
.export Map_Load, Field_ClearDirectPage, Oam_HideUnused, Oam_BeginFrame

; mapChangeState bit 5 (a door walk, modes 1-4): when moveTimer of eventTriggerActor has run out,
; clears mapChangeState and doorWalkMode. In: D = 0. Out: index 16-bit.
Door_FinishWalk:
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda f:actors+Actor::moveTimer,x
    bne @walking
    stz z:mapChangeState
    stz z:doorWalkMode
@walking:
    rts

; Door transition by doorMode & DOOR_MODE_MASK, for eventTriggerActor (X):
; 0: doorMode |= DOOR_MODE_RESTART and jmp Fade_Out (the map change runs once the fade ends).
; Other modes set eventGatherPending ($80; $40 from mode 5 up).
; 1-4: doorWalkMode = mode, mapChangeState |= MAP_STATE_DOOR_WALK (Door_FinishWalk); moveTimer of X
; = $20 and all three party actors walk up / down / right / left; an actor already off screen
; (displayFlags bit 7, screen x or y >= $100) fades at once instead.
; 5-$0A: Door_QueueModeSound, the party walks up (ySpeed $82, moveTimer of X = $10), doorMode low
; bits = DOOR_MODE_RESTART, Fade_Out, then brl Door_ReplaceTilesAbove with the pattern from
; Door_QueueModeSound.
; $0B-$1D: doorWalkMode = mode, moveTimer of X = $18, doorMode low bits = DOOR_MODE_RESTART, the party
; walks up, down, down-left, up-right, down-right ($0B-$0F) or up-left, then jmp Fade_OutFast.
; DOOR_MODE_WAIT: waits for moveTimer of X, then as 0. (DOOR_MODE_RESTART is handled by
; Field_UpdateMapChange.) In: D = 0. Out: index 16-bit; A 8-bit, except 16-bit at the rts of the mode 1-4 walk.
Door_StartTransition:
    sep #$20
    .a8
    rep #$10
    .i16
    ldx z:eventTriggerActor
    lda z:doorMode
    and #DOOR_MODE_MASK
    bne @notFade
@fadeNow:
    sep #$20
    lda z:doorMode
    ora #DOOR_MODE_RESTART
    sta z:doorMode
    jmp Fade_Out
@notFade:
    pha
    lda #$80
    sta z:eventGatherPending
    pla
    cmp #DOOR_MODE_WAIT
    bne @notWait
    lda f:actors+Actor::moveTimer,x
    beq @fadeNow
    rts
@notWait:
    cmp #DOOR_MODE_TILES_FIRST
    bcs @notWalk
    sta z:doorWalkMode
    dec a
    sta z:doorWalkDirection
    lda #MAP_STATE_DOOR_WALK
    tsb z:mapChangeState
    lda f:actors+Actor::displayFlags,x
    bmi @offScreen
    rep #$20
    .a16
    lda f:actors+Actor::screenX,x
    cmp #$0100
    bcs @offScreen
    lda f:actors+Actor::screenY,x
    cmp #$0100
    bcc @setWalk
@offScreen:
    sep #$20
    .a8
    lda #$20
    sta f:actors+Actor::moveTimer,x
    bra @fadeNow
@setWalk:
    sep #$20
    ldy #$8200
    lda z:doorWalkDirection
    beq @startWalk
    ldy #$0200
    dec a
    beq @startWalk
    ldy #$0002
    dec a
    beq @startWalk
    ldy #$0082
@startWalk:
    lda #$20
    sta f:actors+Actor::moveTimer,x
    rep #$20
    .a16
    tya
    sta f:actors+Actor::xSpeed
    sta f:actors+1*.sizeof(Actor)+Actor::xSpeed
    sta f:actors+2*.sizeof(Actor)+Actor::xSpeed
    rts
@notWalk:
    lsr z:eventGatherPending
    .a8
    cmp #DOOR_MODE_DIAGONAL_FIRST
    bcs @diagonalWalk
    jsr Door_QueueModeSound
    xba
    pha
    lda #$82
    sta f:actors+Actor::ySpeed
    sta f:actors+1*.sizeof(Actor)+Actor::ySpeed
    sta f:actors+2*.sizeof(Actor)+Actor::ySpeed
    lda #$00
    sta f:actors+Actor::xSpeed
    sta f:actors+1*.sizeof(Actor)+Actor::xSpeed
    sta f:actors+2*.sizeof(Actor)+Actor::xSpeed
    lda #$10
    sta f:actors+Actor::moveTimer,x
    lda z:doorMode
    and #$FF^DOOR_MODE_MASK
    ora #DOOR_MODE_RESTART
    sta z:doorMode
    phx
    jsr Fade_Out
    plx
    pla
    brl Door_ReplaceTilesAbove
    .byte $60
@diagonalWalk:
    sta z:doorWalkMode
    pha
    lda #$18
    sta f:actors+Actor::moveTimer,x
    lda z:doorMode
    and #$FF^DOOR_MODE_MASK
    ora #DOOR_MODE_RESTART
    sta z:doorMode
    pla
    ldy #$8200
    cmp #$0B
    beq @setSpeeds
    ldy #$0200
    cmp #$0C
    beq @setSpeeds
    ldy #$0282
    cmp #$0D
    beq @setSpeeds
    ldy #$8202
    cmp #$0E
    beq @setSpeeds
    ldy #$0202
    cmp #$0F
    beq @setSpeeds
    ldy #$8282
@setSpeeds:
    rep #$20
    .a16
    tya
    sta f:actors+Actor::xSpeed
    sta f:actors+1*.sizeof(Actor)+Actor::xSpeed
    sta f:actors+2*.sizeof(Actor)+Actor::xSpeed
    jmp Fade_OutFast

; Door modes 5-$0A: queues sound $E8, $E9, $EA, $EB, $EB, $EC for actor X (other modes
; $EC) and returns B (high byte of A) = tile pattern for Door_ReplaceTilesAbove (0, 1, 2,
; 3, 0, 1). In: A = doorMode & $1F, 8-bit A, X = actor. Ends in Field_QueueActorSound.
Door_QueueModeSound:
    .a8
    cmp #$05
    beq @mode5
    cmp #$06
    beq @mode6
    cmp #$07
    beq @mode7
    cmp #$08
    beq @mode8
    cmp #$09
    beq @mode9
    lda #$01
    xba
    lda #$EC
    bra Field_QueueActorSound
@mode9:
    lda #$00
    xba
    lda #$EB
    bra Field_QueueActorSound
@mode8:
    lda #$03
    xba
    lda #$EB
    bra Field_QueueActorSound
@mode7:
    lda #$02
    xba
    lda #$EA
    bra Field_QueueActorSound
@mode6:
    lda #$01
    xba
    lda #$E9
    bra Field_QueueActorSound
@mode5:
    lda #$00
    xba
    lda #$E8

; Queues sound A in queuedSound with soundPan from the screen x of actor X (the high nibble of the
; low byte, in both nibbles; soundPanNibble keeps it). In: 8-bit A, X = actor offset. B is
; preserved; returns with rts.
Field_QueueActorSound:
    sta z:queuedSound
    lda f:actors+Actor::screenX,x
    .a8
    and #$F0
    sta a:soundPanNibble
    lsr a
    lsr a
    lsr a
    lsr a
    ora a:soundPanNibble
    sta a:soundPan
    rts

; Field_QueueActorSound, but only when actor X is driven by a controller
; (controllerMask >= 1). In: A = sound, 8-bit A.
Field_QueueControlledActorSound:
    pha
    lda f:actors+Actor::controllerMask,x
    .a8
    cmp #$01
    pla
    bcs Field_QueueActorSound
    rts

; Writes metatile $B2 (and / or $B6 one cell right) into the layer map (bank $7F, rows of $80 bytes)
; in the cell above actor X and $B3 / $B7 into the actor's own cell (layer 2 when layerFlags bit 7),
; then queues the row for redrawing (pendingRowFlags $41 / $C0, pendingRowOffset = actor y - camera y
; of that layer, wrapped, - 2). Pattern A: 0 = $B2/$B3, 1 = $B6/$B7, 2 = both side by side, 3 = both,
; one cell left. In: A = pattern, X = actor, 8-bit A, 16-bit index. DB = $7E inside, restored.
Door_ReplaceTilesAbove:
    phb
    pha
    .a8
    lda #$7E
    pha
    plb
    lda #$7F
    sta z:doorCellPtr+2
    lda #$41
    sta z:pendingRowFlags
    lda a:.loword(actors+Actor::layerFlags),x
    .i16
    ldy #$0000
    asl a
    bcc @setLayerBase
    lda #$C0
    sta z:pendingRowFlags
    ldy #$4000
@setLayerBase:
    sty z:doorLayerBase
    rep #$20
    .a16
    lda a:.loword(actors+Actor::xPos),x
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:doorColumn
    lda a:.loword(actors+Actor::yPos),x
    and #$0FF0
    asl a
    asl a
    asl a
    ora z:doorColumn
    clc
    adc z:doorLayerBase
    sec
    sbc #$0080
    sta z:doorCellPtr
    sep #$20
    .a8
    pla
    beq @firstPairOnly
    dec a
    beq @secondPairOnly
    dec a
    beq @bothPairs
    ldy z:doorCellPtr
    dey
    sty z:doorCellPtr
@bothPairs:
    ldy #$0001
    lda #$B2
    sta [doorCellPtr]
    lda #$B6
    sta [doorCellPtr],y
    ldy #$0080
    lda #$B3
    sta [doorCellPtr],y
    iny
    lda #$B7
    bra @storeLowerTile
@secondPairOnly:
    lda #$B6
    sta [doorCellPtr]
    ldy #$0080
    lda #$B7
    bra @storeLowerTile
@firstPairOnly:
    lda #$B2
    sta [doorCellPtr]
    ldy #$0080
    lda #$B3
@storeLowerTile:
    sta [doorCellPtr],y
    lda z:pendingRowFlags
    asl a
    rep #$20
    .a16
    lda a:.loword(actors+Actor::yPos),x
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
    adc z:layer1PixelHeight
@storeRowOffset:
    sep #$20
    .a8
    sec
    sbc #$02
    sta z:pendingRowOffset
    plb
    rts

; An actor stepped on a tile with attribute bit 4 (returnTileFlag, set by Party_MoveWithCollision):
; stops the three party actors, clears zSpeed of X, eventTriggerActor = X (when no event runs),
; Camera_RestoreBackup (mapId and camera from cameraSaveBackup), doorMode = $A0,
; mapChangeState = MAP_STATE_DOOR, mapChangeFlags = MAP_CHANGE_KEEP_CAMERA: the saved map is loaded
; again with the saved camera. In: X = actor offset, 16-bit index. Out: 8-bit A; rts.
Field_ReturnToSavedMap:
    rep #$20
    .a16
    lda #$0000
    sta f:actors+Actor::xSpeed
    sta f:actors+1*.sizeof(Actor)+Actor::xSpeed
    sta f:actors+2*.sizeof(Actor)+Actor::xSpeed
    sta f:actors+Actor::zSpeed,x
    sep #$20
    .a8
    lda z:eventState
    bne @restoreCamera
    stx z:eventTriggerActor
@restoreCamera:
    jsl Camera_RestoreBackup
    sep #$20
    lda #$A0
    sta z:doorMode
    lda #MAP_STATE_DOOR
    sta z:mapChangeState
    lda #MAP_CHANGE_KEEP_CAMERA
    sta z:mapChangeFlags
@return:
    rts

; Fade_OutFast, then mapChangeState = MAP_STATE_FLIGHT | MAP_STATE_FLIGHT_LANDING ($81):
; Field_UpdateMapChange then enters the world map in a landing spin (flightSpin $80) at the
; flightX/flightY the caller set (spot triggers $0D00+, Event_OpSystem 3/4). It does not load a
; field map. 16-bit A on entry, 8-bit A out; returns with rtl.
Field_RequestWorldMapLanding:
    jsr Fade_OutFast
    sep #$20
    .a8
    lda #MAP_STATE_FLIGHT|MAP_STATE_FLIGHT_LANDING
    sta z:mapChangeState
    rtl

; Loads map mapId: Map_InstallInterruptVectors, Map_LoadHeader, Map_BuildLayers,
; Map_ApplyDisplaySettingsFar, Map_SetBgRegistersFar, Map_ApplyScrollPresetFar, Party_InitForMap,
; Entity_LoadList, Hud_RebuildFar, Oam_Clear (oamUsedEnd = $200), Fade_Start (X = $0F00, Y = $0101),
; Field_InitDialogueWindowHdma; then dialogueRequests = 0, flightMode bits 0-3 cleared, BG1 scroll
; registers from bg1ScrollX/Y (low byte, high 0), bg3SceneState = mapChangeFlags &
; MAP_CHANGE_BG3_SCENE, IRQ position H $B8 / V $C4, SplitScreen_Setup when lastDoor is 0, and
; Stub_Combat_ClearTransientState.
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts (8-bit A and index).
Map_Load:
    jsr Map_InstallInterruptVectors
    jsr Map_LoadHeader
    jsr Map_BuildLayers
    jsl Map_ApplyDisplaySettingsFar
    jsl Map_SetBgRegistersFar
    jsl Map_ApplyScrollPresetFar
    jsl Party_InitForMap
    jsr Entity_LoadList
    jsl Hud_RebuildFar
    jsr Oam_Clear
    rep #$10
    .i16
    ldx #$0200
    stx a:oamUsedEnd
    ldx #$0F00
    ldy #$0101
    jsr Fade_Start
    jsl Field_InitDialogueWindowHdma
    sep #$20
    .a8
    stz a:dialogueRequests
    sep #$30
    .i8
    lda #$0F
    trb z:flightMode
    lda z:bg1ScrollX
    sta a:BG1HOFS
    stz a:BG1HOFS
    lda z:bg1ScrollY
    sta a:BG1VOFS
    stz a:BG1VOFS
    lda z:mapChangeFlags
    and #MAP_CHANGE_BG3_SCENE
    sta z:bg3SceneState
    lda #$B8
    sta a:HTIMEL
    stz a:HTIMEH
    lda #$C4
    sta a:VTIMEL
    stz a:VTIMEH
    lda a:lastDoor
    ora a:lastDoor+1
    bne @skipSplitScreen
    jsl SplitScreen_Setup
@skipSplitScreen:
    jsl Stub_Combat_ClearTransientState
    rts

; Copies the 8 bytes at Field_NmiTrampoline (the NMI and IRQ jml, Field_IrqTrampoline second) to
; nmiVector. The source is read with an absolute address: DB must be $00 (the bank-0 mirror of C0).
; Entered with A 16-bit, X/Y 8-bit (traced); returns with rts (8-bit A and index).
Map_InstallInterruptVectors:
    sep #$30
    .a8
    .i8
    ldx #$07
@copyLoop:
    lda a:.loword(Field_NmiTrampoline),x
    sta a:nmiVector,x
    dex
    bpl @copyLoop
    rts

; Data: jml Field_Nmi, copied to $0100.
Field_NmiTrampoline:
    .byte $5C
    .faraddr Field_Nmi

; Data: jml Field_Irq, copied to $0104.
Field_IrqTrampoline:
    .byte $5C
    .faraddr Field_Irq

; Clears direct page $02-$CF (words, from $CE down).
; Entered with A 8-bit, X/Y 8-bit (traced); returns with rts (16-bit A).
Field_ClearDirectPage:
    sep #$30
    .a8
    .i8
    ldx #$CE
    rep #$20
    .a16
    lda #$0000
@clearLoop:
    sta z:lowDirectPage,x
    dex
    dex
    bne @clearLoop
    rts

; Moves the OAM entries from oamIndex up to last frame's end (oamUsedEnd; at most entry $1FC, and
; always one: with oamIndex = $200, a full table, that store lands on the first two bytes of oamHighBuffer) off screen (x $FF, y $E0), then oamUsedEnd = oamIndex.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts.
Oam_HideUnused:
    rep #$30
    .a16
    .i16
    ldx z:oamIndex
    lda #$E0FF
@hideLoop:
    cpx a:oamUsedEnd
    bcs @last
    sta a:oamBuffer+OamEntry::posX,x
    inx
    inx
    inx
    inx
    cpx #$01FC
    bcc @hideLoop
@last:
    sta a:oamBuffer+OamEntry::posX,x
    lda z:oamIndex
    sta a:oamUsedEnd
    rts

; Starts the frame's sprite list: oamIndex = 0, oamHighBit = 1, oamHighIndex = 0, clears the
; high table (oamBuffer + $200 - $21F), and runs Fx_UpdateFieldEffectFar when event flag $F7 is set.
; Entered with A 16-bit, X/Y 16-bit (traced); returns with rts (8-bit A).
Oam_BeginFrame:
    rep #$30
    .a16
    .i16
    lda #$0001
    sta z:oamHighBit
    stz z:oamHighIndex
    stz z:oamIndex
    stz z:oamIndex+1
    ldx #$0200
@clearHighLoop:
    stz a:oamBuffer+OamEntry::posX,x
    inx
    inx
    cpx #$0220
    bcc @clearHighLoop
    sep #$20
    .a8
    lda f:eventFlags+247
    beq @done
    jsl Fx_UpdateFieldEffectFar
@done:
    rts
