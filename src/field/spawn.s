; field/spawn.s
; C0:DCDC-C0:E1A2  (runs in bank $00)
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_00"

.export Entity_LoadList, Entity_InitPaletteAndMonsterFar, Entity_SpawnScrolledIn
.export Entity_RemoveObject, Entity_InitMonsterFar

; Loads the map's entity list (Map_Load): entityCount = entityListCount (hangs for ever when it
; is 49 or more), record bank from entityListPointer+2, then Object_ClearAll, Entity_CopyList and
; Entity_SpawnInitial. Sets DB = $7E for the duration.
Entity_LoadList:
    sep #$20
    .a8
    phb
    lda #$7E
    pha
    plb
    lda a:.loword(entityListCount)
    sta z:entityCount
@hangIfTooMany:
    cmp #$31
    bcs @hangIfTooMany
    lda a:.loword(entityListPointer+2)
    sta z:entityRecordPtr+2
    jsr Object_ClearAll
    jsr Entity_CopyList
    jsr Entity_SpawnInitial
    plb
    rts

; Copies entityCount 8-byte entity records (entityRecordPtr, set by Object_ClearAll) into the
; 16-byte entityTable entries (Entity_CopyRecord). When mapChangeFlags bit 7 was set (it is
; cleared here) the positions saved in cameraSaveState's entityPositions (3 bytes per entity,
; all 48) replace the entries' tileX / tileY / placement.
Entity_CopyList:
    rep #$10
    .i16
    sep #$20
    .a8
    ldx #$0000
    stz z:entityScanIndex
    lda z:entityCount
    sta z:entityRecordsLeft
    bne @copyLoop
    lda #$80
    trb z:mapChangeFlags
    rts
@copyLoop:
    jsr Entity_CopyRecord
    rep #$20
    .a16
    lda z:entityRecordPtr
    clc
    adc #$0008
    sta z:entityRecordPtr
    txa
    clc
    adc #$0010
    tax
    sep #$20
    .a8
    dec z:entityRecordsLeft
    bne @copyLoop
    lda #$80
    trb z:mapChangeFlags
    bne @restorePositions
    rts
@restorePositions:
    rep #$20
    .a16
    ldx #$0000
    txy
@restoreLoop:
    lda a:.loword(cameraSaveState+CameraSaveState::entityPositions+SavedEntityPos::tileX),y
    sta a:.loword(entityTable+EntityRecord::tileX),x
    sep #$20
    .a8
    lda a:.loword(cameraSaveState+CameraSaveState::entityPositions+SavedEntityPos::placement),y
    sta a:.loword(entityTable+EntityRecord::placement),x
    rep #$20
    .a16
    txa
    clc
    adc #$0010
    tax
    iny
    iny
    iny
    cpy #$0090
    bcc @restoreLoop
    rts

; Copies one 8-byte record from [entityRecordPtr] into EntityRecord flagIndex..event of the
; entityTable entry at X, sets flags = bit 7 of the record's y byte | (bit 7 of its x byte) >> 1,
; and state = 1 (present, not spawned).
; In: X = entityTable offset. A 16-bit inside.
Entity_CopyRecord:
    .i16
    ldy #$0000
    rep #$20
    .a16
    lda [entityRecordPtr],y
    sta a:.loword(entityTable+EntityRecord::flagIndex),x
    iny
    iny
    lda [entityRecordPtr],y
    sta a:.loword(entityTable+EntityRecord::tileX),x
    pha
    iny
    iny
    lda [entityRecordPtr],y
    sta a:.loword(entityTable+EntityRecord::placement),x
    iny
    iny
    lda [entityRecordPtr],y
    sta a:.loword(entityTable+EntityRecord::event),x
    pla
    sep #$20
    .a8
    lsr a
    sta z:entityXFlagBit
    xba
    and #$80
    ora z:entityXFlagBit
    and #$C0
    sta a:.loword(entityTable+EntityRecord::flags),x
    lda #$01
    sta a:.loword(entityTable+EntityRecord::state),x
    rts

; Initial spawn at map load: for each object slot (3-11, or 3-5 in mapEntityMode bit 7) sets the
; spawn window (Entity_SetSpawnWindow) and scans the whole list from entry 0 for an entity to put
; in it (Entity_FindSpawnable). Stops early once objectSetupMode bit 7 (a set-up object ran).
Entity_SpawnInitial:
    sep #$20
    .a8
    .i16
    ldx #$0600
    sep #$20
    lda z:mapEntityMode
    asl a
    lda #$09
    bcc @setSlotCount
    lda #$03
@setSlotCount:
    ldy #$0000
@nextSlot:
    pha
    lda z:entityCount
    sta z:entityScanLeft
    phy
    jsr Entity_SetSpawnWindow
    jsr Entity_FindSpawnable
    rep #$20
    .a16
    ply
    txa
    clc
    adc #.sizeof(Actor)
    tax
    sep #$20
    .a8
    pla
    bit z:objectSetupMode
    bmi @done
    dec a
    bne @nextSlot
@done:
    rts

; Scans entityTable from entry Y for an entity that may spawn into actor slot X: stops at an empty
; entry (state 0), skips spawned ones (state bit 7), tries the rest (Entity_TrySpawn), at most
; entityScanLeft entries and not past entry 48. In: X = actor slot, Y = entityTable offset.
; Out: carry set = spawned (Y = its entry), clear = none; running off entry 48 also returns set.
Entity_FindSpawnable:
    sep #$20
    .a8
    lda a:.loword(entityTable+EntityRecord::state),y
    beq @noneLeft
    bmi @nextEntity
    jsr Entity_TrySpawn
    bcc @nextEntity
    rts
@noneLeft:
    clc
    rts
@nextEntity:
    sep #$20
    dec z:entityScanLeft
    beq @noneLeft
    rep #$20
    .a16
    tya
    clc
    adc #$0010
    tay
    cmp #$0300
    bcc Entity_FindSpawnable
    rts

; Tries to spawn entity Y into actor slot X. The entity's flag condition must hold
; (Entity_CheckFlagCondition) and, unless its flags bit 6, it must be inside the spawn window
; (Entity_IsInWindow). Types $57-$7F are set-up objects: objectSetupMode = $80, setupSpawnX/Y =
; tile x/y * 16, Setup_RunMapObjectsFar runs the type's script. Other types fill actor X:
; slotState 1, a previous offscreen occupant's position saved (Entity_SavePosition), fields
; +$02-$61 cleared, spawnPlacement / spawnTypeId / objectEvent = the entry's placement / typeId /
; event, then typeId, frameBank ($D2 when type bit 7, else $D3), type record, position tile * 16 + 4,
; facing and layer from spawnPlacement, entity links (entityOffset, the entry's actorOffset,
; state = $81). Normally it then sets palette bits from spawnPlacement, Entity_SetSpritePriority and
; Ai_StartFar; in mapEntityMode bit 7 it calls Entity_SetSpritePriority and falls through into
; Entity_InitPaletteAndMonster (palette, monster stats, AI). Out: carry set = spawned, clear = not.
Entity_TrySpawn:
    sep #$20
    .a8
    lda a:.loword(entityTable+EntityRecord::flags),y
    and #$40
    beq @windowed
    jsl Entity_CheckFlagCondition
    bcs @spawn
    bcc @noSpawn
@windowed:
    jsl Entity_CheckFlagCondition
    bcc @noSpawn
    jsr Entity_IsInWindow
    bcs @spawn
@noSpawn:
    rts
@spawn:
    sep #$20
    lda a:.loword(entityTable+EntityRecord::typeId),y
    cmp #$57
    bcc @normalObject
    cmp #$80
    bcs @normalObject
    lda #$80
    sta z:objectSetupMode
    rep #$20
    .a16
    lda a:.loword(entityTable+EntityRecord::tileX),y
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:setupSpawnX
    lda a:.loword(entityTable+EntityRecord::tileY),y
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:setupSpawnY
    lda a:.loword(entityTable+EntityRecord::typeId),y
    and #$00FF
    jsl Setup_RunMapObjectsFar
    sep #$20
    .a8
    sec
    rts
@normalObject:
    lda #SLOT_ACTIVE
    sta a:.loword(actors+Actor::slotState),x
    stz a:.loword(actors+Actor::slotState+1),x
    lda a:.loword(actors+Actor::offscreen),x
    beq @clearRecord
    jsr Entity_SavePosition
@clearRecord:
    rep #$20
    .a16
    phx
    phy
    .i16
    ldy #$0030
@clearLoop:
    stz a:.loword(actors+Actor::xPos),x
    inx
    inx
    dey
    bne @clearLoop
    ply
    plx
    lda a:.loword(entityTable+EntityRecord::event),y
    sta a:.loword(actors+Actor::objectEvent),x
    lda a:.loword(entityTable+EntityRecord::placement),y
    sta a:.loword(actors+Actor::spawnPlacement),x
    sep #$20
    .a8
    stz a:.loword(actors+Actor::height),x
    stz a:.loword(actors+Actor::effectState),x
    stz a:.loword(actors+Actor::weaponTrailActive),x
    stz a:.loword(actors+Actor::baseColorSet),x
    stz a:.loword(actors+Actor::colorCycle),x
    stz a:.loword(actors+Actor::colorCycle2),x
    stz a:.loword(actors+Actor::pendingSpellHit),x
    xba
    sta a:.loword(actors+Actor::typeId),x
    asl a
    lda #$D2
    bcs @setFrameBank
    inc a
@setFrameBank:
    sta a:.loword(actors+Actor::frameBank),x
    lda #$00
    sta a:.loword(actors+Actor::framePieceCount),x
    jsl Object_LoadTypeRecordFar
    rep #$20
    .a16
    lda f:Anim_FrameListPointers+32
    sta a:.loword(actors+Actor::animListPtr),x
    lda a:.loword(entityTable+EntityRecord::tileX),y
    and #$007F
    asl a
    sec
    rol a
    asl a
    asl a
    sta a:.loword(actors+Actor::xPos),x
    lda a:.loword(entityTable+EntityRecord::tileY),y
    and #$007F
    asl a
    sec
    rol a
    asl a
    asl a
    sta a:.loword(actors+Actor::yPos),x
    tya
    sta a:.loword(actors+Actor::entityOffset),x
    txa
    sta a:.loword(entityTable+EntityRecord::actorOffset),y
    sep #$20
    .a8
    lda a:.loword(entityTable+EntityRecord::flags),y
    sta a:.loword(actors+Actor::entityFlags),x
    lda #$81
    sta a:.loword(entityTable+EntityRecord::state),y
    lda a:.loword(actors+Actor::spawnPlacement),x
    pha
    asl a
    asl a
    asl a
    asl a
    and #$80
    sta a:.loword(actors+Actor::layerFlags),x
    pla
    pha
    asl a
    rol a
    rol a
    and #$03
    cmp #$03
    bne @testFaceLeft
    lda #$02
    bra @storeFacing
@testFaceLeft:
    cmp #$02
    bne @storeFacing
    lda #FACING_LEFT
@storeFacing:
    sta a:.loword(actors+Actor::facing),x
    lda a:.loword(actors+Actor::typeRecord+1),x
    and #$20
    beq @initAnim
    lda #FACING_UP
    sta a:.loword(actors+Actor::facing),x
@initAnim:
    lda #$00
    sta a:.loword(actors+Actor::animId),x
    lda #ANIM_KEY_RESTART
    sta a:.loword(actors+Actor::animKey),x
    pla
    bit z:mapEntityMode
    bpl @setPalette
    brl @initPaletteAndMonster
@setPalette:
    and #$30
    lsr a
    lsr a
    lsr a
    sta z:oamAttrBits
    lda a:.loword(actors+Actor::oamAttr),x
    and #$F9
    ora z:oamAttrBits
    sta a:.loword(actors+Actor::oamAttr),x
    and #$0E
    asl a
    asl a
    asl a
    asl a
    rep #$20
    .a16
    and #$00FF
    inc a
    inc a
    sta a:.loword(actors+Actor::paletteOffset),x
    jsr Entity_SetSpritePriority
    rep #$10
    phx
    sep #$20
    .a8
    lda a:.loword(actors+Actor::spawnTypeId),x
    jsl Ai_StartFar
    plx
    sec
    rts
@initPaletteAndMonster:
    jsr Entity_SetSpritePriority

; Actor_LoadPaletteFar, then Entity_InitMonster (stats, weapon graphics, AI) for actor X.
; Out: carry set; X = effectActor (see Entity_InitMonster).
Entity_InitPaletteAndMonster:
    jsl Actor_LoadPaletteFar
    jsr Entity_InitMonster
    sec
    rts

; Far entry of Entity_InitPaletteAndMonster. RTL.
Entity_InitPaletteAndMonsterFar:
    jsr Entity_InitPaletteAndMonster
    rtl

; Sets the OAM priority bits (oamAttr bits 4-5) of actor X from spawnPlacement bits 0-2: values 4-7 give
; priority (value & 3); values 0-3 give priority 2, then Actor_ReadGroundTileFar.
Entity_SetSpritePriority:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::spawnPlacement),x
    and #$07
    cmp #$04
    bcs @priorityFromFlags
    lda #$20
    lda a:.loword(actors+Actor::oamAttr),x
    and #$CF
    ora #$20
    sta a:.loword(actors+Actor::oamAttr),x
    jsl Actor_ReadGroundTileFar
    rts
@priorityFromFlags:
    and #$03
    lsr a
    ror a
    ror a
    lsr a
    lsr a
    sta z:oamAttrBits
    lda a:.loword(actors+Actor::oamAttr),x
    and #$CF
    ora z:oamAttrBits
    sta a:.loword(actors+Actor::oamAttr),x
    rts

; Tests whether entity Y's tile position lies in the spawn window: spawnLeft1/spawnTop1, or
; spawnLeft2/spawnTop2 when its placement bit 3, with size spawnWidth x spawnHeight. Both wrap
; with layer1Width/Height. Out: carry set = inside.
Entity_IsInWindow:
    sep #$20
    .a8
    lda a:.loword(entityTable+EntityRecord::placement),y
    and #$08
    bne @layer2Window
    lda a:.loword(entityTable+EntityRecord::tileX),y
    and #$7F
    sec
    sbc z:spawnLeft1
    bcs @testWidth
    adc z:layer1Width
@testWidth:
    cmp z:spawnWidth
    bcs @outside
    lda a:.loword(entityTable+EntityRecord::tileY),y
    and #$7F
    sec
    sbc z:spawnTop1
    bcs @testHeight
    adc z:layer1Height
@testHeight:
    cmp z:spawnHeight
    bcs @outside
    sec
    rts
@outside:
    clc
    rts
@layer2Window:
    lda a:.loword(entityTable+EntityRecord::tileX),y
    and #$7F
    sec
    sbc z:spawnLeft2
    bcs @testWidth2
    adc z:layer1Width
@testWidth2:
    cmp z:spawnWidth
    bcs @outside
    lda a:.loword(entityTable+EntityRecord::tileY),y
    and #$7F
    sec
    sbc z:spawnTop2
    bcs @testHeight2
    adc z:layer1Height
@testHeight2:
    cmp z:spawnHeight
    bcs @outside
    sec
    rts

; Scroll spawning (Actor_UpdateAnimation): unless a map change, bg3SceneState, mapChangeFlags bit 2
; or no entities, sets the strip window (Entity_SetScrollWindow), advances entityScanIndex by
; n = entityCount / 8 + 1 (mod entityCount) and tail-jumps to Entity_FindSpawnable for n entries
; from there. In: X = the actor slot to fill. Out: Entity_FindSpawnable's carry.
Entity_SpawnScrolledIn:
    sep #$20
    .a8
    lda z:mapChangeState
    ora z:bg3SceneState
    bne @return
    lda z:mapChangeFlags
    and #MAP_CHANGE_MODE7_SCENE
    bne @return
    lda z:entityCount
    bne @scan
@return:
    rts
@scan:
    jsr Entity_SetScrollWindow
    sep #$20
    lda z:entityCount
    lsr a
    lsr a
    lsr a
    inc a
    sta z:entityScanLeft
    clc
    adc z:entityScanIndex
    cmp z:entityCount
    bcc @storeIndex
    sbc z:entityCount
@storeIndex:
    sta z:entityScanIndex
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    tay
    jmp Entity_FindSpawnable

; Removes object X (Event_RefreshObject): when its slot is active, frees it and saves its position
; (Entity_SavePosition); clears offscreen; then rescans the whole entity list with a whole-map
; window so a waiting entity can take slot X. RTL.
Entity_RemoveObject:
    sep #$20
    .a8
    lda a:.loword(actors+Actor::slotState),x
    beq @freed
    stz a:.loword(actors+Actor::slotState),x
    jsr Entity_SavePosition
@freed:
    sep #$20
    stz a:.loword(actors+Actor::offscreen),x
    lda z:entityCount
    sta z:entityScanLeft
    .i16
    ldy #$0000
    rep #$20
    .a16
    stz z:spawnLeft1
    stz z:spawnLeft2
    lda #$FFFF
    sta z:spawnWidth
    jsr Entity_FindSpawnable
    rtl

; Far entry of Entity_InitMonster. RTL.
; Never runs: its only reference is C1:D9DD, in the action 5 branch of Ai_RunAndApplyAction, which never runs.
Entity_InitMonsterFar:
    jsr Entity_InitMonster
    rtl

; Monster set-up of object X: Stub_Stats_InitActor with A = spawnTypeId, Actor_LoadWeaponGraphics,
; then Ai_StartFar with A = spawnTypeId of the actor in effectActor. Out: X = effectActor.
Entity_InitMonster:
    sep #$20
    .a8
    phx
    lda a:.loword(actors+Actor::spawnTypeId),x
    jsl Stub_Stats_InitActor
    rep #$10
    .i16
    plx
    jsr Actor_LoadWeaponGraphics
    rep #$10
    ldx z:effectActor
    sep #$20
    lda a:.loword(actors+Actor::spawnTypeId),x
    phx
    jsl Ai_StartFar
    plx
    rts

; Sets the spawn strip for scroll spawning on the side the leader (leaderActor) is moving to
; (8 directions, from its xSpeed/ySpeed); a standing leader cycles left/right/up/down every 4
; frames. Each case branches to Entity_PositionSpawnWindow with A = height << 8 | y offset and
; spawnOffsetX = width << 8 | x offset (tiles).
Entity_SetScrollWindow:
    rep #$30
    .a16
    .i16
    ldy z:leaderActor
    lda a:.loword(actors+Actor::xSpeed),y
    sep #$20
    .a8
    xba
    bne @movingVertically
    xba
    beq @standing
    bpl @right
    bmi @left
@movingVertically:
    bpl @movingDown
    xba
    beq @up
    bmi @upLeft
    bpl @upRight
@movingDown:
    xba
    beq @down
    bmi @downLeft
    bpl @downRight
@standing:
    lda z:frameCounter
    lsr a
    lsr a
    and #$03
    beq @left
    dec a
    beq @right
    dec a
    beq @up
    bra @down
@downRight:
    rep #$20
    .a16
    lda #$0612
    sta z:spawnOffsetX
    lda #$1008
    bra Entity_PositionSpawnWindow
@downLeft:
    rep #$20
    lda #$06F8
    sta z:spawnOffsetX
    lda #$1008
    bra Entity_PositionSpawnWindow
@upRight:
    rep #$20
    lda #$0612
    sta z:spawnOffsetX
    lda #$10F8
    bra Entity_PositionSpawnWindow
@upLeft:
    rep #$20
    lda #$06F8
    sta z:spawnOffsetX
    lda #$10F8
    bra Entity_PositionSpawnWindow
@up:
    rep #$20
    lda #$14FE
    sta z:spawnOffsetX
    lda #$06F8
    bra Entity_PositionSpawnWindow
@down:
    rep #$20
    lda #$14FE
    sta z:spawnOffsetX
    lda #$0612
    bra Entity_PositionSpawnWindow
@right:
    rep #$20
    lda #$0612
    sta z:spawnOffsetX
    lda #$12FE
    bra Entity_PositionSpawnWindow
@left:
    rep #$20
    lda #$06F8
    sta z:spawnOffsetX
    lda #$12FE
    bra Entity_PositionSpawnWindow

; Sets the spawn window for the initial spawn: the whole map (spawnLeft/Top = 0, size $FF) when
; there are fewer than 10 entities (4 in mapEntityMode bit 7), else 32 x 32 tiles starting 8 tiles
; left of and above the camera (falls into Entity_PositionSpawnWindow).
Entity_SetSpawnWindow:
    sep #$20
    .a8
    lda z:entityCount
    bit z:mapEntityMode
    bpl @normalMode
    cmp #$04
    bcs @aroundScreen
@wholeMap:
    rep #$20
    .a16
    stz z:spawnLeft1
    stz z:spawnLeft2
    lda #$FFFF
    sta z:spawnWidth
    rts
@normalMode:
    .a8
    cmp #$0A
    bcc @wholeMap
@aroundScreen:
    rep #$20
    .a16
    lda #$20F8
    sta z:spawnOffsetX
    lda #$20F8

; Stores the window size (spawnWidth, spawnHeight) and places the window: spawnLeft1/spawnTop1 =
; layer 1 camera tile + offset, spawnLeft2/spawnTop2 likewise for layer 2, each wrapped at the
; layer's size. In: A = height << 8 | y offset, spawnOffsetX = width << 8 | x offset.
Entity_PositionSpawnWindow:
    sep #$20
    .a8
    xba
    sta z:spawnHeight
    lda z:spawnWidthArg
    sta z:spawnWidth
    xba
    sta z:spawnOffsetY
    rep #$20
    .a16
    lda z:cameraX1
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    bit z:spawnOffsetX
    bpl @addRight1
    adc z:spawnOffsetX
    bpl @storeLeft1
    adc z:layer1Width
    bra @storeLeft1
@addRight1:
    adc z:spawnOffsetX
    cmp z:layer1Width
    bcc @storeLeft1
    sbc z:layer1Width
@storeLeft1:
    sta z:spawnLeft1
    rep #$20
    .a16
    lda z:cameraY1
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    bit z:spawnOffsetY
    bpl @addDown1
    adc z:spawnOffsetY
    bpl @storeTop1
    adc z:layer1Height
    bra @storeTop1
@addDown1:
    adc z:spawnOffsetY
    cmp z:layer1Height
    bcc @storeTop1
    sbc z:layer1Height
@storeTop1:
    sta z:spawnTop1
    rep #$20
    .a16
    lda z:cameraX2
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    bit z:spawnOffsetX
    bpl @addRight2
    adc z:spawnOffsetX
    bpl @storeLeft2
    adc z:layer2Width
    bra @storeLeft2
@addRight2:
    adc z:spawnOffsetX
    cmp z:layer2Width
    bcc @storeLeft2
    sbc z:layer2Width
@storeLeft2:
    sta z:spawnLeft2
    rep #$20
    .a16
    lda z:cameraY2
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    .a8
    clc
    bit z:spawnOffsetY
    bpl @addDown2
    adc z:spawnOffsetY
    bpl @storeTop2
    adc z:layer2Height
    bra @storeTop2
@addDown2:
    adc z:spawnOffsetY
    cmp z:layer2Height
    bcc @storeTop2
    sbc z:layer2Height
@storeTop2:
    sta z:spawnTop2
    rts
