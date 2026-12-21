; object/anim.s
; C2:1394-C2:1A81
; Generated from db/ and the ROM by tools/build.py; edit the database, not this file.

.include "common.inc"

.segment "BANK_C2"

.export SetupObj_SetAnimation, SetupObj_UpdateAnimation, SetupObj_NudgeVertical
.export SetupObj_NudgeHorizontal, SetupObj_TestMapCollision, SetupObj_TestCharacterCollision
.export SetupObj_TestCharacterOverlap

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

; Script command: flips the object horizontally (toggles SETUPOBJ_HFLIP).
ObjAnim_ToggleHFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    eor #SETUPOBJ_HFLIP
    sta a:SetupObject::flags,x
    rts

; Script command: toggles SETUPOBJ_VFLIP.
; Never runs: no object sprite script uses command $03.
ObjAnim_ToggleVFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    eor #SETUPOBJ_VFLIP
    sta a:SetupObject::flags,x
    rts

; Script command: clears SETUPOBJ_HFLIP.
; Never runs: no object sprite script uses command $05.
ObjAnim_ClearHFlip:
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    .a16
    and #$FFFF^SETUPOBJ_HFLIP
    sta a:SetupObject::flags,x
    rts

; Script command: clears SETUPOBJ_VFLIP.
; Never runs: no object sprite script uses command $09.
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
; Never runs: no object sprite script uses command $0B.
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
    stz z:<(moveDx+1)
    stz z:<(moveDy+1)
    ldx z:<setupCurObject
    lda [<spriteScriptPtr],y
    sta z:<moveDx
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_HFLIP
    beq @noHflip
    lda z:<moveDx
    eor #$FF
    inc a
    sta z:<moveDx
@noHflip:
    iny
    lda [<spriteScriptPtr],y
    sta z:<moveDy
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_VFLIP
    beq @extendDx
    lda z:<moveDy
    eor #$FF
    inc a
    sta z:<moveDy
@extendDx:
    lda z:<moveDx
    bpl @extendDy
    lda #$FF
    sta z:<(moveDx+1)
@extendDy:
    lda z:<moveDy
    bpl @move
    lda #$FF
    sta z:<(moveDy+1)
@move:
    iny
    phy
    rep #$20
    .a16
    lda z:<moveDx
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
    sbc z:<moveDx
    sta a:SetupObject::mapX,x
    jsr SetupObj_NudgeVertical
@moveY:
    lda z:<moveDy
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
    sbc z:<moveDy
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

; Out: carry set if the object is off the map, or, with SETUPOBJ_MAP_COLLISION, hits a wall tile at
; one of the points (x + w, y), (x - w, y), (x, y + h), (x, y - h) around (mapX, mapY + groundOffset),
; w/h from SetupObj_MapBoxSizes by sizeIndex (contact bits 1, 4, 2, 8). Also reads its ground layer.
; Collision map 7F:0000, tile attributes layer1TileProps, each +$4000/+$400 for flag bit 1 and again
; for bit 15 of actor 0's layerFlags word (bit 7 of the byte after it, frameChanged). Out: X = setupCurObject
; (not on the off-map exit). Sets setupCurFlags.
SetupObj_TestMapCollision:
    lda a:SetupObject::flags,x
    sta z:<setupCurFlags
    lda a:SetupObject::mapX,x
    cmp a:layer1PixelWidth
    bcs @offMap
    sta z:<footX
    lda a:SetupObject::mapY,x
    clc
    adc a:SetupObject::groundOffset,x
    cmp a:layer1PixelHeight
    bcc @onMap
@offMap:
    rts
@onMap:
    sta z:<footY
    lda a:SetupObject::sizeIndex,x
    asl a
    tax
    lda f:SetupObj_MapBoxSizes,x
    .a16
    and #$00FF
    sta z:<mapBoxHalfWidth
    lda f:SetupObj_MapBoxSizes+1,x
    and #$00FF
    sta z:<mapBoxHalfHeight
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
    sta z:<probeDirBit
    lda z:<footX
    clc
    adc z:<mapBoxHalfWidth
    sta z:<probeX
    lda z:<footY
    sta z:<probeY
    jsr SetupObj_TestTileAt
    bcs @done
    lda #$0004
    sta z:<probeDirBit
    lda z:<footX
    sec
    sbc z:<mapBoxHalfWidth
    sta z:<probeX
    jsr SetupObj_TestTileAt
    bcs @done
    lda #$0002
    sta z:<probeDirBit
    lda z:<footX
    sta z:<probeX
    lda z:<footY
    clc
    adc z:<mapBoxHalfHeight
    sta z:<probeY
    jsr SetupObj_TestTileAt
    bcs @done
    lda #$0008
    sta z:<probeDirBit
    lda z:<footY
    sec
    sbc z:<mapBoxHalfHeight
    sta z:<probeY
    jsr SetupObj_TestTileAt
@done:
    ldx z:<setupCurObject
    rts

; Stores the layer bits (0-1) of the tile under (footX, footY) in the object's layerFlags.
SetupObj_ReadGroundLayer:
    lda z:<footY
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
    lda z:<footX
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

; Out: carry set if the tile at (probeX, probeY) is a wall for the object: (attribute bits 0-1 | layerFlags) = 3, or
; the high nibble of attribute byte 2 is 1; then contactBits |= probeDirBit, the direction is blocked
; (SetupObj_SetBlockedDir) and X = setupCurObject.
SetupObj_TestTileAt:
    lda z:<probeY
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
    lda z:<probeX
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
    lda z:<probeDirBit
    ora a:SetupObject::contactBits,x
    sta a:SetupObject::contactBits,x
    jsr SetupObj_SetBlockedDir
    ldx z:<setupCurObject
    sec
    rts

; Records direction probeDirBit (1 right, 2 down, 4 left, 8 up) in blockedDirs, clearing the opposite one
; (SetupObj_DirKeepMasks). Out: X = setupCurObject.
SetupObj_SetBlockedDir:
    sep #$20
    .a8
    lda z:<probeDirBit
    lsr a
    tax
    lda f:SetupObj_DirKeepMasks,x
    ldx z:<setupCurObject
    and a:SetupObject::blockedDirs,x
    sta a:SetupObject::blockedDirs,x
    rep #$20
    .a16
    lda z:<probeDirBit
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
    adc #.loword(actors)
    tax
    lda a:Actor::slotState,x
    cmp #SLOT_ACTIVE
    bne @skipCharacter
    lda a:Actor::status,x
    bit #STATUS_DEAD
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
; Never runs: no object sprite script uses command $0F.
ObjAnim_Nop:
    ldx z:<setupCurObject
    rts

; Script command (word): continues the script at that position.
ObjAnim_Jump:
    ldx z:<setupCurObject
    lda [<spriteScriptPtr],y
    tay
    sta a:SetupObject::animPos,x
    rts

; Script command (offset word, value word): params[offset] = value.
; Never runs: no object sprite script uses command $13.
ObjAnim_SetParam:
    lda [<spriteScriptPtr],y
    clc
    adc z:<setupCurObject
    tax
    iny
    iny
    lda [<spriteScriptPtr],y
    sta a:SetupObject::params,x
    iny
    iny
    ldx z:<setupCurObject
    rts

; Script command (word): switches to sprite script n from its start.
ObjAnim_StartScript:
    ldx z:<setupCurObject
    lda [<spriteScriptPtr],y
    sta a:SetupObject::animScript,x
    stz a:SetupObject::animPos,x
    asl a
    tax
    lda f:SetupAnim_ScriptTable,x
    sta z:<spriteScriptPtr
    .i16
    ldy #$0000
    ldx z:<setupCurObject
    rts

; Script command (word): plays sound n (Setup_PlaySfx, X = $0F).
ObjAnim_Sound:
    lda [<spriteScriptPtr],y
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
    lda [<spriteScriptPtr],y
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
    adc #.loword(actors)
    tax
    lda a:Actor::status,x
    and #STATUS_IMMOBILE|STATUS_FROZEN|STATUS_PETRIFIED|STATUS_SPACED_OUT|STATUS_BARREL|STATUS_ENGULFED|STATUS_DEAD
    bne @skipByte
    lda a:Actor::effectState,x
    and #$00FF
    bne @skipByte
    lda [<spriteScriptPtr],y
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
    sta z:<objectX
    lda a:SetupObject::mapY,x
    sta z:<objectY
    sep #$20
    .a8
    stz z:<(linkDx+1)
    stz z:<(linkDy+1)
    lda [<spriteScriptPtr],y
    sta z:<linkDx
    bpl @extendDy
    lda #$FF
    sta z:<(linkDx+1)
@extendDy:
    iny
    lda [<spriteScriptPtr],y
    sta z:<linkDy
    bpl @mirror
    lda #$FF
    sta z:<(linkDy+1)
@mirror:
    iny
    rep #$20
    .a16
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_HFLIP
    beq @noHflip
    lda z:<linkDx
    eor #$FFFF
    inc a
    sta z:<linkDx
@noHflip:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_VFLIP
    beq @place
    lda z:<linkDy
    eor #$FFFF
    inc a
    sta z:<linkDy
@place:
    lda a:SetupObject::targetSlot,x
    and #$00FF
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    lda z:<objectX
    clc
    adc z:<linkDx
    sta a:Actor::xPos,x
    lda z:<objectY
    clc
    adc z:<linkDy
    sta a:Actor::yPos,x
    ldx z:<setupCurObject
    rts

; Script command (step, active bytes): sets the linked actor's animStep and animStepActive, moveTimer =
; 5 * active, and clears its xSpeed/ySpeed.
; Never runs: no object sprite script uses command $21.
ObjAnim_SetLinkedAnimStep:
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    sep #$20
    .a8
    lda [<spriteScriptPtr],y
    iny
    sta a:Actor::animStep,x
    lda [<spriteScriptPtr],y
    sta a:Actor::animStepActive,x
    asl a
    asl a
    clc
    adc [<spriteScriptPtr],y
    iny
    sta a:Actor::moveTimer,x
    stz a:Actor::xSpeed,x
    stz a:Actor::ySpeed,x
    rep #$20
    .a16
    ldx z:<setupCurObject
    rts

; Script command (x, y, n bytes): sets the linked actor's xSpeed, ySpeed and moveTimer = 5 * n.
; Never runs: no object sprite script uses command $23.
ObjAnim_SetLinkedSpeed:
    ldx z:<setupCurObject
    lda a:SetupObject::targetSlot,x
    .a16
    and #$00FF
    xba
    asl a
    clc
    adc #.loword(actors)
    tax
    sep #$20
    .a8
    lda [<spriteScriptPtr],y
    iny
    sta a:Actor::xSpeed,x
    lda [<spriteScriptPtr],y
    iny
    sta a:Actor::ySpeed,x
    lda [<spriteScriptPtr],y
    asl a
    asl a
    clc
    adc [<spriteScriptPtr],y
    iny
    sta a:Actor::moveTimer,x
    rep #$20
    .a16
    ldx z:<setupCurObject
    rts

; Script command (script word, dx, dy): spawns a child (SetupChild_Update, object; flags = parent flags & $88E7
; | $0220) at the offset with sprite script n; params = parent record, dx, dy. The allocation's carry is not
; checked: with no free record the fields are written at X = 9.
ObjAnim_SpawnChild:
    stz z:<(childDx+1)
    stz z:<(childDy+1)
    lda [<spriteScriptPtr],y
    iny
    iny
    sta z:<childScript
    jsr SetupObj_GetChildPosition
    phy
    lda a:SetupObject::flags,x
    .a16
    and #SETUPOBJ_CAMERA_MASK|SETUPOBJ_MODE7|SETUPOBJ_FIXED_SCREEN_Y|SETUPOBJ_HFLIP|SETUPOBJ_VFLIP|SETUPOBJ_ANIMATED|SETUPOBJ_CELL_TILES
    ora #SETUPOBJ_FIXED_SCREEN_Y|$200
    tay
    .i16
    ldx #.loword(SetupChild_Update)
    jsr SetupObj_Allocate
    lda z:<childScript
    sta a:SetupObject::animScript,x
    lda z:<childX
    sta a:SetupObject::mapX,x
    lda z:<childY
    sta a:SetupObject::mapY,x
    lda z:<childZ
    sta a:SetupObject::z,x
    lda z:<childParent
    sta a:SetupObject::params,x
    lda z:<childDx
    sta a:SetupObject::params+2,x
    lda z:<childDy
    sta a:SetupObject::params+4,x
    ldx z:<setupCurObject
    ply
    rts

; Reads a signed dx, dy (mirrored by the flip flags) and returns the child position in childX / childY,
; z in childZ, the parent record in childParent. The caller clears the high bytes of childDx / childDy first.
; Out: X = setupCurObject, Y after the two bytes, 16-bit A.
SetupObj_GetChildPosition:
    sep #$20
    .a8
    lda [<spriteScriptPtr],y
    sta z:<childDx
    bpl @extendDy
    lda #$FF
    sta z:<(childDx+1)
@extendDy:
    iny
    lda [<spriteScriptPtr],y
    sta z:<childDy
    bpl @mirror
    lda #$FF
    sta z:<(childDy+1)
@mirror:
    iny
    phy
    rep #$20
    .a16
    ldx z:<setupCurObject
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_HFLIP
    beq @noHflip
    lda z:<childDx
    eor #$FFFF
    inc a
    sta z:<childDx
@noHflip:
    lda a:SetupObject::flags,x
    bit #SETUPOBJ_VFLIP
    beq @store
    lda z:<childDy
    eor #$FFFF
    inc a
    sta z:<childDy
@store:
    lda a:SetupObject::mapX,x
    clc
    adc z:<childDx
    sta z:<childX
    lda a:SetupObject::mapY,x
    clc
    adc z:<childDy
    sta z:<childY
    lda a:SetupObject::z,x
    sta z:<childZ
    stx z:<childParent
    ply
    rts

; Script command: clears the frame map buffer 7F:BC00-BFFF by fixed-source DMA. Unlike the other commands it
; does not reload X (left at the command index $26).
; Never runs: no object sprite script uses command $27.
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
    lda #DMAP_1REG|DMAP_FIXED
    sta f:DMAP7
    lda #<WMDATA
    sta f:BBAD7
    lda #^Setup_ZeroByte
    sta f:A1B7
    lda #DMA_CH7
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

; Script command (word): Setup_RunAnimCommand (object) with it: actor animation command (high byte) with
; its operand (low byte) on actor setupAnimCommandActor.
ObjAnim_RunActorAnimCommand:
    lda [<spriteScriptPtr],y
    iny
    iny
    phy
    jsr Setup_RunAnimCommand
    ply
    ldx z:<setupCurObject
    rts

; Script command (word): sets screenY.
ObjAnim_SetScreenY:
    lda [<spriteScriptPtr],y
    iny
    iny
    ldx z:<setupCurObject
    sta a:Actor::screenY,x
    rts

; Script command (word): sets pieceXOffset/pieceYOffset.
ObjAnim_SetPieceOffset:
    lda [<spriteScriptPtr],y
    ldx z:<setupCurObject
    sta a:SetupObject::pieceXOffset,x
    iny
    iny
    rts

; Script command (script word, flags word, dx, dy): ObjAnim_SpawnChild with explicit flags (also no check for a
; failed allocation).
ObjAnim_SpawnChildWithFlags:
    stz z:<(childDx+1)
    stz z:<(childDy+1)
    lda [<spriteScriptPtr],y
    iny
    iny
    sta z:<childScript
    lda [<spriteScriptPtr],y
    iny
    iny
    sta z:<childFlags
    jsr SetupObj_GetChildPosition
    phy
    ldy z:<childFlags
    .i16
    ldx #.loword(SetupChild_Update)
    jsr SetupObj_Allocate
    lda z:<childScript
    sta a:SetupObject::animScript,x
    lda z:<childX
    sta a:SetupObject::mapX,x
    lda z:<childY
    sta a:SetupObject::mapY,x
    lda z:<childZ
    sta a:SetupObject::z,x
    lda z:<childParent
    sta a:SetupObject::params,x
    lda z:<childDx
    sta a:SetupObject::params+2,x
    lda z:<childDy
    sta a:SetupObject::params+4,x
    ldx z:<setupCurObject
    ply
    rts
