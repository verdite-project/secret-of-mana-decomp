; object/behaviour.s
; C2:102B-C2:1462
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export SetupObj_ScrollBgToObject, SetupObj_RunColorCommands, SetupObj_RunActionHandler
.export SetupObj_MarkCharacterContacts, SetupObj_DrawSelfDrawn, SetupObj_SetAnimation
.export SetupObj_UpdateAnimation

; Sets the BG origin from the object (mapX, mapY - z/2) and writes the BG1 (Mode 7) or BG2 scroll
; so the layer follows it; off-screen BG2 frames are parked at x = -$110. Then the screen
; position (SetupObj_UpdateScreenPos). Leaves the x scroll value in setupBgScreenX and the layer's screen y in
; setupBgScreenY for Setup_UploadVram. In: X = object, setupCurFlags.
SetupObj_ScrollBgToObject:
    lda a:SetupObject::mapX,x
    sta a:setupBgOriginX
    lda a:SetupObject::z,x
    lsr a
    eor z:<setupAllOnes
    inc a
    clc
    adc a:SetupObject::mapY,x
    sta a:setupBgOriginY
    lda z:<setupCurFlags
    .a16
    and #SETUPOBJ_MODE7
    eor #SETUPOBJ_MODE7
    tax
    lda a:setupBgOriginX
    clc
    adc a:setupBgFrameX
    sec
    sbc a:cameraX1
    eor #$FFFF
    inc a
    sta a:bg1ScrollX,x
    sta a:setupBgScreenX
    lda z:<setupCurFlags
    bit #SETUPOBJ_MODE7
    bne @scrollY
    lda a:setupBgScreenX
    clc
    adc #$0110
    bmi @parkOffscreen
    sec
    sbc #$01A0
    bmi @scrollY
@parkOffscreen:
    lda #$FEF0
    sta a:bg1ScrollX,x
@scrollY:
    lda a:cameraY1
    sta z:<bgCameraY
    lda a:layer1PixelHeight
    sec
    sbc #$00E0
    cmp z:<bgCameraY
    bcs @haveCameraY
    lda a:cameraY1
    sec
    sbc a:layer1PixelHeight
    sta z:<bgCameraY
@haveCameraY:
    lda a:setupBgOriginY
    clc
    adc a:setupBgFrameY
    sec
    sbc z:<bgCameraY
    sta a:setupBgScreenY
    eor #$FFFF
    inc a
    sta a:bg1ScrollY,x
    ldx z:<setupCurObject
    jsr SetupObj_UpdateScreenPos
    rts

; Runs the object's two colour commands, colorCycle+2/+3 then colorCycle+0/+1 (command, arg); neither runs while
; colorCycle+0 is 0. In: X = object. Out: 16-bit A.
SetupObj_RunColorCommands:
    sep #$20
    .a8
    lda a:Actor::colorCycle,x
    beq @done
    lda a:Actor::colorCycle+2,x
    beq @firstCommand
    xba
    lda a:Actor::colorCycle+3,x
    xba
    txy
    iny
    iny
    jsr SetupObj_DoColorCommand
@firstCommand:
    lda a:Actor::colorCycle,x
    xba
    lda a:Actor::colorCycle+1,x
    xba
    txy
    jsr SetupObj_DoColorCommand
@done:
    rep #$20
    .a16
    rts

; Colour command A (8-bit), argument in B: $80 restores the rows from paletteRowIds, $B0 loads colour set B
; (SetupObj_LoadColorSet); both then clear the command byte at Y. $B4 rotates colours (SetupObj_RotateRowColors),
; $C0 flashes (SetupObj_FlashRows), $C1 ends the flash (SetupObj_EndFlash). Rows: paletteRows up to 4, ending
; at 0. In: X = object, Y = the command byte (colorCycle or colorCycle+2). Out: X = setupCurObject.
SetupObj_DoColorCommand:
    .a8
    cmp #$80
    bne @not80
    jmp @restoreRows
@not80:
    cmp #$B0
    bne @notB0
    jmp @loadColorSets
@notB0:
    cmp #$B4
    bne @notB4
    jmp SetupObj_RotateRowColors
@notB4:
    cmp #$C0
    bne @notC0
    jmp SetupObj_FlashRows
@notC0:
    cmp #$C1
    bne @done
    jmp SetupObj_EndFlash
@done:
    rts
@restoreRows:
    phy
@restoreLoop:
    lda a:SetupObject::paletteRows,x
    beq @restoreDone
    rep #$20
    .a16
    phx
    and #$00FF
    tax
    lda a:paletteRowIds,x
    and #$00FF
    jsr Setup_SetPaletteRow
    plx
    sep #$20
    .a8
    inx
    txa
    and #$04
    beq @restoreLoop
@restoreDone:
    plx
    stz a:Actor::colorCycle,x
    ldx z:<setupCurObject
    rts
@loadColorSets:
    phy
    xba
    sta z:<colourSetId
@colorSetLoop:
    lda a:SetupObject::paletteRows,x
    beq @colorSetsDone
    jsr SetupObj_LoadColorSet
    inx
    txa
    and #$04
    beq @colorSetLoop
@colorSetsDone:
    plx
    stz a:Actor::colorCycle,x
    ldx z:<setupCurObject
    rts

; Copies colours 1-7 of colour set colourSetId (Pal_Sprites + 30 * set) to palette row A of bgPaletteShadow.
; 8-bit A in and out; X preserved.
SetupObj_LoadColorSet:
    phx
    sta z:<colourSetRow
    .a8
    lda #$C8
    sta z:<(colourSetPtr+2)
    rep #$20
    .a16
    lda z:<colourSetRow
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda z:<colourSetId
    and #$00FF
    asl a
    sta z:<colourSetX2
    asl a
    asl a
    asl a
    asl a
    sbc z:<colourSetX2
    adc #.loword(Pal_Sprites)
    sta z:<colourSetPtr
    .i16
    ldy #$0000
@copyColor:
    lda [<colourSetPtr],y
    sta a:bgPaletteShadow+2,x
    inx
    inx
    iny
    iny
    cpy #$000E
    bne @copyColor
    sep #$20
    .a8
    plx
    rts

; Rotates the colour range colourRange (high nibble = first, low = last colour) in each paletteRows row.
SetupObj_RotateRowColors:
    xba
    sta z:<colourRange
@nextRow:
    lda a:SetupObject::paletteRows,x
    beq @done
    phx
    jsr SetupObj_RotateColorRange
    plx
    inx
    txa
    .a8
    and #$04
    beq @nextRow
@done:
    ldx z:<setupCurObject
    rts

; Rotates colours first-last of palette row A one step up in bgPaletteShadow. 8-bit A in/out.
SetupObj_RotateColorRange:
    rep #$20
    .a16
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    sta z:<rotateRowOffset
    lda z:<colourRange
    and #$00F0
    lsr a
    lsr a
    lsr a
    adc z:<rotateRowOffset
    sta z:<rotateFirstOffset
    lda z:<colourRange
    and #$000F
    asl a
    adc z:<rotateRowOffset
    tay
    sec
    sbc #$0002
    tax
    lda a:bgPaletteShadow,y
    sta z:<wrappedColour
@shiftColor:
    lda a:bgPaletteShadow,x
    sta a:bgPaletteShadow,y
    txy
    dex
    dex
    cpy z:<rotateFirstOffset
    bne @shiftColor
    lda z:<wrappedColour
    sta a:bgPaletteShadow,y
    sep #$20
    .a8
    rts

; Copies palette id 1 (Setup_CopyPaletteRow) over each paletteRows row (up to 4) and sets the command byte at
; Y to $C1, so the next frame ends the flash. Out: X = setupCurObject.
SetupObj_FlashRows:
    phy
@nextRow:
    lda a:SetupObject::paletteRows,x
    beq @done
    rep #$20
    .a16
    phx
    and #$00FF
    tax
    lda #$0001
    jsr Setup_CopyPaletteRow
    plx
    sep #$20
    .a8
    inx
    txa
    and #$04
    beq @nextRow
@done:
    plx
    lda #$C1
    sta a:Actor::colorCycle,x
    ldx z:<setupCurObject
    rts

; Sets colorCycle+0 = $80 (also when the $C1 was in colorCycle+2), so the next frame restores the rows.
SetupObj_EndFlash:
    ldx z:<setupCurObject
    .a8
    lda #$80
    sta a:Actor::colorCycle,x
    rts

; Applies gravity (SETUPOBJ_DRAW_GRAVITY), then calls actionHandler through JMP (handlerVector),
; unless event flag 255 bit 0, dialogueRequests bit 6, effectState $C0 or no handler.
SetupObj_RunActionHandler:
    lda a:SetupObject::drawFlags,x
    .a16
    bit #SETUPOBJ_DRAW_GRAVITY
    beq @checkPause
    jsr SetupObj_ApplyGravity
@checkPause:
    lda f:eventFlags+255
    bit #$0001
    bne @done
    lda a:dialogueRequests
    bit #DIALOGUE_REQ_TILEMAP
    bne @done
    lda a:Actor::effectState,x
    and #$00FF
    cmp #EFFECT_ON_TARGET
    beq @done
    lda a:SetupObject::actionHandler,x
    beq @done
    sta z:<handlerVector
    jmp (handlerVector)
@done:
    rts

; Adds zSpeed to z (clamped at 0, which also stops the fall) and setupGravity to zSpeed.
SetupObj_ApplyGravity:
    lda a:SetupObject::zSpeedSub,x
    clc
    adc a:SetupObject::zSub,x
    sta a:SetupObject::zSub,x
    lda a:SetupObject::zSpeed,x
    adc a:SetupObject::z,x
    sta a:SetupObject::z,x
    bpl @addGravity
    stz a:SetupObject::zSub,x
    stz a:SetupObject::z,x
    stz a:SetupObject::zSpeedSub,x
    stz a:SetupObject::zSpeed,x
@addGravity:
    lda a:SetupObject::zSpeedSub,x
    clc
    adc a:setupGravity
    sta a:SetupObject::zSpeedSub,x
    lda a:SetupObject::zSpeed,x
    adc a:setupGravity+2
    sta a:SetupObject::zSpeed,x
    rts

; For a SETUPOBJ_SOLID object below z $40 with a sizeIndex: tests each character against the object's box
; (SetupObj_BodyBoxes by sizeIndex, at mapX, mapY + groundOffset) and sets its block bits. Out: carry clear.
SetupObj_MarkCharacterContacts:
    lda a:SetupObject::flags,x
    .a16
    bit #SETUPOBJ_SOLID
    beq @done
    lda a:SetupObject::z,x
    cmp #$0040
    bcs @done
    lda a:SetupObject::mapX,x
    sta z:<bodyBoxX
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::groundOffset,x
    sta z:<bodyBoxY
    lda a:SetupObject::sizeIndex,x
    beq @done
    asl a
    tax
    lda f:SetupObj_BodyBoxes,x
    and #$00FF
    sta z:<bodyBoxHalfWidth
    lda f:SetupObj_BodyBoxes+1,x
    and #$00FF
    sta z:<bodyBoxHalfHeight
    .i16
    ldy #$0000
@nextCharacter:
    jsr SetupObj_TestCharacterContact
    iny
    cpy #$0003
    bne @nextCharacter
    ldx z:<setupCurObject
@done:
    clc
    rts

; Character Y (0-2, skipped unless slotState 1) against the box in bodyBoxX..bodyBoxHalfHeight: loads its
; xPos/yPos, xSpeed and box (SetupObj_BodyBoxes by (shadowSize & 3) + 1), then SetupObj_SetCharacterBlockBits.
SetupObj_TestCharacterContact:
    tya
    xba
    asl a
    clc
    .a16
    adc #.loword(actors)
    sta z:<bodyContactActor
    tax
    lda a:Actor::slotState,x
    cmp #SLOT_ACTIVE
    bne @done
    lda a:Actor::xPos,x
    sta z:<charBoxX
    lda a:Actor::yPos,x
    sta z:<charBoxY
    lda a:Actor::xSpeed,x
    sta z:<charSpeed
    lda a:Actor::shadowSize,x
    and #$0003
    inc a
    asl a
    tax
    lda f:SetupObj_BodyBoxes,x
    and #$00FF
    sta z:<charBoxHalfWidth
    lda f:SetupObj_BodyBoxes+1,x
    and #$00FF
    sta z:<charBoxHalfHeight
    jsr SetupObj_SetCharacterBlockBits
@done:
    rts

; If the boxes overlap, ORs into the character's moveOverride bit 0 when it moves toward the object in x (bit 7
; of the low byte of charSpeed) and bit 1 in y (bit 15 of charSpeed), so its movement code blocks that axis.
; In: bodyContactActor = character.
SetupObj_SetCharacterBlockBits:
    stz z:<blockBits
    lda z:<bodyBoxX
    sec
    sbc z:<charBoxX
    bpl @dxAbs
    .a16
    eor #$FFFF
    inc a
@dxAbs:
    sta z:<boxDistance
    lda z:<bodyBoxHalfWidth
    clc
    adc z:<charBoxHalfWidth
    cmp z:<boxDistance
    bcc @storeBits
    lda z:<bodyBoxY
    sec
    sbc z:<charBoxY
    bpl @dyAbs
    eor #$FFFF
    inc a
@dyAbs:
    sta z:<boxDistance
    lda z:<bodyBoxHalfHeight
    clc
    adc z:<charBoxHalfHeight
    cmp z:<boxDistance
    bcc @storeBits
    lda z:<bodyBoxX
    sec
    sbc z:<charBoxX
    eor z:<(charSpeed-1)                ; 16-bit eor: bit 15 = sign of charSpeed's x byte
    bmi @testY
    lda #$0001
    ora z:<blockBits
    sta z:<blockBits
@testY:
    lda z:<bodyBoxY
    sec
    sbc z:<charBoxY
    eor z:<charSpeed
    bmi @storeBits
    lda #$0002
    ora z:<blockBits
    sta z:<blockBits
@storeBits:
    sep #$20
    .a8
    ldx z:<bodyContactActor
    lda z:<blockBits
    ora a:Actor::moveOverride,x
    sta a:Actor::moveOverride,x
    rep #$20
    .a16
    rts

; Runs the action handler and draws the pieces of every record with a selfDraw word; selfDraw
; bit 1 toggles each frame (drawn every other frame) unless mapEntityMode bit 6.
SetupObj_DrawSelfDrawn:
    lda a:oamIndex
    lsr a
    lsr a
    sta z:<setupOamSlot
    lda a:oamHighBit
    sta z:<setupOamHighBitCopy
    .a16
    lda #$0080
    sta z:<setupOamHighInit
    .i16
    ldy #$0000
@nextObject:
    tya
    xba
    asl a
    clc
    adc #.loword(actors+3*.sizeof(Actor))
    sta z:<setupCurObject
    tax
    lda a:SetupObject::selfDraw,x
    beq @skipObject
    lda a:mapEntityMode
    bit #$0040
    bne @draw
    lda a:SetupObject::selfDraw,x
    eor #$0002
    sta a:SetupObject::selfDraw,x
    bit #$0002
    beq @skipObject
@draw:
    phy
    jsr SetupObj_RunActionHandler
    jsr SetupObj_DrawPieces
    ply
@skipObject:
    iny
    cpy #$0009
    bne @nextObject
    lda z:<setupOamSlot
    asl a
    asl a
    sta a:oamIndex
    lda #$0001
    sta a:setupDrawnFlag
    rts

; Starts sprite script A: animScript = A, animPos = 0, animDelay = 1, frame bank $CA; also clears struckMask.
; In: X = object, 16-bit A.
SetupObj_SetAnimation:
    sta a:SetupObject::animScript,x
    .a16
    lda #$0001
    sta a:SetupObject::animDelay,x
    stz a:SetupObject::animPos,x
    sep #$20
    .a8
    stz a:Actor::struckMask,x
    lda #$CA
    sta a:SetupObject::framePtr+2,x
    rep #$20
    .a16
    rts

; Counts animDelay down and steps the script at 0; SETUPOBJ_CELL_TILES objects allocate their
; frame cells and rebuild the frame every frame, others only on a step.
SetupObj_UpdateAnimation:
    lda a:SetupObject::flags,x
    bpl @notCellTiles
    sep #$20
    .a8
    lda #$C1
    sta z:<(spriteScriptPtr+2)
    lda a:SetupObject::animDelay,x
    beq @buildFrame
    dec a:SetupObject::animDelay,x
    bne @buildFrame
    jsr SetupObj_StepAnimScript
@buildFrame:
    rep #$20
    .a16
    jsr SetupObj_AllocateFrameCells
    jsr SetupObj_BuildFrame
    rep #$20
    rts
@notCellTiles:
    sep #$20
    .a8
    lda #$C1
    sta z:<(spriteScriptPtr+2)
    lda a:SetupObject::animDelay,x
    beq @done
    dec a:SetupObject::animDelay,x
    bne @done
    jsr SetupObj_StepAnimScript
    rep #$20
    .a16
    jsr SetupObj_BuildFrame
@done:
    rep #$20
    rts

; Runs commands (odd bytes, SetupObj_RunAnimCommand) up to the next frame entry: frame pointer (2 bytes, even
; low byte) and delay; stores animPos. Scripts from SetupAnim_ScriptTable[animScript], bank C1 (spriteScriptPtr+2).
; In: X = object, 8-bit A. Out: 16-bit A.
SetupObj_StepAnimScript:
    rep #$20
    .a16
    lda a:SetupObject::animScript,x
    asl a
    tax
    lda f:SetupAnim_ScriptTable,x
    sta z:<spriteScriptPtr
    ldx z:<setupCurObject
    sep #$20
    .a8
    ldy a:SetupObject::animPos,x
@nextByte:
    lda [<spriteScriptPtr],y
    sta z:<animScriptByte
    iny
    bit #$01
    beq @frameEntry
    jsr SetupObj_RunAnimCommand
    sep #$20
    bra @nextByte
@frameEntry:
    sta a:SetupObject::framePtr,x
    lda [<spriteScriptPtr],y
    sta a:SetupObject::framePtr+1,x
    iny
    lda [<spriteScriptPtr],y
    sta a:SetupObject::animDelay,x
    iny
    rep #$20
    .a16
    tya
    sta a:SetupObject::animPos,x
    rts

; Runs sprite script command A (odd, $01-$33) through ObjAnim_CommandHandlers. In: Y = the
; position after the command byte; commands read arguments with [spriteScriptPtr],y.
SetupObj_RunAnimCommand:
    rep #$20
    .a16
    and #$00FE
    tax
    jmp (.loword(ObjAnim_CommandHandlers),x)

; 26 command handlers for the sprite script, indexed by command byte & $FE.
ObjAnim_CommandHandlers:
    .addr .loword(ObjAnim_ToggleHFlip)
    .addr .loword(ObjAnim_ToggleVFlip)
    .addr .loword(ObjAnim_ClearHFlip)
    .addr .loword(ObjAnim_SetHFlip)
    .addr .loword(ObjAnim_ClearVFlip)
    .addr .loword(ObjAnim_SetVFlip)
    .addr .loword(ObjAnim_Move)
    .addr .loword(ObjAnim_Nop)
    .addr .loword(ObjAnim_Jump)
    .addr .loword(ObjAnim_SetParam)
    .addr .loword(ObjAnim_StartScript)
    .addr .loword(ObjAnim_Sound)
    .addr .loword(ObjAnim_SetFrameBank)
    .addr .loword(ObjAnim_Restart)
    .addr .loword(ObjAnim_SetLinkedReaction)
    .addr .loword(ObjAnim_PlaceLinked)
    .addr .loword(ObjAnim_SetLinkedAnimStep)
    .addr .loword(ObjAnim_SetLinkedSpeed)
    .addr .loword(ObjAnim_SpawnChild)
    .addr .loword(ObjAnim_ClearBgMap)
    .addr .loword(ObjAnim_StartFlicker)
    .addr .loword(ObjAnim_StopFlicker)
    .addr .loword(ObjAnim_RunActorAnimCommand)
    .addr .loword(ObjAnim_SetScreenY)
    .addr .loword(ObjAnim_SetPieceOffset)
    .addr .loword(ObjAnim_SpawnChildWithFlags)
