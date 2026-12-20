; object/object_c2102b.s
; C2:102B-C2:27F2
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export SetupObj_ScrollBgToObject, SetupObj_RunColorCommands, SetupObj_RunActionHandler
.export SetupObj_MarkCharacterContacts, SetupObj_DrawSelfDrawn, SetupObj_SetAnimation
.export SetupObj_UpdateAnimation, SetupObj_NudgeVertical, SetupObj_NudgeHorizontal
.export SetupObj_TestMapCollision, SetupObj_TestCharacterCollision, SetupObj_TestCharacterOverlap
.export SetupObj_AllocateCellLow, SetupObj_DrawPieces, Setup_RunScript, Setup_UnpackSetListToRam
.export Setup_UnpackEntryToRam, Setup_UnpackEntryToVramHigh, Setup_LoadPaletteRow
.export Setup_SetPaletteRow, Setup_CopyPaletteRow, SetupObj_SpawnPaletteTask

; Sets the BG origin from the object (mapX, mapY - z/2) and writes the BG1 (Mode 7) or BG2 scroll
; so the layer follows it; off-screen BG2 frames are parked at x = -$110. Then the screen
; position (SetupObj_UpdateScreenPos).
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
    sta z:<setupScratch
    lda a:layer1PixelHeight
    sec
    sbc #$00E0
    cmp z:<setupScratch
    bcs @haveCameraY
    lda a:cameraY1
    sec
    sbc a:layer1PixelHeight
    sta z:<setupScratch
@haveCameraY:
    lda a:setupBgOriginY
    clc
    adc a:setupBgFrameY
    sec
    sbc z:<setupScratch
    sta a:setupBgScreenY
    eor #$FFFF
    inc a
    sta a:bg1ScrollY,x
    ldx z:<setupCurObject
    jsr SetupObj_UpdateScreenPos
    rts

; Runs the object's two colour commands, colorCycle+2/+3 then colorCycle+0/+1 (command, arg).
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
    sta z:<(setupWorkArea+10)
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

; Copies colours 1-7 of colour set z:$46 (Pal_Sprites + 30 * set) to palette row A of bgPaletteShadow.
; 8-bit A in and out; X preserved.
SetupObj_LoadColorSet:
    phx
    sta z:<(setupWorkArea+18)
    .a8
    lda #$C8
    sta z:<(setupWorkPtr+2)
    rep #$20
    .a16
    lda z:<(setupWorkArea+18)
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda z:<(setupWorkArea+10)
    and #$00FF
    asl a
    sta z:<(setupWorkArea+18)
    asl a
    asl a
    asl a
    asl a
    sbc z:<(setupWorkArea+18)
    adc #.loword(Pal_Sprites)
    sta z:<setupWorkPtr
    .i16
    ldy #$0000
@copyColor:
    lda [<setupWorkPtr],y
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

; Rotates the colour range z:$46 (high nibble = first, low = last colour) in each paletteRows row.
SetupObj_RotateRowColors:
    xba
    sta z:<(setupWorkArea+10)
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
    sta z:<(setupWorkArea+26)
    lda z:<(setupWorkArea+10)
    and #$00F0
    lsr a
    lsr a
    lsr a
    adc z:<(setupWorkArea+26)
    sta z:<(setupWorkArea+34)
    lda z:<(setupWorkArea+10)
    and #$000F
    asl a
    adc z:<(setupWorkArea+26)
    tay
    sec
    sbc #$0002
    tax
    lda a:bgPaletteShadow,y
    sta z:<setupScratch
@shiftColor:
    lda a:bgPaletteShadow,x
    sta a:bgPaletteShadow,y
    txy
    dex
    dex
    cpy z:<(setupWorkArea+34)
    bne @shiftColor
    lda z:<setupScratch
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

; Sets colorCycle = $80, so the next frame restores the rows.
SetupObj_EndFlash:
    ldx z:<setupCurObject
    .a8
    lda #$80
    sta a:Actor::colorCycle,x
    rts

; Applies gravity (SETUPOBJ_DRAW_GRAVITY), then calls actionHandler through JMP (setupWorkPtr),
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
    bit #$0040
    bne @done
    lda a:Actor::effectState,x
    and #$00FF
    cmp #$00C0
    beq @done
    lda a:SetupObject::actionHandler,x
    beq @done
    sta z:<setupWorkPtr
    jmp (setupWorkPtr)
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
    adc #$E000
    sta z:<bodyContactActor
    tax
    lda a:Actor::slotState,x
    cmp #$0001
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
    eor z:<(charBoxHalfWidth+1)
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
    adc #$E600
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
    sta z:<(setupWorkPtr+2)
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
    sta z:<(setupWorkPtr+2)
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
; low byte) and delay; stores animPos. Scripts from SetupAnim_ScriptTable[animScript], bank C1 (setupWorkPtr+2).
; In: X = object, 8-bit A. Out: 16-bit A.
SetupObj_StepAnimScript:
    rep #$20
    .a16
    lda a:SetupObject::animScript,x
    asl a
    tax
    lda f:SetupAnim_ScriptTable,x
    sta z:<setupWorkPtr
    ldx z:<setupCurObject
    sep #$20
    .a8
    ldy a:SetupObject::animPos,x
@nextByte:
    lda [<setupWorkPtr],y
    sta z:<(setupWorkArea+42)
    iny
    bit #$01
    beq @frameEntry
    jsr SetupObj_RunAnimCommand
    sep #$20
    bra @nextByte
@frameEntry:
    sta a:SetupObject::framePtr,x
    lda [<setupWorkPtr],y
    sta a:SetupObject::framePtr+1,x
    iny
    lda [<setupWorkPtr],y
    sta a:SetupObject::animDelay,x
    iny
    rep #$20
    .a16
    tya
    sta a:SetupObject::animPos,x
    rts

; Runs sprite script command A (odd, $01-$33) through ObjAnim_CommandHandlers. In: Y = the
; position after the command byte; commands read arguments with [setupWorkPtr],y.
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

; Script command: flips the object horizontally (toggles SETUPOBJ_HFLIP).
ObjAnim_ToggleHFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    eor #SETUPOBJ_HFLIP
    sta a:SetupObject::flags,x
    rts

; Script command: toggles SETUPOBJ_VFLIP.
ObjAnim_ToggleVFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    eor #SETUPOBJ_VFLIP
    sta a:SetupObject::flags,x
    rts

; Script command: clears SETUPOBJ_HFLIP.
ObjAnim_ClearHFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    and #$FFFF^SETUPOBJ_HFLIP
    sta a:SetupObject::flags,x
    rts

; Script command: clears SETUPOBJ_VFLIP.
ObjAnim_ClearVFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    and #$FFFF^SETUPOBJ_VFLIP
    sta a:SetupObject::flags,x
    rts

; Script command: sets SETUPOBJ_HFLIP.
ObjAnim_SetHFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    ora #SETUPOBJ_HFLIP
    sta a:SetupObject::flags,x
    rts

; Script command: sets SETUPOBJ_VFLIP.
ObjAnim_SetVFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    ora #SETUPOBJ_VFLIP
    sta a:SetupObject::flags,x
    rts

; Script command (dx, dy signed bytes, mirrored by the flip flags): moves the object, undoing a
; step blocked by the map or a character and nudging along the other axis.
ObjAnim_Move:
    sep #$20
    .a8
    stz z:<(setupWorkArea+45)
    stz z:<(setupWorkArea+47)
    ldx z:<setupCurObject
    lda [<setupWorkPtr],y
    sta z:<(setupWorkArea+44)
    lda a:SetupObject::flags,x
    bit #$40
    beq @noHflip
    lda z:<(setupWorkArea+44)
    eor #$FF
    inc a
    sta z:<(setupWorkArea+44)
@noHflip:
    iny
    lda [<setupWorkPtr],y
    sta z:<(setupWorkArea+46)
    lda a:SetupObject::flags,x
    bit #$80
    beq @extendDx
    lda z:<(setupWorkArea+46)
    eor #$FF
    inc a
    sta z:<(setupWorkArea+46)
@extendDx:
    lda z:<(setupWorkArea+44)
    bpl @extendDy
    lda #$FF
    sta z:<(setupWorkArea+45)
@extendDy:
    lda z:<(setupWorkArea+46)
    bpl @move
    lda #$FF
    sta z:<(setupWorkArea+47)
@move:
    iny
    phy
    rep #$20
    .a16
    lda z:<(setupWorkArea+44)
    clc
    adc a:SetupObject::mapX,x
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @undoX
    jsr SetupObj_TestCharacterCollision
    bcc @moveY
@undoX:
    lda a:SetupObject::mapX,x
    sec
    sbc z:<(setupWorkArea+44)
    sta a:SetupObject::mapX,x
    jsr SetupObj_NudgeVertical
@moveY:
    lda z:<(setupWorkArea+46)
    clc
    adc a:SetupObject::mapY,x
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoY
    jsr SetupObj_TestCharacterCollision
    bcc @done
@undoY:
    lda a:SetupObject::mapY,x
    sec
    sbc z:<(setupWorkArea+46)
    sta a:SetupObject::mapY,x
    jsr SetupObj_NudgeHorizontal
@done:
    ply
    rts

; Nudges the object 2 pixels down (up if blockedDirs bit 1) unless that collides.
SetupObj_NudgeVertical:
    lda a:SetupObject::blockedDirs,x
    .a16
    bit #$0002
    bne @nudgeUp
    lda a:SetupObject::mapY,x
    clc
    adc #$0002
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoDown
    jsr SetupObj_TestCharacterCollision
    bcc @doneDown
@undoDown:
    lda a:SetupObject::mapY,x
    sec
    sbc #$0002
    sta a:SetupObject::mapY,x
@doneDown:
    rts
@nudgeUp:
    lda a:SetupObject::mapY,x
    clc
    adc #$FFFE
    sta a:SetupObject::mapY,x
    jsr SetupObj_TestMapCollision
    bcs @undoUp
    jsr SetupObj_TestCharacterCollision
    bcc @doneUp
@undoUp:
    lda a:SetupObject::mapY,x
    sec
    sbc #$FFFE
    sta a:SetupObject::mapY,x
@doneUp:
    rts

; Nudges the object 2 pixels right (left if blockedDirs bit 0) unless that collides.
SetupObj_NudgeHorizontal:
    lda a:SetupObject::blockedDirs,x
    .a16
    bit #$0001
    bne @nudgeLeft
    lda a:SetupObject::mapX,x
    clc
    adc #$0002
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @undoRight
    jsr SetupObj_TestCharacterCollision
    bcc @doneRight
@undoRight:
    lda a:SetupObject::mapX,x
    sec
    sbc #$0002
    sta a:SetupObject::mapX,x
@doneRight:
    rts
@nudgeLeft:
    lda a:SetupObject::mapX,x
    clc
    adc #$FFFE
    sta a:SetupObject::mapX,x
    jsr SetupObj_TestMapCollision
    bcs @undoLeft
    jsr SetupObj_TestCharacterCollision
    bcc @doneLeft
@undoLeft:
    lda a:SetupObject::mapX,x
    sec
    sbc #$FFFE
    sta a:SetupObject::mapX,x
@doneLeft:
    rts

; Out: carry set if the object is off the map, or, with SETUPOBJ_MAP_COLLISION, hits a wall tile at one of the
; points (x + w, y), (x - w, y), (x, y + h), (x, y - h) around (mapX, mapY + groundOffset), w/h from
; SetupObj_MapBoxSizes by sizeIndex (contact bits 1, 4, 2, 8). Also reads its ground layer. Collision map 7F:0000,
; tile attributes 7F:B800, each +$4000/+$400 for flag bit 1 and again for bit 15 of actor 0's layerFlags word.
; Out: X = setupCurObject (not on the off-map exit).
SetupObj_TestMapCollision:
    lda a:SetupObject::flags,x
    sta z:<setupCurFlags
    lda a:SetupObject::mapX,x
    cmp a:layer1PixelWidth
    bcs @offMap
    sta z:<setupWorkArea
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::groundOffset,x
    cmp a:layer1PixelHeight
    bcc @onMap
@offMap:
    rts
@onMap:
    sta z:<(setupWorkArea+2)
    lda a:SetupObject::sizeIndex,x
    asl a
    tax
    lda f:SetupObj_MapBoxSizes,x
    .a16
    and #$00FF
    sta z:<(setupWorkArea+4)
    lda f:SetupObj_MapBoxSizes+1,x
    and #$00FF
    sta z:<(setupWorkArea+6)
    lda #$7F00
    sta z:<(setupSrcPtr+1)
    sta z:<(setupDestPtr+1)
    lda #$0000
    sta z:<setupSrcPtr
    lda #$B800
    sta z:<setupDestPtr
    lda z:<setupCurFlags
    bit #$0002
    beq @checkLayer
    lda #$4000
    clc
    adc z:<setupSrcPtr
    sta z:<setupSrcPtr
    lda #$0400
    clc
    adc z:<setupDestPtr
    sta z:<setupDestPtr
@checkLayer:
    lda a:.loword(actors+Actor::layerFlags)
    bpl @testEdges
    lda z:<setupSrcPtr
    clc
    adc #$4000
    sta z:<setupSrcPtr
    lda z:<setupDestPtr
    clc
    adc #$0400
    sta z:<setupDestPtr
@testEdges:
    ldx z:<setupCurObject
    jsr SetupObj_ReadGroundLayer
    clc
    lda z:<setupCurFlags
    bit #SETUPOBJ_MAP_COLLISION
    beq @done
    lda #$0001
    sta z:<(setupWorkArea+52)
    lda z:<setupWorkArea
    clc
    adc z:<(setupWorkArea+4)
    sta z:<(setupWorkArea+48)
    lda z:<(setupWorkArea+2)
    sta z:<(setupWorkArea+50)
    jsr SetupObj_TestTileAt
    bcs @done
    lda #$0004
    sta z:<(setupWorkArea+52)
    lda z:<setupWorkArea
    sec
    sbc z:<(setupWorkArea+4)
    sta z:<(setupWorkArea+48)
    jsr SetupObj_TestTileAt
    bcs @done
    lda #$0002
    sta z:<(setupWorkArea+52)
    lda z:<setupWorkArea
    sta z:<(setupWorkArea+48)
    lda z:<(setupWorkArea+2)
    clc
    adc z:<(setupWorkArea+6)
    sta z:<(setupWorkArea+50)
    jsr SetupObj_TestTileAt
    bcs @done
    lda #$0008
    sta z:<(setupWorkArea+52)
    lda z:<(setupWorkArea+2)
    sec
    sbc z:<(setupWorkArea+6)
    sta z:<(setupWorkArea+50)
    jsr SetupObj_TestTileAt
@done:
    ldx z:<setupCurObject
    rts

; Stores the layer bits (0-1) of the tile under ($3C, $3E) in the object's layerFlags.
SetupObj_ReadGroundLayer:
    lda z:<(setupWorkArea+2)
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:<mathOperandA
    .a16
    lda #$0080
    sta z:<mathOperandB
    sep #$20
    .a8
    jsr Math_Multiply8
    rep #$20
    .a16
    lda z:<setupWorkArea
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc z:<mathResult
    tay
    lda [<setupSrcPtr],y
    and #$00FF
    asl a
    asl a
    tay
    lda [<setupDestPtr],y
    and #$0003
    sep #$20
    .a8
    sta a:Actor::layerFlags,x
    rep #$20
    .a16
    rts

; Out: carry set if the tile at ($6C, $6E) is a wall for the object: (attribute bits 0-1 | layerFlags) = 3, or
; the high nibble of attribute byte 2 is 1; then contactBits |= z:$70, the direction is blocked
; (SetupObj_SetBlockedDir) and X = setupCurObject.
SetupObj_TestTileAt:
    lda z:<(setupWorkArea+50)
    lsr a
    lsr a
    lsr a
    lsr a
    sta z:<mathOperandA
    .a16
    lda #$0080
    sta z:<mathOperandB
    sep #$20
    .a8
    jsr Math_Multiply8
    rep #$20
    .a16
    lda z:<mathSector
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc z:<mathResult
    tay
    lda [<setupSrcPtr],y
    and #$00FF
    asl a
    asl a
    tay
    lda [<setupDestPtr],y
    ora a:Actor::layerFlags,x
    and #$0003
    cmp #$0003
    beq @wall
    iny
    iny
    lda [<setupDestPtr],y
    and #$00F0
    cmp #$0010
    beq @wall
    clc
    rts
@wall:
    lda z:<(setupWorkArea+52)
    ora a:SetupObject::contactBits,x
    sta a:SetupObject::contactBits,x
    jsr SetupObj_SetBlockedDir
    ldx z:<setupCurObject
    sec
    rts

; Records direction z:$70 (1 right, 2 down, 4 left, 8 up) in blockedDirs, clearing the opposite one
; (SetupObj_DirKeepMasks). Out: X = setupCurObject.
SetupObj_SetBlockedDir:
    sep #$20
    .a8
    lda z:<(setupWorkArea+52)
    lsr a
    tax
    lda f:SetupObj_DirKeepMasks,x
    ldx z:<setupCurObject
    and a:SetupObject::blockedDirs,x
    sta a:SetupObject::blockedDirs,x
    rep #$20
    .a16
    lda z:<(setupWorkArea+52)
    ora a:SetupObject::blockedDirs,x
    sta a:SetupObject::blockedDirs,x
    rts

; Out: carry set if the SETUPOBJ_SOLID object (z below $40; box SetupObj_BodyBoxes by sizeIndex at mapX,
; mapY + groundOffset) overlaps a character with slotState 1 and status bit 15 clear. X = setupCurObject.
SetupObj_TestCharacterCollision:
    lda a:SetupObject::flags,x
    .a16
    bit #SETUPOBJ_SOLID
    beq @noCollision
    lda a:SetupObject::z,x
    cmp #$0040
    bcs @noCollision
    lda a:SetupObject::mapX,x
    sta z:<bodyBoxX
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::groundOffset,x
    sta z:<bodyBoxY
    lda a:SetupObject::sizeIndex,x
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
    tya
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::slotState,x
    cmp #$0001
    bne @skipCharacter
    lda a:Actor::status,x
    bit #$8000
    bne @skipCharacter
    lda a:Actor::xPos,x
    sta z:<charBoxX
    lda a:Actor::yPos,x
    sta z:<charBoxY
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
    jsr SetupObj_TestCharacterOverlap
    bcc @skipCharacter
    sec
    rts
@skipCharacter:
    iny
    cpy #$0003
    bne @nextCharacter
    ldx z:<setupCurObject
@noCollision:
    clc
    rts

; Out: carry set if the bodyBox (bodyBoxX/Y, half sizes) overlaps the charBox; then ORs Y * $10 into
; contactBits (character 1 bit 4, character 2 bit 5, character 0 nothing) and X = setupCurObject.
SetupObj_TestCharacterOverlap:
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
    bcc @done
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
    bcc @done
    ldx z:<setupCurObject
    tya
    asl a
    asl a
    asl a
    asl a
    ora a:SetupObject::contactBits,x
    sta a:SetupObject::contactBits,x
    sec
@done:
    rts

; Script command: no operation.
ObjAnim_Nop:
    ldx z:<setupCurObject
    rts

; Script command (word): continues the script at that position.
ObjAnim_Jump:
    ldx z:<setupCurObject
    lda [<setupWorkPtr],y
    tay
    sta a:SetupObject::animPos,x
    rts

; Script command (offset word, value word): params[offset] = value.
ObjAnim_SetParam:
    lda [<setupWorkPtr],y
    clc
    adc z:<setupCurObject
    tax
    iny
    iny
    lda [<setupWorkPtr],y
    sta a:SetupObject::params,x
    iny
    iny
    ldx z:<setupCurObject
    rts

; Script command (word): switches to sprite script n from its start.
ObjAnim_StartScript:
    ldx z:<setupCurObject
    lda [<setupWorkPtr],y
    sta a:SetupObject::animScript,x
    stz a:SetupObject::animPos,x
    asl a
    tax
    lda f:SetupAnim_ScriptTable,x
    sta z:<setupWorkPtr
    .i16
    ldy #$0000
    ldx z:<setupCurObject
    rts

; Script command (word): plays sound n (Setup_PlaySfx, X = $0F).
ObjAnim_Sound:
    lda [<setupWorkPtr],y
    iny
    iny
    .i16
    ldx #$000F
    jsr Setup_PlaySfx
    ldx z:<setupCurObject
    rts

; Script command (byte): sets the frame bank (framePtr+2).
ObjAnim_SetFrameBank:
    ldx z:<setupCurObject
    lda [<setupWorkPtr],y
    iny
    sep #$20
    .a8
    sta a:SetupObject::framePtr+2,x
    rep #$20
    .a16
    rts

; Script command: restarts the script from position 0.
ObjAnim_Restart:
    ldx z:<setupCurObject
    .i16
    ldy #$0000
    rts

; Script command (byte): sets Actor::reaction of the linked actor (targetSlot) unless it is disabled
; (status & $C568) or has an effect running; the byte is skipped either way.
ObjAnim_SetLinkedReaction:
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda a:Actor::status,x
    and #$C568
    bne @skipByte
    lda a:Actor::effectState,x
    and #$00FF
    bne @skipByte
    lda [<setupWorkPtr],y
    iny
    phy
    sep #$20
    .a8
    sta a:Actor::reaction,x
    rep #$20
    .a16
    ply
    ldx z:<setupCurObject
    rts
@skipByte:
    iny
    ldx z:<setupCurObject
    rts

; Script command (dx, dy signed bytes, mirrored by the flip flags): places the linked actor at
; the object's position plus the offset.
ObjAnim_PlaceLinked:
    ldx z:<setupCurObject
    lda a:SetupObject::mapX,x
    sta z:<setupScratch
    lda a:SetupObject::mapY,x
    sta z:<(setupScratch+2)
    sep #$20
    .a8
    stz z:<(setupScratch+5)
    stz z:<(setupScratch+7)
    lda [<setupWorkPtr],y
    sta z:<(setupScratch+4)
    bpl @extendDy
    lda #$FF
    sta z:<(setupScratch+5)
@extendDy:
    iny
    lda [<setupWorkPtr],y
    sta z:<(setupScratch+6)
    bpl @mirror
    lda #$FF
    sta z:<(setupScratch+7)
@mirror:
    iny
    rep #$20
    .a16
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_HFLIP
    beq @noHflip
    lda z:<(setupScratch+4)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+4)
@noHflip:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_VFLIP
    beq @place
    lda z:<(setupScratch+6)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+6)
@place:
    lda a:SetupObject::targetSlot,x
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    lda z:<setupScratch
    clc
    adc z:<(setupScratch+4)
    sta a:Actor::xPos,x
    lda z:<(setupScratch+2)
    clc
    adc z:<(setupScratch+6)
    sta a:Actor::yPos,x
    ldx z:<setupCurObject
    rts

; Script command (step, active bytes): sets the linked actor's animStep and animStepActive, moveTimer =
; 5 * active, and clears its xSpeed/ySpeed.
ObjAnim_SetLinkedAnimStep:
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda [<setupWorkPtr],y
    iny
    sta a:Actor::animStep,x
    lda [<setupWorkPtr],y
    sta a:Actor::animStepActive,x
    asl a
    asl a
    clc
    adc [<setupWorkPtr],y
    iny
    sta a:Actor::moveTimer,x
    stz a:Actor::xSpeed,x
    stz a:Actor::ySpeed,x
    rep #$20
    .a16
    ldx z:<setupCurObject
    rts

; Script command (x, y, n bytes): sets the linked actor's xSpeed, ySpeed and moveTimer = 5 * n.
ObjAnim_SetLinkedSpeed:
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #$E000
    tax
    sep #$20
    .a8
    lda [<setupWorkPtr],y
    iny
    sta a:Actor::xSpeed,x
    lda [<setupWorkPtr],y
    iny
    sta a:Actor::ySpeed,x
    lda [<setupWorkPtr],y
    asl a
    asl a
    clc
    adc [<setupWorkPtr],y
    iny
    sta a:Actor::moveTimer,x
    rep #$20
    .a16
    ldx z:<setupCurObject
    rts

; Script command (script word, dx, dy): spawns a child (SetupChild_Update, object_2; flags = parent flags & $88E7
; | $0220) at the offset with sprite script n; params = parent record, dx, dy. The allocation's carry is not
; checked: with no free record the fields are written at X = 9.
ObjAnim_SpawnChild:
    stz z:<(setupScratch+5)
    stz z:<(setupScratch+7)
    lda [<setupWorkPtr],y
    iny
    iny
    sta z:<(setupScratch+2)
    jsr SetupObj_GetChildPosition
    phy
    lda a:SetupObject::flags,x
    .a16
    and #$88E7
    ora #$0220
    tay
    .i16
    ldx #.loword(SetupChild_Update)
    jsr SetupObj_Allocate
    lda z:<(setupScratch+2)
    sta a:SetupObject::animScript,x
    lda z:<(setupScratch+10)
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+12)
    sta a:SetupObject::mapY,x
    lda z:<(setupScratch+8)
    sta a:SetupObject::z,x
    lda z:<(setupScratch+14)
    sta a:SetupObject::params,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::params+2,x
    lda z:<(setupScratch+6)
    sta a:SetupObject::params+4,x
    ldx z:<setupCurObject
    ply
    rts

; Reads a signed dx, dy (mirrored by the flip flags) and returns the child position in $9F/$A1,
; z in $9D, the parent record in $A3.
SetupObj_GetChildPosition:
    sep #$20
    .a8
    lda [<setupWorkPtr],y
    sta z:<(setupScratch+4)
    bpl @extendDy
    lda #$FF
    sta z:<(setupScratch+5)
@extendDy:
    iny
    lda [<setupWorkPtr],y
    sta z:<(setupScratch+6)
    bpl @mirror
    lda #$FF
    sta z:<(setupScratch+7)
@mirror:
    iny
    phy
    rep #$20
    .a16
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_HFLIP
    beq @noHflip
    lda z:<(setupScratch+4)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+4)
@noHflip:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_VFLIP
    beq @store
    lda z:<(setupScratch+6)
    eor #$FFFF
    inc a
    sta z:<(setupScratch+6)
@store:
    lda a:SetupObject::mapX,x
    clc
    adc z:<(setupScratch+4)
    sta z:<(setupScratch+10)
    lda a:SetupObject::mapY,x
    clc
    adc z:<(setupScratch+6)
    sta z:<(setupScratch+12)
    lda a:SetupObject::z,x
    sta z:<(setupScratch+8)
    stx z:<(setupScratch+14)
    ply
    rts

; Script command: clears the frame map buffer 7F:BC00-BFFF by fixed-source DMA.
ObjAnim_ClearBgMap:
    .a16
    lda #$BC00
    sta f:WMADDL
    lda #.loword(Setup_ZeroByte)
    sta f:A1TL7
    lda #$0400
    sta f:DASL7
    sep #$20
    .a8
    lda #$01
    sta f:WMADDH
    lda #$08
    sta f:DMAP7
    lda #$80
    sta f:BBAD7
    lda #^Setup_ZeroByte
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts

; Script command: sets SETUPOBJ_DRAW_FLICKER.
ObjAnim_StartFlicker:
    ldx z:<setupCurObject
    lda a:SetupObject::drawFlags,x
    .a16
    ora #SETUPOBJ_DRAW_FLICKER
    sta a:SetupObject::drawFlags,x
    rts

; Script command: clears SETUPOBJ_DRAW_FLICKER and SETUPOBJ_DRAW_HIDDEN.
ObjAnim_StopFlicker:
    ldx z:<setupCurObject
    lda a:SetupObject::drawFlags,x
    .a16
    and #$FFFF^(SETUPOBJ_DRAW_HIDDEN|SETUPOBJ_DRAW_FLICKER)
    sta a:SetupObject::drawFlags,x
    rts

; Script command (word): Setup_RunAnimCommand (object_2) with it: engine_3 animation command (high byte) with
; its operand (low byte) on actor setupAnimCommandActor.
ObjAnim_RunActorAnimCommand:
    lda [<setupWorkPtr],y
    iny
    iny
    phy
    jsr Setup_RunAnimCommand
    ply
    ldx z:<setupCurObject
    rts

; Script command (word): sets screenY.
ObjAnim_SetScreenY:
    lda [<setupWorkPtr],y
    iny
    iny
    ldx z:<setupCurObject
    sta a:Actor::screenY,x
    rts

; Script command (word): sets pieceXOffset/pieceYOffset.
ObjAnim_SetPieceOffset:
    lda [<setupWorkPtr],y
    ldx z:<setupCurObject
    sta a:SetupObject::pieceXOffset,x
    iny
    iny
    rts

; Script command (script word, flags word, dx, dy): ObjAnim_SpawnChild with explicit flags (also no check for a
; failed allocation).
ObjAnim_SpawnChildWithFlags:
    stz z:<(setupScratch+5)
    stz z:<(setupScratch+7)
    lda [<setupWorkPtr],y
    iny
    iny
    sta z:<(setupScratch+2)
    lda [<setupWorkPtr],y
    iny
    iny
    sta z:<(setupScratch+16)
    jsr SetupObj_GetChildPosition
    phy
    ldy z:<(setupScratch+16)
    .i16
    ldx #.loword(SetupChild_Update)
    jsr SetupObj_Allocate
    lda z:<(setupScratch+2)
    sta a:SetupObject::animScript,x
    lda z:<(setupScratch+10)
    sta a:SetupObject::mapX,x
    lda z:<(setupScratch+12)
    sta a:SetupObject::mapY,x
    lda z:<(setupScratch+8)
    sta a:SetupObject::z,x
    lda z:<(setupScratch+14)
    sta a:SetupObject::params,x
    lda z:<(setupScratch+4)
    sta a:SetupObject::params+2,x
    lda z:<(setupScratch+6)
    sta a:SetupObject::params+4,x
    ldx z:<setupCurObject
    ply
    rts

; Makes sure every 16x16 cell of the current frame is in VRAM: low slots for SETUPOBJ_LOW_CELLS
; objects, high slots otherwise.
SetupObj_AllocateFrameCells:
    lda a:SetupObject::flags,x
    .a16
    bit #SETUPOBJ_LOW_CELLS
    beq @highCells
    jsr SetupObj_AllocateCellsLow
    rts
@highCells:
    jsr SetupObj_AllocateCellsHigh
    rts

; For each piece of the frame at framePtr (count byte, 4-byte pieces, tile = 9 bits), allocates the cell in
; the low slots. Out: carry set (and the rest skipped) if a cell found no free slot or the upload queue is
; full; X = setupCurObject, 16-bit A and index.
SetupObj_AllocateCellsLow:
    lda a:SetupObject::framePtr,x
    sta z:<(setupWorkArea+50)
    sep #$20
    .a8
    lda a:SetupObject::framePtr+2,x
    sta z:<(setupWorkArea+52)
    lda [<(setupWorkArea+50)]
    beq @noPieces
    sta z:<(setupWorkArea+42)
    rep #$20
    .a16
    sep #$10
    .i8
    inc z:<(setupWorkArea+50)
    ldy #$03
    ldx #$00
@nextPiece:
    lda [<(setupWorkArea+50)],y
    and #$01FF
    phx
    jsr SetupObj_AllocateCellLow
    plx
    bcs @done
    tya
    clc
    adc #$0004
    tay
    inx
    cpx z:<(setupWorkArea+42)
    bne @nextPiece
@noPieces:
    clc
@done:
    rep #$30
    .i16
    ldx z:<setupCurObject
    rts

; As SetupObj_AllocateCellsLow for the high slots ($30-$4C).
SetupObj_AllocateCellsHigh:
    lda a:SetupObject::framePtr,x
    sta z:<(setupWorkArea+50)
    sep #$20
    .a8
    lda a:SetupObject::framePtr+2,x
    sta z:<(setupWorkArea+52)
    lda [<(setupWorkArea+50)]
    beq @noPieces
    sta z:<(setupWorkArea+42)
    rep #$20
    .a16
    sep #$10
    .i8
    inc z:<(setupWorkArea+50)
    ldy #$03
    ldx #$00
@nextPiece:
    lda [<(setupWorkArea+50)],y
    and #$01FF
    phx
    jsr SetupObj_AllocateCellHigh
    plx
    bcs @done
    tya
    clc
    adc #$0004
    tay
    inx
    cpx z:<(setupWorkArea+42)
    bne @nextPiece
@noPieces:
    clc
@done:
    rep #$30
    .i16
    ldx z:<setupCurObject
    rts

; Finds the cell's slot or registers it in a free low slot. In: A = tile number.
SetupObj_AllocateCellLow:
    jsr SetupObj_GetCellKey
    sep #$20
    .a8
    jsr SetupObj_FindCellLow
    bcc @done
    jsr SetupObj_FindFreeSlotLow
    bcs @done
    jsr SetupObj_RegisterCellLow
@done:
    rep #$20
    .a16
    rts

; Finds the cell's slot or registers it in a free high slot. In: A = tile number.
SetupObj_AllocateCellHigh:
    jsr SetupObj_GetCellKey
    sep #$20
    .a8
    jsr SetupObj_FindCellHigh
    bcc @done
    jsr SetupObj_FindFreeSlotHigh
    bcs @done
    jsr SetupObj_RegisterCellHigh
@done:
    rep #$20
    .a16
    rts

; z:$68 = the 16x16 cell key of tile A ((A & $1E0) / 4 | (A & $0F) / 2); z:$6C = A.
SetupObj_GetCellKey:
    sta z:<(setupWorkArea+48)
    .a16
    and #$000F
    lsr a
    sta z:<(setupWorkArea+46)
    lda z:<(setupWorkArea+48)
    and #$01E0
    lsr a
    lsr a
    ora z:<(setupWorkArea+46)
    sta z:<(setupWorkArea+44)
    rts

; Out: carry clear if cell z:$68 is in a low slot (0 to cellLowNext - 1). 8-bit A.
SetupObj_FindCellLow:
    .i8
    ldx #$00
    lda z:<(setupWorkArea+44)
@nextSlot:
    cmp a:cellSlotTiles,x
    beq @found
    inx
    cpx a:cellLowNext
    bcc @nextSlot
    rts
@found:
    clc
    rts

; Out: carry clear if cell z:$68 is in a high slot ($30 to cellHighNext - 1). 8-bit A.
SetupObj_FindCellHigh:
    .i8
    ldx #$30
    lda z:<(setupWorkArea+44)
@nextSlot:
    cmp a:cellSlotTiles,x
    beq @found
    inx
    cpx a:cellHighNext
    bcc @nextSlot
    rts
@found:
    clc
    rts

; Out: A = the first low slot from cellLowNext that is free (bit 7 set, not $80/$FE), carry
; clear; carry set if none.
SetupObj_FindFreeSlotLow:
    ldx a:cellLowNext
@nextSlot:
    lda a:cellSlotTiles,x
    bpl @notFree
    .a8
    cmp #$FE
    beq @notFree
    cmp #$80
    beq @notFree
    txa
    clc
    rts
@notFree:
    inx
    .i8
    cpx #$4D
    bne @nextSlot
    sec
    rts

; Out: A = the first high slot from cellHighNext holding $80 (free), carry clear; else carry set.
SetupObj_FindFreeSlotHigh:
    ldx a:cellHighNext
@nextSlot:
    lda a:cellSlotTiles,x
    .a8
    cmp #$80
    bne @notFree
    txa
    clc
    rts
@notFree:
    inx
    .i8
    cpx #$4D
    bne @nextSlot
    sec
    rts

; Registers cell z:$68 in low slot A (cellSlotOfTile, cellSlotTiles) and queues its upload: source 7F:2000 +
; tile * 32 (+$2000 more from tile $100), VRAM $6000 + SetupObj_CellVramTiles[slot] * 16; cellLowNext = slot + 1.
; Out: carry set, nothing queued and cellLowNext unchanged, if 22 uploads are already queued this frame.
SetupObj_RegisterCellLow:
    ldx z:<(setupWorkArea+44)
    sta a:cellSlotOfTile,x
    tax
    lda z:<(setupWorkArea+44)
    sta a:cellSlotTiles,x
    stx z:<(setupWorkArea+46)
    lda z:<cellUploadCount
    .a8
    cmp #$16
    bcs @queueFull
    asl a
    asl a
    tax
    stx z:<(setupWorkArea+44)
    inc z:<cellUploadCount
    lda z:<(setupWorkArea+46)
    inc a
    sta a:cellLowNext
    rep #$20
    .a16
    lda z:<(setupWorkArea+48)
    asl a
    asl a
    asl a
    asl a
    asl a
    cmp #$2000
    bcc @addBase
    clc
    adc #$2000
@addBase:
    clc
    adc #$2000
    sta a:cellUploadQueue,x
    lda z:<(setupWorkArea+46)
    asl a
    tax
    lda f:SetupObj_CellVramTiles,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    ldx z:<(setupWorkArea+44)
    sta a:cellUploadQueue+2,x
    clc
    rts
@queueFull:
    sec
    rts

; As SetupObj_RegisterCellLow, for a high slot (advances cellHighNext).
SetupObj_RegisterCellHigh:
    ldx z:<(setupWorkArea+44)
    sta a:cellSlotOfTile,x
    tax
    lda z:<(setupWorkArea+44)
    sta a:cellSlotTiles,x
    stx z:<(setupWorkArea+46)
    lda z:<cellUploadCount
    .a8
    cmp #$16
    bcs @queueFull
    asl a
    asl a
    tax
    stx z:<(setupWorkArea+44)
    inc z:<cellUploadCount
    lda z:<(setupWorkArea+46)
    inc a
    sta a:cellHighNext
    rep #$20
    .a16
    lda z:<(setupWorkArea+48)
    asl a
    asl a
    asl a
    asl a
    asl a
    cmp #$2000
    bcc @addBase
    clc
    adc #$2000
@addBase:
    clc
    adc #$2000
    sta a:cellUploadQueue,x
    lda z:<(setupWorkArea+46)
    asl a
    tax
    lda f:SetupObj_CellVramTiles,x
    asl a
    asl a
    asl a
    asl a
    clc
    adc #$6000
    ldx z:<(setupWorkArea+44)
    sta a:cellUploadQueue+2,x
    clc
    rts
@queueFull:
    sec
    rts

; Builds the current frame from framePtr. If bit 7 of the frame's second byte is clear, a sprite frame: the
; count byte and the pieces become the piece list at setupCurPieces (SetupObj_BuildPieceList). Otherwise a
; BG frame: block count byte, setupBgFrameX/Y words, then the blocks (SetupObj_DrawBgFrameBlocks). Then the
; frame's boxes that follow (SetupObj_LoadFrameBoxes). In: X = object.
SetupObj_BuildFrame:
    lda a:SetupObject::framePtr,x
    sta z:<setupSrcPtr
    lda a:SetupObject::framePtr+2,x
    sta z:<(setupSrcPtr+2)
    lda [<setupSrcPtr]
    bmi @bgFrame
    lda a:SetupObject::pieceXOffset,x
    sta z:<setupPieceOffset
    lda z:<setupCurPieces
    sta z:<setupDestPtr
    lda [<setupSrcPtr]
    .a16
    and #$00FF
    sta (<setupDestPtr)
    beq @loadBoxes
    sta z:<setupPieceCount
    inc z:<setupSrcPtr
    inc z:<setupSrcPtr
    inc z:<setupDestPtr
    stz z:<(setupWorkArea+42)
    lda a:SetupObject::flags,x
    sta z:<setupCurFlags
    jsr SetupObj_BuildPieceList
@loadBoxes:
    ldx z:<setupCurObject
    jsr SetupObj_LoadFrameBoxes
    rts
@bgFrame:
    lda a:SetupObject::pieceXOffset,x
    sta z:<setupPieceOffset
    sep #$10
    .i8
    lda [<setupSrcPtr]
    and #$00FF
    sta z:<(setupWorkArea+42)
    ldy #$02
    lda [<setupSrcPtr],y
    sta a:setupBgFrameX
    ldy #$04
    lda [<setupSrcPtr],y
    sta a:setupBgFrameY
    lda z:<setupSrcPtr
    clc
    adc #$0006
    sta z:<setupSrcPtr
    jsr SetupObj_DrawBgFrameBlocks
    rep #$10
    .i16
    ldx z:<setupCurObject
    tya
    clc
    adc z:<setupSrcPtr
    sta z:<setupSrcPtr
    jsr SetupObj_LoadFrameBoxes
    rts

; Draws z:$66 BG blocks (6 bytes each: column/row word, width/height word, data pointer in C1).
SetupObj_DrawBgFrameBlocks:
    .i8
    ldx #$00
    ldy #$00
@nextBlock:
    lda [<setupSrcPtr],y
    sta z:<(setupWorkArea+48)
    iny
    iny
    lda [<setupSrcPtr],y
    sta z:<(setupWorkArea+50)
    iny
    iny
    lda z:<(setupWorkArea+51)
    .a16
    and #$00FF
    sta a:setupBgBlockRow
    lda [<setupSrcPtr],y
    sta z:<setupWorkPtr
    iny
    iny
    phx
    phy
    jsr SetupObj_DrawBgBlock
    ply
    plx
    inx
    cpx z:<(setupWorkArea+42)
    bne @nextBlock
    rts

; Draws one BG block into the frame map 7F:BC00 ($40-byte rows): copied raw (first byte 0) or
; unpacked with the mask-and-history scheme; Mode 7 objects use 1-byte cells (upload mode 2),
; others 2-byte (mode 1). Also sets the BG scroll and screen position like SetupObj_ScrollBgToObject.
SetupObj_DrawBgBlock:
    lda z:<mathSector
    .a16
    and #$FF00
    lsr a
    lsr a
    sta z:<(setupWorkArea+54)
    lda z:<mathSector
    and #$00FF
    asl a
    adc z:<(setupWorkArea+54)
    adc #$BC00
    sta z:<setupDestPtr
    sep #$20
    .a8
    lda #$C1
    sta z:<(setupWorkPtr+2)
    lda #$7F
    sta z:<(setupDestPtr+2)
    lda z:<(setupWorkArea+50)
    sta z:<mathOperandA
    lda z:<(setupWorkArea+51)
    sta z:<mathOperandB
    jsr Math_Multiply8
    rep #$30
    .a16
    .i16
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_MODE7
    bne @mode7Cells
    lda z:<(setupWorkArea+50)
    and #$00FF
    asl a
    sta z:<(setupWorkArea+54)
    lda z:<mathResult
    asl a
    sta z:<(setupWorkArea+56)
    lda #$0001
    bra @setUploadMode
@mode7Cells:
    lda z:<(setupWorkArea+50)
    and #$00FF
    sta z:<(setupWorkArea+54)
    lda z:<mathResult
    sta z:<(setupWorkArea+56)
    lda #$0002
@setUploadMode:
    sta a:setupBgUploadMode
    lda a:SetupObject::flags,x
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
    lda a:cameraY1
    sta z:<setupScratch
    lda a:layer1PixelHeight
    sec
    sbc #$00E0
    cmp z:<setupScratch
    bcs @haveCameraY
    lda a:cameraY1
    sec
    sbc a:layer1PixelHeight
    sta z:<setupScratch
@haveCameraY:
    lda a:setupBgOriginY
    clc
    adc a:setupBgFrameY
    sec
    sbc z:<setupScratch
    sta a:setupBgScreenY
    eor #$FFFF
    inc a
    sta a:bg1ScrollY,x
    ldx z:<setupCurObject
    jsr SetupObj_UpdateScreenPos
    stz z:<setupScratch
    sep #$30
    .a8
    .i8
@copyBlock:
    lda [<setupWorkPtr]
    bne @unpackBlock
    inc z:<setupWorkPtr
    bne @rowStart
    inc z:<(setupWorkPtr+1)
@rowStart:
    ldy #$00
@copyByte:
    lda [<setupWorkPtr]
    inc z:<setupWorkPtr
    bne @storeRaw
    inc z:<(setupWorkPtr+1)
@storeRaw:
    sta [<setupDestPtr],y
    rep #$20
    .a16
    dec z:<(setupWorkArea+56)
    sep #$20
    .a8
    beq @copyDone
    iny
    cpy z:<(setupWorkArea+54)
    bne @copyByte
    lda z:<setupDestPtr
    clc
    adc #$40
    sta z:<setupDestPtr
    lda z:<(setupDestPtr+1)
    adc #$00
    sta z:<(setupDestPtr+1)
    bra @rowStart
@copyDone:
    rep #$20
    .a16
    rts
@unpackBlock:
    inc z:<setupWorkPtr
    bne @unpackStart
    inc z:<(setupWorkPtr+1)
@unpackStart:
    ldy #$00
@nextMask:
    lda [<setupWorkPtr]
    sta z:<(setupScratch+2)
    inc z:<setupWorkPtr
    bne @startMaskBits
    inc z:<(setupWorkPtr+1)
@startMaskBits:
    ldx #$08
    stx z:<(setupScratch+3)
@nextBit:
    asl z:<(setupScratch+2)
    bcc @repeatHistory
    lda [<setupWorkPtr]
    inc z:<setupWorkPtr
    bne @storeUnpacked
    inc z:<(setupWorkPtr+1)
    bra @storeUnpacked
@repeatHistory:
    lda z:<(setupScratch+1)
@storeUnpacked:
    ldx z:<setupScratch
    stx z:<(setupScratch+1)
    sta z:<setupScratch
    sta [<setupDestPtr],y
    rep #$20
    dec z:<(setupWorkArea+56)
    sep #$20
    .a8
    beq @unpackDone
    iny
    cpy z:<(setupWorkArea+54)
    bne @countBit
    ldy #$00
    lda z:<setupDestPtr
    clc
    adc #$40
    sta z:<setupDestPtr
    lda z:<(setupDestPtr+1)
    adc #$00
    sta z:<(setupDestPtr+1)
@countBit:
    dec z:<(setupScratch+3)
    bne @nextBit
    bra @nextMask
@unpackDone:
    rep #$20
    .a16
    rts

; Loads the frame's hurt, weapon and guard boxes (size word, then offset word if the size is
; non-zero) and mirrors the offsets for SETUPOBJ_HFLIP / SETUPOBJ_VFLIP.
SetupObj_LoadFrameBoxes:
    .i16
    ldy #$0000
    lda [<setupSrcPtr],y
    sta a:SetupObject::hurtBoxSize,x
    beq @weaponBox
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::hurtBoxOffset,x
@weaponBox:
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::weaponBoxSize,x
    beq @guardBox
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::weaponBoxOffset,x
@guardBox:
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::guardBoxSize,x
    beq @mirror
    iny
    iny
    lda [<setupSrcPtr],y
    sta a:SetupObject::guardBoxOffset,x
@mirror:
    sep #$20
    .a8
    lda a:SetupObject::flags,x
    bit #$40
    beq @noHflip
    lda a:SetupObject::weaponBoxOffset,x
    eor #$FF
    inc a
    sta a:SetupObject::weaponBoxOffset,x
    lda a:SetupObject::hurtBoxOffset,x
    eor #$FF
    inc a
    sta a:SetupObject::hurtBoxOffset,x
    lda a:SetupObject::guardBoxOffset,x
    eor #$FF
    inc a
    sta a:SetupObject::guardBoxOffset,x
@noHflip:
    lda a:SetupObject::flags,x
    bit #$80
    beq @done
    lda a:SetupObject::weaponBoxOffset+1,x
    eor #$FF
    inc a
    sta a:SetupObject::weaponBoxOffset+1,x
    lda a:SetupObject::hurtBoxOffset+1,x
    eor #$FF
    inc a
    sta a:SetupObject::hurtBoxOffset+1,x
    lda a:SetupObject::guardBoxOffset+1,x
    eor #$FF
    inc a
    sta a:SetupObject::guardBoxOffset+1,x
@done:
    rep #$20
    .a16
    rts

; Converts setupPieceCount frame pieces to the piece list (x, y, tile, attr); piece size 8 or 16
; (SetupObj_PieceSizes) from bit 13 of the attribute word, or always 16 for SETUPOBJ_CELL_TILES.
SetupObj_BuildPieceList:
    lda z:<setupCurFlags
    .a16
    bit #SETUPOBJ_CELL_TILES
    bne @fixedSize
@nextPiece:
    sep #$30
    .a8
    .i8
    ldy #$03
    lda [<setupSrcPtr],y
    asl a
    asl a
    asl a
    rol a
    and #$01
    tax
    lda f:SetupObj_PieceSizes,x
    sta z:<(setupWorkArea+52)
    jsr SetupObj_SetPieceX
    jsr SetupObj_SetPieceY
    jsr SetupObj_SetPieceAttr
    rep #$30
    .a16
    .i16
    lda z:<setupSrcPtr
    clc
    adc #$0004
    sta z:<setupSrcPtr
    lda z:<setupDestPtr
    clc
    adc #$0004
    sta z:<setupDestPtr
    inc z:<(setupWorkArea+42)
    lda z:<(setupWorkArea+42)
    cmp z:<setupPieceCount
    bcc @nextPiece
    rts
@fixedSize:
    lda #$0010
    sta z:<(setupWorkArea+52)
@nextFixedPiece:
    sep #$30
    .a8
    .i8
    jsr SetupObj_SetPieceX
    jsr SetupObj_SetPieceY
    jsr SetupObj_SetPieceAttr
    rep #$30
    .a16
    .i16
    lda z:<setupSrcPtr
    clc
    adc #$0004
    sta z:<setupSrcPtr
    lda z:<setupDestPtr
    clc
    adc #$0004
    sta z:<setupDestPtr
    inc z:<(setupWorkArea+42)
    lda z:<(setupWorkArea+42)
    cmp z:<setupPieceCount
    bcc @nextFixedPiece
    rts

SetupObj_PieceSizes:
    .byte $10, $20

; Piece x = frame x + pieceXOffset, mirrored (-(x + size)) for SETUPOBJ_HFLIP. 8-bit A/X/Y.
SetupObj_SetPieceX:
    lda [<setupSrcPtr]
    clc
    adc z:<setupPieceOffset
    sta z:<(setupWorkArea+48)
    lda z:<setupCurFlags
    .a8
    bit #$40
    beq @store
    lda z:<(setupWorkArea+52)
    clc
    adc z:<(setupWorkArea+48)
    eor #$FF
    inc a
    sta z:<(setupWorkArea+48)
@store:
    lda z:<(setupWorkArea+48)
    sta (<setupDestPtr)
    rts

; Piece y = frame y + pieceYOffset, mirrored for SETUPOBJ_VFLIP. 8-bit A/X/Y.
SetupObj_SetPieceY:
    .i8
    ldy #$01
    lda [<setupSrcPtr],y
    clc
    adc z:<(setupPieceOffset+1)
    sta z:<(setupWorkArea+48)
    lda z:<setupCurFlags
    .a8
    bit #$80
    beq @store
    lda z:<(setupWorkArea+52)
    clc
    adc z:<(setupWorkArea+48)
    eor #$FF
    inc a
    sta z:<(setupWorkArea+48)
@store:
    lda z:<(setupWorkArea+48)
    sta (<setupDestPtr),y
    rts

; Piece attribute word: the frame's tile/attr, or for SETUPOBJ_CELL_TILES the tile of the cell's VRAM
; slot (cellSlotOfTile -> SetupObj_CellVramTiles) with the attribute bits 9-15 kept; plus paletteBase * 2
; in the palette bits; the object's flip flags are XORed into bits 14-15. Enters with 8-bit A/X/Y, returns
; 8-bit A and index.
SetupObj_SetPieceAttr:
    lda z:<(setupCurFlags+1)
    .a8
    bit #$80
    bne @cellTile
    rep #$20
    .a16
    .i8
    ldy #$02
    lda [<setupSrcPtr],y
    sta z:<(setupWorkArea+48)
    bra @addPalette
@cellTile:
    rep #$20
    ldy #$02
    lda [<setupSrcPtr],y
    sta z:<(setupWorkArea+50)
    and #$000F
    lsr a
    sta z:<(setupWorkArea+46)
    lda z:<(setupWorkArea+50)
    and #$01E0
    lsr a
    lsr a
    ora z:<(setupWorkArea+46)
    tax
    lda a:cellSlotOfTile,x
    asl a
    tax
    lda z:<(setupWorkArea+50)
    and #$FE00
    sta z:<(setupWorkArea+50)
    lda f:SetupObj_CellVramTiles,x
    ora z:<(setupWorkArea+50)
    sta z:<(setupWorkArea+48)
@addPalette:
    rep #$10
    .i16
    ldx z:<setupCurObject
    lda a:SetupObject::paletteBase,x
    sep #$10
    .i8
    xba
    asl a
    clc
    adc z:<(setupWorkArea+48)
    sta z:<(setupWorkArea+48)
    lda z:<setupCurFlags
    xba
    and #$C000
    eor z:<(setupWorkArea+48)
    ldy #$02
    sta (<setupDestPtr),y
    sep #$20
    .a8
    rts

; Emits the current object's piece list (7E:F800 + $80 per object) into OAM from setupOamSlot
; and advances setupOamSlot by the pieces drawn.
SetupObj_DrawPieces:
    ldx z:<setupCurObject
    jsr SetupObj_UpdateScreenPos
    lda z:<setupCurObject
    sec
    .a16
    sbc #$E600
    lsr a
    lsr a
    clc
    adc #$F800
    sta z:<setupSrcPtr
    lda (<setupSrcPtr)
    and #$00FF
    beq @done
    sta z:<setupPieceCount
    inc z:<setupSrcPtr
    stz z:<(setupWorkArea+42)
    lda a:SetupObject::flags,x
    sta z:<setupCurFlags
    lda z:<setupOamSlot
    sta z:<setupScratch
    jsr SetupObj_EmitPieces
    lda z:<setupOamSlot
    clc
    adc z:<setupPieceCount
    sta z:<setupOamSlot
    rts
@done:
    rts

; Emits the pieces last to first at the screen position less z/2; SETUPOBJ_DRAW_LOW_PRIORITY
; uses the low-priority attribute. Off-screen pieces are dropped.
SetupObj_EmitPieces:
    lda a:SetupObject::z,x
    lsr a
    .a16
    eor #$FFFF
    clc
    adc z:<setupScreenY
    sta z:<setupScreenY
    lda z:<setupPieceCount
    dec a
    sta z:<(setupScratch+2)
    asl a
    asl a
    clc
    adc z:<setupSrcPtr
    sta z:<setupSrcPtr
    lda a:SetupObject::drawFlags,x
    bit #SETUPOBJ_DRAW_LOW_PRIORITY
    bne @nextPieceLow
@nextPiece:
    jsr SetupObj_EmitPiece
    bcs @prevPiece
    inc z:<setupScratch
    inc z:<(setupWorkArea+42)
@prevPiece:
    lda z:<setupSrcPtr
    sec
    sbc #$0004
    sta z:<setupSrcPtr
    lda z:<(setupWorkArea+42)
    cmp z:<setupPieceCount
    bcc @nextPiece
    rts
@nextPieceLow:
    jsr SetupObj_EmitPieceLowPriority
    bcs @prevPieceLow
    inc z:<setupScratch
    inc z:<(setupWorkArea+42)
@prevPieceLow:
    lda z:<setupSrcPtr
    sec
    sbc #$0004
    sta z:<setupSrcPtr
    lda z:<(setupWorkArea+42)
    cmp z:<setupPieceCount
    bcc @nextPieceLow
    rts

; Copies mapX/mapY to xPos/yPos and computes screenX/screenY by subtracting the camera chosen
; by SETUPOBJ_CAMERA_MASK (with vertical wrap); SETUPOBJ_FIXED_SCREEN_Y keeps screenY; height
; = z / 2.
SetupObj_UpdateScreenPos:
    lda a:SetupObject::mapX,x
    sta z:<setupScreenX
    sta a:Actor::xPos,x
    lda z:<setupCurFlags
    .a16
    and #SETUPOBJ_CAMERA_MASK
    beq @storeScreenX
    dec a
    asl a
    asl a
    tay
    lda z:<setupScreenX
    sec
    sbc a:cameraX1,y
    sta z:<setupScreenX
@storeScreenX:
    lda z:<setupScreenX
    sta a:Actor::screenX,x
    lda a:SetupObject::mapY,x
    sta z:<setupScreenY
    sta a:Actor::yPos,x
    lda z:<setupCurFlags
    and #SETUPOBJ_CAMERA_MASK
    beq @storeScreenY
    dec a
    asl a
    asl a
    tay
    lda z:<setupScreenY
    sec
    sbc a:cameraY1,y
    sta z:<setupScreenY
    lda a:layer1PixelHeight,y
    sec
    sbc #$0070
    cmp a:cameraY1,y
    bcs @storeScreenY
    lda z:<setupScreenY
    clc
    adc a:layer1PixelHeight,y
    sta z:<setupScreenY
@storeScreenY:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_FIXED_SCREEN_Y
    bne @storeHeight
    lda z:<setupScreenY
    sta a:Actor::screenY,x
@storeHeight:
    lda a:SetupObject::z,x
    lsr a
    sep #$20
    .a8
    sta a:Actor::height,x
    rep #$20
    .a16
    rts

; Writes one piece to OAM slot z:$95. Out: carry set if it is off screen (not written).
SetupObj_EmitPiece:
    lda z:<setupScratch
    asl a
    asl a
    tax
    jsr SetupObj_SetOamX
    bcs @done
    jsr SetupObj_SetOamY
    bcs @done
    jsr SetupObj_SetOamAttr
    clc
@done:
    rts

; As SetupObj_EmitPiece with priority bit 13 cleared.
SetupObj_EmitPieceLowPriority:
    lda z:<setupScratch
    asl a
    asl a
    tax
    jsr SetupObj_SetOamX
    bcs @done
    jsr SetupObj_SetOamY
    bcs @done
    jsr SetupObj_SetOamAttrLowPriority
    clc
@done:
    rts

; OAM x of the piece (signed byte + setupScreenX). Out: carry set (and setupPieceCount
; decremented) if outside -32..255.
SetupObj_SetOamX:
    lda (<setupSrcPtr)
    .a16
    and #$00FF
    bit #$0080
    beq @addScreenX
    ora #$FF00
@addScreenX:
    clc
    adc z:<setupScreenX
    sta z:<(setupScratch+2)
    clc
    adc #$0020
    bmi @offscreen
    sec
    sbc #$0120
    bpl @offscreen
    lda z:<(setupScratch+2)
    sta a:oamBuffer,x
    sta z:<(setupScratch+4)
    clc
    rts
@offscreen:
    dec z:<setupPieceCount
    sec
    rts

; OAM y of the piece. Out: carry set (y = $E0, setupPieceCount decremented) if off screen.
SetupObj_SetOamY:
    lda (<setupSrcPtr)
    .a16
    and #$FF00
    bpl @addScreenY
    ora #$00FF
@addScreenY:
    xba
    clc
    adc z:<setupScreenY
    sta z:<(setupScratch+2)
    clc
    adc #$0020
    bmi @offscreen
    sec
    sbc #$0100
    bpl @offscreen
    lda z:<(setupScratch+2)
    sta a:oamBuffer+1,x
    clc
    rts
@offscreen:
    lda #$00E0
    sta a:oamBuffer+1,x
    dec z:<setupPieceCount
    sec
    rts

; OAM attribute word (with priority bit 13 set) and the high-table bits: x bit 8 and the size
; bit (attribute bit 13 of the source).
SetupObj_SetOamAttr:
    .i16
    ldy #$0002
    lda (<setupSrcPtr),y
    sta z:<(setupScratch+6)
    .a16
    ora #$2000
    sta z:<(setupScratch+2)
    lda z:<(setupScratch+2)
    sta a:oamBuffer+2,x
    sep #$30
    .a8
    .i8
    lda z:<setupScratch
    and #$03
    tax
    lda f:SetupObj_OamHighMasks,x
    tay
    lda z:<setupScratch
    lsr a
    lsr a
    tax
    tya
    and a:oamHighBuffer,x
    sta a:oamHighBuffer,x
    lda z:<(setupScratch+5)
    asl a
    bcc @testSize
    lda z:<setupScratch
    and #$03
    tax
    lda f:SetupObj_OamHighBitA,x
    tay
    lda z:<setupScratch
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@testSize:
    lda z:<(setupScratch+7)
    bit #$20
    beq @done
    lda z:<setupScratch
    and #$03
    tax
    lda f:SetupObj_OamHighBitB,x
    tay
    lda z:<setupScratch
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@done:
    rep #$30
    .a16
    .i16
    rts

; As SetupObj_SetOamAttr with priority bit 13 cleared.
SetupObj_SetOamAttrLowPriority:
    .i16
    ldy #$0002
    lda (<setupSrcPtr),y
    sta z:<(setupScratch+6)
    .a16
    and #$DFFF
    sta z:<(setupScratch+2)
    lda z:<(setupScratch+2)
    sta a:oamBuffer+2,x
    sep #$30
    .a8
    .i8
    lda z:<setupScratch
    and #$03
    tax
    lda f:SetupObj_OamHighMasks,x
    tay
    lda z:<setupScratch
    lsr a
    lsr a
    tax
    tya
    and a:oamHighBuffer,x
    sta a:oamHighBuffer,x
    lda z:<(setupScratch+5)
    asl a
    bcc @testSize
    lda z:<setupScratch
    and #$03
    tax
    lda f:SetupObj_OamHighBitA,x
    tay
    lda z:<setupScratch
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@testSize:
    lda z:<(setupScratch+7)
    bit #$20
    beq @done
    lda z:<setupScratch
    and #$03
    tax
    lda f:SetupObj_OamHighBitB,x
    tay
    lda z:<setupScratch
    lsr a
    lsr a
    tax
    tya
    ora a:oamHighBuffer,x
    sta a:oamHighBuffer,x
@done:
    rep #$30
    .a16
    .i16
    rts

SetupObj_OamHighMasks:
    .byte $FC, $F3, $CF, $3F

; Runs the set-up script at C1:A until the $FF byte; each opcode goes through Setup_Dispatch.
; In: A = script address, 16-bit A/X/Y. Format: docs/formats/object-scripts.md.
Setup_RunScript:
    sta z:<setupScriptPtr
    .a16
    lda #$00C1
    sta z:<(setupScriptPtr+2)
@nextOpcode:
    sep #$30
    .a8
    .i8
    lda [<setupScriptPtr]
    cmp #$FF
    beq @done
    rep #$30
    .a16
    .i16
    inc z:<setupScriptPtr
    jsr Setup_Dispatch
    bra @nextOpcode
@done:
    rep #$30
    rts

; Jumps to the handler for opcode A (Setup_OpcodeHandlers); setupScriptPtr points past it.
Setup_Dispatch:
    .a16
    and #$00FF
    asl a
    tax
    jmp (.loword(Setup_OpcodeHandlers),x)

; 31 handler addresses for opcodes $00-$1E (20 distinct handlers).
Setup_OpcodeHandlers:
    .addr .loword(Setup_OpLoadPalette)
    .addr .loword(Setup_OpLoadPalette)
    .addr .loword(Setup_OpNop)
    .addr .loword(Setup_OpNop)
    .addr .loword(Setup_OpSpawn)
    .addr .loword(Setup_OpNopAlt)
    .addr .loword(Setup_OpNopAlt)
    .addr .loword(Setup_OpClearObjects)
    .addr .loword(Setup_OpSound)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackRam)
    .addr .loword(Setup_OpUnpackVram)
    .addr .loword(Setup_OpPoke)
    .addr .loword(Setup_OpSkipWord)
    .addr .loword(Setup_OpSkipWordAlt)
    .addr .loword(Setup_OpSpawnMain)
    .addr .loword(Setup_OpClearBgMap)
    .addr .loword(Setup_OpClearUpperObjects)
    .addr .loword(Setup_OpSpawnMainRecord)
    .addr .loword(Setup_OpUnpackVramHigh)
    .addr .loword(Setup_OpClearVram)
    .addr .loword(Setup_OpRun)
    .addr .loword(Setup_OpUnpackLzVram)
    .addr .loword(Setup_OpUnpackLzVramHigh)

; Opcode (id word, row word): loads palette id into palette row (Setup_LoadPaletteRow).
Setup_OpLoadPalette:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tay
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tax
    tya
    jmp Setup_LoadPaletteRow

; Opcode with no operands that does nothing.
Setup_OpNop:
    rts

; Opcode (flags word, handler word): SetupObj_Allocate.
Setup_OpSpawn:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tay
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tax
    jmp SetupObj_Allocate

; A second do-nothing opcode.
Setup_OpNopAlt:
    rts

; Opcode: clears all object records (SetupObj_ClearAll).
Setup_OpClearObjects:
    jmp SetupObj_ClearAll

; Opcode (word): sound command (Setup_PlaySong).
Setup_OpSound:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_PlaySong

; Opcode (word): unpacks graphics entry n to RAM (Setup_UnpackEntryToRam).
Setup_OpUnpackRam:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackEntryToRam

; Opcode (word): unpacks graphics entry n to VRAM (Setup_UnpackEntryToVram).
Setup_OpUnpackVram:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackEntryToVram

; Opcode (address word, value word): stores the value at 7E:address.
Setup_OpPoke:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    sta z:<setupScriptArg
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    sta (<setupScriptArg)
    rts

; Opcode (word): reads and ignores the word.
Setup_OpSkipWord:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_DoNothing

; A second opcode that reads and ignores a word.
Setup_OpSkipWordAlt:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_DoNothing

; Opcode (flags word, handler word): allocates the map entity's main object and initialises it
; (Setup_InitMainObject); a failed allocation is not checked.
Setup_OpSpawnMain:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tay
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    tax
    jsr SetupObj_Allocate
    jsr Setup_InitMainObject
    rts

; Initialises the main object X from its map entity (setupEntityOffset): position from entity
; bytes 10/11 * 16, defeatEvent from bytes 14-15, spawnParam, alive, monster stats for
; setupObjectType (Stub_Stats_InitActor), its palettes; then a map collision test.
Setup_InitMainObject:
    stx z:<setupCurObject
    ldy a:setupEntityOffset
    lda a:.loword(entityTable+10),y
    .a16
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:SetupObject::mapX,x
    lda a:.loword(entityTable+11),y
    and #$007F
    asl a
    asl a
    asl a
    asl a
    sta a:SetupObject::mapY,x
    lda a:.loword(entityTable+14),y
    and #$0FFF
    sta a:SetupObject::defeatEvent,x
    lda a:setupSpawnParam
    sta a:SetupObject::spawnParam,x
    lda #$0001
    sta a:Actor::slotState,x
    stz a:SetupObject::mapXSub,x
    stz a:SetupObject::mapYSub,x
    stz a:SetupObject::groundOffset,x
    lda a:SetupObject::mapY,x
    sta a:Actor::screenY,x
    stz a:SetupObject::hitReaction,x
    lda #$3000
    sta a:$0092,x
    stz a:Actor::effectState,x
    sep #$20
    .a8
    stz a:$0046,x
    stz a:Actor::colorCycle2Delay,x
    stz a:Actor::typeRecord+4,x
    lda #$01
    sta a:Actor::facing,x
    rep #$20
    .a16
    lda a:setupObjectType
    jsl Stub_Stats_InitActor
    lda a:setupObjectType
    ldx z:<setupCurObject
    jsr Setup_LoadPaletteList
    ldx z:<setupCurObject
    jsr SetupObj_TestMapCollision
    rts

; Loads the palette list Setup_PaletteLists[type - $54] ((row, id) byte pairs to $FF): row +
; setupPaletteBase goes to the object's paletteRows. In: A = object type, X = object.
Setup_LoadPaletteList:
    sec
    .a16
    sbc #$0054
    asl a
    tax
    lda #$C100
    sta z:<(setupScriptArg+1)
    lda f:Setup_PaletteLists,x
    sta z:<setupScriptArg
    ldx z:<setupCurObject
    lda a:setupPaletteBase
    sta a:SetupObject::paletteBase,x
    sta z:<(setupTemp+10)
@nextPair:
    lda [<setupScriptArg]
    inc z:<setupScriptArg
    and #$00FF
    cmp #$00FF
    beq @done
    sep #$20
    .a8
    clc
    adc z:<(setupTemp+10)
    sta a:SetupObject::paletteRows,x
    rep #$20
    .a16
    inx
    phx
    tax
    lda [<setupScriptArg]
    inc z:<setupScriptArg
    and #$00FF
    jsr Setup_LoadPaletteRow
    plx
    bra @nextPair
@done:
    rts

; Opcode: fills the frame map 7F:BC00 with $0300 words and BG2 map VRAM $3800 ($800 words).
Setup_OpClearBgMap:
    .a16
    lda #$BC00
    sta f:WMADDL
    sep #$20
    .a8
    lda #$01
    sta f:WMADDH
    .i16
    ldx #$0000
@fillMap:
    lda #$00
    sta f:WMDATA
    lda #$03
    sta f:WMDATA
    inx
    cpx #$0200
    bne @fillMap
    rep #$20
    .a16
    lda #$3800
    sta f:VMADDL
    ldx #$0000
    lda #$0300
@fillVram:
    sta f:VMDATAL
    inx
    cpx #$0800
    bne @fillVram
    rts
    ; Lone RTS after the routine's last return; nothing branches, jumps or points here.
@unreachedRts:
    rts

; Opcode: clears records 3-8 and all piece lists (7E:EC00-FC7F), then 7E:0E60-105F (setupObjectBusy of every
; record, and the cell tables after it), by fixed-source WRAM DMA of Setup_ZeroByte.
Setup_OpClearUpperObjects:
    .a16
    lda #$EC00
    sta f:WMADDL
    lda #.loword(Setup_ZeroByte)
    sta f:A1TL7
    lda #$1080
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:WMADDH
    lda #$08
    sta f:DMAP7
    lda #$80
    sta f:BBAD7
    lda #^Setup_ZeroByte
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    lda #$0E60
    sta f:WMADDL
    lda #$0200
    sta f:DASL7
    sep #$20
    .a8
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts

; Opcode (record word): spawns the main object from an object record (SetupObj_SpawnFromRecord, object_2),
; then Setup_InitMainObject.
Setup_OpSpawnMainRecord:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jsr SetupObj_SpawnFromRecord
    jsr Setup_InitMainObject
    rts

; Opcode (word): unpacks graphics entry n to the VRAM high bytes.
Setup_OpUnpackVramHigh:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackEntryToVramHigh

; Opcode: clears the frame map 7F:BC00-BFFF and the first half of VRAM (word addresses $0000-$3FFF, $8000
; bytes) by fixed-source DMA of Setup_ZeroByte.
Setup_OpClearVram:
    .a16
    lda #$BC00
    sta f:WMADDL
    lda #.loword(Setup_ZeroByte)
    sta f:A1TL7
    lda #$0400
    sta f:DASL7
    sep #$20
    .a8
    lda #$01
    sta f:WMADDH
    lda #$08
    sta f:DMAP7
    lda #$80
    sta f:BBAD7
    lda #^Setup_ZeroByte
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    lda #$0000
    sta f:VMADDL
    lda #.loword(Setup_ZeroByte)
    sta f:A1TL7
    lda #$8000
    sta f:DASL7
    sep #$20
    .a8
    lda #$09
    sta f:DMAP7
    lda #$18
    sta f:BBAD7
    lda #^Setup_ZeroByte
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts

; Opcode (address word): jumps to C2:address, which returns to the interpreter.
Setup_OpRun:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    sta z:<setupScriptArg
    jmp (setupScriptArg)

; Opcode (word): LZ-decompresses graphics entry n to 7F:6000, then unpacks it to VRAM.
Setup_OpUnpackLzVram:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackLzEntryToVram

; Opcode (word): as Setup_OpUnpackLzVram, to the VRAM high bytes.
Setup_OpUnpackLzVramHigh:
    lda [<setupScriptPtr]
    inc z:<setupScriptPtr
    inc z:<setupScriptPtr
    jmp Setup_UnpackLzEntryToVramHigh

; Unpacks graphics set A: SetupGfx_Sets[A] * 4 selects a list of up to 4 entry bytes at D0:BADF (ending at
; $FF); entry n gives a source word at D0:BB0C + 2n in bank DB, unpacked ($400 bytes) to 7F:7000 + $400 * k
; for list position k (MaskHist_UnpackToRam). Called by SetupObj_SpawnProjectile (object_2).
Setup_UnpackSetListToRam:
    tax
    lda f:SetupGfx_Sets,x
    .a16
    and #$00FF
    asl a
    asl a
    sta z:<(setupWorkArea+10)
@nextEntry:
    ldx z:<(setupWorkArea+10)
    lda f:SetupGfx_Sets+31,x
    and #$00FF
    cmp #$00FF
    beq @done
    asl a
    tax
    lda f:SetupGfx_Sets+76,x
    sta z:<setupSrcPtr
    lda #$0400
    sta z:<(setupWorkArea+44)
    lda z:<(setupWorkArea+10)
    and #$0003
    xba
    asl a
    asl a
    clc
    adc #$7000
    sta z:<setupDestPtr
    sep #$20
    .a8
    lda #$DB
    sta z:<(setupSrcPtr+2)
    lda #$7F
    sta z:<(setupDestPtr+2)
    rep #$20
    .a16
    stz z:<(setupWorkArea+46)
    stz z:<(setupWorkArea+48)
    jsr MaskHist_UnpackToRam
    inc z:<(setupWorkArea+10)
    bra @nextEntry
@done:
    rts

; Unpacks graphics entry A (8-byte records in SetupGfx_Entries: source bank, dest bank, source, dest, size)
; to RAM with the mask-and-history scheme (MaskHist_UnpackToRam).
Setup_UnpackEntryToRam:
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    lda f:SetupGfx_Entries,x
    sta z:<(setupSrcPtr+2)
    lda f:SetupGfx_Entries+1,x
    sta z:<(setupDestPtr+2)
    rep #$20
    .a16
    lda f:SetupGfx_Entries+2,x
    sta z:<setupSrcPtr
    lda f:SetupGfx_Entries+4,x
    sta z:<setupDestPtr
    lda f:SetupGfx_Entries+6,x
    sta z:<(setupWorkArea+44)
    stz z:<(setupWorkArea+46)
    stz z:<(setupWorkArea+48)
    jsr MaskHist_UnpackToRam
    rts

; Mask-and-history unpacker to RAM: per mask byte (MSB first) a set bit reads a literal, a
; clear bit repeats the byte two back. In: setupSrcPtr, setupDestPtr, z:$68 = size; skips
; 7F:4000-5FFF. 16-bit A, uses 8-bit X/Y internally.
MaskHist_UnpackToRam:
    sep #$10
    .i8
    clc
    lda z:<(setupWorkArea+44)
    .a16
    adc #$0007
    lsr a
    lsr a
    lsr a
    sta z:<(setupWorkArea+44)
@nextMask:
    lda [<setupSrcPtr]
    xba
    sta z:<(setupWorkArea+50)
    inc z:<setupSrcPtr
    ldx #$08
@nextBit:
    asl z:<(setupWorkArea+50)
    bcc @repeatHistory
    lda [<setupSrcPtr]
    inc z:<setupSrcPtr
    bra @storeByte
@repeatHistory:
    lda z:<(setupWorkArea+48)
@storeByte:
    ldy z:<(setupWorkArea+46)
    sty z:<(setupWorkArea+48)
    sta z:<(setupWorkArea+46)
    sta [<setupDestPtr]
    inc z:<setupDestPtr
    dex
    bne @nextBit
    lda z:<setupDestPtr
    cmp #$4000
    bne @countGroup
    clc
    adc #$2000
    sta z:<setupDestPtr
@countGroup:
    dec z:<(setupWorkArea+44)
    bne @nextMask
    rep #$10
    .i16
    rts

; Unpacks graphics entry A to VRAM (dest word = VRAM address).
Setup_UnpackEntryToVram:
    asl a
    asl a
    asl a
    tax
    sep #$20
    .a8
    lda f:SetupGfx_Entries,x
    sta z:<(setupSrcPtr+2)
    rep #$20
    .a16
    lda f:SetupGfx_Entries+2,x
    sta z:<setupSrcPtr
    lda f:SetupGfx_Entries+4,x
    sta f:VMADDL
    lda f:SetupGfx_Entries+6,x
    sta z:<(setupWorkArea+44)
    stz z:<(setupWorkArea+46)
    stz z:<(setupWorkArea+48)
    jsr MaskHist_UnpackToVram
    rts

; Mask-and-history unpacker to VRAM, alternating low and high bytes (VMDATAL first, then VMDATAH). Sets DB = $00
; for the register stores and restores it. In: setupSrcPtr, z:$68 = size; VMADD already set.
MaskHist_UnpackToVram:
    sep #$10
    .i8
    phb
    ldx #$00
    phx
    plb
    stz z:<(setupWorkArea+52)
    clc
    lda z:<(setupWorkArea+44)
    .a16
    adc #$0007
    lsr a
    lsr a
    lsr a
    sta z:<(setupWorkArea+44)
@nextMask:
    lda [<setupSrcPtr]
    xba
    sta z:<(setupWorkArea+50)
    inc z:<setupSrcPtr
    ldx #$08
@nextBit:
    asl z:<(setupWorkArea+50)
    bcc @repeatHistory
    lda [<setupSrcPtr]
    inc z:<setupSrcPtr
    bra @storeByte
@repeatHistory:
    lda z:<(setupWorkArea+48)
@storeByte:
    ldy z:<(setupWorkArea+46)
    sty z:<(setupWorkArea+48)
    sta z:<(setupWorkArea+46)
    lda z:<(setupWorkArea+52)
    eor #$0001
    sta z:<(setupWorkArea+52)
    beq @highByte
    ldy z:<(setupWorkArea+46)
    sty a:VMDATAL
    bra @countBit
@highByte:
    ldy z:<(setupWorkArea+46)
    sty a:VMDATAH
@countBit:
    dex
    bne @nextBit
    dec z:<(setupWorkArea+44)
    bne @nextMask
    plb
    rep #$10
    .i16
    rts

; Unpacks graphics entry A to the VRAM high bytes only.
Setup_UnpackEntryToVramHigh:
    asl a
    asl a
    asl a
    tax
    lda f:SetupGfx_Entries+4,x
    sta f:VMADDL
    lda f:SetupGfx_Entries+2,x
    sta z:<setupSrcPtr
    lda f:SetupGfx_Entries+6,x
    sta z:<(setupWorkArea+44)
    stz z:<(setupWorkArea+46)
    stz z:<(setupWorkArea+48)
    sep #$20
    .a8
    lda f:SetupGfx_Entries,x
    sta z:<(setupSrcPtr+2)
    rep #$20
    .a16
    jsr MaskHist_UnpackToVramHigh
    rts

; Mask-and-history unpacker writing only VMDATAH. Sets DB = $00 for the register stores and restores it.
MaskHist_UnpackToVramHigh:
    sep #$10
    .i8
    phb
    ldx #$00
    phx
    plb
    clc
    lda z:<(setupWorkArea+44)
    .a16
    adc #$0007
    lsr a
    lsr a
    lsr a
    sta z:<(setupWorkArea+44)
@nextMask:
    lda [<setupSrcPtr]
    xba
    sta z:<(setupWorkArea+50)
    inc z:<setupSrcPtr
    ldx #$08
@nextBit:
    asl z:<(setupWorkArea+50)
    bcc @repeatHistory
    lda [<setupSrcPtr]
    inc z:<setupSrcPtr
    bra @storeByte
@repeatHistory:
    lda z:<(setupWorkArea+48)
@storeByte:
    ldy z:<(setupWorkArea+46)
    sty z:<(setupWorkArea+48)
    sta z:<(setupWorkArea+46)
    ldy z:<(setupWorkArea+46)
    sty a:VMDATAH
    dex
    bne @nextBit
    dec z:<(setupWorkArea+44)
    bne @nextMask
    plb
    rep #$10
    .i16
    rts

; LZ-decompresses entry A to 7F:6000 (Lz_DecompressFar), then MaskHist_UnpackToVram.
Setup_UnpackLzEntryToVram:
    asl a
    asl a
    asl a
    tax
    lda f:SetupGfx_Entries,x
    sta z:<setupScratch
    sta z:<(setupScratch+8)
    lda f:SetupGfx_Entries+2,x
    sta z:<(setupScratch+2)
    lda f:SetupGfx_Entries+4,x
    sta z:<(setupScratch+4)
    lda f:SetupGfx_Entries+6,x
    sta z:<(setupScratch+6)
    .i16
    ldy #$6000
    ldx z:<(setupScratch+2)
    .a16
    lda #$007F
    sta z:<(setupScratch+9)
    lda z:<(setupScratch+8)
    jsl Lz_DecompressFar
    sep #$20
    .a8
    lda #$7F
    sta z:<(setupSrcPtr+2)
    rep #$20
    .a16
    lda #$6000
    sta z:<setupSrcPtr
    lda z:<(setupScratch+4)
    sta f:VMADDL
    lda z:<(setupScratch+6)
    sta z:<(setupWorkArea+44)
    stz z:<(setupWorkArea+46)
    stz z:<(setupWorkArea+48)
    jmp MaskHist_UnpackToVram

; LZ-decompresses entry A to 7F:6000, then MaskHist_UnpackToVramHigh.
Setup_UnpackLzEntryToVramHigh:
    asl a
    asl a
    asl a
    tax
    lda f:SetupGfx_Entries,x
    sta z:<setupScratch
    sta z:<(setupScratch+8)
    lda f:SetupGfx_Entries+2,x
    sta z:<(setupScratch+2)
    lda f:SetupGfx_Entries+4,x
    sta z:<(setupScratch+4)
    lda f:SetupGfx_Entries+6,x
    sta z:<(setupScratch+6)
    .i16
    ldy #$6000
    ldx z:<(setupScratch+2)
    .a16
    lda #$007F
    sta z:<(setupScratch+9)
    lda z:<(setupScratch+8)
    jsl Lz_DecompressFar
    sep #$20
    .a8
    lda #$7F
    sta z:<(setupSrcPtr+2)
    rep #$20
    .a16
    lda #$6000
    sta z:<setupSrcPtr
    lda z:<(setupScratch+4)
    sta f:VMADDL
    lda z:<(setupScratch+6)
    sta z:<(setupWorkArea+44)
    stz z:<(setupWorkArea+46)
    stz z:<(setupWorkArea+48)
    jmp MaskHist_UnpackToVramHigh

; Loads palette id A (address from SetupGfx_PaletteAddrs, 32 bytes in bank C2) into palette row X & $0F of
; bgPaletteShadow by WRAM DMA and records it in paletteRowIds.
Setup_LoadPaletteRow:
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16
    tay
    txa
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    sta f:WMADDL
    tya
    asl a
    tax
    lda f:SetupGfx_PaletteAddrs,x
    sta f:A1TL7
    lda #$0020
    sta f:DASL7
    sep #$20
    .a8
    lda #$00
    sta f:WMADDH
    lda #$00
    sta f:DMAP7
    lda #$80
    sta f:BBAD7
    lda #$C2
    sta f:A1B7
    lda #$80
    sta f:MDMAEN
    rep #$20
    .a16
    rts

; Records palette id A for row X in paletteRowIds, then falls into Setup_CopyPaletteRow.
Setup_SetPaletteRow:
    sep #$20
    .a8
    sta a:paletteRowIds,x
    rep #$20
    .a16

; Copies palette id A into palette row X of bgPaletteShadow by CPU loop.
Setup_CopyPaletteRow:
    tay
    txa
    .a16
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    sta z:<setupSrcPtr
    lda #$C200
    sta z:<(setupWorkPtr+1)
    tya
    asl a
    tax
    lda f:SetupGfx_PaletteAddrs,x
    sta z:<setupWorkPtr
    .i16
    ldy #$0000
@copyColor:
    lda [<setupWorkPtr],y
    sta (<setupSrcPtr),y
    iny
    iny
    cpy #$0020
    bcc @copyColor
    rts

; Empty routine (RTS); target of the skip-word opcodes.
Setup_DoNothing:
    rts

; Spawns the palette task object (SetupObj_PaletteTaskHandler, flags $6000: upper slot, every frame).
; In: A = mode (0 = one-shot), X = palette id, Y = row and options. Carry set if no record (A/X/Y popped).
SetupObj_SpawnPaletteTask:
    pha
    phx
    phy
    .i16
    ldx #.loword(SetupObj_PaletteTaskHandler)
    ldy #$6000
    jsr SetupObj_Allocate
    bcs @noRecord
    pla
    sta a:SetupObject::animDelay,x
    pla
    sta a:SetupObject::animPos,x
    pla
    sta a:SetupObject::animScript,x
    rts
@noRecord:
    ply
    plx
    pla
    rts

; Handler of the palette task: in one-shot mode copies one colour (option bit 15) or the whole
; palette id into the row and frees itself (carry set); otherwise runs the state routine for
; its state from SetupObj_PaletteTaskStates (or ...Alt when option bit 15 is set).
SetupObj_PaletteTaskHandler:
    lda a:SetupObject::animScript,x
    beq @oneShot
    jmp @runState
@oneShot:
    lda a:SetupObject::animDelay,x
    bpl @wholeRow
    .a16
    and #$0F00
    xba
    asl a
    sta z:<(setupWorkArea+42)
    lda a:SetupObject::animPos,x
    asl a
    tax
    lda z:<(setupWorkArea+42)
    clc
    adc f:SetupGfx_PaletteAddrs,x
    sta z:<setupWorkPtr
    ldx z:<setupCurObject
    lda a:SetupObject::animDelay,x
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    adc z:<(setupWorkArea+42)
    sta z:<setupSrcPtr
    sep #$20
    .a8
    lda #$C2
    sta z:<(setupWorkPtr+2)
    rep #$20
    .a16
    lda [<setupWorkPtr]
    sta (<setupSrcPtr)
    sec
    rts
@wholeRow:
    and #$000F
    xba
    lsr a
    lsr a
    lsr a
    clc
    adc #$0600
    sta z:<setupWorkPtr
    lda a:SetupObject::animPos,x
    asl a
    tax
    lda #$C200
    sta z:<(setupSrcPtr+1)
    lda f:SetupGfx_PaletteAddrs,x
    sta z:<setupSrcPtr
    .i16
    ldy #$0000
@copyColor:
    lda [<setupSrcPtr],y
    sta (<setupWorkPtr),y
    iny
    iny
    cpy #$0020
    bne @copyColor
    ldx z:<setupCurObject
    rep #$20
    sec
    rts
@runState:
    lda a:SetupObject::animDelay,x
    bmi SetupObj_PaletteTaskRunAltState
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupObj_PaletteTaskStates),x)

; State routines of the palette task (they run on into object_2: C2:27F2 and up).
SetupObj_PaletteTaskStates:
    .addr .loword(PaletteFade_StartRow)
    .addr .loword(PaletteFade_StepsColors0To3)
    .addr .loword(PaletteFade_StepsColors4To7)
    .addr .loword(PaletteFade_StepsColors8To11)
    .addr .loword(PaletteFade_StepsColors12To15)
    .addr .loword(PaletteFade_StepRow)
    .addr .loword(PaletteFade_Finish)

SetupObj_PaletteTaskRunAltState:
    lda a:SetupObject::state,x
    asl a
    tax
    jmp (.loword(SetupObj_PaletteTaskStatesAlt),x)

; State routines of the palette task with option bit 15 (C2:28FA and up).
SetupObj_PaletteTaskStatesAlt:
    .addr .loword(PaletteFade_StartColor)
    .addr .loword(PaletteFade_StepsOneColor)
    .addr .loword(PaletteFade_NextState)
    .addr .loword(PaletteFade_NextState)
    .addr .loword(PaletteFade_NextState)
    .addr .loword(PaletteFade_StepColor)
    .addr .loword(PaletteFade_Finish)
